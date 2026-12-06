# MIAGED 👗 — Vente de vêtements (TP2 MIAGE · EMSI)

Application **Flutter multiplateforme** (Web, Android, iOS) de vente de vêtements,
connectée à **Firebase Cloud Firestore**, avec une **IA (Gemini via Firebase AI Logic)**
qui reconnaît automatiquement la catégorie d'un vêtement à partir de sa photo.

## 🔑 Utilisateurs de test

| Login   | Password    |
|---------|-------------|
| `user1` | `password1` |
| `user2` | `password2` |

Ces comptes (et un catalogue de 25 vêtements Femme / Homme, dont des articles soldés)
sont créés automatiquement au premier lancement (`lib/data/seed_data.dart`).
On peut aussi **créer un compte** depuis l'écran de connexion, ou se connecter avec **Google / Apple**.

## ✅ Fonctionnalités réalisées

| User Story | Statut | Détails |
|---|---|---|
| **US#1 [MVP] Login** | ✅ | HeaderBar « MIAGED », champs *Login* / *Password* (obfusqué, bouton afficher/masquer), bouton *Se connecter*. Vérification en base ; en cas d'échec ou de champs vides : log console + message, l'app reste fonctionnelle. |
| **US#2 [MVP] Liste des vêtements** | ✅ | BottomNavigationBar *Acheter / Panier / Profil* (onglet actif d'une autre couleur). Liste déroulante (grille responsive) récupérée de Firestore en temps réel : image, titre, taille, prix. Clic → détail. |
| **US#3 [MVP] Détail** | ✅ | Galerie d'images, titre, catégorie, taille, marque, prix. Choix de la taille. Boutons *Retour* et *Ajouter au panier* (ajout en base). |
| **US#4 [MVP] Panier** | ✅ | Image, titre, taille choisie, prix, croix à droite pour retirer l'article ; total général mis à jour instantanément. Par défaut, **aucun autre bouton d'action** (conforme au MVP). |
| **US#5 [MVP] Profil** | ✅ | Données lues en base : login (lecture seule), password (obfusqué), anniversaire (sélecteur de date), adresse, code postal (clavier numérique, chiffres uniquement), ville. Bouton *Valider* (sauvegarde en base) et *Se déconnecter* (retour au login). |
| **US#6 Ajout d'un vêtement + IA** | ✅ | Bouton *Ajouter un vêtement* sur le profil. Formulaire : image, titre, catégorie (**non éditable, déterminée par l'IA** dès que l'image est choisie), taille, marque, prix (clavier numérique, chiffres uniquement). Bouton *Valider* → enregistrement en base. |

### Bonus
- 🎬 **Écran d'ouverture animé** : le monogramme MIAGED se dessine, rebondit et émet des ondes, puis le nom apparaît lettre par lettre.
- 📝 **Inscription** (création du compte en base) et **connexion Google / Apple** (Firebase Authentication).
- 🛍️ Accueil façon boutique de mode : onglets **FEMME / HOMME / SOLDES**, bandeau défilant, bannière plein écran
  animée (zoom lent, texte qui apparaît, indicateurs façon « stories »), filtres par catégorie, grille qui apparaît en cascade.
