# MIAGED — Boutique de vêtements (TP2 Développement Mobile · MIAGE · EMSI)

Application **Flutter multiplateforme** (Web, Android, iOS) de vente de vêtements, connectée à
**Firebase Cloud Firestore**, avec une **IA (Gemini via Firebase AI Logic)** qui détermine
automatiquement la catégorie d'un vêtement à partir de sa photo.

Réalisé par **Aya TIJINI** — MIAGE, EMSI.

<p align="center">
  <img src="docs/screenshots/01-ouverture.jpg" width="200" alt="Écran d'ouverture">
  <img src="docs/screenshots/04-accueil.jpg" width="200" alt="Accueil">
  <img src="docs/screenshots/07-fiche-produit.jpg" width="200" alt="Fiche produit">
  <img src="docs/screenshots/13-paiement.jpg" width="200" alt="Paiement">
</p>

---

## 🔑 Identifiants de connexion

| Login   | Password    | Profil |
|---------|-------------|--------|
| `user1` | `password1` | Promenade des Anglais, 06000 Nice |
| `user2` | `password2` | 12 boulevard Zerktouni, 20000 Casablanca |

Ces deux comptes et un catalogue de **25 vêtements** (Femme / Homme, dont des articles soldés) sont
créés automatiquement au premier lancement (`lib/data/seed_data.dart`). On peut aussi **créer un compte**
depuis l'écran de connexion, ou se connecter avec **Google / Apple**.

## ▶️ Lancer le projet

