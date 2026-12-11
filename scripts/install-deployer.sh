#!/bin/bash

# Installe la commande globale deployer pour l'utilisateur courant.

# Affiche un message d'erreur et arrête l'installation.
erreur() {
    echo "Erreur : $1" >&2
    exit 1
}

# Localise le chemin réel du script d'installation.
chemin_installateur=$(readlink -f -- "${BASH_SOURCE[0]}") \
    || erreur "Impossible de localiser le script d'installation."

# Localise le dossier contenant les scripts du projet.
dossier_scripts=$(dirname "$chemin_installateur")

# Définit le chemin de la commande à installer.
source="$dossier_scripts/deployer"

# Définit le dossier d'installation de l'utilisateur.
destination="$HOME/.local/bin"

# Définit le chemin du futur lien symbolique.
lien="$destination/deployer"

# Vérifie que la commande source existe et est exécutable.
if [ ! -f "$source" ] || [ ! -x "$source" ]; then
    erreur "La commande deployer est absente ou non exécutable."
fi

# Crée le dossier d'installation s'il n'existe pas.
mkdir -p "$destination" \
    || erreur "Impossible de créer le dossier d'installation."

# Vérifie si la commande est déjà installée.
if [ -L "$lien" ] && [ "$(readlink -f -- "$lien")" = "$source" ]; then

    # Informe l'utilisateur que l'installation existe déjà.
    echo "La commande deployer est déjà installée."

# Refuse d'écraser un fichier ou un lien existant.
elif [ -e "$lien" ] || [ -L "$lien" ]; then
    erreur "Une autre commande deployer existe déjà dans $destination."

else

    # Crée le lien symbolique vers la commande du dépôt.
    ln -sT -- "$source" "$lien" \
        || erreur "Impossible de créer le lien symbolique."

    # Confirme la réussite de l'installation.
    echo "Installation de deployer réussie."
fi

# Vérifie si le dossier d'installation appartient au PATH.
case ":$PATH:" in
    *":$destination:"*)

        # Identifie la commande sélectionnée dans cet environnement Bash.
        commande_active=$(command -v deployer) || commande_active=""

        # Vérifie que la commande sélectionnée correspond au projet.
        if [ -n "$commande_active" ] &&
           [ -f "$commande_active" ] &&
           [ "$(readlink -f -- "$commande_active")" = "$source" ]; then

            echo "La commande deployer est accessible depuis le PATH."

        else

            # Signale un conflit de priorité sans modifier le PATH.
            echo "Attention : la commande deployer du projet n'est pas prioritaire."

            if [ -n "$commande_active" ]; then
                echo "Commande sélectionnée : $commande_active"
            fi

            echo 'Vérifiez les commandes avec type -a deployer.'
            echo 'Placez export PATH="$HOME/.local/bin:$PATH" dans ~/.bashrc si nécessaire.'
        fi
        ;;
    *)

        # Informe l'utilisateur que le dossier doit être ajouté au PATH.
        echo "Attention : $destination n'est pas dans le PATH."
        echo 'Ajoutez export PATH="$HOME/.local/bin:$PATH" à ~/.bashrc.'
        ;;
esac

# Affiche le chemin de la commande installée.
echo "Commande installée : $lien"

# Indique comment vérifier la commande dans le terminal utilisateur.
echo "Avant utilisation, vérifiez la commande avec : type -a deployer"

# Permet d'utiliser explicitement la commande du projet.
echo 'Pour utiliser directement la commande installée : "$HOME/.local/bin/deployer"'

# Termine l'installation avec un code de succès.
exit 0
