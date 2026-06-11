# Backend Firebase Yosser

Le backend est préparé, mais Firebase n’est pas encore configuré avec un vrai projet.

## Ce qui est déjà codé

- `firebase_core`, `firebase_auth`, `cloud_firestore`
- Initialisation dans `lib/core/backend/firebase_bootstrap.dart`
- Statut backend dans `lib/core/backend/backend_status.dart`
- Auth Firebase dans `lib/features/auth/data/auth_service.dart`
- Profil utilisateur Firestore dans `users/{uid}`
- Produits Firestore dans `products`
- Commandes Firestore dans `orders`
- Conversations dans `conversations/{id}/messages`
- Règles Firestore dans `firestore.rules`

## Collections Firestore

### `users`

Document id : `uid`

Champs :

- `uid`
- `name`
- `email`
- `role`
- `region`
- `createdAt`
- `updatedAt`

### `products`

Champs :

- `title`
- `category`
- `quantity`
- `unitPrice`
- `location`
- `description`
- `ownerId`
- `status`
- `imagePath`
- `createdAt`
- `updatedAt`

### `orders`

Champs :

- `buyerId`
- `productName`
- `quantity`
- `total`
- `status`
- `createdAt`
- `updatedAt`

### `conversations`

Champs :

- `participants`
- `lastMessage`
- `createdAt`
- `updatedAt`

Sous-collection :

- `messages`

## Activer Firebase réellement

1. Crée un projet sur Firebase Console.
2. Active Authentication > Sign-in method > Email/Password.
3. Crée Cloud Firestore.
4. Installe FlutterFire CLI si besoin :

```bash
dart pub global activate flutterfire_cli
```

5. Configure le projet :

```bash
flutterfire configure
```

6. Remplace `lib/firebase_options.dart` par celui généré.
7. Dans `lib/firebase_options.dart`, mets :

```dart
static const bool isConfigured = true;
```

8. Publie les règles Firestore depuis Firebase Console ou Firebase CLI :

```bash
firebase deploy --only firestore:rules
```

## Important Windows

Flutter a signalé que les plugins Firebase nécessitent les symlinks.

Active Developer Mode :

```powershell
start ms-settings:developers
```

Puis relance :

```bash
flutter pub get
flutter analyze
flutter test
```
