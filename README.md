# MIAGED 👗 — Vente de vêtements (TP2 MIAGE · EMSI)

Application **Flutter multiplateforme** (Web, Android, iOS) de vente de vêtements,
connectée à **Firebase Cloud Firestore**, avec une **IA (Gemini via Firebase AI Logic)**
qui reconnaît automatiquement la catégorie d'un vêtement à partir de sa photo.

## 🔑 Utilisateurs de test

| Login   | Password    |
|---------|-------------|
| `user1` | `password1` |
| `user2` | `password2` |

Ces comptes (et un catalogue de 12 vêtements) sont créés automatiquement au premier
lancement si la base est vide (`lib/data/seed_data.dart`).

## ✅ Fonctionnalités réalisées

| User Story | Statut | Détails |
|---|---|---|
| **US#1 [MVP] Login** | ✅ | HeaderBar « MIAGED », champs *Login* / *Password* (obfusqué, bouton afficher/masquer), bouton *Se connecter*. Vérification en base ; en cas d'échec ou de champs vides : log console + message, l'app reste fonctionnelle. |
| **US#2 [MVP] Liste des vêtements** | ✅ | BottomNavigationBar *Acheter / Panier / Profil* (onglet actif d'une autre couleur). Liste déroulante (grille responsive) récupérée de Firestore en temps réel : image, titre, taille, prix. Clic → détail. |
| **US#3 [MVP] Détail** | ✅ | Image, titre, catégorie, taille, marque, prix. Boutons *Retour* et *Ajouter au panier* (ajout en base). |
| **US#4 [MVP] Panier** | ✅ | Image, titre, taille, prix, croix à droite pour retirer l'article ; total général mis à jour instantanément. Aucun autre bouton d'action. |
| **US#5 [MVP] Profil** | ✅ | Données lues en base : login (lecture seule), password (obfusqué), anniversaire (sélecteur de date), adresse, code postal (clavier numérique, chiffres uniquement), ville. Bouton *Valider* (sauvegarde en base) et *Se déconnecter* (retour au login). |
| **US#6 Ajout d'un vêtement + IA** | ✅ | Bouton *Ajouter un vêtement* sur le profil. Formulaire : image, titre, catégorie (**non éditable, déterminée par l'IA** dès que l'image est choisie), taille, marque, prix (clavier numérique, chiffres uniquement). Bouton *Valider* → enregistrement en base. |

### Bonus
- 🏷️ Filtre par catégorie sur la page *Acheter*.
- 🔴 Badge sur l'onglet *Panier* avec le nombre d'articles.
- ✨ L'IA propose aussi un **titre** pour le vêtement et détecte si la photo ne contient **aucun vêtement**.
- 📱 Interface responsive (mobile, tablette, navigateur), Material 3, animations Hero.
- 🧪 Tests unitaires et tests d'interface (parcours complet login → panier → profil).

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
├── models/                   # AppUser, Clothing, CartItem (+ conversion Firestore)
├── repositories/             # Accès Firestore : users, clothes, users/{id}/cart
├── services/                 # IA : ClothingClassifier (Gemini)
├── state/                    # SessionController (utilisateur connecté)
├── screens/                  # Un écran par User Story
├── widgets/                  # Composants réutilisables (image, chips, état vide)
├── data/seed_data.dart       # Comptes et catalogue de démonstration
├── theme/app_theme.dart      # Thème Material 3
└── utils/formatters.dart     # Prix, dates, filtre de saisie
```

**Modèle de données Firestore**

```
users/{login}            login, password, birthday, address, postalCode, city
users/{login}/cart/{id}  clothingId, title, size, price, image, addedAt
clothes/{id}             title, category, size, brand, price, image, createdBy, createdAt
```

## 🚀 Installation

Prérequis : [Flutter](https://docs.flutter.dev/get-started/install) 3.50+, un compte Google.

### 1. Créer et configurer le projet Firebase
1. Sur <https://console.firebase.google.com>, créer un projet (le plan gratuit *Spark* suffit).
2. **Firestore Database** → *Créer une base de données* → coller les règles de [`firestore.rules`](firestore.rules).
3. **AI Services → AI Logic** → *Get started* → choisir **Gemini Developer API**.
4. Lier l'application Flutter au projet :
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

- `test/unit/` : formatage, dépôts Firestore (avec `fake_cloud_firestore`), analyse de la réponse de l'IA.
- `test/widget/` : critères d'acceptance des US#1 à US#5 (login vide/erroné, liste, détail, ajout et
  suppression du panier, total, modification du profil, déconnexion).

## ⚠️ Limites connues
- Les mots de passe sont stockés en clair dans Firestore, comme dans le modèle fourni par l'énoncé
  (en production : Firebase Authentication).
- Les règles Firestore sont ouvertes pour la même raison (pas d'utilisateur Firebase identifiable).

---
Photos : [Unsplash](https://unsplash.com) (licence Unsplash).
