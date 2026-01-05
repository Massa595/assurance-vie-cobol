# Projet Assurance Vie - Modules COBOL

## Arborescence du projet

projet-assurance-vie/
├── README.md     <- documentation principale
├── README_TESTS.md   <- cas de tests et résultats attendus
│
├── src/
│   ├── menu-ass-vie.cbl
│   ├── ref-client-creer.cbl
│   └── vie-contrat-creer.cbl
│
├── copy/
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

**Remarques :**
- Tous les modules COBOL sont dans `src/`.
- Les copybooks sont dans `src/copy/`.
- Les fichiers indexés (`.idx`) contiennent les données.

---

## Options de compilation et emplacement des fichiers

Pour compiler les modules COBOL avec `cobc` sur WSL Bash :

### 1. Module `ref-client-creer`
- cobc -m -free -Icopy src/ref-client-creer.cbl

### 2. Module `vie-contrat-creer`
cobc -m -free -Icopy src/vie-contrat-creer.cbl
ou comme en exécutable (exemple sur menu-ass-vie.cbl)

### 3. Module `menu-ass-vie.cbl`
- Compilation en exécutable (valable pour les programmes principaux, mettre le nom du programme souhaité) : cobc -x -free -Icopy src/menu-ass-vie.cbl -o bin/menu-ass-vie
   - L'exécutable est généré dans (bin/menu-ass-vie) et on peut lancer avec : ./bin/menu-ass-vie


**Explications :**
- `-x` : génère un exécutable indépendant.
- `-m` : génère un module COBOL à appeler via `CALL`.
- `-free` : syntaxe COBOL “free format”.
- `-Icopy` : indique le dossier des copybooks utilisés.

**Organisation des fichiers générés :**
- Les fichiers créés par les programmes (contrats, clients, compteurs…) sont placés dans `data/`.
- Les exécutables sont placés dans `bin/`.
---

## Cas de Tests

### Cas de test 1 : Création d’un contrat avec un client existant

**Préconditions :**
- `clients.idx` contient un client existant `client-numero = 000123`.

**Étapes :**
1. Exécuter `./vie-contrat-creer`.
2. Choisir option `1` pour client existant.  
3. Saisir `000123`.  
4. Choisir type de support : `1` (fonds-euro).  
5. Saisir versement initial : `500`.  

**Résultat attendu :**
Félicitations ! Le contrat d'assurance vie 'ctr-ass-vie-20260102-000001' a été créé avec succès le 02/01/2026 à 14:35:22.  
La date d'effet du contrat est la date du jour.  
Numéro de contrat : ctr-ass-vie-20260102-000001  
Souscripteur      : Jean Dupont  
Assuré            : Jean Dupont  
Créé le           : 02/01/2026 à 14:35:22  
Date d'effet      : 02/01/2026  
Type de support d'investissement : fonds-euro  
Versement initial: 500 euros  

- Contrat enregistré dans `vie-contrats.idx`.  
- Compteur des contrats incrémenté.

---

### Cas de test 2 : Création d’un contrat avec création d’un nouveau client

**Préconditions :**
- `clients.idx` accessible.
- `ref-client-creer` compilé.

**Étapes :**
1. Exécuter `./vie-contrat-creer`.
2. Choisir option `2` pour créer un nouveau client.  
3. Saisir :
   - Nom : `Martin`  
   - Prénom : `Alice`  
   - Date de naissance : `19950715`  
   - Sexe : `F`  
   - Nationalité : `Française`  
   - Adresse : `12 rue des Fleurs`  
   - Résidence fiscale : `FR`  
4. Choisir type de support : `2` (unités de compte).  
5. Saisir versement initial : `1000`.  

**Résultat attendu :**
Félicitations ! Le contrat d'assurance vie 'ctr-ass-vie-20260102-000002' a été créé avec succès le 02/01/2026 à 14:42:10.  
La date d'effet du contrat est la date du jour.  
Numéro de contrat : ctr-ass-vie-20260102-000002  
Souscripteur      : Alice Martin  
Assuré            : Alice Martin  
Créé le           : 02/01/2026 à 14:42:10  
Date d'effet      : 02/01/2026  
Type de support d'investissement : unites-compte  
Versement initial: 1000 euros  

- Nouveau client ajouté à `clients.idx`.  
- Compteurs mis à jour.

---

### Tests complémentaires recommandés

Test | Étapes | Résultat attendu
---- | ------ | -----------------
Annulation de création | Option `3` au choix du client | Affiche "Création de contrat annulée", aucun fichier modifié
Versement invalide | Saisir un montant <100 ou >10000 | Message d’erreur et nouvelle saisie
Date de naissance invalide | Saisir date hors `[19000101, aujourd’hui]` | Message d’erreur et nouvelle saisie
Vérification identifiants | Créer plusieurs clients et contrats | `client-id` et `contrat-num` uniques, respectant `ctr-ass-vie-YYYYMMDD-numcompteur`

---

### Remarques

- Les modules COBOL utilisent des **fichiers indexés** pour stocker clients, contrats et compteurs.  
- Tous les sous-programmes appelés doivent être compilés avec `-m` pour être utilisables comme subprogram.  
- Le projet est conçu pour être exécuté dans un environnement **Linux/WSL** avec `GnuCOBOL`.  
