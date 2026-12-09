
#!/bin/bash

# Script d'analyse des statistiques de fréquentation du site Scrubas.

# Affiche un message d'erreur et arrête le script avec le code 1.
erreur() {
    echo "Erreur : $1" >&2
    exit 1
}

# Utilise le conteneur site pour cette première version.
conteneur="site"

# Vérifie que Docker est installé.
command -v docker >/dev/null 2>&1 \
    || erreur "Docker n'est pas installé."

# Vérifie que le moteur Docker est accessible.
docker info >/dev/null 2>&1 \
    || erreur "Docker n'est pas accessible."

# Vérifie que le conteneur existe.
docker container inspect "$conteneur" >/dev/null 2>&1 \
    || erreur "Le conteneur '$conteneur' n'existe pas."

# Récupère les journaux du conteneur.
if ! journaux=$(docker logs "$conteneur" 2>/dev/null); then
    erreur "Impossible de lire les journaux Docker."
fi

# Conserve uniquement les véritables lignes de requêtes HTTP Apache.
requetes=$(printf '%s\n' "$journaux" | grep -E '^[^[:space:]]+ - - \[[^]]+\] "[A-Z]+ [^"]+ HTTP/[0-9.]+" [0-9]{3}([[:space:]]|$)' || true)

# Refuse de continuer si aucune requête HTTP n'a été trouvée.
if [ -z "$requetes" ]; then
    erreur "Aucune requête HTTP trouvée dans les journaux."
fi

# Compte les requêtes HTTP valides.
total_requetes=$(printf '%s\n' "$requetes" | grep -c '^')

# Affiche le nombre total de requêtes.
printf 'Requêtes : %s\n' "$total_requetes"
