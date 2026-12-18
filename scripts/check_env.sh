#!/usr/bin/env bash
# Vérifie que le poste est prêt pour travailler sur TripMind.
# Usage : bash scripts/check_env.sh   (depuis la racine du projet)
# Le script ne modifie rien : il affiche seulement ce qui va et ce qui manque.

ok=0
ko=0

pass() { echo "  [OK]   $1"; ok=$((ok + 1)); }
fail() { echo "  [KO]   $1"; echo "         -> $2"; ko=$((ko + 1)); }
warn() { echo "  [!]    $1"; echo "         -> $2"; }

echo "== Système =="
if grep -qi microsoft /proc/version 2>/dev/null; then
  pass "WSL détecté ($(. /etc/os-release && echo "$PRETTY_NAME"))"
else
  pass "Linux natif ($(. /etc/os-release && echo "$PRETTY_NAME"))"
fi

case "$PWD" in
  /mnt/*) warn "Projet situé sur le disque Windows ($PWD)" \
               "Le déplacer dans le système Linux, par exemple ~/liora/TripMind (beaucoup plus rapide)." ;;
  *) pass "Projet dans le système de fichiers Linux" ;;
esac

echo "== Git =="
if command -v git >/dev/null; then
  pass "git $(git --version | awk '{print $3}')"
  email=$(git config user.email)
  if [ -n "$email" ]; then
    pass "Email Git utilisé dans ce dossier : $email"
  else
    fail "Aucun email Git configuré" "git config --global user.email \"ton-email@exemple.com\""
  fi
else
  fail "git absent" "sudo apt install -y git"
fi

remote=$(git remote get-url origin 2>/dev/null)
host=$(echo "$remote" | sed -n 's/^git@\([^:]*\):.*/\1/p')
if [ -n "$host" ]; then
  if ssh -T -o BatchMode=yes -o ConnectTimeout=10 "git@$host" 2>&1 | grep -q "successfully authenticated"; then
    pass "Connexion SSH à GitHub ($host)"
  else
    fail "Connexion SSH à GitHub refusée ($host)" "Voir SETUP.md, étape 4 (clé SSH) et étape 5 (invitation à l'organisation)."
  fi
else
  warn "Remote non SSH ou absent ($remote)" "Cloner avec une adresse git@... (voir SETUP.md)."
fi

echo "== Docker =="
if docker --version >/dev/null 2>&1; then
  pass "docker $(docker --version | awk '{print $3}' | tr -d ,)"
  if docker info >/dev/null 2>&1; then
    pass "Docker fonctionne sans sudo"
  else
    fail "Docker installé mais ne répond pas (ou demande sudo)" \
         "Lancer Docker Desktop sous Windows, puis rouvrir le terminal (voir SETUP.md, étape 6)."
  fi
  if docker compose version >/dev/null 2>&1; then
    pass "docker compose $(docker compose version --short)"
  else
    fail "Plugin docker compose absent" "Mettre à jour Docker Desktop (Compose y est inclus)."
  fi
else
  fail "Docker absent ou non relié à Ubuntu" "Voir SETUP.md, étape 6 (Docker Desktop : activer l'intégration WSL)."
fi

echo "== Python =="
if command -v uv >/dev/null; then
  pass "uv $(uv --version | awk '{print $2}')"
  if [ -f .python-version ]; then
    wanted=$(cat .python-version)
    if uv python find "$wanted" >/dev/null 2>&1; then
      pass "Python $wanted disponible pour uv"
    else
      fail "Python $wanted non installé" "uv python install $wanted"
    fi
  fi
else
  fail "uv absent" "curl -LsSf https://astral.sh/uv/install.sh | sh  puis rouvrir le terminal"
fi

echo "== Outils =="
if command -v make >/dev/null; then pass "make"; else fail "make absent" "sudo apt install -y make"; fi
if command -v code >/dev/null; then
  pass "VS Code accessible avec la commande code"
else
  warn "Commande code introuvable" "Installer VS Code sous Windows + extension WSL, puis rouvrir le terminal."
fi

echo
echo "Résultat : $ok OK, $ko à corriger."
[ "$ko" -eq 0 ]