- 🏷️ **Soldes** : prix barré, nouveau prix en rouge et pourcentage de réduction.
- 📏 Fiche produit : galerie avec zoom, **choix de la taille** (panneau de sélection si aucune taille n'est choisie),
  guide des tailles, sections dépliables (composition, livraison et retours).
- 🚚 **Commande (option)** : livraison **à domicile**, **retrait en magasin** ou **point relais** ; paiement par
  **carte** (aperçu animé qui se retourne pour le CVV, contrôle de Luhn), **PayPal**, **Apple Pay**, **Google Pay**,
  **carte cadeau** ou **à la livraison** ; confirmation animée et historique « Mes commandes » dans le profil.
  > Le paiement est **simulé** : aucun débit, et seuls le réseau et les 4 derniers chiffres de la carte sont enregistrés.
  > Pour respecter le critère #4 de l'US#4, le bouton « Commander » est **masqué par défaut** :
  > il s'active dans **Profil → Boutique → Activer la commande et le paiement**.
- 🔴 Jauge « livraison offerte dès 50 € » et badge sur l'onglet *Panier*.
- ✨ L'IA propose aussi un **titre** pour le vêtement et détecte si la photo ne contient **aucun vêtement**.
- 📱 Interface responsive (mobile, tablette, navigateur), respect du réglage « réduire les animations ».
- 🧪 Tests unitaires et tests d'interface (connexion, inscription, Google, rayons, tailles, panier, profil, commande).

### Design
Identité propre à MIAGED, inspirée des codes des grandes enseignes de prêt-à-porter : noir et blanc
éditorial, typographie **Bodoni Moda** (titres) et **Jost** (interface), majuscules espacées, boutons
rectangulaires, photos plein cadre et rouge réservé aux soldes.

## 🤖 Partie IA (US#6)

- **Modèle** : `gemini-3.8-flash` (multimodal, utilisable sans facturation) via
  [Firebase AI Logic](https://firebase.google.com/docs/ai-logic) et le *Gemini Developer API*.
- **Aucune clé d'API dans le code** : l'appel passe par le projet Firebase et est protégé par **App Check**.
- **Sortie structurée** : la réponse est contrainte par un schéma JSON
  (`isClothing`, `category` parmi une liste fermée, `suggestedTitle`, `color`) → pas de texte libre à parser.
- Catégories : Haut, Chemise, Pull, Veste, Manteau, Pantalon, Short, Jupe, Robe, Chaussures, Accessoire.
- Code : [`lib/services/clothing_classifier.dart`](lib/services/clothing_classifier.dart)
  (interface `ClothingClassifier` + implémentation `GeminiClothingClassifier`, remplaçable par un faux dans les tests).

**Images de test** : dossier [`docs/images-ia/`](docs/images-ia/) (robe, chaussures, sac, jean,
t-shirt, sweat, jupe — photos Unsplash). Les images ajoutées sont redimensionnées (900 px max)
et stockées en base64 dans Firestore (pas besoin de Firebase Storage, qui exige le plan payant Blaze).

## 🗂️ Architecture

```
lib/
├── main.dart                 # Initialisation Firebase, App Check, données initiales
├── app.dart                  # MaterialApp + injection des dépendances (provider)
├── models/                   # AppUser, Clothing, CartItem, ShopOrder (+ conversion Firestore)
├── repositories/             # Accès Firestore : utilisateurs, vêtements, panier, commandes
├── services/                 # IA (Gemini) et connexion Google / Apple
├── state/                    # Session, préférences, onglet actif
├── screens/                  # Ouverture, connexion, inscription, accueil, fiche, panier, commande, profil
├── widgets/                  # Logo animé, vignette produit, image Ken Burns, bandeau défilant, prix…
├── data/seed_data.dart       # Comptes et catalogue de démonstration
├── theme/app_theme.dart      # Identité visuelle (couleurs, polices, composants)
└── utils/                    # Prix, dates, validation des cartes, transitions
tool/demo_main.dart           # Mode démo hors ligne (base en mémoire, IA et Google simulés)
```

**Modèle de données Firestore**

```
users/{login}              login, password, birthday, address, postalCode, city, provider, displayName
users/{login}/cart/{id}    clothingId, title, brand, size (taille choisie), price, image, addedAt
users/{login}/orders/{id}  items, delivery, deliveryAddress, payment, paymentDetail, subtotal, shipping, total
clothes/{id}               title, category, gender, size, sizes, brand, price, oldPrice, image, createdBy, createdAt
meta/catalogue             version du catalogue de démonstration
```

Les comptes Google / Apple sont stockés sous `users/{uid Firebase}` (login = adresse e-mail).

## 🚀 Installation

Prérequis : [Flutter](https://docs.flutter.dev/get-started/install) 3.50+, un compte Google.

### 1. Créer et configurer le projet Firebase
1. Sur <https://console.firebase.google.com>, créer un projet (le plan gratuit *Spark* suffit).
2. **Firestore Database** → *Créer une base de données* → coller les règles de [`firestore.rules`](firestore.rules).
3. **AI Services → AI Logic** → *Get started* → choisir **Gemini Developer API**.
4. **Authentication → Sign-in method** : activer **Google** (gratuit). Pour **Apple**, un compte
   Apple Developer est nécessaire ; sans lui, le bouton affiche un message explicite.
5. Lier l'application Flutter au projet :
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   flutterfire configure        # génère lib/firebase_options.dart
   ```

### 2. Lancer l'application
```bash
flutter pub get
flutter run -d chrome           # ou un émulateur Android / iOS
```

**Sans projet Firebase**, le mode démo lance toute l'interface avec une base en mémoire
(l'IA et la connexion Google / Apple y sont simulées) :
```bash
flutter run -d chrome -t tool/demo_main.dart
```

### 3. App Check (obligatoire pour l'IA)
Firebase AI Logic impose App Check. En développement, l'application utilise le
*fournisseur de debug* :
1. Au premier lancement, un jeton de debug s'affiche dans la console (console du navigateur pour le Web).
2. Le copier dans **Console Firebase → App Check → Apps → ⋮ → Gérer les jetons de debug**.
3. Pour réutiliser un jeton connu : `flutter run -d chrome --dart-define=APP_CHECK_DEBUG_TOKEN=<jeton>`.

## 🧪 Tests

```bash
flutter analyze
flutter test                    # ou : flutter test --platform chrome
```

- `test/unit/` : formatage, dépôts Firestore (avec `fake_cloud_firestore`), inscription, comptes Google,
  commandes, soldes, frais de livraison, validation des cartes, analyse de la réponse de l'IA.
- `test/widget/` : critères d'acceptance des US#1 à US#5 (login vide/erroné, liste, rayons, détail,
  choix de la taille, panier sans bouton de paiement, total, profil, déconnexion), inscription,
  connexion Google, et tunnel de commande complet.
- Les tests sont aussi lancés automatiquement par GitHub Actions à chaque push (`.github/workflows/ci.yml`).

## ⚠️ Limites connues
- Les mots de passe sont stockés en clair dans Firestore, comme dans le modèle fourni par l'énoncé
  (en production : Firebase Authentication).
- Les règles Firestore sont ouvertes pour la même raison (pas d'utilisateur Firebase identifiable).
- Le paiement est une simulation pédagogique : aucun prestataire de paiement réel n'est appelé.

---
Photos : [Unsplash](https://unsplash.com) (licence Unsplash).
