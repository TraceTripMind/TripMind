# TripMind

> Plateforme de planification de voyages alimentée par un pipeline de données open source.
> Projet de fin d'études — Titre RNCP niveau 7 « Data Engineer ».

TripMind permet de rechercher des lieux, d'indiquer ses préférences et d'obtenir un
itinéraire personnalisé et géographiquement cohérent. Côté Data Engineering, le projet
construit un pipeline automatisé, testé et traçable : collecte depuis des API ouvertes,
stockage brut, nettoyage, tables métier, puis exposition via une API.

## Démarrer

Nouveau dans l'équipe ? Suis le guide **[SETUP.md](SETUP.md)** pour installer ton
environnement (WSL2, Git, SSH, Docker, uv, VS Code), puis vérifie ton poste :

```bash
bash scripts/check_env.sh
```

## Contenu actuel du dépôt

| Fichier | Rôle |
| --- | --- |
| `SETUP.md` | Guide d'installation de l'environnement, étape par étape |
| `scripts/check_env.sh` | Vérifie automatiquement qu'un poste est prêt |
| `.python-version` | Version de Python commune à l'équipe (lue par uv) |
| `.gitattributes` | Fins de ligne Linux (LF) pour tout le monde |
| `.gitignore` | Fichiers que Git ne doit jamais suivre (secrets, venv, données) |
| `.vscode/extensions.json` | Extensions VS Code recommandées à l'équipe |
| `.vscode/settings.json` | Réglages VS Code communs (formatage, tests) |

Le dépôt grandira étape par étape : socle Python, base de données, ingestion,
transformations, orchestration, API. Chaque étape mettra ce README à jour.

## Conventions

- `main` est protégée : toute modification passe par une Pull Request relue.
- Une branche par tâche : `feat/…`, `fix/…`, `docs/…`, `chore/…`.
- Commits au format Conventional Commits : `feat:`, `fix:`, `docs:`, `chore:`, `test:`.

## Équipe

| Membre | Rôle principal |
| --- | --- |
| Samy Bouhassoune | À définir |
| Membre 2 | À définir |
| Membre 3 | À définir |
