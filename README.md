# Finol — Moteur financier COBOL + Spring Boot

Projet de découverte du **COBOL** dans le contexte d'une stack back-end moderne **Java / Spring Boot**.

Le COBOL reste omniprésent dans le secteur financier et bancaire (mainframes, systèmes de gestion). Ce projet explore concrètement comment un programme COBOL s'interface avec une API REST Spring Boot pour effectuer des calculs financiers — le tout piloté depuis une interface React.

> **Parallèle mainframe** : en environnement de production, PostgreSQL devient DB2 et `ProcessBuilder` devient un appel CICS. La logique métier reste identique.

---

## Pourquoi ce projet

- Comprendre la structure d'un programme COBOL (divisions, PIC, COMPUTE, EVALUATE)
- Voir comment Java communique avec un binaire COBOL via `ProcessBuilder` (stdin/stdout)
- Intégrer ce moteur de calcul dans une API REST sécurisée (JWT)
- Construire une application complète autour de ce concept (CRUD clients, opérations, authentification)

---

## Stack technique

| Couche | Technologies |
|--------|-------------|
| **Back-end** | Spring Boot 4 · Java 21 · Spring Security (JWT) · Spring Data JPA |
| **Moteur de calcul** | GnuCOBOL (free-format) · binaire appelé via `ProcessBuilder` |
| **Base de données** | PostgreSQL 16 (Docker) |
| **Front-end** | React 19 · TypeScript · Tailwind CSS · Vite |

---

## Comment ca marche

```
Utilisateur
    │
    ▼
┌──────────┐    HTTP/JSON    ┌────────────────────┐    stdin    ┌──────────────────┐
│  React   │ ──────────────► │  Spring Boot API   │ ─────────► │  Binaire COBOL   │
│ (Vite)   │ ◄────────────── │  CobolService.java │ ◄───────── │  calcul-financier│
└──────────┘                 └────────────────────┘   stdout    └──────────────────┘
                                      │                              "OK 1234.56"
                                      ▼
                              ┌──────────────┐
                              │  PostgreSQL   │
                              └──────────────┘
```

1. L'utilisateur crée un client et une opération financière depuis l'interface React
2. Il clique sur **Calculer** — l'API Spring Boot reçoit la requête
3. `CobolService` lance le binaire COBOL via `ProcessBuilder`, lui envoie les paramètres sur `stdin` (type, montant, taux, durée)
4. Le programme COBOL effectue le calcul et renvoie le résultat sur `stdout` (`OK 1234.56`)
5. Le résultat est sauvegardé en base et renvoyé au front-end

---

## Les 4 calculs COBOL

| Type | Description | Formule |
|------|-------------|---------|
| `PRET` | Mensualité de prêt | `M = C × t × (1+t)^n / ((1+t)^n − 1)` |
| `COTIS` | Cotisation d'assurance | `montant × taux / 12 × durée` |
| `INTERET` | Intérêts composés | `montant × (1 + taux/12)^n − montant` |
| `PENALITE` | Pénalité de retard | `montant × taux` |

Chaque calcul est un paragraphe COBOL distinct (CALCULATE-LOAN, CALCULATE-PREMIUM, etc.), dispatché via `EVALUATE` (équivalent du `switch/case`).

---

## Architecture du projet

```
finance/
├── docker-compose.yaml          # PostgreSQL + backend
├── .env.example                 # Variables d'environnement
├── sql/
│   └── iniitsql.sql             # Schema + données initiales
├── backend/                     # Spring Boot (Java 21)
│   ├── Dockerfile               # Multi-stage : compile COBOL + build JAR
│   ├── pom.xml
│   └── src/main/java/com/martin/finol/
│       ├── controller/          # Auth, Client, Operation
│       ├── service/
│       │   └── CobolService.java    # <- Appel au binaire COBOL
│       ├── entity/              # User, Client, Operation
│       ├── repository/          # JPA repositories
│       ├── security/            # JWT filter, config
│       └── dto/                 # Auth request/response
├── cobol/
│   ├── calcul-financier.cob     # Source COBOL (free-format, commenté)
│   ├── Makefile                 # Compilation : make all
│   └── test.sh                  # Tests unitaires COBOL
└── frontend/                    # React + TypeScript + Tailwind
    └── src/
        ├── api/                 # Axios + intercepteur JWT
        ├── context/             # Contexte d'authentification
        ├── pages/               # Login, Clients, Operations
        └── components/          # Formulaires, table, layout
```

---

## Installation et lancement

### Prerequis

- Docker et Docker Compose
- Node.js (pour le front-end en dev)

### 1. Configurer l'environnement

