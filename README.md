# TripMind

> Plateforme de planification de voyages alimentée par un pipeline de données open source.
> Projet de fin d'études — Titre RNCP niveau 7 « Data Engineer ».

TripMind permet de rechercher des lieux, d'indiquer ses préférences et d'obtenir un
itinéraire personnalisé et géographiquement cohérent. Côté Data Engineering, le projet
construit un pipeline automatisé, testé et traçable : collecte depuis des API ouvertes,
stockage brut, nettoyage, tables métier, puis exposition via une API.

## Démarrer

Nouveau dans l'équipe ? Suis le guide **[SETUP.md](SETUP.md)** pour installer ton
environnement (WSL2, Git, SSH, Docker Desktop, uv, VS Code), puis :

```bash
bash scripts/check_env.sh     # vérifie que ton poste est prêt
cp .env.example .env          # crée ta configuration locale (première fois)
uv sync                       # installe les dépendances Python
docker compose up -d          # lance la base PostgreSQL/PostGIS
uv run pytest                 # lance les tests
```

## Stack actuelle

| Outil | Rôle dans le projet |
| --- | --- |
| Git + GitHub | Versionner le code, Pull Requests, suivi des tâches |
| GitHub Actions | CI : vérifie le code et lance les tests à chaque Pull Request |
| Python 3.12 + uv | Langage du projet ; uv gère Python et les dépendances |
| Ruff | Vérifie le style et détecte les erreurs dans le code |
| pytest | Lance les tests automatiques |
| Docker Desktop + Compose | Lance les services du projet à l'identique pour tous |
| PostgreSQL 16 + PostGIS 3.4 | Base de données, avec calculs géographiques |

## Contenu du dépôt

```
TripMind/
├── .github/workflows/ci.yml   # CI : Ruff + pytest à chaque Pull Request
├── .vscode/                   # Extensions et réglages VS Code communs
├── scripts/check_env.sh       # Vérifie qu'un poste est prêt
├── src/tripmind/              # Code Python du projet
├── tests/                     # Tests pytest
├── .env.example               # Modèle de configuration (sans secret)
├── .gitattributes             # Fins de ligne Linux (LF) pour tous
├── .gitignore                 # Fichiers exclus de Git (.env, .venv…)
├── .python-version            # Version de Python commune (3.12)
├── docker-compose.yml         # Base PostgreSQL/PostGIS
├── pyproject.toml             # Description du projet et dépendances
├── uv.lock                    # Versions exactes des dépendances
├── SETUP.md                   # Guide d'installation du poste
└── README.md                  # Ce fichier
```

**Règles de rangement :** le code va dans `src/tripmind/`, les tests dans `tests/`.
Le fichier `.env` contient tes valeurs personnelles (mot de passe de la base) : il n'est
jamais commité.

## Conventions

- `main` est protégée : toute modification passe par une Pull Request.
- Une branche par tâche : `feat/…`, `fix/…`, `docs/…`, `chore/…`.
- Commits au format Conventional Commits : `feat:`, `fix:`, `docs:`, `chore:`, `test:`.

## Équipe

| Membre |
| --- |
| Samy |
| Paul |
| Aby  |
