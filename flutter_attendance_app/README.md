<div align="center">

# 📱 Application Mobile de Gestion Événementielle

**Gestion d'événements & suivi de présence par QR Code**

*Flutter • Firebase • QR Code*

</div>

## 📌 Description

Application mobile Flutter de **gestion d'événements** et de **suivi de présence (attendance)** via **QR Code**. Elle permet aux organisateurs de créer des événements, et aux participants de valider leur présence en **scannant un QR Code**. Les données sont exportables en **Excel** pour un suivi administratif simple.

## ✨ Fonctionnalités

- 🔐 **Authentification** (Flutter + Firebase Auth) — séparée admin / utilisateur
- 📅 **Création & gestion d'événements** (admin)
- 🎫 **Scan de QR Code** pour l'enregistrement de présence
- 👥 **Gestion des participants** & présence
- 📊 **Tableau de bord admin** (dashboard)
- 📤 **Export Excel** des présences `excel` + `path_provider`

## 🛠️ Stack Technique

| Brique | Technologie |
|--------|-------------|
| **Framework** | Flutter (Dart) |
| **Backend / Auth** | Firebase Auth + Cloud Firestore |
| **QR Code** | `mobile_scanner`, `qr_flutter` |
| **Export** | `excel`, `path_provider` |
| **State Management** | Riverpod (`flutter_riverpod`) |

## 🏗️ Architecture (Clean Architecture)

```
lib/
├── main.dart
├── core/            # constants, thème, erreurs
├── data/            # modèles, repo impl, datasources (auth, excel)
├── domain/          # entities, repositories, usecases
└── presentation/    # providers, screens (admin/user/auth), widgets
```

## 🚀 Démarrage

```bash
# 1. Cloner et entrer dans le dossier
cd flutter_attendance_app

# 2. Installer les dépendances
flutter pub get

# 3. Configurer Firebase dans votre projet (firebase_options.dart)
#    (créer un projet Firebase et générer les options)

# 4. Lancer l'application
flutter run
```

> **Note** : La configuration Firebase vient du dossier `flutter_attendance_app/firebase_options.dart`. Le projet inclut `firestore.rules` pour la sécurité des données Firestore.

## Tests du pointage

```bash
flutter pub get
flutter test test/register_attendance_test.dart test/scanner_session_test.dart test/scan_screen_test.dart
npm ci
npm run test:rules
```

Les tests Firestore utilisent Java 25 ou supérieur et un émulateur local sur `127.0.0.1:8088`,
avec le projet fictif `demo-cjm-attendance` : aucune donnée de production n'est utilisée.
Les présences et le compteur sont écrits dans une seule transaction. Le refus du
double scan s'applique à une session Firebase et à un événement, pas à une identité
étudiante garantie entre appareils.

Pour une recette navigateur isolée, lancer les émulateurs puis compiler le mode
local (ne pas déployer cette compilation) :

```bash
npx firebase emulators:start --project demo-cjm-attendance --only auth,firestore
flutter build web --debug --dart-define=FIREBASE_EMULATORS=true
```

Le mode local utilise exclusivement le projet fictif, Auth sur `127.0.0.1:9098`
et Firestore sur `127.0.0.1:8088`, sans persistance Firestore. Sans ce paramètre,
la configuration Firebase habituelle est conservée.
La recette peut être exécutée dans le navigateur : scanner les QR d'un événement
actif et fermé, changer de membre, puis vérifier la liste et l'export. Une caméra
simulée valide la chaîne de décodage mais pas une caméra physique de téléphone.
Les règles doivent être déployées avec la version intégrée après validation par
l'équipe ; les tests locaux ne les déploient pas.

## Recette partagée du Sprint 1

Le projet Firebase `cjm-recette-sprint1-20261229` est séparé de la production.
Utiliser uniquement des noms et des données fictifs sur cette version :

```bash
flutter build web --release --dart-define=FIREBASE_RECETTE=true
npx firebase deploy --project cjm-recette-sprint1-20261229 --only hosting,firestore:rules
```

Lien de recette : https://cjm-recette-sprint1-20261229.web.app
Autoriser la caméra dans le navigateur pour scanner un QR affiché sur un autre
écran. Les accès administrateur sont transmis séparément, jamais dans le dépôt.
Sans `FIREBASE_RECETTE` ni `FIREBASE_EMULATORS`, la configuration habituelle reste
inchangée. Ne pas utiliser le mode émulateur pour cette publication.

---

*Application développée pour le Club des Jeunes Motivés (CJM).*