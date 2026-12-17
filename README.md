# DB Evolution Lab

### Étude comparative de Flyway et Liquibase pour la gestion de l'évolution des schémas de bases de données

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-336791?logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Flyway](https://img.shields.io/badge/Flyway-13.14.0-CC0200)
![Liquibase](https://img.shields.io/badge/Liquibase-À%20renseigner-2962FF)
![License](https://img.shields.io/badge/License-Académique-lightgrey)

---

## 1. Présentation du projet

**DB Evolution Lab** est un projet académique consacré à l'étude et à la comparaison de deux outils de gestion des évolutions de schémas de bases de données : **Flyway** et **Liquibase**.

Dans le cadre du développement logiciel, les structures des bases de données évoluent régulièrement. L'ajout de colonnes, la création de tables, la modification de contraintes ou encore l'ajout d'index doivent être réalisés de manière contrôlée afin de garantir la cohérence et la traçabilité des changements.

Ce projet vise à mettre en pratique les mécanismes de migration de bases de données en utilisant un scénario commun basé sur un système universitaire.

Deux bases PostgreSQL indépendantes sont utilisées :

- `universite_flyway` : dédiée aux expérimentations avec Flyway.
- `universite_liquibase` : dédiée aux expérimentations avec Liquibase.

Les deux outils doivent appliquer les mêmes évolutions fonctionnelles sur des bases initialement équivalentes. Cette approche permet de comparer leurs mécanismes, leurs configurations, leur traçabilité et leur facilité d'utilisation.

Le projet s'appuie sur Docker Compose afin de proposer un environnement reproductible et indépendant de l'installation PostgreSQL locale.

## 2. Objectifs

Les principaux objectifs sont les suivants :

- Comprendre les problématiques liées à l'évolution des schémas de bases de données.
- Étudier le fonctionnement des outils de migration Flyway et Liquibase.
- Mettre en place un environnement PostgreSQL isolé avec Docker.
- Définir un scénario commun de migration pour les deux outils.
- Organiser et exécuter les migrations de manière progressive.
- Étudier la traçabilité des migrations et les mécanismes de validation.
- Expérimenter la détection des modifications apportées aux scripts de migration.
- Étudier les mécanismes de réparation et de gestion des métadonnées.
- Comparer les deux solutions sur la base d'expérimentations concrètes.
- Préparer une architecture permettant à une application backend de consommer les bases migrées.

## 3. Technologies utilisées

| Technologie | Rôle |
|---|---|
| PostgreSQL 17 | Système de gestion de bases de données relationnelles |
| Docker | Conteneurisation de l'environnement |
| Docker Compose | Orchestration des services |
| Docker Compose | Pour executions des commandes migrations directements |
| Flyway 13.14.0 | Gestion des migrations SQL |
| Liquibase | Gestion des migrations déclaratives et versionnées |
| pgAdmin 4 | Administration et inspection des bases |
| Git / GitHub | Gestion du code source et collaboration |

## 4. Architecture du projet

Le projet repose sur une architecture organisée autour d'un serveur PostgreSQL conteneurisé et de deux outils de migration indépendants.

### 4.1. Vue générale

```text
                         DB EVOLUTION LAB
                                |
                         Docker Compose
                                |
                     +---------------------+
                     |   PostgreSQL 17     |
                     |   Docker Container  |
                     +---------------------+
                                |
                +---------------+---------------+
                |                               |
        +---------------+               +---------------+
        | universite_   |               | universite_   |
        | flyway        |               | liquibase     |
        +---------------+               +---------------+
                |                               |
          +-----------+                   +-----------+
          |  Flyway   |                   | Liquibase |
          +-----------+                   +-----------+
                |                               |
          Scripts SQL                    Changelogs
          versionnés                     versionnés
                |                               |
                +---------------+---------------+
                                |
                       Comparaison des
                       résultats obtenus
                                
```

### 4.2. Isolation des environnements

Les deux bases de données sont hébergées sur le même serveur PostgreSQL, mais restent indépendantes.

| Élément | Flyway | Liquibase |
|---|---|---|
| Base de données | `universite_flyway` | `universite_liquibase` |
| Outil de migration | Flyway | Liquibase |
| Répertoire de migration | `flyway/sql/` | `liquibase/` |
| Historique | `flyway_schema_history` | `DATABASECHANGELOG` |
| Suivi des verrous | Non applicable | `DATABASECHANGELOGLOCK` |

Cette séparation permet de réaliser les expérimentations sans que les migrations d'un outil interfèrent avec celles de l'autre.

### 4.3. Organisation du dépôt

```text
db-evolution-lab/
├── database/
│   └── init/
│       └── 01-create-databases.sql
│
├── docs/
│   ├── captures/
│   │   ├── flyway/
│   │   └── liquibase/
│   └── rapport/
│
├── flyway/
│   ├── sql/
│      ├── V1__create_etudiants.sql
│      ├── V2__add_email_to_etudiants.sql
│      ├── V3__create_formations.sql
│      ├── V4__create_inscriptions.sql
│      └── V5__add_index_inscriptions.sql
│
├── liquibase/
│   └── # Changelogs et configuration Liquibase
│
│
├── .env.example
├── .gitignore
├── docker-compose.yml
└── README.md
```

L'arborescence pourra évoluer au fur et à mesure de l'intégration des différentes composantes.

## 5. Scénario fonctionnel commun

Afin de comparer les deux outils dans des conditions similaires, un scénario de gestion universitaire a été retenu.

Le modèle de données repose sur trois entités principales :

- **Étudiants** : informations relatives aux étudiants.
- **Formations** : informations sur les formations proposées.
- **Inscriptions** : association entre les étudiants et les formations.

### 5.1. Évolution du schéma

Les évolutions sont organisées en cinq versions successives.

| Version | Évolution | Description |
|---|---|---|
| V1 | Création des étudiants | Création de la table `etudiants` |
| V2 | Ajout de l'email | Ajout de la colonne `email` et d'une contrainte d'unicité |
| V3 | Création des formations | Création de la table `formations` |
| V4 | Gestion des inscriptions | Création de la table `inscriptions` avec clés étrangères et contraintes |
| V5 | Optimisation | Création d'un index sur `inscriptions.formation_id` |

### 5.2. Modèle relationnel attendu

```text
+-----------------------+
|      ETUDIANTS        |
+-----------------------+
| id (PK)               |
| nom                   |
| prenom                |
| date_naissance        |
| email                 |
+-----------------------+
           |
           | 1
           |
           | N
+-----------------------+       +-----------------------+
|     INSCRIPTIONS      | N   1 |      FORMATIONS       |
+-----------------------+-------+-----------------------+
| id (PK)               |       | id (PK)               |
| etudiant_id (FK)      |       | code                  |
| formation_id (FK)     |       | libelle               |
| date_inscription      |       | duree_mois            |
| statut                |       +-----------------------+
+-----------------------+
```

### 5.3. Contraintes métier

Le scénario prévoit notamment :

- Une clé primaire pour chaque table.
- Une adresse email unique pour les étudiants.
- Un code unique pour chaque formation.
- Une durée de formation strictement positive.
- Des clés étrangères entre les inscriptions, les étudiants et les formations.
- L'interdiction d'inscrire plusieurs fois un même étudiant à une même formation.
- Une liste contrôlée de statuts d'inscription.
- Un index sur la colonne `formation_id` de la table `inscriptions`.

## 6. Mise en place de l'environnement

### 6.1. Prérequis

Pour reproduire le projet, les outils suivants sont nécessaires :

- Docker Desktop ou Docker Engine.
- Docker Compose.
- Git.
- Un terminal compatible avec les commandes Docker.
- pgAdmin 4 (facultatif, pour visualiser les bases).

### 6.2. Récupération du projet

```bash
git clone <URL_DU_DEPOT_GITHUB>
cd db-evolution-lab
```

### 6.3. Configuration des variables d'environnement

Créer le fichier `.env` à partir du modèle fourni :

```bash
cp .env.example .env
```

Adapter ensuite les variables d'environnement selon la configuration locale.

Exemple du fichier `.env.example` :

```env
POSTGRES_USER=postgres
POSTGRES_PASSWORD=CHANGE_ME_WITH_A_STRONG_PASSWORD
POSTGRES_DB=postgres
POSTGRES_PORT=5433
```

**Important :** le fichier `.env` contient les informations confidentielles de connexion. Il ne doit jamais être publié sur GitHub.

### 6.4. Démarrage de PostgreSQL

Vérifier la configuration Docker Compose :

```bash
docker compose config --quiet
```

Démarrer PostgreSQL :

```bash
docker compose up -d postgres
```

Vérifier l'état du conteneur :

```bash
docker compose ps
```

Consulter les journaux :

```bash
docker compose logs postgres
```

Le serveur PostgreSQL est accessible depuis la machine hôte sur le port `5433`.

Les bases `universite_flyway` et `universite_liquibase` sont créées automatiquement lors de la première initialisation du volume PostgreSQL.

### 6.5. Connexion avec pgAdmin

Pour inspecter les bases depuis pgAdmin 4, utiliser les paramètres suivants :

| Paramètre | Valeur |
|---|---|
| Host | `localhost` |
| Port | `5433` |
| Maintenance database | `postgres` |
| Username | `postgres` |
| Password | Valeur de `POSTGRES_PASSWORD` dans `.env` |

Les deux bases peuvent ensuite être consultées indépendamment.

## 7. Partie Flyway

Cette partie présente l'implémentation et les expérimentations réalisées avec Flyway.

### 7.1. Présentation

Flyway est un outil de gestion des migrations de bases de données. Il permet de versionner les évolutions du schéma à travers des fichiers de migration, généralement écrits en SQL.

Chaque migration possède un numéro de version et une description.

Dans ce projet, les migrations suivent la convention :

```text
V<version>__<description>.sql
```

### 7.2. Configuration

La configuration Flyway utilise les paramètres suivants :

```text
URL       : jdbc:postgresql://postgres:5432/universite_flyway
USER      : postgres
LOCATIONS : filesystem:/flyway/sql
```

Les scripts SQL sont montés dans le conteneur Flyway depuis le répertoire local `flyway/sql`.

### 7.3. Migrations implémentées

Les cinq migrations suivantes ont été développées :

| Fichier | Fonction |
|---|---|
| `V1__create_etudiants.sql` | Création de la table des étudiants |
| `V2__add_email_to_etudiants.sql` | Ajout de l'email et de sa contrainte d'unicité |
| `V3__create_formations.sql` | Création de la table des formations |
| `V4__create_inscriptions.sql` | Création des inscriptions et de leurs contraintes |
| `V5__add_index_inscriptions.sql` | Ajout d'un index sur les inscriptions |

### 7.4. Exécution des migrations

Consulter l'état des migrations :

```bash
docker compose run --rm flyway info
```

Appliquer progressivement les migrations :

```bash
docker compose run --rm flyway -target=1 migrate
docker compose run --rm flyway -target=2 migrate
docker compose run --rm flyway -target=3 migrate
docker compose run --rm flyway -target=4 migrate
docker compose run --rm flyway -target=5 migrate
```

Appliquer toutes les migrations en attente :

```bash
docker compose run --rm flyway migrate
```

Vérifier l'état final :

```bash
docker compose run --rm flyway info
```

### 7.5. Historique des migrations

Flyway utilise la table `flyway_schema_history` pour enregistrer les migrations exécutées.

Dans notre expérimentation, cette table permet notamment de consulter :

- La version de chaque migration.
- Sa description.
- Sa date d'exécution.
- Son checksum.
- Son état d'exécution.

À l'issue des cinq migrations, les versions V1 à V5 sont enregistrées avec un statut de réussite.

### 7.6. Validation des migrations

La commande suivante permet de vérifier la cohérence entre les migrations présentes dans le projet et les métadonnées enregistrées en base :

```bash
docker compose run --rm flyway validate
```

L'expérimentation a confirmé la validation réussie des cinq migrations.

### 7.7. Expérimentation sur les checksums

Une expérimentation complémentaire a été réalisée sur une base de test isolée nommée `universite_flyway_repair`.

L'objectif était de vérifier le comportement de Flyway lorsqu'un fichier de migration déjà exécuté est modifié.

Après modification temporaire du fichier V5, la commande `validate` a détecté une différence entre le checksum enregistré en base et celui calculé à partir du fichier local.

Le résultat a confirmé que Flyway détecte les modifications apportées aux migrations déjà appliquées.

### 7.8. Expérimentation de la commande Repair

La commande `repair` a ensuite été exécutée sur la base de test :

```bash
docker compose run --rm \
  -e FLYWAY_URL=jdbc:postgresql://postgres:5432/universite_flyway_repair \
  flyway repair
```

Après cette opération, le checksum enregistré dans `flyway_schema_history` a été actualisé.

Le fichier V5 original a ensuite été restauré, ce qui a permis de provoquer une nouvelle divergence, puis de réaliser une seconde réparation.

Les validations finales ont réussi sur les deux bases.

**Conclusion de l'expérimentation :** `repair` met à jour les métadonnées de suivi des migrations. Cette commande ne réexécute pas les scripts SQL et ne corrige pas automatiquement le schéma métier.

L'expérimentation a été réalisée sur une base isolée afin de préserver la base principale.

### 7.9. Bilan de l'implémentation Flyway

Les résultats obtenus montrent que Flyway permet :

- Une gestion versionnée des évolutions SQL.
- Une exécution progressive des migrations.
- Une traçabilité à travers `flyway_schema_history`.
- Une détection des modifications de scripts grâce aux checksums.
- Une validation de la cohérence des migrations.
- Une actualisation contrôlée des métadonnées avec `repair`.

**État :** les cinq migrations et les expérimentations `info`, `migrate`, `validate` et `repair` ont été réalisées et vérifiées.

## 8. Partie Liquibase

Cette partie est consacrée à l'étude et à l'implémentation de Liquibase sur la base PostgreSQL `universite_liquibase`.

Liquibase est un outil open source de gestion des évolutions de bases de données. Il permet de décrire, versionner, appliquer et suivre les modifications apportées à un schéma de base de données.

Contrairement à une approche reposant uniquement sur des scripts SQL versionnés, Liquibase utilise des fichiers appelés *changelogs*, qui regroupent des unités de modification appelées *changesets*.

### 8.1. Présentation de Liquibase

Liquibase permet d'automatiser la gestion des changements apportés aux bases de données tout au long du cycle de vie d'une application.

Un changeset représente une modification précise du schéma ou des données. Il est identifié notamment par un identifiant, un auteur et le fichier changelog auquel il appartient.

Liquibase offre plusieurs possibilités :

- Décrire les évolutions de manière déclarative.
- Exécuter des instructions SQL personnalisées.
- Conserver un historique des changements appliqués.
- Vérifier la cohérence des changelogs.
- Définir des conditions d'exécution avec les préconditions.
- Organiser les migrations à l'aide de contextes et de labels.
- Définir des opérations de retour arrière lorsque cela est possible.

### 8.2. Architecture et configuration

Dans DB Evolution Lab, Liquibase est destiné à fonctionner avec la base PostgreSQL indépendante `universite_liquibase`.

L'architecture générale repose sur les composants suivants :

| Composant | Rôle |
|---|---|
| PostgreSQL 17 | Système de gestion de bases de données |
| Liquibase | Outil de gestion des migrations |
| Changelogs | Fichiers décrivant les évolutions |
| Changesets | Unités individuelles de modification |
| DATABASECHANGELOG | Historique des changesets exécutés |
| DATABASECHANGELOGLOCK | Gestion des verrous pendant les migrations |
| Docker | Environnement d'exécution conteneurisé |

La configuration de connexion devra cibler la base :

```text
Base de données : universite_liquibase
SGBD            : PostgreSQL 17
```

Les paramètres de connexion seront définis à partir des variables d'environnement afin d'éviter de stocker les informations sensibles directement dans les fichiers de configuration.

### 8.3. Organisation des changelogs

Liquibase organise les évolutions à travers des fichiers changelog.

Chaque changelog peut contenir plusieurs changesets ou faire référence à d'autres fichiers de migration.

Un changeset est généralement caractérisé par :

- Un identifiant (`id`).
- Un auteur (`author`).
- Une définition du changement.
- Éventuellement, des préconditions.
- Éventuellement, des instructions de rollback.

Cette organisation permet de regrouper les modifications de manière logique et de conserver une trace de leur exécution.

L'organisation définitive des fichiers sera présentée avec l'arborescence de l'implémentation.

### 8.4. Formats de changelogs étudiés

Liquibase prend en charge plusieurs formats de description des migrations.

#### 8.4.1. Format XML

XML permet de décrire les changements à l'aide d'une structure hiérarchique.

Il facilite l'organisation des changesets et permet d'utiliser les différentes balises proposées par Liquibase pour représenter les opérations sur la base de données.

#### 8.4.2. Format YAML

YAML permet de décrire les migrations avec une syntaxe plus concise et lisible.

Il constitue une alternative intéressante au XML pour les équipes souhaitant organiser les changements dans des fichiers plus légers.

#### 8.4.3. Format JSON

JSON permet également de représenter les changelogs sous une forme structurée.

Il peut être utilisé dans des environnements où les fichiers JSON sont déjà largement employés pour la configuration et les échanges de données.

#### 8.4.4. Format SQL

Liquibase prend également en charge les migrations écrites directement en SQL.

Cette possibilité permet de conserver un contrôle précis sur les instructions exécutées tout en bénéficiant des mécanismes de suivi et de gestion des migrations de Liquibase.

### 8.5. Implémentation des évolutions

Afin de garantir une comparaison équitable avec Flyway, Liquibase doit reproduire le même scénario fonctionnel sur la base `universite_liquibase`.

Les évolutions attendues sont les suivantes.

#### 8.5.1. Création de la table `etudiants`

Création de la table contenant les informations principales des étudiants :

- Identifiant unique.
- Nom.
- Prénom.
- Date de naissance.

#### 8.5.2. Ajout de la colonne `email`

Ajout d'une colonne `email` à la table `etudiants`, accompagnée d'une contrainte d'unicité afin d'éviter les doublons.

#### 8.5.3. Création de la table `formations`

Création de la table `formations` avec :

- Un identifiant.
- Un code unique.
- Un libellé.
- Une durée exprimée en mois.
- Une contrainte garantissant une durée strictement positive.

#### 8.5.4. Création de la table `inscriptions`

Création de la table permettant d'associer les étudiants aux formations.

Cette table doit intégrer :

- Une clé primaire.
- Une clé étrangère vers `etudiants`.
- Une clé étrangère vers `formations`.
- Une date d'inscription.
- Un statut.
- Une contrainte d'unicité sur le couple étudiant-formation.
- Une contrainte de validation des statuts autorisés.

#### 8.5.5. Ajout de l'index

Création d'un index sur la colonne `formation_id` de la table `inscriptions` afin de faciliter les recherches et les opérations portant sur les inscriptions par formation.

### 8.6. Exécution des migrations

Liquibase propose plusieurs commandes pour gérer le cycle de vie des migrations.

| Commande | Fonction |
|---|---|
| `update` | Applique les changesets en attente |
| `status` | Affiche les changements en attente |
| `validate` | Vérifie la cohérence des changelogs |
| `history` | Consulte l'historique des changements |
| `rollback` | Annule des changements lorsque les instructions nécessaires sont disponibles |
| `clearCheckSums` | Supprime les checksums enregistrés afin qu'ils puissent être recalculés |

Les commandes seront adaptées à la configuration Docker retenue pour le projet.

### 8.7. Gestion de l'historique

Liquibase utilise principalement deux tables techniques pour suivre les migrations.

**DATABASECHANGELOG**

Cette table conserve les informations relatives aux changesets exécutés.

Elle permet notamment de retrouver :

- L'identifiant du changeset.
- Son auteur.
- Le fichier changelog correspondant.
- La date d'exécution.
- Le numéro d'ordre d'exécution.
- Le checksum.
- Le type d'exécution.

**DATABASECHANGELOGLOCK**

Cette table permet de gérer les verrous nécessaires pendant les opérations de migration.

Elle contribue à éviter que plusieurs processus Liquibase exécutent simultanément des migrations incompatibles sur une même base.

### 8.8. Validation des changements

Liquibase propose la commande `validate`, qui permet de vérifier la cohérence des changelogs et de détecter certaines erreurs dans leur définition.

Cette validation intervient avant l'exécution des changements et contribue à sécuriser le processus de migration.

Elle doit être complétée par des contrôles SQL permettant de vérifier que les tables, les colonnes, les contraintes et les index attendus sont effectivement présents dans PostgreSQL.

### 8.9. Gestion des erreurs et des modifications

Liquibase conserve les informations relatives aux changesets exécutés et utilise son historique pour déterminer les changements qui restent à appliquer.

Lorsqu'une erreur survient, il est nécessaire d'examiner le message retourné, de vérifier l'état de la base et d'identifier le changeset concerné.

Les modifications apportées à un changeset déjà exécuté doivent être maîtrisées afin de préserver la cohérence entre les fichiers de migration et l'historique enregistré dans la base.

Liquibase propose également des mécanismes de gestion des checksums et de retour arrière, selon la nature des changements.

### 8.10. Expérimentations complémentaires

Les expérimentations complémentaires ont pour objectif d'étudier plus précisément :

- La validation des changelogs.
- La gestion des checksums.
- Le comportement après modification d'un changeset déjà exécuté.
- La gestion des erreurs de migration.
- Les mécanismes de rollback.
- La cohérence entre l'historique et le schéma réel.

Les résultats et les preuves de ces expérimentations seront ajoutés après leur réalisation.

### 8.11. Résultats obtenus

Les résultats de l'implémentation seront présentés à partir des vérifications effectuées sur `universite_liquibase`.

Les contrôles porteront notamment sur :

- L'application des cinq évolutions.
- La présence des trois tables métier.
- La conformité des colonnes et des contraintes.
- La présence de l'index attendu.
- Le contenu de `DATABASECHANGELOG`.
- Le fonctionnement des commandes de validation.
- Les résultats des expérimentations complémentaires.

### 8.12. Bilan de l'implémentation Liquibase

Cette section présentera le bilan de l'utilisation de Liquibase dans le scénario universitaire.

Elle permettra notamment d'évaluer :

- La facilité de configuration.
- La lisibilité des changelogs.
- La gestion des changements.
- La traçabilité des migrations.
- Les mécanismes de validation.
- Les possibilités de rollback.
- Les avantages et les limites observés.

Le bilan définitif sera établi à partir des résultats expérimentaux.

---

## 9. Comparaison Flyway / Liquibase

Cette section a pour objectif de confronter Flyway et Liquibase à partir du même scénario universitaire et des résultats obtenus lors des expérimentations.

Les deux outils permettent de gérer les évolutions d'une base de données PostgreSQL, mais adoptent des approches différentes concernant la description des changements, leur organisation et leur suivi.

### 9.1. Comparaison fonctionnelle

Flyway repose principalement sur des migrations versionnées. Dans notre expérimentation, les changements sont décrits dans cinq fichiers SQL indépendants.

Liquibase repose sur des changelogs regroupant des changesets identifiés par un auteur et un identifiant.

Les deux approches permettent d'organiser les évolutions dans le temps et d'assurer leur application contrôlée.

### 9.2. Comparaison technique

Sur le plan technique, Flyway privilégie une approche directe avec des scripts SQL.

Liquibase propose plusieurs formats de description : XML, YAML, JSON et SQL. Il permet également d'utiliser des mécanismes complémentaires comme les préconditions, les contextes et les labels.

Les deux outils peuvent être intégrés dans un environnement Docker et fonctionner avec PostgreSQL.

### 9.3. Comparaison des mécanismes de traçabilité

Flyway conserve l'historique des migrations dans la table `flyway_schema_history`.

Liquibase utilise principalement les tables `DATABASECHANGELOG` et `DATABASECHANGELOGLOCK`.

Ces mécanismes permettent de connaître les changements exécutés et de suivre l'évolution de la base de données.

### 9.4. Comparaison des mécanismes de validation et de réparation

Flyway propose les commandes `validate` et `repair`.

Dans notre expérimentation, `validate` a permis de détecter une modification apportée à une migration déjà exécutée, tandis que `repair` a permis de rétablir la cohérence des checksums sur une base de test isolée.

Liquibase propose également une commande `validate` et des mécanismes de gestion des checksums, notamment avec `clearCheckSums`.

Les deux solutions permettent donc de contrôler la cohérence des migrations, mais leurs procédures de réparation ne sont pas identiques.

### 9.5. Tableau comparatif

| Critère | Flyway | Liquibase |
|---|---|---|
| Approche de migration | Migrations versionnées | Changelogs et changesets |
| Formats de migration | SQL dans notre expérimentation | XML, YAML, JSON et SQL |
| Organisation des fichiers | Scripts indépendants numérotés | Changelogs et changesets |
| Identification des changements | Numéro de version | Identifiant et auteur |
| Gestion de l'historique | `flyway_schema_history` | `DATABASECHANGELOG` |
| Gestion des verrous | Mécanisme interne | `DATABASECHANGELOGLOCK` |
| Validation des migrations | `validate` | `validate` |
| Gestion des checksums | Checksum par migration | MD5SUM par changeset |
| Réparation | `repair` | `clearCheckSums` pour les checksums |
| Rollback | Selon les fonctionnalités disponibles et les scripts d'annulation | Rollback intégré, selon les changements et instructions disponibles |
| Intégration Docker | Configuration et migrations vérifiées | À documenter après expérimentation |
| Facilité de prise en main | Approche directe avec SQL | Approche plus structurée |
| Flexibilité | Grande liberté avec SQL | Plusieurs formats et fonctionnalités déclaratives |
| Maintenabilité | Bonne avec des migrations versionnées | Bonne avec des changelogs structurés |

### 9.6. Synthèse des résultats

Flyway et Liquibase répondent au même besoin général : assurer une gestion contrôlée, versionnée et traçable des évolutions de bases de données.

Flyway se distingue par une approche simple et directe, particulièrement adaptée aux projets dans lesquels les développeurs souhaitent maîtriser les instructions SQL exécutées.

Liquibase propose une approche plus structurée, avec plusieurs formats de description et des fonctionnalités complémentaires pour organiser et contrôler les changements.

Le choix entre les deux outils dépend du contexte technique, de la complexité du projet, des habitudes de l'équipe et du niveau de flexibilité recherché.

La conclusion comparative définitive sera établie après la vérification des expérimentations Liquibase et la confrontation des résultats obtenus sur les deux bases PostgreSQL.

### 12.1. Arrêter les services

```bash
docker compose down
```

Cette commande arrête et supprime les conteneurs du projet, sans supprimer le volume de données PostgreSQL.

### 12.2. Supprimer également les données

**Attention :** la commande suivante supprime également le volume PostgreSQL et donc les bases de données du projet.

```bash
docker compose down -v
```

À utiliser uniquement lorsque la suppression complète de l'environnement est souhaitée.

## 13. Résultats attendus

À la fin du projet, les résultats attendus sont :

1. Un environnement PostgreSQL reproductible.
2. Deux bases de données indépendantes.
3. Deux implémentations de migrations fonctionnelles.
4. Un ensemble d'évolutions identiques appliquées avec les deux outils.
5. Une traçabilité des changements.
6. Des expérimentations sur la validation et la gestion des modifications.
7. Une comparaison technique et fonctionnelle argumentée.
8. Une documentation accompagnée de preuves visuelles.
9. Une architecture backend permettant d'exploiter les bases migrées.

## 14. Équipe et répartition du travail

Le projet est réalisé dans un cadre académique collaboratif.

| Membre | Responsabilité |
|---|---|
| Gana FAYE | Conception et implémentation de la partie Flyway |
| Ibrahima Khalil DIOP | Conception et implémentation de la partie Liquibase |

## 16. Conclusion

DB Evolution Lab constitue un environnement pratique d'étude de la gestion des évolutions de bases de données.

En s'appuyant sur un scénario universitaire commun, le projet permet d'étudier les mécanismes proposés par Flyway et Liquibase dans des conditions contrôlées et reproductibles.

L'utilisation de bases PostgreSQL indépendantes garantit l'isolation des expérimentations et permet une comparaison structurée des deux solutions.

Le projet met ainsi en évidence l'importance du versionnement, de la traçabilité, de la validation et de la maîtrise des changements dans le cycle de vie d'une application utilisant une base de données relationnelle.

---

**Projet académique : DB Evolution Lab**  
**Thème : Gestion et comparaison des migrations de bases de données**  
**SGBD : PostgreSQL 17**  
**Outils étudiés : Flyway et Liquibase**
