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

Cette Pull Request a été approuvée puis fusionnée le
16 décembre 2026 avec Squash and merge, avant la PR #24.

Commit obtenu sur main :

`f286e48418e8503beb8b3eb8f37e57c9b76584a7`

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
ligne du README depuis un ancêtre commun.

Après la fusion de la PR #23, GitHub a signalé un
conflit de contenu dans README.md sur la PR #24.

Les deux titres étaient incompatibles. Git ne pouvait
pas déterminer automatiquement lequel conserver.
Une résolution manuelle était donc nécessaire.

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

Après la fusion de la PR #23, les commandes suivantes
ont été exécutées dans le dépôt local :

```bash
git fetch origin
git status
git switch docs/12-conflit-readme
git status
git rev-parse HEAD
git rev-parse origin/main
```

Résultats observés :

- Branche B : `31a78d88449474a60778049b0d694b62ce9a139b`
- `origin/main` : `f286e48418e8503beb8b3eb8f37e57c9b76584a7`
- Arbre de travail propre.

La référence distante `origin/main` a été utilisée
directement, sans modifier la branche main locale.

## 9. Apparition du conflit

Commandes réellement exécutées :

```bash
git merge origin/main
git status
```

Sortie observée :

```text
Auto-merging README.md
CONFLICT (content): Merge conflict in README.md
Automatic merge failed; fix conflicts and then commit the result.
```

Git a identifié README.md comme fichier modifié
des deux côtés. Les trois captures de la PR #23
ont été intégrées automatiquement dans l'index :

- docs/screenshots/curl-scrubas.png
- docs/screenshots/deploy.png
- docs/screenshots/stats.png

Le conflit a été constaté sur GitHub et dans le terminal.

## 10. Marqueurs de conflit

Les commandes suivantes ont permis d'examiner le conflit :

```bash
grep -nE '^(<<<<<<<|=======|>>>>>>>)' README.md
head -n 25 README.md
tail -n 15 README.md
```

Marqueurs réellement observés :

```text
1:<<<<<<< HEAD
3:=======
457:>>>>>>> origin/main
```

HEAD contenait le titre de la branche B.
La version entrante contenait le titre et l'ensemble
de la documentation de la branche A.

## 11. Résolution manuelle

Le fichier a été ouvert dans l'éditeur Nano :

```bash
nano README.md
```

La résolution manuelle a consisté à :

1. Conserver le titre de la branche B.
2. Supprimer le titre concurrent de la branche A.
3. Conserver intégralement le reste du README de A.
4. Supprimer les trois marqueurs de conflit.
5. Enregistrer le fichier et quitter Nano.

Titre final retenu :

```markdown
# Scrubas - Projet final : site web, Docker et déploiement
```

La résolution a été réalisée localement sous Ubuntu WSL2,
sans utiliser l'éditeur web de GitHub.

En cas d'erreur avant le commit, `git merge --abort`
aurait permis d'annuler la fusion en cours.
Cette commande n'a pas été nécessaire.

## 12. Validation de la résolution

Commandes exécutées après la modification :

```bash
grep -nE '^(<<<<<<<|=======|>>>>>>>)' README.md
git diff origin/main -- README.md
```

Aucun marqueur de conflit restant n'a été détecté.

La comparaison avec origin/main a montré une seule
modification : le titre du README.

```diff
-# Scrubas - Documentation du projet final
+# Scrubas - Projet final : site web, Docker et déploiement
```

Le fichier a ensuite été validé dans Git :

```bash
git add README.md
git status
git commit -m "merge: résout le conflit README avec main"
```

Le conflit a été résolu et le commit de fusion créé.

## 13. Vérification du commit de fusion

Commandes réellement exécutées :

```bash
git log --oneline --graph -10
git log -1 --format='%p'
git merge-base --is-ancestor origin/main HEAD && echo "main est intégrée"
git diff --stat origin/main HEAD
git diff origin/main HEAD -- README.md
git status
```

Commit de résolution :

`7ef883c7351687633a435a89d8b38b1e79fa2d22`

Les deux parents du commit sont :

- `31a78d8` : branche B avant résolution.
- `f286e48` : main après fusion de la PR #23.

La commande merge-base a confirmé que origin/main
était intégrée dans la branche B.

Avant l'ajout des preuves documentaires, le diff avec
origin/main concernait uniquement trois fichiers :

- README.md : modification du titre uniquement.
- docs/conflit-git.md : documentation du conflit.
- docs/workflow-git.md : documentation du workflow.

Le bilan était de 695 insertions et une suppression.

L'arbre de travail était propre. Le contenu du README
et les trois captures introduites par la PR #23
ont été préservés.

## 14. Publication et revue

Le commit de résolution a été publié avec :

```bash
git push origin docs/12-conflit-readme
```

