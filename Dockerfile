# Image du site web de l'équipe Scrubas.
# Construction : docker build -t projet-final .
# Lancement    : docker run -d --name site -p 8081:80 projet-final

# Image officielle PHP 8.4 avec le serveur web Apache déjà configuré.
FROM php:8.4-apache

# Déclare le nom du serveur pour supprimer l'avertissement Apache AH00558
# au démarrage du conteneur (journaux plus lisibles pour stats.sh),
# puis vérifie la syntaxe de la configuration Apache dès la construction.
RUN echo "ServerName localhost" > /etc/apache2/conf-available/servername.conf \
    && a2enconf servername \
    && apache2ctl configtest

# Copie uniquement le contenu du dossier site/ dans la racine web d'Apache.
COPY site-inexistant/ /var/www/html/

# Documente le port 80 sur lequel Apache écoute dans le conteneur.
EXPOSE 80
