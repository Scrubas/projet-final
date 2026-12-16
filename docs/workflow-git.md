# Workflow Git de l'équipe Scrubas

Ce document présente les règles de travail collaboratif
utilisées par l'équipe pour développer et maintenir le projet.

## 1. Organisation des tâches

Chaque travail est associé à une issue GitHub.
L'issue est assignée au membre responsable de sa réalisation.

Une issue doit préciser :
- le contexte et l'objectif de la tâche ;
- les actions à réaliser ;
- les critères d'acceptation ;
- le responsable ;
- le relecteur.

Le responsable réalise les modifications et le relecteur
vérifie leur conformité avant la fusion.

## 2. Création d'une branche

Les développements ne sont jamais réalisés directement
sur la branche principale `main`.

Avant de commencer une nouvelle tâche :

```bash
git switch main
git pull --ff-only origin main
git status --short --branch
```

La branche de travail est créée à partir de `main` :

```bash
git switch -c type/numero-description
```

La convention de nommage utilisée est :

```text
type/numero-description
```

Exemples :

- `feat/11-commande-deployer`
- `feat/8-script-stats`
- `docs/9-readme`
- `docs/12-conflit-readme`

## 3. Réalisation des modifications

Chaque tâche est développée sur sa propre branche.

Les modifications doivent être :
- cohérentes avec l'objectif de l'issue ;
- limitées au périmètre prévu ;
- lisibles et correctement organisées ;
- accompagnées de documentation lorsque nécessaire.

Les commits doivent représenter des étapes de travail
distinctes et utiliser des messages explicites.

Les messages suivent la convention `type: description`.

Les types utilisés dans le projet sont :

- `feat` : nouvelle fonctionnalité ;
- `fix` : correction ;
- `docs` : documentation ;
- `chore` : configuration ou maintenance ;
- `refactor` : réorganisation du code ;
- `test` : ajout ou modification de tests ;
- `ci` : intégration continue.

Exemple :

```bash
git status --short
git diff --check
git diff
git add fichier
git diff --cached
git commit -m "docs: décrit le workflow Git"
```

Pour chaque tâche, un minimum de trois
commits significatifs est demandé par branche.

## 4. Publication de la branche

La branche est publiée sur GitHub :

```bash
git push -u origin nom-de-branche
```

Les modifications sont ensuite proposées dans une
Pull Request à destination de `main`.

La Pull Request doit :
- utiliser le modèle du dépôt ;
- expliquer les modifications réalisées ;
- indiquer les tests effectués ;
- référencer l'issue avec `Closes #numero` ;
- désigner un relecteur.

## 5. Revue de code

Chaque Pull Request doit faire l'objet d'une revue
par un autre membre de l'équipe.

Le circuit de revue prévu par le modèle de Pull Request
du projet est obligatoire.

Le déroulement est le suivant :

1. Le relecteur examine les fichiers modifiés.
2. Il vérifie les critères d'acceptation.
3. Il publie un commentaire directement sur une ligne
   des fichiers modifiés.
4. Il soumet une demande de modification avec
   `Request changes`.
5. L'auteur réalise la correction sur la même branche
   et publie un nouveau commit.
6. Le relecteur examine ce commit et vérifie la correction
   ainsi que l'absence de régression.
7. Le relecteur résout les conversations traitées.
8. Il soumet une revue `Approve` lorsque tout est conforme.

Les remarques doivent correspondre à de véritables
améliorations ou anomalies. Aucune correction artificielle
ne doit être inventée pour satisfaire la procédure.

Les conversations doivent être résolues avant la fusion.

Le Ruleset Protect main active la règle
`dismiss_stale_reviews_on_push`.

Lorsqu'un nouveau commit publié modifie les changements
déjà examinés, GitHub annule automatiquement les
approbations devenues obsolètes.

Un changement de base introduisant de nouvelles
modifications entraîne également une nouvelle validation.

Une nouvelle approbation est obligatoire lorsque
l'approbation précédente a été annulée.

Par conséquent, après chaque publication de modifications,
l'équipe vérifie de nouveau le statut des approbations.

## 6. Protection de la branche main

La branche `main` est protégée par un Ruleset GitHub.

Les règles principales sont :

- Pull Request obligatoire ;
- au moins une approbation ;
- conversations de revue résolues ;
- vérifications obligatoires réussies ;
- branche à jour avec `main` ;
- fusion exclusivement avec Squash and merge ;
- historique linéaire ;
- interdiction du force push ;
- aucun contournement des règles de protection.

Le workflow GitHub Actions exécute notamment le check
`build`, qui vérifie la construction de l'image Docker.

Le check `build` vérifie la construction de l'image
Docker avec la commande :

```bash
docker build -t projet-final .
```

Il ne démarre pas de conteneur et ne réalise pas
de requête HTTP avec `curl`.

Il n'exécute pas non plus `deploy.sh` ni `stats.sh`.

Un build réussi ne remplace donc pas les tests
fonctionnels des scripts et du site web.

## 7. Mise à jour d'une branche de travail

Lorsqu'une branche doit intégrer les dernières
modifications de `main`, récupérer les informations
du dépôt distant :

```bash
git fetch origin
```

Puis intégrer `main` dans la branche de travail :

```bash
git switch nom-de-branche
git merge origin/main
```

Après cette opération, vérifier les modifications :

```bash
git status --short --branch
git log --oneline --graph -8
git diff --check
```

Publier ensuite la branche :

```bash
git push origin nom-de-branche
```

Après la publication de la branche mise à jour,
les vérifications obligatoires doivent réussir sur
la nouvelle version de la Pull Request.

Le statut des approbations doit également être vérifié.

Si les modifications publiées ou le changement de base
ont rendu l'approbation obsolète, une nouvelle
approbation indépendante est obligatoire avant la fusion.

## 8. Fusion d'une Pull Request

Une Pull Request peut être fusionnée lorsque :

- les modifications ont été approuvées ;
- toutes les conversations sont résolues ;
- les vérifications obligatoires sont réussies ;
- la branche respecte les règles de protection.

La méthode utilisée est exclusivement
**Squash and merge**.

Cette méthode regroupe les modifications de la
Pull Request dans un seul commit sur `main`.

Les branches de travail sont ensuite supprimées
automatiquement après leur fusion, selon la
configuration du dépôt.

## 9. Bonnes pratiques

L'équipe applique les règles suivantes :

- ne jamais développer directement sur `main` ;
- ne jamais utiliser de force push ;
- ne jamais contourner les revues obligatoires ;
- conserver des commits explicites ;
- vérifier les changements avant chaque commit ;
- tester les fonctionnalités avant de demander une revue ;
- ne pas fusionner une Pull Request sans approbation ;
- conserver les preuves des vérifications et du conflit résolu.

## 10. Exercice de résolution de conflit

L'issue #12 met en pratique ce workflow à travers
deux Pull Requests modifiant volontairement la même
ligne du README.

La première Pull Request doit être fusionnée avant
la seconde.

Le conflit est ensuite constaté et résolu localement
en intégrant `main` dans la seconde branche.

La résolution détaillée, les commandes exécutées
et les preuves de cet exercice sont présentées dans :

`docs/conflit-git.md`
