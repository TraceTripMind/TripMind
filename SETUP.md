# Installer son poste pour TripMind

Ce guide permet à chaque membre de l'équipe de travailler dans le **même environnement**, sur Windows
(via WSL2) ou sur Ubuntu natif.

**Objectif final :** la commande `bash scripts/check_env.sh` affiche **0 à corriger**.

---

## Versions de référence

Ce tableau fait foi pour toute l'équipe. Quand une version change, on la modifie **ici**,
dans `.python-version` si c'est Python.

| Composant | Version de référence | Où elle est définie |
| --- | --- | --- |
| Ubuntu (WSL ou natif) | 24.04 LTS | Ce guide |
| Python | 3.12 | `.python-version` (lu par uv) |
| Gestionnaire Python | uv (dernière version) | Ce guide |
| Docker | Docker Desktop | Ce guide |
| Docker Compose | v2 ou plus (`docker compose`, sans tiret) | Inclus avec Docker |
| Éditeur | VS Code + extension WSL | `.vscode/extensions.json` |
| Bibliothèques Python | Versions verrouillées | `pyproject.toml` + `uv.lock` |
| Services (PostgreSQL…) | Versions des images | `docker-compose.yml` |

**Règle d'équipe :** on n'installe rien d'autre sur son poste. Les bibliothèques Python, la base de
données et les outils du pipeline arrivent par `uv sync` ou `docker compose`, pour que tout le monde
ait les mêmes versions.

---

## Vue d'ensemble

