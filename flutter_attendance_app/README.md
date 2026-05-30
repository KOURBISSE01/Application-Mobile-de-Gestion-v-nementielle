# 📱 Club Attendance — Application Flutter

> Gestion des événements et suivi de présence via QR Code  
> Projet de fin d'études — Architecture Clean + Firebase

---

## 🗂️ Structure du projet

```
lib/
├── main.dart                          # Point d'entrée
├── firebase_options.dart              # Config Firebase (généré par CLI)
│
├── core/
│   ├── constants/
│   │   ├── app_theme.dart             # Thème, couleurs, styles
│   │   └── app_strings.dart           # Textes et constantes
│   └── errors/
│       └── failures.dart              # Classes d'erreurs métier
│
├── domain/                            # 🧠 Logique métier pure (pas de Flutter)
│   ├── entities/
│   │   ├── event_entity.dart          # Entité Événement
│   │   └── participant_entity.dart    # Entité Participant
│   ├── repositories/
│   │   └── event_repository.dart      # Contrat abstrait du repository
│   └── usecases/
│       └── register_attendance_usecase.dart  # Cas d'usage : scan QR
│
├── data/                              # 🔌 Implémentation Firebase
│   ├── models/
│   │   ├── event_model.dart           # Modèle Firestore Événement
│   │   └── participant_model.dart     # Modèle Firestore Participant
│   ├── repositories/
│   │   └── event_repository_impl.dart # Implémentation Firebase
│   └── datasources/
│       ├── auth_service.dart          # Service d'authentification
│       └── excel_service.dart         # Export Excel
│
└── presentation/                      # 🎨 Interface utilisateur
    ├── providers/
    │   └── providers.dart             # Tous les providers Riverpod
    └── screens/
        ├── splash_screen.dart         # Écran de démarrage
        ├── auth/
        │   ├── login_selection_screen.dart   # Choix Admin/Membre
        │   ├── admin_login_screen.dart       # Connexion Admin
        │   └── user_login_screen.dart        # Connexion Membre
        ├── admin/
        │   ├── admin_dashboard_screen.dart   # Dashboard Admin
        │   ├── create_event_screen.dart      # Créer un événement
        │   └── event_detail_screen.dart      # Détail + QR + Participants
        └── user/
            └── scan_screen.dart       # Scanner QR Code

firestore.rules                        # Règles de sécurité Firestore
```

---

## 🚀 Installation et configuration

### Étape 1 — Prérequis

```bash
# Vérifiez que Flutter est installé
flutter --version   # >= 3.0.0

# Installer les outils Firebase
npm install -g firebase-tools
dart pub global activate flutterfire_cli
```

### Étape 2 — Créer un projet Firebase

