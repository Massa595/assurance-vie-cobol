# Projet COBOL – Gestion de contrats d’assurance vie

## 🎯 Objectif du projet
Ce projet personnel a pour objectif de :
- renforcer mes compétences en **COBOL** et en **environnements legacy**
- mieux comprendre les **mécanismes métier de l’assurance vie**

Le projet est développé en **GNU COBOL (mode free)**, en s’inspirant de
pratiques issues des environnements **banque / assurance**.

---

## 🏦 Contexte fonctionnel
L’application simule un mini système de gestion d’assurance vie permettant :
- la création d’un **référentiel client**
- la création d’un **contrat d’assurance vie**
- la gestion de statuts et règles métiers de premier niveau
- la gestion des données via des **fichiers indexés**

Les modules sont volontairement **monolithiques (IHM + métier)** afin de rester
auto-portants.  
En environnement réel, l’IHM serait séparée de la logique métier. (c'est dans la todod list)

---

## 🧩 Architecture générale

### 📁 Organisation du projet

projet-assurance-vie/
├── README.md         <- documentation principale
├── README_TESTS.md   <- cas de tests et résultats attendus
│
├── src/
│   ├── menu-ass-vie.cbl
│   ├── ref-client-creer.cbl
│   └── vie-contrat-creer.cbl
│
├── copybooks/
│   ├── cpy-clients.cpy
│   └── cpy-contrats.cpy
│
├── data/
│   ├── clients.idx
│   ├── vie-contrats.idx
│   └── compteur.idx
│
└── scripts/
    └── build.sh

### Menu principal
- `menu-ass-vie.cbl`  
  Point d’entrée de l’application.  
  Permet d’accéder aux différentes fonctionnalités (clients, contrats). 

   - Compilation en exécutable (valable pour les programmes principaux, mettre le nom du programme souhaité) : cobc -x -free -Icopy src/menu-ass-vie.cbl -o bin/menu-ass-vie
   - L'exécutable est généré dans (bin/menu-ass-vie) et on peut lancer avec : ./bin/menu-ass-vie

### Référentiel client
- `ref-client-creer.cbl`  
  Création d’un client dans un fichier indexé :
  - génération automatique du numéro client
  - contrôles de saisie
  - gestion des 
  
  - Compilation en module objet (valable pour les modules appelés, mettre le nom du module souhaité) : - cobc -m -free -Icopy src/ref-client-creer.cbl


### Gestion des contrats d’assurance vie
- `vie-contrat-creer.cbl`  
  Création d’un contrat d’assurance vie :
  - récupération ou création du souscripteur
  - choix du support d’investissement
  - versement initial
  - génération du numéro de contrat
  - enregistrement et confirmation

  - compilation : cobc -m -free -Icopy src/vie-contrat-creer.cbl

---

## 📦 Copybooks
Les structures de données sont mutualisées via des copybooks :
- `cpy-clients.cpy` : modèle de données du client
- `cpy-contrats.cpy` : modèle de données du contrat d’assurance vie

---

## 💾 Stockage des données
Les données sont stockées dans des **fichiers indexés** :
- `clients.idx` : référentiel clients
- `vie-contrats.idx` : contrats d’assurance vie
- `compteur.idx` : génération des identifiants (clients / contrats)

---

## 🛠️ Technologies utilisées
- **COBOL** (GNU COBOL – mode free)
- Fichiers indexés
- Copybooks

---

## 🚀 Évolutions possibles
- consultation des contrats
- gestion des opérations (valorisation, rachat)
- historisation des mouvements
- séparation IHM / logique métier
- passage en mode batch ou transactionnel

---

## 👤 Auteur
Projet personnel réalisé dans un objectif de **montée en compétences COBOL
et environnement banque / assurance**, avec environ **2 ans d’expérience**
professionnelle dans le domaine.