| Étape | Ce qu'on installe ou configure | Pourquoi |
| --- | --- | --- |
| [1](#1-wsl2-et-ubuntu-windows-uniquement) | WSL2 + Ubuntu *(Windows uniquement)* | Travailler dans le même Linux que le reste de l'équipe |
| [2](#2-paquets-de-base) | Paquets de base | Outils système utilisés ensuite |
| [3](#3-identité-git) | Identité Git | Relier ses commits à son profil GitHub |
| [4](#4-clé-ssh) | Clé SSH | Se connecter à GitHub sans mot de passe |
| [5](#5-accès-au-dépôt-github) | Accès à l'organisation GitHub | Avoir le droit de lire et pousser du code |
| [6](#6-docker) | Docker | Lancer les services du projet |
| [7](#7-uv-et-python) | uv + Python | Même Python et mêmes bibliothèques |
| [8](#8-vs-code) | VS Code | Éditeur relié à WSL, extensions communes |
| [9](#9-cloner-le-projet) | Cloner le projet | Récupérer le code |
| [10](#10-vérifier-son-poste) | Vérifier | Contrôler automatiquement que tout est prêt |
| [11](#11-installer-les-dépendances-du-projet) | Dépendances du projet | Mêmes outils Python |
| [12](#12-vérifier-son-code-avant-de-pousser) | Ruff, pytest et la CI | Vérifier son code |
| [13](#13-lancer-la-base-de-données) | Base PostgreSQL/PostGIS | Base de données |

---

## 1. WSL2 et Ubuntu (Windows uniquement)

**Pourquoi :** WSL2 fait tourner un vrai Linux dans Windows. Docker, Python et les scripts
du projet se comportent alors exactement comme sur Ubuntu natif.

Dans **PowerShell en administrateur** :

```powershell
wsl --install -d Ubuntu-24.04
```

Redémarre le PC, ouvre **Ubuntu** depuis le menu Démarrer, choisis un nom d'utilisateur
et un mot de passe Linux. Ce mot de passe sert pour `sudo` ; rien ne s'affiche quand tu le tapes, c'est normal.

**Vérification** dans PowerShell, la colonne VERSION doit afficher **2** :

```powershell
wsl -l -v
```

Si elle affiche 1 : `wsl --set-version Ubuntu-24.04 2`.

### Repères Windows ↔ Linux

| Sous Windows | Dans Ubuntu (WSL) |
| --- | --- |
| `C:\Users\moi\Bureau\fichier.zip` | `/mnt/c/Users/moi/Bureau/fichier.zip` |
| Séparateur `\` | Séparateur `/` |
| Dossier Linux depuis l'Explorateur | `\\wsl.localhost\Ubuntu-24.04\home\<user>\` |

---

## 2. Paquets de base

**Pourquoi :** mettre le système à jour et installer les petits outils utilisés par les étapes suivantes.

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y git curl make unzip ca-certificates
```

---

## 3. Identité Git

**Pourquoi :** chaque commit enregistre un nom et un email. GitHub utilise l'email pour relier
le commit à ton profil : avec un autre email, ton travail n'apparaît pas comme le tien.

**Vérifier l'existant :**

```bash
git config --global --list
```

```bash
git config --global user.name "Prénom Nom"
git config --global user.email "email-de-ton-compte-github@exemple.com"
git config --global init.defaultBranch main
git config --global pull.rebase true
```

- `init.defaultBranch main` : les nouveaux dépôts créés avec `git init` utilisent `main`.
- `pull.rebase true` : `git pull` replace tes commits après ceux des autres, sans commit de
  fusion inutile ; l'historique reste lisible.

---

## 4. Clé SSH

**Pourquoi :** une clé SSH prouve ton identité à GitHub sans mot de passe. Elle a deux parties :

- la clé **privée** (ex. `id_ed25519`) reste sur ton PC et ne se partage **jamais** ;
- la clé **publique** (`id_ed25519.pub`) se donne à GitHub, sans risque.

### 4.1 Regarder ce qui existe

```bash
ls ~/.ssh
ssh -T git@github.com
```

| Résultat | Que faire |
| --- | --- |
| `Hi <ton-pseudo>! You've successfully authenticated` | Rien, passe à l'étape 5 |
| `Permission denied (publickey)` alors qu'une clé `id_ed25519` existe | Elle sert à autre chose (travail, serveur) : **ne pas l'écraser**, suivre 4.3 |
| Aucun fichier `id_ed25519` | Suivre 4.2 |

À la première connexion, SSH affiche une empreinte et demande `yes/no`. L'empreinte
ED25519 officielle de GitHub est `SHA256:+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU` :
si elle correspond, réponds `yes`.

### 4.2 Première clé sur ce PC

```bash
ssh-keygen -t ed25519 -C "email-de-ton-compte-github@exemple.com"
cat ~/.ssh/id_ed25519.pub
```

Sur GitHub : **photo de profil › Settings › SSH and GPG keys › New SSH key**.

| Champ | Valeur |
| --- | --- |
| Title | Nom du PC, ex. `WSL Ubuntu - Laptop` |
| Key type | Authentication Key |
| Key | La ligne entière affichée par `cat`, de `ssh-ed25519` jusqu'à l'email |

```bash
ssh -T git@github.com
```

### 4.3 Une clé existe déjà pour autre chose

On crée une clé dédiée sous un autre nom de fichier (`-f`), puis un alias `github-perso` :

```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_perso -C "email-perso@exemple.com"
cat ~/.ssh/id_ed25519_perso.pub      # à ajouter sur GitHub comme en 4.2
nano ~/.ssh/config
```

Contenu à coller dans `~/.ssh/config` (enregistrer : Ctrl+O, Entrée, Ctrl+X) :

```
Host github-perso
    HostName github.com
    User git
    IdentityFile ~/.ssh/id_ed25519_perso
    IdentitiesOnly yes
```

```bash
chmod 600 ~/.ssh/config
ssh -T git@github-perso
```

Avec cet alias, remplace `github.com` par `github-perso` dans toutes les adresses SSH :
`git@github-perso:TraceTripMind/TripMind.git`.

---

## 5. Accès au dépôt GitHub

**Pourquoi :** le dépôt appartient à l'organisation **TraceTripMind**. Sans en être membre,
le clone répond `Repository not found`, même avec une clé SSH valide.

1. Envoyer son **pseudo GitHub** à un administrateur de l'organisation.
2. Accepter l'invitation reçue par email ou sur <https://github.com/TraceTripMind>.
3. Vérifier qu'on voit le dépôt <https://github.com/TraceTripMind/TripMind>.

---

## 6. Docker

**Pourquoi :** Docker lance PostgreSQL/PostGIS dans des conteneurs
identiques pour tout le monde, sans les installer sur son système.

### Installer Docker Desktop

1. Télécharger et installer Docker Desktop pour Windows : <https://www.docker.com/products/docker-desktop/>.
   Passer cette étape s'il est déjà installé.
2. Dans Docker Desktop, **Settings › General** : cocher **Use the WSL 2 based engine**.
3. **Settings › Resources › WSL integration** : activer **Ubuntu-24.04**.
4. **Apply & restart**, puis fermer et rouvrir le terminal Ubuntu.

On n'installe **rien** dans Ubuntu : Docker Desktop fournit les commandes `docker` et
`docker compose` directement dans le terminal Ubuntu.

Docker Desktop doit être **lancé sous Windows** pendant le travail.
Il est gratuit pour un usage personnel et éducatif.

### Tester

```bash
docker run --rm hello-world
docker compose version
```

Le message **Hello from Docker!** confirme que tout fonctionne.

---

## 7. uv et Python

**Pourquoi :** uv installe la bonne version de Python (celle de `.python-version`), crée
l'environnement virtuel `.venv/` du projet et installe exactement les mêmes versions de
bibliothèques pour tout le monde grâce au fichier `uv.lock`. Il remplace pip, venv et pyenv.

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

**Fermer et rouvrir le terminal**, puis :

```bash
uv --version
uv python install 3.12
```

Règles :

- jamais de `sudo pip install` ni de `pip install` global ;
- ajouter une bibliothèque au projet : `uv add <paquet>` (met à jour `pyproject.toml` et `uv.lock`) ;
- se synchroniser après un `git pull` : `uv sync`.

---

## 8. VS Code

**Pourquoi :** VS Code s'installe sous Windows mais travaille **dans** WSL grâce à l'extension WSL :
terminal, Python et Git sont ceux d'Ubuntu.

1. Installer VS Code sous Windows : <https://code.visualstudio.com>.
2. Installer l'extension **WSL** (Microsoft).
3. Rouvrir le terminal Ubuntu et vérifier : `code --version`.

Le dépôt fournit la configuration commune :

| Fichier | Effet |
| --- | --- |
| `.vscode/extensions.json` | VS Code propose d'installer les extensions de l'équipe (Python, Ruff, Docker, YAML, SQLTools…) |
| `.vscode/settings.json` | Formatage Ruff à la sauvegarde, fins de ligne LF, tests pytest, Python de `.venv/` |

---

## 9. Cloner le projet

**Pourquoi au bon endroit :** le projet doit être dans le système de fichiers Linux (`~/...`),
jamais dans `/mnt/c/...` : les accès y sont très lents et Docker y gère mal les droits.

```bash
mkdir -p ~/liora && cd ~/liora
git clone git@github.com:TraceTripMind/TripMind.git      # cas 4.3 : git@github-perso:...
cd TripMind
code .
```

En bas à gauche de VS Code doit apparaître **WSL: Ubuntu-24.04**. Accepter l'installation
des extensions recommandées (**Install in WSL**).

---

## 10. Vérifier son poste

```bash
bash scripts/check_env.sh
```

Le script contrôle : système et emplacement du projet, Git et l'email utilisé, la connexion
SSH à GitHub, Docker (sans sudo), Docker Compose, uv, la version de Python, make et VS Code.
Il **ne modifie rien** : chaque ligne `[KO]` indique la commande à lancer pour corriger.

**0 à corriger = poste prêt.**

---


## 11. Installer les dépendances du projet

**Pourquoi :** uv lit `uv.lock` et installe exactement les mêmes versions d'outils pour tout le monde.

```bash
cd ~/liora/TripMind
uv sync
```

---

## 12. Vérifier son code avant de pousser

**Pourquoi :** ce sont les mêmes contrôles que la CI. Les lancer avant de pousser évite une Pull Request défaillant.

```bash
uv run ruff check .        # erreurs et style du code
uv run ruff check --fix .  # corrige automatiquement ce qui peut l'être
uv run pytest              # lance les tests
```

---


## 13. Lancer la base de données

**Pourquoi :** le projet utilise PostgreSQL avec l'extension PostGIS (calculs géographiques).
Docker Compose lance la même version pour tout le monde, sans rien installer sur son poste.

**Première fois : créer son fichier de configuration**

```bash
cp .env.example .env
```

Ouvrir `.env` et changer `POSTGRES_PASSWORD`. Ce fichier contient tes valeurs personnelles :
il est ignoré par Git et ne doit **jamais** être commité.

**Lancer, vérifier, arrêter** (Docker Desktop doit être ouvert)

```bash
docker compose up -d      # démarre la base en arrière-plan
docker compose ps         # attendre le statut (healthy)
docker compose exec db psql -U tripmind -d tripmind -c "SELECT PostGIS_Version();"
docker compose down       # arrête la base (les données sont conservées)
```

**Se connecter depuis VS Code ou Python :** `localhost`, port `5432` (ou la valeur de
`POSTGRES_PORT` dans `.env`), utilisateur, mot de passe et base indiqués dans `.env`.

---

## Garder son poste à jour

```bash
sudo apt update && sudo apt upgrade -y    # Ubuntu
uv self update                            # uv
cd ~/liora/TripMind && git switch main && git pull && uv sync   # projet
```

Docker Desktop se met à jour depuis son icône sous Windows.
