# Yosser

Application Flutter pour une plateforme agricole : produits, services, contacts, panier, facture, paiement simulé et backend Firebase préparé.

## État actuel

- Front Flutter complet.
- Firebase Auth + Firestore préparés côté code.
- Firebase reste en mode désactivé tant que `flutterfire configure` n’a pas été lancé.
- Données simulées dans `lib/data/agri_content.dart` pour garder le mode démo.
- Design structuré avec des composants réutilisables.

## Lancer le projet

```bash
flutter pub get
flutter run
```

## Comprendre le code

Lis d’abord `docs/ARCHITECTURE.md`, puis `docs/BACKEND_FIREBASE.md`.

Les fichiers importants :

- `lib/main.dart` : démarre l’app.
- `lib/app.dart` : configure routes + thème.
- `lib/features/home/main_shell.dart` : contient la navigation principale.
- `lib/shared/widgets/yosser_ui.dart` : composants UI réutilisables.
- `lib/data/agri_content.dart` : données front-only.
- `lib/core/backend/firebase_bootstrap.dart` : initialisation Firebase.
- `lib/features/auth/data/auth_service.dart` : login, inscription, logout.
- `firestore.rules` : règles de sécurité Firestore.

## Flux principal

`Login` → `Accueil` → `Catégories` → `Fiche technique` → `Facture` → `Paiement`

Autres onglets :

- `Publier` : formulaire front pour ajouter un produit.
- `Messages` : liste des contacts + conversation.
- `Panier` : produits sélectionnés.
- `Profil` : infos utilisateur, favoris, paramètres.
