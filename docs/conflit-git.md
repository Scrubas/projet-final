# Résolution d'un conflit Git

## 1. Objectif

L'objectif de l'issue #12 est de démontrer la maîtrise
de Git en provoquant puis en résolvant un véritable
conflit de fusion entre deux Pull Requests.

La résolution doit préserver les contributions des
deux branches et respecter les protections de main.

## 2. Organisation

- Dépôt : Scrubas/projet-final.
- Issue principale : #12.
- Issue associée : #9.
- Responsable de la branche B : hugofds78.
- Relecteur prévu : MeteoreStars.
- Collaborateur : kobeissiy-cyber.

## 3. Point de départ commun

Les deux branches sont créées depuis le même commit
de la branche main :

`c5e9d92f4a0fd291bc14047958e9a53ccdcb683d`

Ce commit correspond à l'intégration du script de
statistiques dans la Pull Request #21.

Le fichier README.md contient initialement :

```markdown
# Projet final - Scrubas
```

## 4. Branche A

La branche `docs/9-readme` est réalisée par
kobeissiy-cyber dans le cadre de l'issue #9.

Elle contient la documentation complète du projet.

Sa Pull Request est la suivante :

https://github.com/Scrubas/projet-final/pull/23

Le titre choisi est :

```markdown
# Scrubas - Documentation du projet final
```

Cette Pull Request doit être fusionnée en premier.

## 5. Branche B

La branche `docs/12-conflit-readme` est réalisée
par hugofds78 dans le cadre de l'issue #12.

Elle contient :

- une modification du titre du README ;
- la documentation du workflow Git ;
- la documentation de la résolution du conflit ;
- les preuves de la démonstration.

Le titre choisi est :

```markdown
# Scrubas - Projet final : site web, Docker et déploiement
```

La branche B ne modifie aucune autre ligne du README
avant la résolution du conflit.

## 6. Origine du conflit

Les deux branches modifient différemment la même
ligne du même fichier depuis un ancêtre commun.

Lorsque la Pull Request A sera fusionnée dans main,
la branche B contiendra une version concurrente
de cette ligne.

Git ne pourra pas déterminer automatiquement
quelle version du titre doit être conservée.

Une intervention manuelle sera donc nécessaire.

## 7. Ordre des opérations

Le scénario prévu est le suivant :

1. Créer les deux branches depuis le même commit.
2. Réaliser au moins trois commits significatifs
   sur chaque branche.
3. Ouvrir les deux Pull Requests.
4. Effectuer les revues indépendantes.
5. Corriger les modifications demandées.
6. Approuver et fusionner la Pull Request A.
7. Constater le conflit sur la Pull Request B.
8. Récupérer la dernière version de main.
9. Fusionner main dans la branche B.
10. Résoudre manuellement le conflit.
11. Créer et publier le commit de fusion.
12. Vérifier la disparition du conflit.
13. Obtenir une nouvelle approbation.
14. Fusionner la Pull Request B.

## 8. Récupération de main

Après la fusion effective de la Pull Request A,
récupérer les dernières modifications :

```bash
git switch main
git pull --ff-only origin main
git status --short --branch
```

Revenir ensuite sur la branche B :

```bash
git switch docs/12-conflit-readme
git status --short --branch
```

Le dépôt doit être propre avant la fusion.

## 9. Apparition du conflit

Fusionner main dans la branche de travail :

```bash
git merge main
```

En cas de conflit, examiner son état :

```bash
git status
git diff --name-only --diff-filter=U
git diff -- README.md
```

Le fichier README.md devrait être identifié
comme fichier en conflit.

## 10. Marqueurs de conflit

Git utilise les marqueurs suivants pour signaler
les différentes versions du contenu :

- sept signes inférieur : début de la version locale ;
- sept signes égal : séparation des versions ;
- sept signes supérieur : fin de la version entrante.

La version locale correspond à HEAD, tandis que
la version entrante correspond à main.

Ces marqueurs devront être supprimés pendant
la résolution manuelle.

## 11. Résolution manuelle

Ouvrir le fichier README.md :

