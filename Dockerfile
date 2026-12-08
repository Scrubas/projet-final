# Image du site web de l'équipe Scrubas.
# Construction : docker build -t projet-final .
# Lancement    : docker run -d --name site -p 8081:80 projet-final

# Image officielle PHP 8.4 avec le serveur web Apache déjà configuré.
FROM php:8.4-apache

# Copie uniquement le contenu du dossier site/ dans la racine web d'Apache.
COPY site/ /var/www/html/

# Documente le port 80 sur lequel Apache écoute dans le conteneur.
EXPOSE 80