Prérequis : [Flutter](https://docs.flutter.dev/get-started/install) 3.50 ou plus récent, et Google Chrome.

```bash
git clone https://github.com/warethedevils/miaged.git
cd miaged
flutter pub get
```

**Lancement immédiat, sans configuration (mode démo)** — toute l'application avec une base de données
en mémoire ; l'IA et la connexion Google / Apple y sont simulées :

```bash
flutter run -d chrome -t tool/demo_main.dart
```

**Version complète avec Firebase** (Firestore + IA Gemini) : le fichier `lib/firebase_options.dart`
du dépôt est provisoire ; il faut le générer pour son propre projet Firebase (voir
[Configuration Firebase](#-configuration-firebase)), puis :

```bash
flutter run -d chrome
```

> 💡 Pour tester la livraison et le paiement : **Profil → Boutique → Activer la commande et le paiement**
> (désactivé par défaut pour respecter le critère #4 de l'US#4), puis le bouton **Commander** apparaît dans le panier.

---

## 📸 Captures d'écran

### Ouverture, connexion et inscription
| Ouverture animée | Connexion | Inscription |
|:---:|:---:|:---:|
| <img src="docs/screenshots/01-ouverture.jpg" width="230"> | <img src="docs/screenshots/02-connexion.jpg" width="230"> | <img src="docs/screenshots/03-inscription.jpg" width="230"> |

### Boutique (US#2)
| Accueil Femme | Catalogue | Soldes |
|:---:|:---:|:---:|
| <img src="docs/screenshots/04-accueil.jpg" width="230"> | <img src="docs/screenshots/05-catalogue.jpg" width="230"> | <img src="docs/screenshots/06-soldes.jpg" width="230"> |

### Fiche produit (US#3)
| Détail | Choix de la taille | Guide des tailles |
|:---:|:---:|:---:|
| <img src="docs/screenshots/07-fiche-produit.jpg" width="230"> | <img src="docs/screenshots/08-choix-taille.jpg" width="230"> | <img src="docs/screenshots/09-guide-tailles.jpg" width="230"> |

### Panier (US#4) et commande
| Panier | Panier vide | Livraison |
|:---:|:---:|:---:|
| <img src="docs/screenshots/10-panier.jpg" width="230"> | <img src="docs/screenshots/11-panier-vide.jpg" width="230"> | <img src="docs/screenshots/12-livraison.jpg" width="230"> |

| Paiement | Confirmation |
|:---:|:---:|
| <img src="docs/screenshots/13-paiement.jpg" width="230"> | <img src="docs/screenshots/14-confirmation.jpg" width="230"> |

### Profil (US#5) et ajout d'un vêtement avec l'IA (US#6)
| Profil | Nouveau vêtement |
|:---:|:---:|
| <img src="docs/screenshots/15-profil.jpg" width="230"> | <img src="docs/screenshots/16-ajout-ia.jpg" width="230"> |

---

## ✅ Fonctionnalités réalisées

| User Story | Statut | Détails |
|---|---|---|
| **US#1 [MVP] Login** | ✅ | HeaderBar avec le nom de l'application, champs *Login* / *Password* (obfusqué, bouton afficher/masquer), bouton *Se connecter*. Vérification en base ; en cas d'échec ou de champs vides : log dans la console + message, l'application reste fonctionnelle. |
| **US#2 [MVP] Liste des vêtements** | ✅ | BottomNavigationBar *Acheter / Panier / Profil* (onglet actif d'une autre couleur). Liste déroulante récupérée de Firestore en temps réel : image, titre, taille, prix. Clic → détail. |
| **US#3 [MVP] Détail** | ✅ | Image (galerie), titre, catégorie, taille, marque, prix. Boutons *Retour* et *Ajouter au panier* (ajout en base). |
| **US#4 [MVP] Panier** | ✅ | Image, titre, taille, prix ; croix à droite pour retirer l'article ; total général mis à jour instantanément. Par défaut, **aucun autre bouton d'action**. |
| **US#5 [MVP] Profil** | ✅ | Données lues en base : login (lecture seule), password (obfusqué), anniversaire, adresse, code postal (clavier numérique, chiffres uniquement), ville. Bouton *Valider* (sauvegarde en base) et *Se déconnecter* (retour au login). |
| **US#6 Ajout d'un vêtement + IA** | ✅ | Bouton *Ajouter un vêtement* sur le profil. Formulaire : image, titre, catégorie (**non éditable, déterminée par l'IA** dès que l'image est choisie), taille, marque, prix (clavier numérique, chiffres uniquement). Bouton *Valider* → enregistrement en base. |

### Fonctionnalités en plus
- 🎬 **Écran d'ouverture animé** : le cintre MIAGED surgit et se balance, le nom se déploie, puis deux battements avec des ondes.
- 📝 **Inscription** (le compte est créé en base) et **connexion Google / Apple** (Firebase Authentication).
- 🛍️ Accueil façon boutique de mode : onglets **FEMME / HOMME / SOLDES**, bandeau défilant, bannière plein écran
  animée (zoom lent, texte qui apparaît, indicateurs de progression), filtres par catégorie, grille qui apparaît en cascade.
- 🏷️ **Soldes** : prix barré, nouveau prix en rouge et pourcentage de réduction.
- 📏 Fiche produit : galerie avec zoom, **choix de la taille** (panneau de sélection si aucune taille n'est choisie),
  guide des tailles, sections dépliables.
- 🚚 **Commande (option)** : livraison **à domicile**, **retrait en magasin** ou **point relais** ; paiement par
  **carte** (aperçu animé qui se retourne pour le CVV, contrôle de Luhn), **PayPal**, **Apple Pay**, **Google Pay**,
  **carte cadeau** ou **à la livraison** ; confirmation animée et historique « Mes commandes » dans le profil.
  > Le paiement est **simulé** : aucun débit n'est effectué, et seuls le réseau et les 4 derniers chiffres
  > de la carte sont enregistrés. Carte de test : `4242 4242 4242 4242`, date future, CVV `123`.
- 🔴 Jauge « livraison offerte dès 50 € » et badge du nombre d'articles sur l'onglet *Panier*.
- ✨ L'IA propose aussi un **titre** pour le vêtement et signale une photo qui ne montre **aucun vêtement**.
- 📱 Interface responsive (mobile, tablette, navigateur) ; les animations en boucle respectent le réglage « réduire les animations ».

### Design
Identité propre à MIAGED, inspirée des codes des enseignes de prêt-à-porter : noir et blanc éditorial,
typographie **Bodoni Moda** (titres) et **Jost** (interface), majuscules espacées, boutons rectangulaires,
photos plein cadre et rouge réservé aux soldes. L'en-tête et le bandeau défilant sont partagés entre les pages
(`lib/widgets/shop_chrome.dart`) pour garder un rendu cohérent.

---

## 🤖 Partie IA (US#6)

- **Modèle** : `gemini-3.8-flash` (multimodal, utilisable sans facturation) via
  [Firebase AI Logic](https://firebase.google.com/docs/ai-logic) et la *Gemini Developer API*.
- **Aucune clé d'API dans le code** : l'appel passe par le projet Firebase et est protégé par **App Check**.
- **Sortie structurée** : la réponse est contrainte par un schéma JSON
  (`isClothing`, `category` parmi une liste fermée, `suggestedTitle`, `color`), donc pas de texte libre à interpréter.
- **Catégories** : Haut, Chemise, Pull, Veste, Manteau, Pantalon, Short, Jupe, Robe, Chaussures, Accessoire.
- **Code** : [`lib/services/clothing_classifier.dart`](lib/services/clothing_classifier.dart) — interface
  `ClothingClassifier` et implémentation `GeminiClothingClassifier`, remplaçable par un faux classifieur dans les tests.
- **Images pour tester l'IA** : dossier [`docs/images-ia/`](docs/images-ia/) (robe, chaussures, sac, jean,
  t-shirt, sweat, jupe — photos Unsplash).
- Les photos ajoutées sont redimensionnées (900 px max) et stockées en base64 dans Firestore
  (pas besoin de Firebase Storage, qui exige le plan payant Blaze).

---

## 🗂️ Architecture

```
lib/
├── main.dart                 # Initialisation Firebase, App Check, données initiales
├── app.dart                  # MaterialApp + injection des dépendances (provider)
├── models/                   # AppUser, Clothing, CartItem, ShopOrder (+ conversion Firestore)
├── repositories/             # Accès Firestore : utilisateurs, vêtements, panier, commandes
├── services/                 # IA (Gemini) et connexion Google / Apple
├── state/                    # Session, préférences, onglet actif
├── screens/                  # Ouverture, connexion, inscription, accueil, fiche, panier, commande, profil, ajout
├── widgets/                  # Logo, vignette produit, image animée, bandeau défilant, prix, en-tête commun…
├── data/seed_data.dart       # Comptes et catalogue de démonstration
├── theme/app_theme.dart      # Identité visuelle (couleurs, polices, composants)
└── utils/                    # Prix, dates, validation des cartes, transitions
tool/demo_main.dart           # Mode démo hors ligne (base en mémoire, IA et Google simulés)
test/                         # Tests unitaires et tests d'interface
docs/                         # Captures d'écran et images de test pour l'IA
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

**Principales dépendances** : `firebase_core`, `cloud_firestore`, `firebase_ai`, `firebase_app_check`,
`firebase_auth`, `provider`, `image_picker`, `flutter_animate`, `google_fonts`, `shared_preferences`
(tests : `fake_cloud_firestore`).

---

## 🔥 Configuration Firebase

1. Sur <https://console.firebase.google.com>, créer un projet (le plan gratuit *Spark* suffit).
2. **Firestore Database** → *Créer une base de données* → coller les règles de [`firestore.rules`](firestore.rules).
3. **AI Services → AI Logic** → *Get started* → choisir **Gemini Developer API**.
4. **Authentication → Sign-in method** : activer **Google** (gratuit). Pour **Apple**, un compte
   Apple Developer est nécessaire ; sans lui, le bouton affiche un message explicite.
5. Lier l'application au projet (génère `lib/firebase_options.dart`) :
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   firebase login
   flutterfire configure
   ```
6. **App Check** (obligatoire pour l'IA) : au premier lancement, un jeton de debug s'affiche dans la console
   du navigateur ; le copier dans **Console Firebase → App Check → Apps → ⋮ → Gérer les jetons de debug**.
   Pour réutiliser un jeton connu : `flutter run -d chrome --dart-define=APP_CHECK_DEBUG_TOKEN=<jeton>`.

---

## 🧪 Tests

```bash
flutter analyze
flutter test
```

- `test/unit/` : formatage, accès Firestore (avec `fake_cloud_firestore`), inscription, comptes Google,
  commandes, soldes, frais de livraison, validation des cartes, analyse de la réponse de l'IA.
- `test/widget/` : critères d'acceptance des US#1 à US#5 (login vide ou erroné, liste, rayons, détail,
  choix de la taille, panier sans bouton de paiement, total, profil, déconnexion), inscription,
  connexion Google et tunnel de commande complet.
- Les tests sont lancés automatiquement par GitHub Actions à chaque push (`.github/workflows/ci.yml`).

## ⚠️ Limites connues
- Les mots de passe sont stockés en clair dans Firestore, comme dans le modèle fourni par l'énoncé
  (en production : Firebase Authentication).
- Les règles Firestore sont ouvertes pour la même raison (pas d'utilisateur Firebase identifiable).
- Le paiement est une simulation pédagogique : aucun prestataire de paiement réel n'est appelé.

---
Photos : [Unsplash](https://unsplash.com) (licence Unsplash).
