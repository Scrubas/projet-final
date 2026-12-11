#!/bin/bash

# Script d'analyse des statistiques de fréquentation du site Scrubas.

# Affiche un message d'erreur et arrête le script avec le code 1.
erreur() {
    echo "Erreur : $1" >&2
    exit 1
}

# Refuse les arguments supplémentaires.
if [ "$#" -gt 1 ]; then
    erreur "Utilisation : $0 [nom_du_conteneur]"
fi

# Utilise le conteneur fourni ou site par défaut.
conteneur="${1:-site}"

# Définit un ordre stable pour départager les égalités.
export LC_ALL=C

# Vérifie la présence des commandes nécessaires.
for commande in docker grep cut sort uniq head; do
    command -v "$commande" >/dev/null 2>&1 \
        || erreur "La commande $commande n'est pas installée."
done

# Vérifie que le moteur Docker est accessible.
docker info >/dev/null 2>&1 \
    || erreur "Docker n'est pas accessible."

# Vérifie que le conteneur existe.
docker container inspect -- "$conteneur" >/dev/null 2>&1 \
    || erreur "Le conteneur '$conteneur' n'existe pas."

# Récupère les journaux du conteneur.
if ! journaux=$(docker logs -- "$conteneur" 2>/dev/null); then
    erreur "Impossible de lire les journaux Docker."
fi

# Filtre uniquement les véritables lignes de requêtes HTTP Apache.
requetes=$(printf '%s\n' "$journaux" | grep -E '^[^[:space:]]+ - - \[[^]]+\] "[A-Z]+ [^"]+ HTTP/[0-9.]+" [0-9]{3}([[:space:]]|$)' || true)

# Refuse de continuer si aucune requête HTTP n'a été trouvée.
if [ -z "$requetes" ]; then
    erreur "Aucune requête HTTP trouvée dans les journaux."
fi

# Compte les requêtes HTTP valides.
total_requetes=$(printf '%s\n' "$requetes" | grep -c '^')

# Extrait le champ 9 et compte uniquement les statuts HTTP 404.
erreurs_404=$(printf '%s\n' "$requetes" | cut -d' ' -f9 | grep -c '^404$' || true)

# Extrait le champ 1 et compte les requêtes par adresse IP.
ligne_ip=$(printf '%s\n' "$requetes" | cut -d' ' -f1 | sort | uniq -c | sort -rn | head -n 1)

# Extrait l'adresse IP la plus active.
ip_active=$(printf '%s\n' "$ligne_ip" | {
    read -r _ valeur
    printf '%s' "$valeur"
})

# Extrait le champ 7 et compte les requêtes par page.
ligne_page=$(printf '%s\n' "$requetes" | cut -d' ' -f7 | sort | uniq -c | sort -rn | head -n 1)

# Extrait la page la plus demandée.
page_active=$(printf '%s\n' "$ligne_page" | {
    read -r _ valeur
    printf '%s' "$valeur"
})

# Affiche le nombre total de requêtes.
printf 'Requêtes : %s\n' "$total_requetes"

# Affiche le nombre d'erreurs HTTP 404.
printf 'Erreurs 404 : %s\n' "$erreurs_404"

# Affiche l'adresse IP la plus active.
printf 'IP la plus active : %s\n' "$ip_active"

# Affiche la page la plus demandée.
printf 'Page la plus demandée : %s\n' "$page_active"
