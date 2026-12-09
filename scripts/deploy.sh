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
