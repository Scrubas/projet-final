# Scrubas - Documentation du projet final

## Présentation

Le projet final de l'équipe Scrubas consiste à publier un site web
statique en suivant un circuit de travail complet :

- chaque tâche est suivie dans une issue GitHub ;
- chaque développement est réalisé sur une branche dédiée ;
- chaque modification est relue dans une Pull Request ;
- le site est conteneurisé avec Docker ;
- le déploiement sur un serveur Linux est automatisé par un script Bash.

Le site est volontairement simple : c'est la chaîne de collaboration,
de construction et de déploiement qui fait l'objet du projet.

Ce document permet à n'importe quel membre de l'équipe d'installer,
de déployer et d'utiliser le projet sur un nouveau serveur Linux.

## Membres de l'équipe

| Membre | Rôle principal |
|---|---|
| [@hugofds78](https://github.com/hugofds78) | Organisation GitHub, script de déploiement, commande `deployer` |
| [@MeteoreStars](https://github.com/MeteoreStars) | Site web, conflit de fusion Git |
| [@sekiedo](https://github.com/sekiedo) | Dockerfile, intégration continue |
| [@nsemkoub-blip](https://github.com/nsemkoub-blip) | Script de statistiques |
| [@kobeissiy-cyber](https://github.com/kobeissiy-cyber) | Documentation, tests et validation |

Le détail des contributions est présenté dans la section
[Contributions](#contributions).

## Technologies utilisées

- **GitHub** : hébergement du dépôt, issues, Pull Requests,
  revues de code, Ruleset de protection de `main` et GitHub Actions.
- **Linux** : système du serveur de déploiement (Ubuntu ou Ubuntu sous WSL).
- **Bash** : scripts de déploiement et de statistiques.
- **Docker** : image basée sur `php:8.4-apache`, qui sert le contenu
  du dossier `site/` avec Apache.
- **HTML et CSS** : site web statique.

## Arborescence du dépôt

```text
projet-final/
├── .github/
│   ├── ISSUE_TEMPLATE/          Modèles d'issues
│   ├── PULL_REQUEST_TEMPLATE.md Modèle de Pull Request
│   └── workflows/
│       └── docker.yml           Vérification du build Docker sur chaque PR
├── docs/
│   ├── deployer.md              Documentation de la commande deployer
│   └── screenshots/             Captures de validation
├── scripts/
│   ├── deploy.sh                Déploiement du site
│   ├── stats.sh                 Statistiques de fréquentation
│   ├── deployer                 Commande globale de déploiement
│   └── install-deployer.sh      Installation de la commande deployer
├── site/
│   ├── assets/logo.svg
│   ├── index.html
│   └── style.css
├── .dockerignore                Fichiers exclus de l'image
├── Dockerfile                   Construction de l'image du site
└── README.md
```

## Prérequis

Sur le serveur Linux (Ubuntu ou Ubuntu sous WSL) :

- Bash et les commandes GNU Coreutils ;
- Git ;
- Docker Engine, avec un moteur Docker démarré ;
- curl ;
- un accès à Internet pour cloner le dépôt et télécharger
  l'image `php:8.4-apache` ;
- le port 8081 libre sur le serveur.

Vérifier les outils installés :

```bash
git --version
docker --version
curl --version
```

Vérifier que l'utilisateur courant peut utiliser Docker sans sudo :

```bash
docker info
```

Si la commande échoue avec une erreur de permission, ajouter
l'utilisateur au groupe `docker`, puis fermer et rouvrir la session :

```bash
sudo usermod -aG docker "$USER"
```

## Installation sur un serveur neuf

### 1. Cloner le dépôt

Le projet est installé dans le dossier `~/serveur/projet-final` :

```bash
mkdir -p ~/serveur
git clone https://github.com/Scrubas/projet-final.git ~/serveur/projet-final
cd ~/serveur/projet-final
```

Vérifier que la branche active est `main` et que le dépôt est propre :

```bash
git branch --show-current
git status
```

### 2. Configurer le domaine local scrubas.test

Le site est accessible avec le nom de domaine local `scrubas.test`.
Ajouter ce nom dans le fichier `/etc/hosts` du serveur :

```bash
echo "127.0.0.1 scrubas.test" | sudo tee -a /etc/hosts
```

Vérifier la résolution du nom :

```bash
getent hosts scrubas.test
```

Résultat attendu :

```text
127.0.0.1       scrubas.test
```

Cette commande n'ajoute la ligne qu'une fois : ne pas la relancer
si `scrubas.test` est déjà présent dans `/etc/hosts`.

## Docker

### Image du site

Le `Dockerfile` construit l'image `projet-final` :

- image de base `php:8.4-apache` ;
- déclaration du nom de serveur Apache pour éviter l'avertissement
  AH00558 dans les journaux ;
- vérification de la configuration Apache pendant la construction ;
- copie du dossier `site/` dans `/var/www/html/` ;
- exposition du port 80 du conteneur.

Le fichier `.dockerignore` exclut du contexte de construction
tout ce qui n'est pas utile à l'image : historique Git,
configuration GitHub, documentation, scripts et fichiers d'éditeur.

### Construction et lancement manuels

Ces commandes sont utiles pour comprendre ce que fait le script
de déploiement. En temps normal, utiliser `./scripts/deploy.sh`.

```bash
docker build -t projet-final .
docker run -d --name site -p 8081:80 projet-final
```

Le port 8081 du serveur est relié au port 80 du conteneur `site`.

## Déploiement

### Premier déploiement

Depuis la racine du dépôt, sur la branche `main` :

```bash
./scripts/deploy.sh
```

Résultat attendu en fin d'exécution :

```text
Déploiement réussi
```

Le site est alors accessible sur :

```text
http://scrubas.test:8081
```

### Mise à jour du site

Pour publier les dernières modifications fusionnées dans `main`,
relancer simplement le même script :

```bash
./scripts/deploy.sh
```

### Fonctionnement de deploy.sh

Le script `scripts/deploy.sh` réalise les étapes suivantes :

1. Il se place automatiquement à la racine du dépôt,
   quel que soit le répertoire courant.
2. Il vérifie la présence de Git, Docker et curl,
   puis l'accès au moteur Docker.
3. Il refuse le déploiement si la branche active n'est pas `main`.
4. Il refuse le déploiement si le dépôt contient des modifications locales.
5. Il récupère les dernières modifications avec
   `git pull --ff-only origin main`.
6. Il refuse le déploiement si `main` contient des commits locaux
   non publiés.
7. Il reconstruit l'image Docker `projet-final`.
8. Il arrête et supprime l'ancien conteneur `site`, s'il existe.
9. Il démarre un nouveau conteneur `site` sur le port 8081.
10. Il vérifie jusqu'à dix fois, toutes les deux secondes,
    que le site répond avec le code HTTP 200.

En cas de succès, il affiche `Déploiement réussi` et retourne le code 0.
En cas d'échec, il affiche un message commençant par `Erreur :`
et retourne le code 1.

```bash
./scripts/deploy.sh
echo "Code de retour : $?"
```