1. Allez sur [console.firebase.google.com](https://console.firebase.google.com)
2. Créez un nouveau projet (ex: `club-attendance`)
3. Activez les services suivants :
   - **Authentication** → Email/Password + Connexion anonyme
   - **Firestore Database** → Créez la base en mode test d'abord

### Étape 3 — Configurer Firebase dans Flutter

```bash
# Dans le dossier du projet
cd club_attendance

# Se connecter à Firebase
firebase login

# Configurer automatiquement (génère firebase_options.dart)
flutterfire configure
```

> ✅ Cette commande crée automatiquement `lib/firebase_options.dart`  
> avec les bonnes valeurs pour Android, iOS et Web.

### Étape 4 — Installer les dépendances

```bash
flutter pub get
```

### Étape 5 — Configuration Android

Dans `android/app/build.gradle`, vérifiez :
```gradle
android {
    compileSdkVersion 34
    defaultConfig {
        minSdkVersion 21   // minimum requis par mobile_scanner
        targetSdkVersion 34
    }
}
```

Dans `android/app/src/main/AndroidManifest.xml`, ajoutez les permissions :
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"
    android:maxSdkVersion="28" />
```

### Étape 6 — Configuration iOS

Dans `ios/Runner/Info.plist`, ajoutez :
```xml
<key>NSCameraUsageDescription</key>
<string>L'application a besoin d'accéder à la caméra pour scanner les QR Codes</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Pour sauvegarder les QR Codes générés</string>
```

### Étape 7 — Déployer les règles Firestore

```bash
firebase deploy --only firestore:rules
```

### Étape 8 — Lancer l'application

```bash
# Mode debug
flutter run

# Mode release Android
flutter build apk --release

# Mode release iOS
flutter build ios --release
```

---

## 🔐 Créer le compte administrateur

1. Allez dans **Firebase Console → Authentication**
2. Cliquez sur **Ajouter un utilisateur**
3. Entrez l'email et le mot de passe de l'admin
4. Utilisez ces identifiants dans l'écran "Connexion Admin"

---

## ☁️ Structure Firestore

```
events (collection)
└── {event_id} (document)
    ├── name: string
    ├── location: string | null
    ├── created_at: timestamp
    ├── is_active: boolean
    ├── participant_count: number
    └── participants (sous-collection)
        └── {user_id} (document = uid Firebase)
            ├── nom: string
            ├── event_id: string
            └── timestamp: timestamp
```

---

## 📱 Fonctionnalités

### Admin 👑
| Fonctionnalité | Description |
|---|---|
| Connexion sécurisée | Email + mot de passe Firebase |
| Tableau de bord | Stats en temps réel (actifs, participants total) |
| Créer événement | Nom + lieu, ID UUID auto-généré |
| QR Code unique | Généré automatiquement avec `qr_flutter` |
| Participants live | Stream Firestore en temps réel |
| Export Excel | Fichier .xlsx avec nom, date, heure |
| Fermer événement | Désactive le scan |
| Supprimer événement | Supprime événement + participants |

### Membre 👤
| Fonctionnalité | Description |
|---|---|
| Connexion par nom | Authentification anonyme Firebase |
| Scanner QR | Caméra via `mobile_scanner` |
| Anti-double scan | Vérification par UID Firebase |
| Résultat instantané | ✅ Succès / ⚠️ Déjà scanné / ❌ Erreur |
| Multi-événements | Peut scanner plusieurs événements différents |

---

## 🧩 Architecture Clean Architecture

```
┌────────────────────────────────────┐
│         Presentation Layer         │  ← Screens, Providers, Widgets
│         (Flutter + Riverpod)       │
└──────────────┬─────────────────────┘
               │ appelle
┌──────────────▼─────────────────────┐
│           Domain Layer             │  ← Entities, Use Cases, Repository (abstract)
│         (Pure Dart)                │
└──────────────┬─────────────────────┘
               │ implémenté par
┌──────────────▼─────────────────────┐
│            Data Layer              │  ← Models, Repository Impl, Firebase Services
│         (Firebase / APIs)          │
└────────────────────────────────────┘
```

---

## 🔧 Packages utilisés

| Package | Usage |
|---|---|
| `firebase_core` | Initialisation Firebase |
| `firebase_auth` | Authentification (email + anonyme) |
| `cloud_firestore` | Base de données temps réel |
| `mobile_scanner` | Scanner QR Code via caméra |
| `qr_flutter` | Génération du QR Code |
| `flutter_riverpod` | Gestion d'état réactive |
| `excel` | Génération fichiers .xlsx |
| `path_provider` | Accès aux dossiers locaux |
| `share_plus` | Partage de fichiers |
| `animate_do` | Animations fluides |
| `intl` | Formatage date/heure |
| `uuid` | Génération UUID pour event_id |

---

## 📊 Format QR Code

Le QR Code encode une chaîne au format :
```
club_attendance:EVENT_ID_UUID
```
Exemple : `club_attendance:a3f2c1d4-8b5e-4f9a-b2c3-d4e5f6a7b8c9`

---

## 🐛 Dépannage courant

| Problème | Solution |
|---|---|
| Caméra ne démarre pas | Vérifier les permissions dans AndroidManifest.xml |
| Firebase non initialisé | Relancer `flutterfire configure` |
| Erreur Firestore rules | Déployer avec `firebase deploy --only firestore:rules` |
| Export Excel échoue | Vérifier la permission WRITE_EXTERNAL_STORAGE |
| minSdkVersion trop bas | Mettre `minSdkVersion 21` dans build.gradle |

---

## 👨‍💻 Développé avec Flutter & Firebase

> Projet de fin d'études — 2024  
> Architecture: Clean Architecture + Riverpod  
> Base de données: Firebase Firestore  
> Authentification: Firebase Authentication
