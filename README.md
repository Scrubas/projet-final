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
