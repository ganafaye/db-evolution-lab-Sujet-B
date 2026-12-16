# DB Evolution Lab

### Étude comparative de Flyway et Liquibase pour la gestion de l'évolution des schémas de bases de données

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-336791?logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?logo=docker&logoColor=white)
![Flyway](https://img.shields.io/badge/Flyway-13.14.0-CC0200)
![Liquibase](https://img.shields.io/badge/Liquibase-À%20renseigner-2962FF)
![Node.js](https://img.shields.io/badge/Node.js-Backend%20prévu-339933?logo=node.js&logoColor=white)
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

Cette partie est consacrée à l'implémentation de Liquibase sur la base `universite_liquibase`.

### 8.1. Présentation de Liquibase

À compléter.

### 8.2. Architecture et configuration

À compléter.

### 8.3. Organisation des changelogs

À compléter.

### 8.4. Formats de changelogs étudiés

#### 8.4.1. Format XML

À compléter.

#### 8.4.2. Format YAML

À compléter.

#### 8.4.3. Format JSON

À compléter.

#### 8.4.4. Format SQL

À compléter.

### 8.5. Implémentation des évolutions

#### 8.5.1. Création de la table `etudiants`

À compléter.

#### 8.5.2. Ajout de la colonne `email`

À compléter.

#### 8.5.3. Création de la table `formations`

À compléter.

#### 8.5.4. Création de la table `inscriptions`

À compléter.

#### 8.5.5. Ajout de l'index

À compléter.

### 8.6. Exécution des migrations

À compléter.

### 8.7. Gestion de l'historique

À compléter.

### 8.8. Validation des changements

À compléter.

### 8.9. Gestion des erreurs et des modifications

À compléter.

### 8.10. Expérimentations complémentaires

À compléter.

### 8.11. Résultats obtenus

À compléter.

### 8.12. Bilan de l'implémentation Liquibase

À compléter.

## 9. Comparaison Flyway / Liquibase

Cette section a pour objectif de confronter les deux outils à partir du scénario universitaire commun.

La comparaison finale sera complétée après la réalisation et la vérification des expérimentations Liquibase.

Les critères retenus sont :

| Critère | Flyway | Liquibase |
|---|---|---|
| Approche de migration | À comparer | À comparer |
| Formats de migration | À comparer | À comparer |
| Organisation des fichiers | À comparer | À comparer |
| Gestion de l'historique | À comparer | À comparer |
| Validation des migrations | À comparer | À comparer |
| Gestion des modifications | À comparer | À comparer |
| Gestion des erreurs | À comparer | À comparer |
| Facilité de configuration | À comparer | À comparer |
| Lisibilité | À comparer | À comparer |
| Reproductibilité | À comparer | À comparer |

### 9.1. Comparaison fonctionnelle

À compléter.

### 9.2. Comparaison technique

À compléter.

### 9.3. Comparaison des mécanismes de traçabilité

À compléter.

### 9.4. Comparaison des mécanismes de validation et de réparation

À compléter.

### 9.5. Synthèse des résultats

À compléter.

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