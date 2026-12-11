
# Commande globale deployer

## Présentation

La commande `deployer` permet de déployer le site web Scrubas
depuis n'importe quel répertoire du serveur Linux.

Elle réutilise le script `scripts/deploy.sh` sans dupliquer
sa logique de déploiement.

Cette fonctionnalité correspond au bonus Linux du projet final.

## Prérequis

- Un environnement Linux ou Ubuntu sous WSL.
- Bash et les commandes GNU Coreutils.
- Git installé.
- Docker installé et accessible.
- curl installé.
- Le dépôt Scrubas cloné localement.
- La branche main à jour et sans modifications locales.

## Installation

Depuis la racine du dépôt, sur la branche main contenant
les scripts de la commande deployer, exécuter :

```bash
./scripts/install-deployer.sh
```

Le script installe un lien symbolique dans :

```text
~/.local/bin/deployer
```

Ce lien pointe vers le fichier `scripts/deployer` du dépôt.

L'installation ne nécessite pas sudo.

Le script refuse d'écraser un fichier ou un lien symbolique
existant qui ne correspond pas à la commande du projet.

Il peut être exécuté plusieurs fois sans créer de doublon.

## Configuration du PATH

Le dossier `~/.local/bin` doit appartenir au PATH.

Pour vérifier la disponibilité de la commande :

```bash
command -v deployer
```

Si le dossier est absent du PATH, ouvrir le fichier Bash :

```bash
nano ~/.bashrc
```

Ajouter la ligne suivante si elle n'est pas déjà présente :

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Enregistrer le fichier, puis recharger la configuration :

```bash
source ~/.bashrc
```

Vérifier de nouveau :

```bash
command -v deployer
```

Le script d'installation ne modifie pas automatiquement
le fichier .bashrc.

## Utilisation

Depuis le dossier personnel :

```bash
cd ~
deployer
```

Depuis un autre répertoire :

```bash
cd /tmp
deployer
```

La commande retrouve automatiquement le script de déploiement
dans le dépôt Git, indépendamment du répertoire courant.

Le script récupère les dernières modifications de main,
reconstruit l'image Docker, remplace le conteneur site
et vérifie la disponibilité HTTP du site.

Résultat attendu :

```text
Déploiement réussi
```

## Codes de retour

Pour vérifier le résultat de la commande :

```bash
deployer
echo "Code de retour : $?"
```

- 0 : déploiement réussi.
- 1 : erreur détectée par les scripts.

La commande utilise exec pour transmettre le code de retour
du script original sans le modifier.

## Protections conservées

La commande deployer conserve les protections de deploy.sh :

- Vérification des prérequis.
- Vérification de l'accès à Docker.
- Refus du déploiement depuis une branche autre que main.
- Refus des modifications locales.
- Refus des commits locaux non publiés.
- Gestion des erreurs Git et Docker.
- Vérification du code HTTP final après redirection.

Le déploiement n'est autorisé que lorsque le dépôt ciblé
respecte les conditions du script deploy.sh.

## Vérification après réouverture du terminal

Fermer puis rouvrir le terminal Ubuntu.

Vérifier que la commande reste accessible :

```bash
command -v deployer
```

Puis vérifier son fonctionnement :

```bash
deployer
```

## Architecture

```text
~/.local/bin/deployer
        |
        | Lien symbolique
        v
projet-final/scripts/deployer
        |
        | exec
        v
projet-final/scripts/deploy.sh
```

Le fichier install-deployer.sh configure uniquement
le lien symbolique et vérifie le PATH.

Le fichier deployer localise et exécute deploy.sh.

Le fichier deploy.sh contient toute la logique de déploiement.

## Vérification de la priorité dans le PATH

Plusieurs commandes peuvent porter le nom deployer.

L'installateur vérifie que le dossier d'installation
appartient au PATH et que la commande sélectionnée dans
son environnement Bash correspond au script du projet.

Après installation, vérifier également la commande
sélectionnée dans son terminal :

```bash
type -a deployer
command -v deployer
```

Si une autre commande est prioritaire, vérifier les
alias, les fonctions et l'ordre des dossiers du PATH.

Pour donner la priorité au dossier d'installation,
ajouter si nécessaire dans ~/.bashrc :

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Puis recharger la configuration et vider le cache
des commandes de Bash :

```bash
source ~/.bashrc
hash -r
type -a deployer
command -v deployer
```

Un alias ou une fonction peut rester prioritaire sur
les commandes du PATH. Vérifier son origine avant
toute modification.

Il est également possible d'utiliser directement
la commande installée :

```bash
"$HOME/.local/bin/deployer"
```

L'installateur ne modifie automatiquement ni le PATH,
ni le fichier ~/.bashrc, ni les autres commandes
existantes.

## Désinstallation

Les commandes suivantes doivent être exécutées depuis
la racine du dépôt projet-final.

Vérifier que le lien installé correspond bien à la
commande du projet :

```bash
ls -l "$HOME/.local/bin/deployer"

readlink -f "$HOME/.local/bin/deployer"
```

Supprimer uniquement le lien correspondant au projet,
après vérification de l'existence du script et de la
résolution des deux chemins :

```bash
# Définit le chemin du lien symbolique installé.
lien="$HOME/.local/bin/deployer"

# Résout la cible du lien symbolique.
cible=$(readlink -f -- "$lien") || cible=""

# Résout le chemin attendu de la commande du projet.
attendu=$(readlink -f -- scripts/deployer) || attendu=""

# Supprime uniquement un lien valide correspondant au projet.
if [ -L "$lien" ] &&
   [ -f scripts/deployer ] &&
   [ -n "$cible" ] &&
   [ -n "$attendu" ] &&
   [ "$cible" = "$attendu" ]; then
    rm -- "$lien"
else
    echo "Lien non reconnu : aucune suppression."
fi
```

Si le script du projet est absent, si un chemin ne peut
pas être résolu ou si le lien appartient à un autre outil,
aucune suppression n'est effectuée.

Cette opération ne supprime ni les scripts du dépôt,
ni les images Docker, ni les conteneurs.

## Limites

- La commande dépend de l'emplacement du dépôt Git.
- Si le dépôt est déplacé, le lien doit être supprimé
  après vérification, puis recréé depuis le nouvel emplacement.
- Si les scripts sont absents de la branche active,
  le lien peut devenir temporairement inutilisable.
- Le dossier d'installation doit être présent dans le PATH.
- Les limites du script deploy.sh restent applicables.

## Responsable

- Auteur : hugofds78.
- Relecteur : kobeissiy-cyber.
- Issue GitHub : #11.