La publication a réussi sans force push :

```text
31a78d8..7ef883c  docs/12-conflit-readme -> docs/12-conflit-readme
```

GitHub a ensuite indiqué que la PR #24 ne présentait
plus de conflit de fusion.

Après la publication du dernier commit documentaire `b0916aa`,
les vérifications finales ont été effectuées :

- check build réussi ;
- cinq conversations de revue résolues ;
- approbation indépendante de MeteoreStars.

La PR #24 a ensuite été fusionnée par hugofds78
avec Squash and merge, dans le commit `2df2fe6`.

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

Les dix captures suivantes proviennent des manipulations
réelles effectuées pendant le projet.

| Preuve | Capture | Contenu |
|---|---|---|
| 01 | [Branches](screenshots/conflit-01-branches.png) | Ancêtre commun et titres concurrents |
| 02 | [PR A](screenshots/conflit-02-pr-a.png) | Commits de la PR #23 en préparation |
| 03 | [PR B](screenshots/conflit-03-pr-b.png) | Commits de la PR #24 en préparation |
| 04 | [Fusion de A](screenshots/conflit-04-fusion-pr-a.png) | PR #23 fusionnée |
| 05 | [Conflit GitHub](screenshots/conflit-05-conflit-github.png) | Blocage de la PR #24 |
| 06 | [Conflit terminal](screenshots/conflit-06-conflit-terminal.png) | Conflit réel dans README.md |
| 07 | [Marqueurs](screenshots/conflit-07-marqueurs.png) | Versions concurrentes |
| 08 | [Résolution](screenshots/conflit-08-resolution.png) | Commit de fusion, parents et vérifications |
| 09 | [PR B résolue](screenshots/conflit-09-pr-b-resolue.png) | Conflit résolu et build réussi |
| 10 | [Approbation et fusion](screenshots/conflit-10-approbation.png) | Approbation et fusion définitive |

Les dix fichiers sont au format PNG.

Les captures 09 et 10 ont été conservées dans
un commentaire de l'issue #12 et ajoutées au dossier
des preuves techniques dans le cadre de l'issue #14.

Cette organisation a permis de préserver l'approbation
de la PR #24 avant sa fusion.

## 17. Résultats de la démonstration

Statut : conflit résolu, vérifié, approuvé et fusionné.

| Élément | Résultat |
|---|---|
| Commit de départ commun | `c5e9d92f4a0fd291bc14047958e9a53ccdcb683d` |
| Pull Request A | #23 |
| Pull Request B | #24 |
| Commit de fusion de A | `f286e48418e8503beb8b3eb8f37e57c9b76584a7` |
| Conflit constaté | Oui, dans README.md |
| Résolution manuelle | Réussie sous Ubuntu WSL2 |
| Commit de résolution | `7ef883c7351687633a435a89d8b38b1e79fa2d22` |
| Deux parents du commit | Vérifiés |
| Intégration de origin/main | Vérifiée |
| Marqueurs restants | Aucun |
| Contenu du README préservé | Oui, seul le titre différait après résolution |
| Publication du commit de résolution | Réussie sans force push |
| Captures 01 à 10 | Collectées |
| Dernier commit examiné | `b0916aa85892b062cbb2b28cc13cdb16ddd9eeb3` |
| Check build final | PASS |
| Conversations de revue | 5 sur 5 résolues |
| Approbation finale | MeteoreStars, APPROVED |
| Commit de fusion de B | `2df2fe6704c996893087894db4e1122abe858080` |
| Issue #12 | Fermée |

Références :

- [Pull Request #23](https://github.com/Scrubas/projet-final/pull/23)
- [Pull Request #24](https://github.com/Scrubas/projet-final/pull/24)
- [Check build final](https://github.com/Scrubas/projet-final/actions/runs/49750630752)
- [Revue finale de MeteoreStars](https://github.com/Scrubas/projet-final/pull/24#pullrequestreview-6367166730)
- [Issue #12](https://github.com/Scrubas/projet-final/issues/12)
- [Rapport de validation finale](validation.md)

Aucun résultat non exécuté n'est présenté comme validé.

## 18. Conclusion

La démonstration a permis de provoquer un véritable
conflit Git entre les deux branches de travail,
puis de le résoudre manuellement sous Linux.

L'intégralité de la documentation issue de la PR #23
a été conservée, ainsi que le titre choisi dans la PR #24.

Le commit de résolution comporte deux parents et a été
publié sans push direct sur main, sans rebase et
sans force push.

La revue indépendante finale, le check build et la fusion
de la PR #24 ont été effectués avec succès.

La fusion définitive a été réalisée le 16 décembre 2026
avec Squash and merge. L'issue #12 est fermée et les
dix captures permettent de retracer la démonstration.
