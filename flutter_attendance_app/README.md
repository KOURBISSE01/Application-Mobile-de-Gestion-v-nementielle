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

---

*Application développée pour le Club des Jeunes Motivés (CJM).*