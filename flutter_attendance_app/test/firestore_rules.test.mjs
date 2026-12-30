import assert from 'node:assert/strict';
import { after, before, beforeEach, test } from 'node:test';
import { readFile } from 'node:fs/promises';
import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, getDoc, getDocs, collection, setDoc, updateDoc, writeBatch, runTransaction, serverTimestamp, increment, Timestamp } from 'firebase/firestore';

let env;
let alpha;
let beta;
let admin;
const eventPath = 'events/atelier-a';
const member = (uid) => env.authenticatedContext(uid, { firebase: { sign_in_provider: 'anonymous' } }).firestore();

before(async () => {
  assert.ok(process.env.FIRESTORE_EMULATOR_HOST, 'Un émulateur est obligatoire ; aucun accès à la production.');
  env = await initializeTestEnvironment({
    projectId: 'demo-cjm-attendance',
    firestore: { rules: await readFile(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
  alpha = member('alpha');
  beta = member('beta');
  admin = env.authenticatedContext('admin', { firebase: { sign_in_provider: 'password' } }).firestore();
});
after(async () => { await env?.cleanup(); });
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), eventPath), {
      name: 'Atelier A', location: 'Salle A', is_active: true,
      created_at: Timestamp.fromMillis(1000), participant_count: 0,
    });
  });
});

function batchAttendance(db, uid, changes = {}, eventChanges = {}) {
  const batch = writeBatch(db);
  batch.set(doc(db, `${eventPath}/participants/${uid}`), {
    nom: uid, event_id: 'atelier-a', timestamp: serverTimestamp(), ...changes,
  });
  batch.update(doc(db, eventPath), { participant_count: increment(1), ...eventChanges });
  return batch.commit();
}

async function transactionalAttendance(db, uid) {
  const event = doc(db, eventPath);
  const participant = doc(db, `${eventPath}/participants/${uid}`);
  return runTransaction(db, async (tx) => {
    const snapshot = await tx.get(event);
    if (!snapshot.exists() || !(snapshot.data().is_active ?? true)) throw new Error('closed');
    if ((await tx.get(participant)).exists()) throw new Error('duplicate');
    tx.set(participant, { nom: uid, event_id: 'atelier-a', timestamp: serverTimestamp() });
    tx.update(event, { participant_count: increment(1) });
    return snapshot.data().name;
  });
}

async function count() { return (await getDoc(doc(admin, eventPath))).data().participant_count; }

test('un membre lit son document absent et pointe avec une heure serveur', async () => {
  assert.equal((await assertSucceeds(getDoc(doc(alpha, `${eventPath}/participants/alpha`)))).exists(), false);
  assert.equal(await assertSucceeds(transactionalAttendance(alpha, 'alpha')), 'Atelier A');
  const participant = (await getDoc(doc(alpha, `${eventPath}/participants/alpha`))).data();
  assert.equal(participant.nom, 'alpha');
  assert.equal(participant.event_id, 'atelier-a');
  assert.ok(participant.timestamp instanceof Timestamp);
  assert.equal(await count(), 1);
});

test('deux scans simultanés de la même session ne modifient qu’une présence', async () => {
  const results = await Promise.allSettled([
    transactionalAttendance(alpha, 'alpha'), transactionalAttendance(alpha, 'alpha'),
  ]);
  assert.equal(results.filter((r) => r.status === 'fulfilled').length, 1);
  // Le SDK peut recevoir le refus des règles avant de rejouer la transaction.
  // La traduction vers DuplicateScanFailure est testée côté dépôt Dart.
  assert.equal(results.filter((r) => r.status === 'rejected' &&
    (r.reason.message === 'duplicate' || r.reason.code === 'permission-denied')).length, 1,
    JSON.stringify(results.map((r) => ({ status: r.status, code: r.reason?.code, message: r.reason?.message }))));
  assert.equal(await count(), 1);
  const first = (await getDoc(doc(alpha, `${eventPath}/participants/alpha`))).data();
  await assertFails(batchAttendance(alpha, 'alpha', { nom: 'Autre nom' }));
  assert.deepEqual((await getDoc(doc(alpha, `${eventPath}/participants/alpha`))).data(), first);
  assert.equal(await count(), 1);
});

test('deux sessions concurrentes persistent avec un compteur de deux après relecture', async () => {
  await Promise.all([transactionalAttendance(alpha, 'alpha'), transactionalAttendance(beta, 'beta')]);
  assert.equal(await count(), 2);
  const people = await getDocs(collection(admin, `${eventPath}/participants`));
  assert.deepEqual(people.docs.map((p) => p.data().nom).sort(), ['alpha', 'beta']);
  await assertFails(transactionalAttendance(alpha, 'beta'));
  assert.equal(await count(), 2);
});

