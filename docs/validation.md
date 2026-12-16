# Rapport de validation finale — Issue #13

Ce document présente les tests d'intégration et la validation finale
du projet Scrubas, réalisés pour l'issue #13.

- Responsable : @kobeissiy-cyber
- Relecteur : @nsemkoub-blip
- Coordinateur : @hugofds78
- Date des tests : 16 décembre 2026

Seuls les résultats réellement observés sont présentés.
Aucune protection n'a été désactivée et aucun push interdit
n'a été tenté pour vérifier les règles GitHub.

## 1. Environnement de test

### Version testée

| Élément | Valeur |
|---|---|
| Dépôt | https://github.com/Scrubas/projet-final |
| Branche | `main` |
| SHA réellement testé | `2df2fe6704c996893087894db4e1122abe858080` |
| Dernier commit | `docs: résout et documente le conflit Git (#24)` |

Le SHA a été vérifié deux fois dans le clone du serveur de test
avec `git log -1` : après le premier clonage et après la réinstallation.

### Serveur Linux de test

Le serveur est une **machine virtuelle neuve**, créée uniquement
pour cette validation. Ce n'est pas un environnement existant.

| Élément | Valeur |
|---|---|
| Machine hôte | macOS 26.1, processeur arm64 |
| Virtualisation | Multipass 1.17.2 |
| Nom de la VM | `scrubas-validation-13` (2 CPU, 2 Go de RAM, 10 Go de disque) |
| Système | Ubuntu 24.04.5 LTS, noyau 6.8.0-155-generic, aarch64 |
| Utilisateur | `ubuntu` |
| Bash | 5.2.21 |
| Git | 2.43.0 (déjà présent sur l'image Ubuntu) |
| curl | 8.5.0 (déjà présent sur l'image Ubuntu) |
| Docker | 29.1.3 (paquet Ubuntu `docker.io`, installé pendant le test) |
| ShellCheck | 0.9.0 (outil d'analyse supplémentaire) |

Au démarrage de la VM, Docker était absent, aucun conteneur
n'existait et le port 8081 était libre.

Les tests ont été exécutés par un script qui affiche chaque
commande, son résultat et son code de retour. Le journal complet
a été conservé par le responsable des tests.

### Vérifications GitHub

Les vérifications GitHub ont été faites en lecture seule
avec le compte @kobeissiy-cyber :

- pages web du dépôt et de l'organisation ;
- API publique de GitHub ;
- archive du dépôt au commit `2df2fe6`.

## 2. Validation GitHub

### 2.1 Permissions des cinq membres

| Membre | Rôle dans l'organisation | Accès au dépôt |
|---|---|---|
| @hugofds78 | Owner | Administrateur (propriétaire de l'organisation) |
| @MeteoreStars | Member | Write (équipe Developers) |
| @sekiedo | Member | Write (équipe Developers) |
| @nsemkoub-blip | Member | Write (équipe Developers) |
| @kobeissiy-cyber | Member | Write (équipe Developers) |

Sources : pages `People` et `Teams` de l'organisation Scrubas.
L'équipe Developers compte 5 membres et a le rôle Write
sur `Scrubas/projet-final`.

La page `Settings` du dépôt renvoie une erreur 404 au compte
@kobeissiy-cyber. C'est cohérent avec le rôle Write :
seul l'administrateur peut modifier les réglages.

### 2.2 Ruleset de protection de main

Le Ruleset « Protect main » a été consulté sur la page
`Rules` du dépôt. Il est **actif** et cible la branche `main`.

| Règle | État constaté |
|---|---|
| Restrict deletions | Activée |
| Require linear history | Activée |
| Block force pushes | Activée |
| Require a pull request before merging | Activée |
| Required approvals | 1 |
| Dismiss stale pull request approvals when new commits are pushed | Activée |
| Require conversation resolution before merging | Activée |
| Require an additional approval for unattributed Copilot pull requests | Activée |
| Restrict who can dismiss pull request reviews | Désactivée |
| Allowed merge methods | Squash uniquement |
| Require status checks to pass | Activée, check `build` (GitHub Actions) |
| Require branches to be up to date before merging | Activée |

Une PR vers `main` exige donc une approbation, des conversations
résolues et un check `build` réussi. Le push direct, le force push
et la suppression de `main` sont bloqués par ces règles.

### 2.3 Squash and merge et suppression automatique des branches

Les réglages généraux du dépôt ne sont pas visibles avec le rôle Write.
Ce point a donc été vérifié par ses effets :

- les 10 commits de `main` ont chacun un seul parent ;
- les 9 commits fusionnés portent tous le titre de leur PR suivi de `(#numéro)`,
  ce qui est la forme d'un Squash and merge ;
- `main` est la seule branche restante, alors que 12 PR ont été ouvertes,
  y compris les branches de test `test/10-*` ;
- le Ruleset n'autorise que la méthode Squash ;
- le rapport préparatoire de l'issue #12 (11/12/2026) indique
  « seul Squash and merge est activé ; branches supprimées automatiquement après fusion ».

### 2.4 Fermeture automatique des issues

| Issue | PR | Mot-clé | Fermeture de l'issue |
|---|---|---|---|
| #3 | #4 | `Closes #3` | 08/12 08:07:00, 2 s après la fusion |
| #5 | #15 | `Closes #5` | 08/12 19:23:23, 1 s après la fusion |
| #6 | #16 | `Closes #6` | 08/12 22:07:34, 2 s après la fusion |
| #7 | #17 | `Closes #7` | 09/12 20:05:17, 1 s après la fusion |
| #10 | #19 | `Closes #10` | 10/12 16:14:14, 1 s après la fusion |
| #11 | #18 | `Closes #11` | 11/12 14:52:54, 2 s après la fusion |
| #8 | #21 | `Closes #8` | 11/12 15:10:02, 1 s après la fusion |
| #9 | #23 | `Closes #9` | 16/12 07:50:52, 1 s après la fusion |
| #12 | #24 | `Closes #12` | 16/12 08:20:57, 2 s après la fusion |

Les heures sont en UTC. Les issues #13 et #14 sont encore ouvertes,
ce qui est normal à ce stade.

### 2.5 Conventions de nommage

Toutes les branches des PR fusionnées respectent la convention
`type/numero-description` :

`chore/3-github-templates`, `feat/5-site-web-scrubas`, `feat/6-docker`,
`feat/7-script-deploy`, `feat/11-commande-deployer`, `ci/10-docker-workflow`,
`feat/8-script-stats`, `docs/9-readme`, `docs/12-conflit-readme`.

Les commits de `main` suivent la forme `type: description (#PR)`
(`feat:`, `ci:`, `docs:`, `chore:`).

À l'intérieur des PR, presque tous les commits suivent aussi
cette convention. Exception constatée : deux commits de la PR #23,
`Add files via upload` et `Update README.md`, créés depuis
l'interface web de GitHub. Voir l'anomalie A5.

### 2.6 Contributions, revues et corrections

| PR | Auteur | Branche | Commits | Revues |
|---|---|---|---|---|
| #4 | @hugofds78 | `chore/3-github-templates` | 4 | @sekiedo : corrections demandées, puis approbation |
| #15 | @MeteoreStars | `feat/5-site-web-scrubas` | 4 | @hugofds78 : corrections demandées, puis approbation |
| #16 | @sekiedo | `feat/6-docker` | 4 | @MeteoreStars : corrections demandées, puis approbation |
| #17 | @hugofds78 | `feat/7-script-deploy` | 4 | @nsemkoub-blip : corrections demandées, puis approbation |
| #19 | @sekiedo | `ci/10-docker-workflow` | 4 | @hugofds78 : corrections demandées, puis approbation |
| #18 | @hugofds78 | `feat/11-commande-deployer` | 6 | @kobeissiy-cyber : corrections demandées, puis approbation |
| #21 | @nsemkoub-blip | `feat/8-script-stats` | 8 | @kobeissiy-cyber : corrections demandées, puis approbation |
| #23 | @kobeissiy-cyber | `docs/9-readme` | 9 | @hugofds78 : corrections demandées, puis approbation ; @sekiedo : approbation |
| #24 | @hugofds78 | `docs/12-conflit-readme` | 6 | @MeteoreStars : corrections demandées, puis approbation |

Les PR #20 et #22 étaient des PR de test du check `build`.
Elles ont été fermées sans fusion, comme prévu.

Résultat :

- chacun des cinq membres a créé au moins une PR fusionnée ;
- chacun des cinq membres a relu au moins une PR ;
- chaque PR fusionnée a reçu une demande de corrections avant son approbation ;
- chaque PR fusionnée contient au moins trois commits.

### 2.7 Preuves du conflit Git résolu

Les preuves finales sont publiées dans le
[bilan final de l'issue #12](https://github.com/Scrubas/projet-final/issues/12#issuecomment-7764006035).

| Élément | Constat |
|---|---|
| PR A fusionnée en premier | #23, commit `f286e48` |
| Conflit réel | Oui, dans `README.md`, sur la PR #24 |
| Résolution | Manuelle, sous Ubuntu WSL2 |
| Commit de résolution | `7ef883c`, avec deux parents |
| Documentation et captures | Commit `b0916aa`, 8 captures dans `docs/screenshots/conflit-*.png` |
| Contenu de la PR #23 | Préservé |
| Check `build` | Réussi |
| Revue | Cinq conversations résolues, approbation de @MeteoreStars |
| Fusion de la PR B | Squash and merge, commit `2df2fe6` |
| Captures 09 et 10 | Publiées dans le commentaire de l'issue #12 |

Les 8 captures du dépôt ont été vérifiées :
ce sont bien des fichiers PNG valides.

