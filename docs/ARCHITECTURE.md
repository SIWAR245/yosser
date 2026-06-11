# Architecture front Yosser

Yosser est organisé par **fonctionnalité**. Chaque dossier dans `lib/features` correspond à une partie visible de l’application.

## Point d’entrée

- `lib/main.dart` : lance l’application avec `runApp`.
- `lib/app.dart` : configure `MaterialApp`, le thème et les routes principales.
- `lib/core/navigation/app_routes.dart` : contient les noms des routes centrales.
- `lib/core/theme/app_theme.dart` : contient les couleurs et le style global.

## Données et backend

- `lib/data/agri_content.dart` : contient les données statiques utilisées pour le front.
- `lib/core/backend` : contient l’état backend, les collections et l’initialisation Firebase.
- `lib/firebase_options.dart` : fichier temporaire à remplacer par `flutterfire configure`.
- Firebase est préparé, mais reste désactivé tant que `DefaultFirebaseOptions.isConfigured` vaut `false`.

## Composants partagés

- `lib/shared/widgets/leaf_backdrop.dart` : fond décoratif avec feuilles vertes.
- `lib/shared/widgets/yosser_ui.dart` : composants réutilisables comme top bar, cartes, search field, boutons et chips.

## Pages par feature

- `lib/features/auth` : login et inscription.
- `lib/features/home` : écran principal avec bottom navigation.
- `lib/features/catalog` : catégories, listes produits, services et prestataires.
- `lib/features/products` : ajout produit et fiche technique.
- `lib/features/cart` : panier et facture.
- `lib/features/payment` : paiement simulé.
- `lib/features/messages` : contacts et conversation.
- `lib/features/profile` : profil utilisateur.
- `lib/features/favorites` : favoris.
- `lib/features/info` : page à propos.

## Flux utilisateur

1. L’utilisateur arrive sur `LoginPage`.
2. `Login` ou `create` ouvre `MainShell`.
3. `MainShell` contient 5 onglets : Accueil, Publier, Messages, Panier, Profil.
4. Accueil ouvre les catégories et les listes produits.
5. Un produit ouvre `TechnicalSheetPage`.
6. `Buy` ouvre `InvoicePage`.
7. `Payer maintenant` ouvre `PaymentPage`.
8. Services ou Contacts ouvrent `MessagePage`.

## Backend préparé

- Auth : `lib/features/auth/data/auth_service.dart`
- Produits : `lib/features/products/data/product_repository.dart`
- Commandes : `lib/features/cart/data/order_repository.dart`
- Messages : `lib/features/messages/data/message_repository.dart`
- Règles : `firestore.rules`

## Règle simple

Quand tu ajoutes une nouvelle page :

1. Crée-la dans le dossier feature correspondant.
2. Mets les données temporaires dans `lib/data/agri_content.dart`.
3. Réutilise les composants de `lib/shared/widgets/yosser_ui.dart`.
4. Ajoute une route dans `lib/core/navigation/app_routes.dart` seulement si la page doit être ouverte globalement.
