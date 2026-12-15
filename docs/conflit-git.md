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

Sa Pull Request est la suivante :

https://github.com/Scrubas/projet-final/pull/24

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

La sortie attendue dans le scénario préparé est :

```text
Auto-merging README.md
CONFLICT (content): Merge conflict in README.md
Automatic merge failed; fix conflicts and then commit the result.
```

Cette sortie est indicative. Le conflit réel devra
être constaté après la fusion effective de la PR #23.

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

Le README initial ne contient qu'une ligne.

Le scénario préparé doit donc produire un bloc
de conflit comprenant :

- côté HEAD : le titre de la branche B ;
- côté main : le titre et le contenu complet du README
  rédigé dans la branche A.

La taille exacte du bloc dépendra de la version finale
du README fusionné dans la PR #23.

Procéder manuellement dans l'ordre suivant :

1. Supprimer le marqueur de début du conflit.
2. Supprimer la ligne contenant le titre côté HEAD.
3. Supprimer le marqueur de séparation des versions.
4. Dans le contenu venant de main, remplacer uniquement
   la première ligne par le titre final convenu.
5. Conserver toutes les autres lignes de ce contenu.
6. Supprimer le marqueur de fin du conflit.
7. Enregistrer le fichier et quitter nano.

Ne supprimer aucune section de la documentation
de la branche A.

Si une erreur survient avant le commit de fusion,
il est possible d'annuler la fusion en cours :

```bash
git merge --abort
```

Cette commande permet de revenir à l'état précédant
la fusion lorsque le dépôt était propre au départ.
Elle abandonne les modifications effectuées pendant
la résolution en cours.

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
git diff --cached main -- README.md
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

| Preuve | Nom du fichier | Contenu | Emplacement |
|---|---|---|---|
| 01 | `conflit-01-branches.png` | Commit de départ commun | `docs/screenshots/` |
| 02 | `conflit-02-pr-a.png` | Pull Request A | `docs/screenshots/` |
| 03 | `conflit-03-pr-b.png` | Pull Request B | `docs/screenshots/` |
| 04 | `conflit-04-fusion-pr-a.png` | Fusion de la PR A | `docs/screenshots/` |
| 05 | `conflit-05-conflit-github.png` | Conflit sur GitHub | `docs/screenshots/` |
| 06 | `conflit-06-conflit-terminal.png` | Conflit dans le terminal | `docs/screenshots/` |
| 07 | `conflit-07-marqueurs.png` | Marqueurs dans README.md | `docs/screenshots/` |
| 08 | `conflit-08-resolution.png` | Résolution et commit de fusion | `docs/screenshots/` |
| 09 | `conflit-09-pr-b-resolue.png` | PR B sans conflit et build réussi | Commentaire de l'issue #12 et dossier de soutenance #14 |
| 10 | `conflit-10-approbation.png` | Approbation et fusion définitive | Commentaire de l'issue #12 et dossier de soutenance #14 |

Les captures 01 à 08 seront ajoutées dans le dépôt
avant la dernière revue de la Pull Request B.

Elles utiliseront le préfixe `conflit-` afin de ne pas
entrer en collision avec les captures de l'issue #9.

Les captures 09 et 10 seront conservées séparément,
après la dernière publication de modifications.

La capture 10 ne pourra être réalisée qu'après
l'approbation et la fusion effective de la PR B.

Cette organisation évite un nouveau commit qui pourrait
invalider l'approbation définitive.

Seules les preuves provenant de manipulations réelles
seront publiées.

## 17. Résultats de la démonstration

Statut : démonstration en préparation.

Cette section sera complétée après les
manipulations réelles, avant la dernière revue.

Les résultats disponibles uniquement après la dernière publication de modifications
(check build final, approbation définitive et fusion de B)
seront consignés dans un commentaire de l'issue #12
et dans le dossier de soutenance #14.

Les résultats non encore observés restent en attente.

| Élément | Résultat |
|---|---|
| Commit de départ commun | c5e9d92f4a0fd291bc14047958e9a53ccdcb683d |
| Pull Request A | #23 |
| Pull Request B | #24 |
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

La conclusion concernant la résolution du conflit
sera rédigée avant la dernière revue de la PR B.

Le bilan définitif de la fusion sera consigné dans
un commentaire de l'issue #12 et dans le dossier
de soutenance #14.