```bash
nano README.md
```

La résolution doit :

- conserver l'intégralité de la documentation
  réalisée dans la branche A ;
- conserver le titre final convenu ;
- supprimer les marqueurs de conflit ;
- ne perdre aucune contribution utile.

Le titre final prévu est :

```markdown
# Scrubas - Projet final : site web, Docker et déploiement
```

## 12. Validation de la résolution

Rechercher les éventuels marqueurs restants :

```bash
grep -nE '^(<<<<<<<|=======|>>>>>>>)' README.md
```

Aucun marqueur de conflit ne doit être présent.

Comparer ensuite le README résolu avec celui de main :

```bash
git diff main -- README.md
```

Seul le titre doit être différent.

Lorsque toutes les vérifications sont réussies :

```bash
git add README.md
git diff --cached --check
git status
```

Créer le commit de fusion :

```bash
git commit -m "Merge branch 'main' into docs/12-conflit-readme"
```

## 13. Vérification du commit de fusion

Vérifier l'historique Git :

```bash
git log --oneline --graph -10
```

Afficher les parents du dernier commit :

```bash
git log -1 --format='%P'
```

Le commit de fusion doit posséder deux parents.

Vérifier que main est intégrée dans la branche :

```bash
git merge-base --is-ancestor main HEAD
echo "Code de retour : $?"
```

Le code attendu est 0.

Vérifier que le README conserve le contenu de main :

```bash
git diff main HEAD -- README.md
git diff --check main...HEAD
git status --short --branch
```

## 14. Publication et revue

Une fois la résolution vérifiée, publier la branche :

```bash
git push origin docs/12-conflit-readme
```

Sur GitHub, vérifier :

- la disparition du conflit ;
- la présence du commit de fusion ;
- le succès du check build ;
- la résolution des conversations ;
- la nouvelle approbation du relecteur.

La fusion définitive sera réalisée avec
Squash and merge.

## 15. Contraintes

Pendant toute la démonstration :

- aucun push direct sur main ;
- aucun force push ;
- aucun rebase ;
- aucune désactivation des protections GitHub ;
- aucune résolution dans l'éditeur web GitHub ;
- aucune suppression du travail d'un autre membre.

La résolution doit être effectuée localement
en fusionnant main dans la branche B.

## 16. Preuves à conserver

Les preuves suivantes seront collectées pendant
les véritables manipulations :

| Preuve | Contenu |
|---|---|
| 01 | Commit de départ commun aux deux branches |
| 02 | Pull Request A |
| 03 | Pull Request B |
| 04 | Fusion de la Pull Request A |
| 05 | Conflit constaté sur GitHub |
| 06 | Conflit constaté dans le terminal |
| 07 | Marqueurs de conflit dans README.md |
| 08 | Résolution et commit de fusion |
| 09 | Pull Request B sans conflit et build réussi |
| 10 | Approbation et fusion définitive |

Les captures seront conservées dans le dossier
de preuves de l'issue #12.

Les captures réalisées après la dernière
approbation seront conservées séparément pour
ne pas provoquer de nouveau push inutile.

## 17. Résultats de la démonstration

Statut : démonstration en préparation.

Cette section sera complétée après les
manipulations réelles.

| Élément | Résultat |
|---|---|
| Commit de départ commun | c5e9d92f4a0fd291bc14047958e9a53ccdcb683d |
| Pull Request A | #23 |
| Pull Request B | À compléter |
| Commit de fusion de A | À compléter |
| Conflit constaté | En attente |
| Commit de résolution | À compléter |
| Contenu préservé | À vérifier |
| Check build final | À vérifier |
| Approbation finale | En attente |
| Commit de fusion de B | À compléter |

Aucun résultat non exécuté ne doit être présenté
comme validé.

## 18. Conclusion

Cette démonstration permettra de vérifier la
capacité de l'équipe à gérer des modifications
concurrentes, à résoudre un conflit manuellement
et à préserver l'intégralité du travail réalisé.

La conclusion définitive sera rédigée après
la résolution et la fusion effective des deux
Pull Requests.