```bash
cp .env.example .env
# Modifier les valeurs si besoin (mot de passe, secret JWT...)
```

### 2. Lancer la base de donnees et le backend

```bash
docker compose up -d
```

Le backend attend que PostgreSQL soit healthy avant de demarrer. Le Dockerfile multi-stage compile le binaire COBOL et le JAR Spring Boot.

### 3. Lancer le front-end (developpement)

```bash
cd frontend
npm install
npm run dev
# http://localhost:5173
```

### Utilisateur de test

| Identifiant | Mot de passe |
|-------------|-------------|
| `admin` | `admin123` |

### Lancement local (sans Docker pour le backend)

```bash
# Terminal 1 : base de donnees seule
docker compose up -d postgres

# Terminal 2 : backend
cd backend
export $(cat ../.env | xargs)
./mvnw spring-boot:run

# Terminal 3 : front-end
cd frontend
npm run dev
```

### Tester le COBOL seul

```bash
cd cobol
make all        # Compile avec GnuCOBOL
make test       # Lance les 4 types de calcul + cas d'erreur
```

---

## Variables d'environnement

### `.env` (racine)

| Variable | Description | Exemple |
|----------|-------------|---------|
| `DB_URL` | URL JDBC PostgreSQL | `jdbc:postgresql://localhost:5432/finance` |
| `DB_NAME` | Nom de la base | `finance` |
| `DB_USERNAME` | Utilisateur PostgreSQL | `admin` |
| `DB_PASSWORD` | Mot de passe PostgreSQL | `motdepasse` |
| `DB_PORT` | Port PostgreSQL | `5432` |
| `JWT_SECRET` | Cle secrete JWT (base64) | — |
| `JWT_EXPIRATION` | Duree du token (ms) | `86400000` (24h) |
| `SERVER_PORT` | Port du backend | `8080` |
| `CORS_ORIGIN` | Origine autorisee | `http://localhost:5173` |
| `COBOL_BINARY_PATH` | Chemin vers le binaire COBOL | `../cobol/calcul-financier` |

### `frontend/.env`

| Variable | Description | Exemple |
|----------|-------------|---------|
| `VITE_API_URL` | URL de l'API | `http://localhost:8080` |

---

## Endpoints API

### Authentification

| Methode | Route | Description |
|---------|-------|-------------|
| POST | `/api/auth/login` | Connexion (retourne JWT) |
| POST | `/api/auth/register` | Inscription |
| POST | `/api/auth/refresh` | Rafraichir le token |

### Clients

| Methode | Route | Description |
|---------|-------|-------------|
| GET | `/api/clients` | Lister les clients |
| GET | `/api/clients/{id}` | Detail d'un client |
| POST | `/api/clients` | Creer un client |
| PUT | `/api/clients/{id}` | Modifier un client |
| DELETE | `/api/clients/{id}` | Supprimer un client |

### Operations

| Methode | Route | Description |
|---------|-------|-------------|
| GET | `/api/operations` | Lister les operations |
| GET | `/api/operations/{id}` | Detail d'une operation |
| POST | `/api/operations` | Creer une operation (statut : PENDING) |
| PUT | `/api/operations/{id}` | Modifier une operation |
| DELETE | `/api/operations/{id}` | Supprimer une operation |
| POST | `/api/operations/{id}/calculate` | Declencher le calcul COBOL |

---

## Schema de la base de donnees

```sql
users       (id, username, password)            -- bcrypt
clients     (id, last_name, first_name, email)
operations  (id, client_id, operation_type, amount, rate,
             duration_months, result, status, created_at)
```

### Types d'operation

| Valeur | Description |
|--------|-------------|
| `PRET` | Mensualite de pret |
| `COTIS` | Cotisation d'assurance |
| `INTERET` | Interets composes |
| `PENALITE` | Penalite de retard |

### Statuts

| Valeur | Description |
|--------|-------------|
| `PENDING` | Cree, pas encore calcule |
| `CALCULATED` | Resultat retourne par COBOL |
| `ERROR` | Echec de l'appel COBOL |

---

## En production : le parallele mainframe

Ce projet simule localement ce qui se passe sur un mainframe en environnement bancaire :

| Ce projet | Mainframe |
|-----------|-----------|
| PostgreSQL | DB2 |
| `ProcessBuilder` (stdin/stdout) | Appel CICS / JCL |
| GnuCOBOL (binaire Linux) | COBOL compile sur z/OS |
| Spring Boot (API REST) | Couche Java EE / middleware |

La logique metier COBOL (calculs financiers) est **strictement identique**. Seul le mode d'appel change.
