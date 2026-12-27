# 🏆 Gestion de tournois universitaires

Plateforme web de gestion de tournois internes : inscriptions des équipes, tirage au sort, planification des matchs sur un stade, saisie des résultats, classements en temps réel et phase éliminatoire jusqu'au champion.

![Java](https://img.shields.io/badge/Java-25-orange?logo=openjdk&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-4.1.2-6DB33F?logo=springboot&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8-4479A1?logo=mysql&logoColor=white)
![Thymeleaf](https://img.shields.io/badge/Thymeleaf-MVC-005F0F?logo=thymeleaf&logoColor=white)
![Maven](https://img.shields.io/badge/Maven-wrapper%20inclus-C71A36?logo=apachemaven&logoColor=white)
![Statut](https://img.shields.io/badge/projet-acad%C3%A9mique-1F5A96)

---

## 📑 Sommaire

1. [Contexte](#-contexte)
2. [Fonctionnalités](#-fonctionnalités)
3. [Règles de gestion](#-règles-de-gestion)
4. [Cycle de vie d'un tournoi](#-cycle-de-vie-dun-tournoi)
5. [Stack technique](#-stack-technique)
6. [Architecture](#-architecture)
7. [Modèle de données](#-modèle-de-données)
8. [Installation et lancement](#-installation-et-lancement)
9. [Configuration](#-configuration)
10. [Guide d'utilisation](#-guide-dutilisation)
11. [Routes principales](#-routes-principales)
12. [Sécurité](#-sécurité)
13. [Structure du projet](#-structure-du-projet)
14. [Tests](#-tests)
15. [Limites connues et perspectives](#-limites-connues-et-perspectives)
16. [Démonstration vidéo](#-démonstration-vidéo)
17. [Auteurs et licence](#-auteurs-et-licence)

---

## 🎓 Contexte

Ce projet a été réalisé dans le cadre du module **JEE** à l'**École Nationale Supérieure d'Arts et Métiers (ENSAM) de Casablanca**, Université Hassan II, Département Informatique, filière **Intelligence Artificielle et Génie Informatique (IAGI)**, année universitaire 2026-2027.

**Problème.** Sans outil dédié, l'organisation d'un tournoi interne (clubs, équipes, calendrier, résultats, classements) est difficile à suivre.

**Solution.** Une application web qui centralise les données et automatise le tirage au sort, le calendrier et le classement.

**Périmètre.** Tournois internes d'un seul établissement, équipes du même établissement, tous les matchs joués dans un seul stade.

---

## ✨ Fonctionnalités

### 👤 Comptes et accès
- Inscription et connexion par rôle (organisateur, joueur).
- Mots de passe hachés avec BCrypt.
- Changement de mot de passe obligatoire pour un mot de passe temporaire.

### 🛠️ Organisateur
- Gérer les **clubs** (création, modification, suppression).
- Créer un **tournoi** et paramétrer ses règles (groupes, qualifiés, durée des matchs, horaires du stade, repos, score de forfait).
- **Valider, refuser ou retirer** les inscriptions des équipes ; clôturer ou rouvrir les inscriptions.
- Lancer ou annuler le **tirage au sort** ; les matchs de poules sont générés et planifiés automatiquement.
- Saisir les **résultats** (score, buts, cartons, tirs au but) et enregistrer un **forfait**.
- **Départager** une égalité parfaite en tirant au sort.
- Générer la **phase éliminatoire** et clôturer le tournoi.

### 🧢 Capitaine (joueur marqué capitaine)
- Créer son équipe, gérer l'effectif (ajout, modification, retrait de joueurs), désigner le capitaine.
- Choisir le logo de l'équipe (un logo unique par équipe).
- **Inscrire** l'équipe à un tournoi.
- **Composer** l'équipe de chaque match (titulaires et remplaçant).
- **Déclarer forfait** avant le début d'un match.

### ⚽ Joueur
- Consulter ses tournois, ses matchs, les résultats et les classements.

### 📊 Moteur de compétition
- Tirage au sort et répartition équilibrée dans les groupes.
- Génération des matchs de poule (méthode du cercle).
- Planification sur un seul stade (durée du match, repos, heures d'ouverture et de fermeture).
- Classement recalculé à chaque résultat, avec départage.
- Arbre éliminatoire, petite finale à partir de 4 qualifiés, propagation automatique du vainqueur.
- Attribution des rangs finaux.

---

## 📏 Règles de gestion

| Règle | Valeur |
|---|---|
| Effectif minimum d'une équipe | **6 joueurs** |
| Joueurs sur le terrain | **5 titulaires** |
| Remplaçants | **1 maximum**, un seul changement |
| Victoire / nul | **3 points / 1 point** |
| Petite finale | À partir de **4 qualifiés** |
| Score nul en phase éliminatoire | Interdit : tirs au but, avec un vainqueur |
| Forfait | Motif obligatoire, impossible si le match a commencé, score forfaitaire (3 par défaut) au profit de l'adversaire |
| Double forfait | Autorisé uniquement en phase de groupes |

**Ordre des critères de classement d'un groupe :** points, différence de buts, buts marqués, confrontation directe (appliquée récursivement), fair-play, puis tirage au sort par l'organisateur. Une égalité parfaite entre équipes qualifiées bloque la génération de la phase éliminatoire tant que le tirage n'est pas fait.

**Barème fair-play :** jaune −1, deux jaunes −3, rouge direct −4, jaune puis rouge direct −5.

**Contrôles de la feuille de match :** 5 titulaires distincts, un remplaçant au maximum, minutes valides, joueurs appartenant à l'équipe, buts des joueurs cohérents avec le score. Toute violation lève une `RegleMetierException` affichée à l'utilisateur.

### Paramètres d'un tournoi (valeurs par défaut)

| Paramètre | Défaut |
|---|---|
| Nombre de groupes | 4 |
| Qualifiés par groupe | 2 |
| Durée d'un match | 30 min |
| Ouverture / fermeture du stade | 12h30 / 14h30 |
| Repos entre deux matchs d'une équipe | 0 min |
| Score de forfait | 3 |

---

## 🔄 Cycle de vie d'un tournoi

```mermaid
stateDiagram-v2
    [*] --> INSCRIPTION_OUVERTE
    INSCRIPTION_OUVERTE --> INSCRIPTION_CLOSE : clôturer les inscriptions
    INSCRIPTION_CLOSE --> INSCRIPTION_OUVERTE : rouvrir les inscriptions
    INSCRIPTION_CLOSE --> TIRAGE_EFFECTUE : tirage au sort
    TIRAGE_EFFECTUE --> INSCRIPTION_CLOSE : annuler le tirage
    TIRAGE_EFFECTUE --> PHASE_GROUPES
    PHASE_GROUPES --> PHASE_ELIMINATOIRE : générer la phase éliminatoire
    PHASE_ELIMINATOIRE --> TERMINE : clôturer
    TERMINE --> [*]
```

Chaque action est bloquée si le tournoi n'est pas dans la bonne étape. Les phases d'un match sont `GROUPES`, `HUITIEMES`, `QUARTS`, `DEMI_FINALE`, `PETITE_FINALE` et `FINALE`. Ses statuts sont `PLANIFIE`, `EN_COURS`, `TERMINE` et `FORFAIT`. Une inscription peut être `EN_ATTENTE`, `VALIDEE`, `REFUSEE` ou `FORFAIT`.

---

## 🧰 Stack technique

| Couche | Technologie |
|---|---|
| Langage | Java 25 |
| Framework | Spring Boot 4.1.2 (Spring MVC) |
| Persistance | Spring Data JPA, Hibernate |
| Base de données | MySQL (`tournament_db`) |
| Vues | Thymeleaf (avec intégration Spring Security) |
| Sécurité | Spring Security, BCrypt |
| Validation | Bean Validation (`@Valid`) |
| Outils | Maven (wrapper inclus), Lombok |
| Tests | Spring Boot Test, H2 (base en mémoire) |

---

## 🏗️ Architecture

Application **monolithique** en couches (une seule application Spring Boot, une seule base de données), avec rendu des pages côté serveur.

```mermaid
flowchart LR
    N[Navigateur] --> V[Vues Thymeleaf]
    V --> C[Contrôleurs]
    C --> S[Services métier]
    S --> D[Repositories Spring Data]
    D --> DB[(MySQL)]
```

| Couche | Rôle |
|---|---|
| **Vues** | Templates Thymeleaf par rôle (organisateur, joueur, consultation, authentification) |
| **Contrôleurs** | Reçoivent les requêtes HTTP, valident les formulaires et appellent les services |
| **Services** | Logique métier et transactions : tirage, classement, phase éliminatoire, matchs, inscriptions, planification du stade |
| **DAO** | 12 entités JPA et 12 repositories Spring Data |

**Injection de dépendances.** Elle se fait par constructeur, avec Lombok `@RequiredArgsConstructor` sur des champs `final` (aucun `@Autowired`). Les composants sont détectés par `@Service`, `@Controller` et `@Component`. Les beans de configuration (`SecurityFilterChain`, `PasswordEncoder`, `Clock`) sont déclarés dans des classes `@Configuration`.

**Choix de conception.**
- Les relations JPA sont en `LAZY` et `spring.jpa.open-in-view=false` : les données sont chargées dans la transaction du service.
- Les formulaires passent par des DTO validés plutôt que par les entités.
- Les erreurs métier et les accès refusés sont gérés de façon centralisée (`@ControllerAdvice`), avec des pages 403 et 404 dédiées.
- Des contraintes d'unicité en base protègent contre les doublons (inscription unique par tournoi et par équipe, nom de groupe unique par tournoi, une ligne de classement par équipe et par groupe).

---

## 🗄️ Modèle de données

Schéma simplifié des principales entités (le schéma complet est généré par Hibernate).

```mermaid
erDiagram
    UTILISATEUR ||--o| ORGANISATEUR : "spécialise"
    UTILISATEUR ||--o| JOUEUR : "spécialise"
    CLUB ||--o{ EQUIPE : contient
    EQUIPE ||--o{ JOUEUR : compte
    TOURNOI ||--o{ INSCRIPTION : reçoit
    EQUIPE ||--o{ INSCRIPTION : "s'inscrit"
    TOURNOI ||--o{ GROUPE : organise
    GROUPE ||--o{ CLASSEMENTGROUPE : classe
    EQUIPE ||--o{ CLASSEMENTGROUPE : "est classée"
    TOURNOI ||--o{ MATCH : planifie
    MATCH ||--o{ EQUIPEMATCH : oppose
    EQUIPE ||--o{ EQUIPEMATCH : joue
    EQUIPEMATCH ||--o{ JOUEURMATCH : aligne
    JOUEUR ||--o{ JOUEURMATCH : participe
```

Les matchs portent un lien vers le match suivant du vainqueur (et du perdant pour la petite finale), ce qui permet la propagation automatique des résultats dans l'arbre éliminatoire.

---

## 🚀 Installation et lancement

### Prérequis

- **JDK 25**
- **MySQL** en cours d'exécution sur `localhost:3306`
- Git (Maven n'est pas à installer : le wrapper `mvnw` est fourni)

### Étapes

```bash
# 1. Cloner le dépôt
git clone https://github.com/aymenazzahidi/Gestion_Tournois_JEE.git
cd Gestion_Tournois_JEE

# 2. Définir les identifiants (voir la section Configuration)
export SPRING_DATASOURCE_USERNAME=root
export SPRING_DATASOURCE_PASSWORD=<mot_de_passe_mysql>
export APP_ORGANISATEUR_EMAIL=organisateur@ensam.ma
export APP_ORGANISATEUR_PASSWORD=<mot_de_passe_organisateur>

# 3. Lancer l'application (Linux / macOS)
./mvnw spring-boot:run
```

Sous Windows (PowerShell) :

```powershell
$env:SPRING_DATASOURCE_USERNAME="root"
$env:SPRING_DATASOURCE_PASSWORD="<mot_de_passe_mysql>"
$env:APP_ORGANISATEUR_EMAIL="organisateur@ensam.ma"
$env:APP_ORGANISATEUR_PASSWORD="<mot_de_passe_organisateur>"
.\mvnw.cmd spring-boot:run
```

L'application est ensuite disponible sur **http://localhost:8080**.

La base `tournament_db` est créée automatiquement si elle n'existe pas, et le schéma est généré par Hibernate au premier démarrage.

### Générer le JAR

```bash
./mvnw clean package
java -jar target/demo-0.0.1-SNAPSHOT.jar
```

---

## ⚙️ Configuration

Le fichier `src/main/resources/application.properties` regroupe les réglages. Chaque propriété peut être remplacée par une **variable d'environnement** (par exemple `spring.datasource.password` devient `SPRING_DATASOURCE_PASSWORD`).

| Propriété | Rôle | Valeur par défaut |
|---|---|---|
| `server.port` | Port HTTP | `8080` |
| `spring.datasource.url` | URL MySQL | `jdbc:mysql://localhost:3306/tournament_db?createDatabaseIfNotExists=True` |
| `spring.datasource.username` | Utilisateur MySQL | `root` |
| `spring.datasource.password` | Mot de passe MySQL | à définir |
| `spring.jpa.hibernate.ddl-auto` | Génération du schéma | `update` |
| `spring.jpa.open-in-view` | Session ouverte pendant le rendu | `false` |
| `spring.jpa.show-sql` | Afficher les requêtes SQL | `true` |
| `spring.thymeleaf.cache` | Cache des templates | `false` (développement) |
| `app.organisateur.email` | E-mail du compte organisateur créé au démarrage | `organisateur@ensam.ma` |
| `app.organisateur.password` | Mot de passe de ce compte | à définir |
| `app.organisateur.nom` / `prenom` / `fonction` | Informations du compte | `Organisateur` / `Principal` / `Responsable du service des sports` |

> ⚠️ **Ne publiez jamais de vrais mots de passe dans le dépôt.** Utilisez des variables d'environnement ou un fichier local ignoré par Git.
> Si `app.organisateur.email` ou `app.organisateur.password` n'est pas renseigné, aucun compte organisateur n'est créé et un avertissement est écrit dans les journaux.

---

## 📘 Guide d'utilisation

Scénario complet, de la création du tournoi au champion :

1. **Organisateur** : se connecter avec le compte défini dans la configuration, puis créer des **clubs** (`/organisateur/clubs`).
2. **Joueurs** : créer un compte via `/inscription`.
3. **Capitaine** : créer son équipe, ajouter au moins **6 joueurs**, choisir un logo (`/joueur/equipe`).
4. **Organisateur** : créer un **tournoi** et fixer ses paramètres (`/organisateur/tournois/nouveau`).
5. **Capitaine** : inscrire l'équipe au tournoi (`/joueur/tournois`).
6. **Organisateur** : valider les inscriptions, clôturer les inscriptions, puis lancer le **tirage au sort**.
7. **Capitaine** : composer l'équipe de chaque match (5 titulaires, 1 remplaçant maximum).
8. **Organisateur** : saisir chaque **résultat** (`/organisateur/matchs/{id}/resultat`) ; le classement se met à jour automatiquement.
9. **Organisateur** : une fois les poules terminées, **générer la phase éliminatoire**, saisir les résultats jusqu'à la finale, puis **clôturer** le tournoi.
10. **Tous** : consulter les résultats et classements dans `/consultation/tournois`.

---

## 🧭 Routes principales

| Zone | Routes |
|---|---|
| Authentification | `/connexion`, `/inscription`, `/mot-de-passe` |
| Consultation | `/consultation/tournois`, `/consultation/tournois/{id}`, `/consultation/matchs/{id}` |
| Organisateur : clubs | `/organisateur/clubs` (liste, création, `/{id}/modifier`, `/{id}/supprimer`) |
| Organisateur : tournois | `/organisateur/tournois` (liste, `/nouveau`, `/{id}`) |
| Organisateur : actions sur un tournoi | `/{id}/inscriptions/{inscriptionId}/valider`, `/refuser`, `/retirer` ; `/{id}/cloturer-inscriptions`, `/rouvrir-inscriptions` ; `/{id}/tirage`, `/annuler-tirage` ; `/{id}/groupes/{groupeId}/departager` ; `/{id}/phase-eliminatoire` ; `/{id}/cloturer` |
| Organisateur : matchs | `/organisateur/matchs/{id}/resultat`, `/organisateur/matchs/{id}/forfait/{equipeId}` |
| Joueur : équipe | `/joueur/equipe` (création, `/joueurs`, `/joueurs/{id}/modifier`, `/retirer`, `/capitaine`, `/logo`) |
| Joueur : tournois et matchs | `/joueur/tournois`, `/joueur/tournois/{id}/inscrire`, `/joueur/matchs`, `/joueur/matchs/{id}/forfait` |

---

## 🔐 Sécurité

- **Authentification** par formulaire (Spring Security), déconnexion via `/deconnexion`.
- **Mots de passe** hachés avec BCrypt ; changement obligatoire pour un mot de passe temporaire.
- **Autorisation par route** : `/organisateur/**` réservé au rôle `ORGANISATEUR`, `/joueur/**` au rôle `JOUEUR`.
- **Contrôle d'accès métier** (`ControleAcces`) : actions réservées au capitaine, tournoi sous la responsabilité de l'organisateur.
- **CSRF** : protection de Spring Security active, jeton injecté automatiquement dans les formulaires Thymeleaf.
- **Injection SQL** : requêtes paramétrées via JPA et Spring Data.
- **Validation** des saisies côté serveur avec Bean Validation.

---

## 🗂️ Structure du projet

```text
Gestion_Tournois_JEE
├── pom.xml
├── mvnw / mvnw.cmd
└── src
    ├── main
    │   ├── java/com/example/demo
    │   │   ├── config          # Sécurité, encodeur, horloge, initialisation des comptes
    │   │   ├── dao
    │   │   │   ├── entities    # 12 entités JPA et énumérations (statuts, phases)
    │   │   │   └── repositories# 12 repositories Spring Data
    │   │   ├── dto             # Formulaires validés
    │   │   ├── service         # Logique métier (tirage, classement, phase éliminatoire…)
    │   │   └── web             # Contrôleurs MVC et gestion centralisée des erreurs
    │   └── resources
    │       ├── application.properties
    │       ├── messages.properties
    │       └── templates       # Vues Thymeleaf par rôle
    └── test
        └── java/com/example/demo
```

**Services principaux :** `TirageService`, `ClassementService`, `PhaseEliminatoireService`, `MatchService`, `InscriptionService`, `TournoiService`, `ClubService`, `EquipeService`, `PlanificationStade`, `ControleAcces`.

---

## 🧪 Tests

```bash
./mvnw test
```

Le projet contient pour l'instant un test de démarrage du contexte Spring. Voir les perspectives ci-dessous.

---

## ⚠️ Limites connues et perspectives

- **Tests** : ajouter des tests unitaires (JUnit, Mockito) sur le tirage, le classement et la phase éliminatoire, puis des tests d'intégration avec H2.
- **Schéma de base** : `ddl-auto=update` convient au développement. En production, utiliser des migrations (Flyway ou Liquibase) avec `validate`.
- **Concurrence** : pas de verrouillage optimiste (`@Version`) ; deux saisies simultanées d'un même résultat sont limitées par le statut du match et les contrôles métier.
- **Périmètre** : un seul stade et un seul établissement.
- **Évolutions possibles** : API REST pour une application mobile ou un front séparé, notifications aux capitaines, export PDF des calendriers et classements.

---

## 🎬 Démonstration vidéo

La vidéo présente le parcours complet de l'application :

1. Connexion de l'organisateur et création d'un tournoi.
2. Création des équipes par les capitaines et inscription au tournoi.
3. Validation des inscriptions, clôture et tirage au sort.
4. Composition des équipes et saisie des résultats, avec mise à jour automatique du classement.
5. Déclaration d'un forfait.
6. Génération de la phase éliminatoire, jusqu'à la finale et au champion.

[https://drive.google.com/file/d/1BZHltNnG4FHWBngZH7PaSxbJbCiotXw9/view?usp=drive_link](https://drive.google.com/drive/folders/1yEYQi3eA9Q_-qOzI2qXX1wYg-_9NBjw4)

---

## 👥 Auteurs et licence

- **Aymen AZZAHIDI** : [@aymenazzahidi](https://github.com/aymenazzahidi)
- **Zakaria ACHBANI**: [@achbanizakaria](https://github.com/achbanizakaria)

**Encadrement :** Pr. BARAGHEN Asmaa
**Établissement :** ENSAM Casablanca, Université Hassan II, Département Informatique, filière IAGI
**Année universitaire :** 2026-2027

**Licence.** Projet académique réalisé dans un cadre pédagogique. Le code est fourni à titre de démonstration ; toute réutilisation doit mentionner les auteurs.
