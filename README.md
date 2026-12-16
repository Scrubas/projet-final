# Scrubas - Projet final : site web, Docker et déploiement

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
| [@hugofds78](https://github.com/hugofds78) | Organisation GitHub, script de déploiement, commande `deployer`, conflit de fusion Git |
| [@MeteoreStars](https://github.com/MeteoreStars) | Site web |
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
│   ├── conflit-git.md           Résolution du conflit Git
│   ├── deployer.md              Documentation de la commande deployer
│   ├── screenshots/             Captures et preuves de validation
│   ├── validation.md            Rapport de validation finale
│   └── workflow-git.md          Workflow Git de l'équipe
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

### Documentation complémentaire

- [Workflow Git](docs/workflow-git.md)
- [Résolution du conflit Git](docs/conflit-git.md)
- [Commande deployer](docs/deployer.md)
- [Rapport de validation finale](docs/validation.md)

## Prérequis

Sur le serveur Linux (Ubuntu ou Ubuntu sous WSL) :

- Bash et les commandes GNU Coreutils ;
- Git ;
- Docker Engine, avec un moteur Docker démarré ;
- curl ;
- un accès à Internet pour cloner le dépôt et télécharger
  l'image `php:8.4-apache` ;
- le port 8081 libre sur le serveur.

### Installation des outils sur Ubuntu

Sur un serveur Ubuntu neuf, installer les outils manquants :

```bash
sudo apt-get update
sudo apt-get install -y git curl
```

Si Docker n'est pas encore installé :

```bash
sudo apt-get install -y docker.io
```

Le paquet Ubuntu `docker.io` a été utilisé lors de la validation
sur la machine virtuelle Ubuntu 24.04 LTS.

Si un moteur Docker fonctionnel est déjà disponible, notamment sous WSL,
il n'est pas nécessaire de le réinstaller.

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

Attention : l'appartenance au groupe `docker` confère des privilèges
équivalents à ceux de root. Réserver cet accès aux utilisateurs autorisés.

Documentation officielle :
https://docs.docker.com/engine/install/linux-postinstall/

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
grep -q "scrubas.test" /etc/hosts || echo "127.0.0.1 scrubas.test" | sudo tee -a /etc/hosts
```

Vérifier la résolution du nom :

```bash
getent hosts scrubas.test
```

Résultat attendu :

```text
127.0.0.1       scrubas.test
```

La ligne n'est ajoutée que si `scrubas.test` est absent de `/etc/hosts` :
la commande peut être relancée sans créer de doublon.

Sous WSL, selon sa configuration (option `generateHosts` du fichier
`/etc/wsl.conf`), le fichier `/etc/hosts` peut être régénéré
automatiquement au démarrage de la distribution. Si `getent hosts scrubas.test`
ne renvoie plus rien, il suffit de relancer la commande de configuration
ci-dessus.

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

Juste après le démarrage du conteneur, Apache peut ne pas encore répondre.
Lors des tests, les messages suivants ont été observés :

```text
curl: (56) Recv failure: Connection reset by peer
Tentative 1/10 échouée.
```

Le script réessaie automatiquement. Ces messages peuvent correspondre
à un délai de démarrage temporaire et ne signifient pas nécessairement
que le déploiement a échoué.

En cas de succès, il affiche `Déploiement réussi` et retourne le code 0.
En cas d'échec, il affiche un message commençant par `Erreur :`
et retourne le code 1.

```bash
./scripts/deploy.sh
echo "Code de retour : $?"
```

## Statistiques de fréquentation

### Utilisation de stats.sh

Le script `scripts/stats.sh` analyse les journaux Apache
du conteneur `site` :

```bash
./scripts/stats.sh
```

Il accepte un argument facultatif : le nom d'un autre conteneur.

```bash
./scripts/stats.sh nom_du_conteneur
```

Résultat obtenu lors du test réel sur le serveur, après le déploiement,
cinq requêtes vers la page d'accueil (dont la vérification faite par
`deploy.sh`) et une requête vers une page inexistante :

```text
Requêtes : 6
Erreurs 404 : 1
IP la plus active : 172.17.0.1
Page la plus demandée : /
```

### Fonctionnement de stats.sh

1. Il refuse plus d'un argument et utilise `site` par défaut.
2. Il vérifie la présence des commandes nécessaires
   (`docker`, `grep`, `cut`, `sort`, `uniq`, `head`)
   et l'accès au moteur Docker.
3. Il vérifie que le conteneur existe.
4. Il récupère les journaux avec `docker logs`.
5. Il ne conserve que les véritables lignes de requêtes HTTP Apache.
6. Il calcule les quatre indicateurs :
   - nombre total de requêtes ;
   - nombre d'erreurs 404 ;
   - adresse IP la plus active ;
   - page la plus demandée.

En cas d'égalité, l'ordre de tri est rendu stable avec `LC_ALL=C`.
En cas d'erreur, le script affiche un message commençant par
`Erreur :` et retourne le code 1.

Les statistiques ne portent que sur le conteneur en cours :
un redéploiement crée un nouveau conteneur, dont les journaux
repartent de zéro.

## Droits d'exécution des scripts

Les scripts sont enregistrés comme exécutables dans Git :
ils peuvent être lancés directement après un `git clone`.

Vérifier les droits enregistrés dans Git :

```bash
git ls-files -s scripts/
```

Le mode attendu pour chaque script est `100755`.

Vérifier les droits sur le serveur :

```bash
ls -l scripts/
```

Si un script n'est pas exécutable, rétablir le droit localement :

```bash
chmod +x scripts/deploy.sh scripts/stats.sh scripts/deployer scripts/install-deployer.sh
```

Pour enregistrer ce droit dans Git, sur une branche de travail :

```bash
git update-index --chmod=+x scripts/nom_du_script
```

## Commandes de vérification

Vérifier l'image Docker construite :

```bash
docker image ls projet-final
```

Vérifier que le conteneur `site` est démarré et publie le port 8081 :

```bash
docker ps --filter name=site
```

Vérifier la réponse du site avec le nom de domaine local :

```bash
curl http://scrubas.test:8081
```

La commande doit afficher le code HTML de la page d'accueil.

Vérifier uniquement le code HTTP :

```bash
curl -s -o /dev/null -w '%{http_code}\n' http://scrubas.test:8081
```

Résultat attendu :

```text
200
```

Consulter les journaux Apache du conteneur :

```bash
docker logs site
```

## Captures de validation

Les captures suivantes ont été réalisées lors de tests réels
sur un serveur Ubuntu 24.04 LTS (machine virtuelle Multipass)
avec Docker 29.1.3.

### Exécution de deploy.sh

![Exécution réussie de ./scripts/deploy.sh](docs/screenshots/deploy.png)

### Réponse du site avec curl

![Résultat de curl http://scrubas.test:8081](docs/screenshots/curl-scrubas.png)

### Résultat de stats.sh

![Résultat de ./scripts/stats.sh](docs/screenshots/stats.png)

## Validation du projet

Le [rapport de validation finale](docs/validation.md) présente
les tests réalisés sur une machine virtuelle Ubuntu 24.04 LTS neuve.

Version fonctionnelle testée : `2df2fe6`.

| Résultat | Nombre |
|---|---:|
| Cas de test | 43 |
| PASS | 42 |
| Dont PASS avec réserve | 5 |
| FAIL | 0 |
| BLOCKED | 0 |
| NOT RUN | 1 |

Le cas non exécuté concerne une tentative de push direct sur main,
interdite par les règles du projet.

Les anomalies documentaires A1, A2, A3, A4, A6 et A7
ont ensuite été corrigées. L'historique concernant A5
a été conservé sans réécriture.

Le rapport original est conservé comme preuve des tests réalisés.
Les corrections documentaires ultérieures ne constituent pas
une nouvelle exécution des tests fonctionnels.

## Fonctionnalités bonus

### Commande globale deployer

La commande `deployer` permet de lancer le déploiement depuis
n'importe quel répertoire du serveur. Elle réutilise
`scripts/deploy.sh` sans dupliquer sa logique.

Installation depuis la racine du dépôt :

```bash
./scripts/install-deployer.sh
```

Utilisation :

```bash
deployer
```

Le dossier `~/.local/bin` doit appartenir au PATH.
L'installation, la configuration du PATH, la désinstallation et
les limites sont détaillées dans [docs/deployer.md](docs/deployer.md).

### Intégration continue avec GitHub Actions

Le workflow `.github/workflows/docker.yml` s'exécute sur chaque
Pull Request. Il construit l'image Docker avec la même commande
que sur le serveur :

```bash
docker build -t projet-final .
```

Le check `build` est obligatoire pour fusionner dans `main` :
une Pull Request dont l'image ne se construit pas ne peut pas
être fusionnée.

### Argument facultatif de stats.sh

Le script `stats.sh` peut analyser un autre conteneur que `site`
en passant son nom en argument (voir
[Statistiques de fréquentation](#statistiques-de-fréquentation)).

## Contributions

L'équipe suit un circuit commun :

1. une issue GitHub décrit chaque tâche, avec un responsable
   et un relecteur ;
2. le responsable travaille sur une branche nommée
   `type/numero-description` ;
3. il réalise au moins trois commits explicites ;
4. il ouvre une Pull Request avec le modèle du dépôt
   et la mention `Closes #numero` ;
5. le relecteur commente, demande des corrections, puis approuve ;
6. la Pull Request est fusionnée avec Squash and merge.

La branche `main` est protégée : Pull Request obligatoire,
une approbation, conversations résolues, check `build` réussi
et historique linéaire.

| Membre | Responsable de | Collaborateur de | Relecteur de |
|---|---|---|---|
| @hugofds78 | Modèles GitHub (#3), `deploy.sh` (#7), commande `deployer` (#11), conflit de fusion Git (#12), rendu final (#14) | — | Site web (#5), intégration continue (#10) |
| @MeteoreStars | Site web (#5) | — | Dockerfile (#6), conflit de fusion Git (#12), rendu final (#14) |
| @sekiedo | Dockerfile et `.dockerignore` (#6), GitHub Actions (#10) | — | Modèles GitHub (#3), Documentation (#9) |
| @nsemkoub-blip | `stats.sh` (#8) | — | `deploy.sh` (#7), tests et validation (#13) |
| @kobeissiy-cyber | Documentation (#9), tests et validation (#13) | Conflit de fusion Git (#12) | `stats.sh` (#8), commande `deployer` (#11) |