test('un événement ancien sans état ni compteur accepte un premier scan puis refuse le doublon', async () => {
  await setDoc(doc(admin, eventPath), { name: 'Ancien atelier', created_at: Timestamp.fromMillis(1000) });
  assert.equal(await transactionalAttendance(alpha, 'alpha'), 'Ancien atelier');
  const ref = doc(alpha, `${eventPath}/participants/alpha`);
  const first = (await getDoc(ref)).data();
  await assert.rejects(transactionalAttendance(alpha, 'alpha'), /duplicate/);
  await assertFails(batchAttendance(alpha, 'alpha'));
  assert.deepEqual((await getDoc(ref)).data(), first);
  assert.equal(await count(), 1);
});

test('après clôture, seul le RH peut encore consulter la fiche de présence', async () => {
  await batchAttendance(alpha, 'alpha');
  await updateDoc(doc(admin, eventPath), { is_active: false });
  await assertFails(getDoc(doc(alpha, `${eventPath}/participants/alpha`)));
  assert.equal((await getDoc(doc(admin, `${eventPath}/participants/alpha`))).data().nom, 'alpha');
  assert.equal(await count(), 1);
});
test('un événement fermé refuse même une écriture atomique directe', async () => {
  await updateDoc(doc(admin, eventPath), { is_active: false });
  await assertFails(batchAttendance(alpha, 'alpha'));
  assert.equal(await count(), 0);
  assert.equal((await getDocs(collection(admin, `${eventPath}/participants`))).empty, true);
});

test('une clôture entre lecture et validation empêche le pointage', async () => {
  let closed = false;
  await assert.rejects(runTransaction(alpha, async (tx) => {
    const event = doc(alpha, eventPath);
    const participant = doc(alpha, `${eventPath}/participants/alpha`);
    const snapshot = await tx.get(event);
    if (!snapshot.data().is_active) throw new Error('closed');
    await tx.get(participant);
    if (!closed) {
      closed = true;
      await updateDoc(doc(admin, eventPath), { is_active: false });
    }
    tx.set(participant, { nom: 'alpha', event_id: 'atelier-a', timestamp: serverTimestamp() });
    tx.update(event, { participant_count: increment(1) });
  }));
  assert.equal(await count(), 0);
  assert.equal((await getDoc(doc(admin, `${eventPath}/participants/alpha`))).exists(), false);
});

test('ni compteur seul, ni présence seule, ni incrément arbitraire ne sont permis', async () => {
  await assertFails(updateDoc(doc(alpha, eventPath), { participant_count: increment(1) }));
  await assertFails(setDoc(doc(alpha, `${eventPath}/participants/alpha`), {
    nom: 'alpha', event_id: 'atelier-a', timestamp: serverTimestamp(),
  }));
  await assertFails(batchAttendance(alpha, 'alpha', {}, { participant_count: increment(2) }));
  assert.equal(await count(), 0);
});

test('un membre ne peut ni changer l’événement ni usurper un UID', async () => {
  await assertFails(batchAttendance(alpha, 'alpha', {}, { name: 'Modifié' }));
  await assertFails(batchAttendance(alpha, 'alpha', {}, { is_active: false }));
  await assertFails(batchAttendance(alpha, 'beta'));
  assert.equal((await getDoc(doc(admin, eventPath))).data().name, 'Atelier A');
  assert.equal(await count(), 0);
});

test('événement incohérent, nom vide ou long, fausse heure et champs ajoutés sont refusés', async () => {
  for (const changes of [
    { event_id: 'autre-evenement' }, { nom: '' }, { nom: 'a'.repeat(101) },
    { timestamp: Timestamp.fromMillis(0) }, { is_admin: true },
  ]) await assertFails(batchAttendance(alpha, 'alpha', changes));
  await assertSucceeds(batchAttendance(alpha, 'alpha', { nom: 'a'.repeat(100) }));
  assert.equal(await count(), 1);
});

test('les membres ne lisent pas les autres présences ; l’admin peut les lister', async () => {
  await batchAttendance(beta, 'beta');
  await assertFails(getDoc(doc(alpha, `${eventPath}/participants/beta`)));
  await assertFails(getDocs(collection(alpha, `${eventPath}/participants`)));
  assert.equal((await assertSucceeds(getDocs(collection(admin, `${eventPath}/participants`)))).size, 1);
});

test('un utilisateur non connecté ne peut lire ni écrire de présence', async () => {
  const guest = env.unauthenticatedContext().firestore();
  await assertFails(getDoc(doc(guest, eventPath)));
  await assertFails(batchAttendance(guest, 'alpha'));
  assert.equal(await count(), 0);
});
