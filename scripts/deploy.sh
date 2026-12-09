#!/bin/bash

# Script de déploiement du site web Scrubas.

# Affiche un message d'erreur et arrête le script.
erreur() {
    echo "Erreur : $1" >&2
    exit 1
}

# Se place automatiquement à la racine du dépôt.
cd "$(dirname "${BASH_SOURCE[0]}")/.." \
    || erreur "Impossible d'accéder au dépôt."

# Vérifie que Git est installé.
command -v git >/dev/null 2>&1 \
    || erreur "Git n'est pas installé."

# Vérifie que Docker est installé.
command -v docker >/dev/null 2>&1 \
    || erreur "Docker n'est pas installé."

# Vérifie que curl est installé.
command -v curl >/dev/null 2>&1 \
    || erreur "curl n'est pas installé."

# Vérifie que le moteur Docker est accessible.
docker info >/dev/null 2>&1 \
    || erreur "Docker n'est pas accessible."
# Vérifie que le dossier correspond à un dépôt Git.
git rev-parse --is-inside-work-tree >/dev/null 2>&1 \
    || erreur "Ce dossier n'est pas un dépôt Git."

# Récupère le nom de la branche active.
branche=$(git branch --show-current) \
    || erreur "Impossible d'identifier la branche active."

# Vérifie que le déploiement est effectué depuis main.
if [ "$branche" != "main" ]; then
    erreur "Le déploiement doit être effectué depuis la branche main."
fi

# Récupère l'état des fichiers du dépôt.
etat=$(git status --porcelain) \
    || erreur "Impossible de vérifier l'état du dépôt."

# Refuse le déploiement si des modifications locales existent.
if [ -n "$etat" ]; then
    erreur "Le dépôt contient des modifications locales."
fi

# Informe l'utilisateur de la mise à jour du dépôt.
echo "Mise à jour du dépôt Git..."

# Récupère les dernières modifications de main.
git pull --ff-only origin main \
    || erreur "Impossible de mettre à jour le dépôt."
# Vérifie que main ne contient aucun commit local non publié.
avance=$(git rev-list --count origin/main..HEAD) \
    || erreur "Impossible de comparer les versions du dépôt."

if [ "$avance" != "0" ]; then
    erreur "La branche main contient des commits locaux non publiés."
fi

# Informe l'utilisateur de la construction de l'image.
echo "Construction de l'image Docker..."

# Construit l'image Docker du projet.
docker build -t projet-final . \
    || erreur "La construction de l'image Docker a échoué."

# Recherche un conteneur nommé exactement site.
conteneur=$(docker ps -a --filter 'name=^/site$' --format '{{.Names}}') \
    || erreur "Impossible de vérifier les conteneurs Docker."

# Vérifie si un ancien conteneur existe.
if [ "$conteneur" = "site" ]; then

    # Informe l'utilisateur du remplacement du conteneur.
    echo "Suppression de l'ancien conteneur..."

    # Arrête et supprime uniquement le conteneur site.
    docker rm -f site \
        || erreur "Impossible de supprimer l'ancien conteneur."
fi

# Informe l'utilisateur du démarrage du nouveau conteneur.
echo "Démarrage du nouveau conteneur..."

# Démarre le site sur le port 8081.
docker run -d --name site -p 8081:80 projet-final \
    || erreur "Impossible de démarrer le nouveau conteneur."
# Informe l'utilisateur de la vérification du site.
echo "Vérification du fonctionnement du site..."

# Initialise le nombre de tentatives de connexion.
tentative=1

# Définit le nombre maximal de tentatives.
max_tentatives=10

# Vérifie la disponibilité du site avec plusieurs tentatives.
while [ "$tentative" -le "$max_tentatives" ]; do


    # Récupère le code HTTP final en suivant les redirections.
    code_http=$(curl --location --silent --show-error \
        --output /dev/null \
        --write-out '%{http_code}' \
        --max-time 3 \
        --max-redirs 10 \
        http://localhost:8081/) || code_http="000"

    # Vérifie que le code HTTP final est exactement 200.
    if [ "$code_http" = "200" ]; then

        # Affiche le message de réussite du déploiement.
        echo "Déploiement réussi"

        # Termine le script avec un code de succès.
        exit 0
    fi

    # Attend avant une nouvelle tentative, sauf à la dernière.
    if [ "$tentative" -lt "$max_tentatives" ]; then

        # Affiche le numéro de la tentative échouée.
        echo "Tentative $tentative/$max_tentatives échouée."

        # Attend deux secondes avant de réessayer.
        sleep 2
    fi

    # Incrémente le compteur de tentatives.
    tentative=$((tentative + 1))
done

# Signale l'échec si le site reste inaccessible.
erreur "Le site ne répond pas sur le port 8081."
