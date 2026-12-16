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

Le SHA a été vérifié avec `git log -1` dans le clone du serveur de test,
après le premier clonage et après la réinstallation. Il a aussi été
vérifié avec `git rev-parse HEAD` dans le clone isolé du test S8.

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

## 3. Validation Linux

L'installation a été réalisée sur la VM neuve en suivant uniquement le README.

### 3.1 Prérequis

| Commande | Résultat |
|---|---|
| `git --version` | `git version 2.43.0` |
| `curl --version` | `curl 8.5.0` |
| `docker --version` (avant installation) | `docker: command not found` (code 127) |
| `docker --version` (après installation) | `Docker version 29.1.3` |
| `docker info` (avant ajout au groupe) | `permission denied while trying to connect to the docker API` (code 1) |
| `sudo usermod -aG docker "$USER"` | Réussi |
| `docker info` (nouvelle session) | `Serveur Docker 29.1.3, Ubuntu 24.04.5 LTS` |

Le README ne précise pas comment installer Docker.
Le paquet Ubuntu `docker.io` a été utilisé :

```bash
sudo apt-get update
sudo apt-get install -y docker.io
```

La procédure du groupe `docker` décrite dans le README
fonctionne exactement comme indiqué.

### 3.2 Clonage du dépôt

```bash
mkdir -p ~/serveur
git clone https://github.com/Scrubas/projet-final.git ~/serveur/projet-final
cd ~/serveur/projet-final
git branch --show-current
git status
```

Résultats :

- clone créé dans `/home/ubuntu/serveur/projet-final` ;
- branche active : `main` ;
- `git status` affiche `nothing to commit, working tree clean`.

### 3.3 Configuration de scrubas.test

La commande du README a été lancée **deux fois** :

```bash
grep -q "scrubas.test" /etc/hosts || echo "127.0.0.1 scrubas.test" | sudo tee -a /etc/hosts
```

| Vérification | Résultat |
|---|---|
| Premier lancement | Ligne `127.0.0.1 scrubas.test` ajoutée |
| Second lancement | Rien ajouté |
| `grep -c "scrubas.test" /etc/hosts` | `1` : aucun doublon |
| `getent hosts scrubas.test` | `127.0.0.1       scrubas.test` |

### 3.4 Droits des scripts

```text
$ git ls-files -s scripts/
100755 ... scripts/deploy.sh
100755 ... scripts/deployer
100755 ... scripts/install-deployer.sh
100755 ... scripts/stats.sh
```

Après le clonage, `ls -l scripts/` affiche `-rwxrwxr-x`
pour les quatre scripts. Aucun `chmod` n'a été nécessaire.

### 3.5 Réponse HTTP sur le port 8081

```text
$ curl -s -o /dev/null -w "%{http_code}\n" http://scrubas.test:8081
200
```

| Ressource | Code HTTP |
|---|---|
| `/` | 200 |
| `/style.css` | 200 |
| `/assets/logo.svg` | 200 |
| `/page-inexistante` | 404 |

`curl http://scrubas.test:8081` affiche bien le code HTML de la page
d'accueil, avec le titre `<title>Scrubas — Projet final</title>`.

### 3.6 Reproductibilité

Dans la même VM, tout a été supprimé :

- le conteneur `site` ;
- l'image `projet-final` ;
- la commande `deployer` ;
- la ligne `scrubas.test` de `/etc/hosts` ;
- le dossier `~/serveur`.

Les étapes du README ont ensuite été refaites dans l'ordre :
clonage, `scrubas.test`, puis `./scripts/deploy.sh`.

| Vérification | Résultat |
|---|---|
| SHA du nouveau clone | `2df2fe6704c996893087894db4e1122abe858080` |
| `./scripts/deploy.sh` | `Déploiement réussi` |
| `curl` sur `http://scrubas.test:8081` | `200` |
| `./scripts/stats.sh` | `Requêtes : 2`, `Erreurs 404 : 0`, `IP la plus active : 172.17.0.1`, `Page la plus demandée : /` |

Limite : cette réinstallation a eu lieu dans la même VM, où
Docker et l'image `php:8.4-apache` étaient déjà présents.
L'installation sur une machine totalement neuve a été faite une seule fois,
lors du premier passage (sections 3.1 à 3.5).

## 4. Validation Docker

### 4.1 Construction de l'image projet-final

```text
$ docker build -t projet-final .
...
Step 3/4 : COPY site/ /var/www/html/
Step 4/4 : EXPOSE 80
Successfully built b095d30010a2
Successfully tagged projet-final:latest
```

- `apache2ctl configtest` affiche `Syntax OK` pendant la construction.
- `docker image ls projet-final` liste `projet-final:latest`.
- `docker image inspect` affiche le port exposé `{"80/tcp":{}}`.

### 4.2 Conformité du Dockerfile

| Exigence du README | Constat |
|---|---|
| Image de base `php:8.4-apache` | `FROM php:8.4-apache` |
| Nom de serveur Apache (AH00558) | `/etc/apache2/conf-enabled/servername.conf` contient `ServerName localhost` |
| Vérification de la configuration Apache | `apache2ctl configtest` : `Syntax OK` |
| Copie de `site/` dans `/var/www/html/` | Oui |
| Exposition du port 80 | `EXPOSE 80` |

### 4.3 Conformité du .dockerignore

Contenu de `/var/www/html` dans l'image :

```text
assets/logo.svg
index.html
style.css
```

Aucun des fichiers exclus n'est présent dans l'image :
`README.md`, `Dockerfile`, `scripts`, `docs` et `.git`.
Le contexte de construction envoyé par `deploy.sh` ne pèse que 20,99 kB.

### 4.4 Conteneur site et publication du port 8081

```text
$ docker ps --filter name=site
CONTAINER ID   IMAGE          ...   STATUS         PORTS                                     NAMES
525cb85cbf07   projet-final   ...   Up 2 seconds   0.0.0.0:8081->80/tcp, [::]:8081->80/tcp   site

$ docker port site
80/tcp -> 0.0.0.0:8081
80/tcp -> [::]:8081
```

Le site répond avec le code 200 (voir section 3.5).

Le build Docker réussi n'a pas été considéré comme une preuve suffisante.
Le fonctionnement a été vérifié par des requêtes HTTP réelles.

## 5. Validation des scripts

### 5.1 Qualité des scripts

| Script | Lignes | Lignes de commentaires | Fins de ligne | `bash -n` |
|---|---|---|---|---|
| `deploy.sh` | 140 | 37 | LF (0 caractère CR) | OK |
| `deployer` | 27 | 7 | LF (0 caractère CR) | OK |
| `install-deployer.sh` | 101 | 24 | LF (0 caractère CR) | OK |
| `stats.sh` | 83 | 22 | LF (0 caractère CR) | OK |

`file` identifie les quatre fichiers comme
`Bourne-Again shell script, Unicode text, UTF-8 text executable`.

ShellCheck 0.9.0 ne signale aucune erreur et aucun avertissement.
Il affiche seulement 3 remarques d'information SC2016 dans `install-deployer.sh`
(lignes 80, 87 et 98). Ces apostrophes simples sont volontaires :
le script doit afficher le texte `$HOME/.local/bin` sans le remplacer.

### 5.2 Premier déploiement

Conditions : aucun conteneur `site`, image construite juste avant.

```text
$ ./scripts/deploy.sh
Mise à jour du dépôt Git...
Already up to date.
Construction de l'image Docker...
Successfully tagged projet-final:latest
Démarrage du nouveau conteneur...
525cb85cbf07...
Vérification du fonctionnement du site...
curl: (56) Recv failure: Connection reset by peer
Tentative 1/10 échouée.
Déploiement réussi
```

- Code de retour : `0`.
- Durée : 2,7 s.

La première tentative échoue parce qu'Apache démarre encore.
Le README décrit ce comportement.

### 5.3 Redéploiement et remplacement du conteneur

```text
$ ./scripts/deploy.sh
...
Suppression de l'ancien conteneur...
site
Démarrage du nouveau conteneur...
ebc21b2ef76b...
Déploiement réussi
```

| Vérification | Résultat |
|---|---|
| Code de retour | 0 |
| Identifiant du conteneur avant | `525cb85cbf07...` |
| Identifiant du conteneur après | `ebc21b2ef76b...`, donc un conteneur différent |
| Nombre de conteneurs `site` | 1 (`site Up 2 seconds 0.0.0.0:8081->80/tcp`) |
| HTTP après redéploiement | 200 |

Lancé depuis `/tmp` avec son chemin complet, `deploy.sh` se place bien
à la racine du dépôt et affiche `Déploiement réussi`.

### 5.4 Fonctionnement de stats.sh

Trafic envoyé sur le premier conteneur :

- la vérification de `deploy.sh` ;
- 3 requêtes vers `/` ;
- 1 requête vers `/style.css` ;
- 1 requête vers `/assets/logo.svg` ;
- 1 requête vers `/page-inexistante`.

Extrait de `docker logs site` :

```text
172.17.0.1 - - [16/Dec/2026:08:52:40 +0000] "GET / HTTP/1.1" 200 7472 "-" "curl/8.5.0"
172.17.0.1 - - [16/Dec/2026:08:52:40 +0000] "GET /style.css HTTP/1.1" 200 6622 "-" "curl/8.5.0"
172.17.0.1 - - [16/Dec/2026:08:52:40 +0000] "GET /assets/logo.svg HTTP/1.1" 200 672 "-" "curl/8.5.0"
172.17.0.1 - - [16/Dec/2026:08:52:40 +0000] "GET /page-inexistante HTTP/1.1" 404 477 "-" "curl/8.5.0"
```

```text
$ ./scripts/stats.sh
Requêtes : 7
Erreurs 404 : 1
IP la plus active : 172.17.0.1
Page la plus demandée : /
```

### 5.5 Vérification des quatre indicateurs

Les quatre valeurs ont été comparées aux journaux du conteneur.

| Indicateur | Valeur attendue d'après les journaux | Valeur affichée | Statut |
|---|---|---|---|
| Requêtes | 7 lignes de requêtes HTTP | 7 | Correct |
| Erreurs 404 | 1 (`/page-inexistante`) | 1 | Correct |
| IP la plus active | `172.17.0.1` (seule IP, passerelle Docker) | 172.17.0.1 | Correct |
| Page la plus demandée | `/` (4 requêtes) | / | Correct |

Après le redéploiement, les journaux repartent de zéro.
Le nouveau conteneur a ensuite reçu :

- la vérification de `deploy.sh` ;
- 1 contrôle `curl` ;
- 4 requêtes vers `/` ;
- 1 requête vers `/page-inexistante`.

`stats.sh` affiche `Requêtes : 7`, `Erreurs 404 : 1`, `IP la plus active : 172.17.0.1`
et `Page la plus demandée : /`. C'est cohérent avec ce trafic.

Le scénario du README compte 6 requêtes, car il ne contient pas
le contrôle `curl` supplémentaire. Ce n'est donc pas une anomalie.

### 5.6 Gestion des erreurs

| Cas testé | Message affiché | Code |
|---|---|---|
| `stats.sh` sans conteneur `site` | `Erreur : Le conteneur 'site' n'existe pas.` | 1 |
| `stats.sh site autre` (2 arguments) | `Erreur : Utilisation : ./scripts/stats.sh [nom_du_conteneur]` | 1 |
| `stats.sh conteneur-inexistant` | `Erreur : Le conteneur 'conteneur-inexistant' n'existe pas.` | 1 |
| `stats.sh` avec Docker inaccessible | `Erreur : Docker n'est pas accessible.` | 1 |
| `deploy.sh` avec Docker inaccessible | `Erreur : Docker n'est pas accessible.` | 1 |
| `deploy.sh` depuis la branche `test/s8-branche` | `Erreur : Le déploiement doit être effectué depuis la branche main.` | 1 |
| `deploy.sh` avec `site/index.html` modifié | `Erreur : Le dépôt contient des modifications locales.` | 1 |
| `deploy.sh` avec un fichier non suivi | `Erreur : Le dépôt contient des modifications locales.` | 1 |
| `deploy.sh` avec un commit local non publié | `Erreur : La branche main contient des commits locaux non publiés.` | 1 |

Pour simuler un Docker inaccessible, la variable `DOCKER_HOST`
a pointé vers un socket inexistant.

Les codes des quatre refus Git viennent de la mesure directe
décrite ci-dessous (test S8).

Après tous ces tests :

- le dépôt est revenu propre (`## main...origin/main`) ;
- le site déjà déployé répondait toujours avec le code 200.

#### Mesure directe des codes de retour des refus Git (test S8)

Lors du premier passage, la commande de test enchaînait une remise
en état juste après `deploy.sh` (par exemple `git switch main`).
Le code affiché était celui de la remise en état : le code de retour
des quatre refus Git n'avait donc pas été mesuré.

Après la revue de @nsemkoub-blip, ces quatre cas ont été mesurés
de nouveau le 16 décembre 2026, entre 09:07:44 et 09:07:47 UTC.

Conditions du test :

- même VM `scrubas-validation-13` ;
- clone de test isolé : `/home/ubuntu/test-s8/projet-final` ;
- SHA testé : `2df2fe6704c996893087894db4e1122abe858080` ;
- état initial : branche `main`, dépôt propre (`## main...origin/main`).

Le code de retour est capturé immédiatement après le script,
avant toute remise en état du dépôt :

```bash
if ./scripts/deploy.sh; then
    rc=0
else
    rc=$?
fi
printf 'Code de retour : %s\n' "$rc"
```

| Cas | Préparation | Message affiché | Code mesuré |
|---|---|---|---|
| 1 | `git switch -c test/s8-branche` | `Erreur : Le déploiement doit être effectué depuis la branche main.` | 1 |
| 2 | Ligne ajoutée dans `site/index.html` (`M site/index.html`) | `Erreur : Le dépôt contient des modifications locales.` | 1 |
| 3 | Fichier `fichier-non-suivi-s8.txt` créé (`?? fichier-non-suivi-s8.txt`) | `Erreur : Le dépôt contient des modifications locales.` | 1 |
| 4 | Commit vide local (`git rev-list --count origin/main..HEAD` = 1) | `Erreur : La branche main contient des commits locaux non publiés.` | 1 |

Dans le cas 4, le script exécute d'abord `git pull --ff-only origin main`
(`Already up to date.`), puis refuse le déploiement.

Le conteneur `site` existant n'a pas été remplacé pendant ces refus :

| Vérification | Résultat |
|---|---|
| Identifiant de `site` avant les refus | `d64d1db239c6a0fa81f1b1963753c740a18beac178bc1986a62cd0de05f06ba1`, démarré à `2026-12-16T08:52:57Z` |
| Identifiant de `site` après chacun des quatre cas | Identique, toujours `running`, même heure de démarrage |
| État final du clone de test | `## main...origin/main`, HEAD `2df2fe6` |
| `curl` sur `http://scrubas.test:8081` | `200` |

### 5.7 Fins de ligne, syntaxe et permissions

Voir les sections 3.4 et 5.1 : les quatre scripts sont en mode `100755`,
en fins de ligne LF, et passent `bash -n` sans erreur.

## 6. Validation des bonus

### 6.1 GitHub Actions et check build obligatoire

- Le workflow `.github/workflows/docker.yml` s'exécute sur `pull_request`.
- Son job `build` lance `docker build -t projet-final .`.
- Il restreint les permissions du jeton à `contents: read`.
- Le check `build` est obligatoire dans le Ruleset (section 2.2).
- Les PR de test #20 (`test/10-echec-docker`) et #22 (`test/10-check-obligatoire`)
  ont servi à démontrer le blocage d'un build cassé.
  Elles ont été fermées sans fusion.
- Le check `build` de la Pull Request de ce rapport est indiqué dans cette PR.

### 6.2 Commande deployer

| Vérification | Résultat |
|---|---|
| `./scripts/install-deployer.sh` (1er lancement) | `Installation de deployer réussie.` |
| `./scripts/install-deployer.sh` (2e lancement) | `La commande deployer est déjà installée.` (pas de doublon) |
| `ls -l ~/.local/bin/deployer` | Lien vers `/home/ubuntu/serveur/projet-final/scripts/deployer` |
| `command -v deployer` (shell de connexion) | `/home/ubuntu/.local/bin/deployer` |
| `cd /tmp && deployer` | `Déploiement réussi`, `Code de retour deployer : 0` |

Dans une session qui n'est pas un shell de connexion,
l'installateur signale bien que `~/.local/bin` n'est pas dans le PATH.
Il propose la ligne à ajouter à `~/.bashrc`, comme le décrit `docs/deployer.md`.

### 6.3 Argument facultatif de stats.sh

Un second conteneur de test, `stats-test`, a été lancé sur le port 8082
avec l'image `projet-final`. Il a reçu 2 requêtes vers `/` et 1 requête
vers `/absente`. Il a été supprimé après le test.

```text
$ ./scripts/stats.sh stats-test
Requêtes : 3
Erreurs 404 : 1
IP la plus active : 172.17.0.1
Page la plus demandée : /
```

`./scripts/stats.sh site` donne le même résultat que `./scripts/stats.sh`.

## 7. Validation documentaire

| Point | Constat |
|---|---|
| Installation du README | Suivie pas à pas sur une VM neuve : elle fonctionne. Il manque seulement la méthode d'installation de Docker (A1). |
| Commandes de vérification du README | Toutes exécutées : résultats conformes à ceux annoncés. |
| Message `Tentative 1/10 échouée.` | Observé à chaque déploiement, comme annoncé. Il est précédé d'une ligne `curl: (56) ...` non mentionnée (A2). |
| Trois captures obligatoires | Présentes et affichées dans le README : `deploy.png`, `curl-scrubas.png`, `stats.png`. Leur format réel est JPEG (A3). |
| Contributions | Le tableau du README correspond aux PR et aux revues de la section 2.6. Il ne mentionne pas la revue de @sekiedo sur la PR #4 (A4). |
| Workflow Git | `docs/workflow-git.md` est présent et décrit le circuit réellement suivi. Il n'est pas cité dans le README (A6). |
| Conflit Git | `docs/conflit-git.md` est présent, avec 8 captures PNG valides. Ses sections 16 à 18 ne sont pas à jour (A7). |
| Versions annoncées | Le README annonce Ubuntu 24.04 LTS et Docker 29.1.3 : identiques à celles du test. |

## 8. Tableau des tests

| N° | Domaine | Test | Statut |
|---|---|---|---|
| G1 | GitHub | Permissions des cinq membres | PASS |
| G2 | GitHub | Ruleset actif sur `main` | PASS |
| G3 | GitHub | Une approbation obligatoire | PASS |
| G4 | GitHub | Check `build` obligatoire | PASS |
| G5 | GitHub | Push direct et force push interdits (lecture des règles) | PASS |
| G6 | GitHub | Squash and merge seul autorisé | PASS (preuve indirecte, section 2.3) |
| G7 | GitHub | Suppression automatique des branches | PASS (preuve indirecte, section 2.3) |
| G8 | GitHub | Fermeture automatique des issues | PASS |
| G9 | GitHub | Nommage des branches | PASS |
| G10 | GitHub | Nommage des commits | PASS avec réserve (A5) |
| G11 | GitHub | Chaque membre a créé et relu une PR | PASS |
| G12 | GitHub | Preuves du conflit Git résolu | PASS |
| G13 | GitHub | Tentative réelle de push direct sur `main` | NOT RUN (interdit par les consignes) |
| L1 | Linux | Prérequis sur serveur neuf | PASS |
| L2 | Linux | Clonage dans `~/serveur/projet-final` | PASS |
| L3 | Linux | Configuration de `scrubas.test` sans doublon | PASS |
| L4 | Linux | Droits d'exécution des scripts | PASS |
| L5 | Linux | `curl` sur le port 8081 : code 200 | PASS |
| L6 | Linux | Réinstallation complète selon le README | PASS (même VM) |
| D1 | Docker | Construction de l'image `projet-final` | PASS |
| D2 | Docker | Conformité du Dockerfile | PASS |
| D3 | Docker | Conformité du `.dockerignore` | PASS |
| D4 | Docker | Conteneur `site` démarré | PASS |
| D5 | Docker | Publication du port 8081 | PASS |
| D6 | Docker | Accessibilité du site (HTML, CSS, logo, 404) | PASS |
| S1 | Scripts | Premier déploiement | PASS |
| S2 | Scripts | Redéploiement et remplacement du conteneur | PASS |
| S3 | Scripts | `deploy.sh` lancé depuis un autre dossier | PASS |
| S4 | Scripts | `stats.sh` : fonctionnement | PASS |
| S5 | Scripts | Quatre indicateurs comparés aux journaux | PASS |
| S6 | Scripts | Erreurs de `stats.sh` | PASS |
| S7 | Scripts | Erreurs de `deploy.sh` (messages) | PASS |
| S8 | Scripts | Code de retour 1 des erreurs Git de `deploy.sh` | PASS (mesure directe, section 5.6) |
| S9 | Scripts | Permissions, `bash -n`, fins de ligne LF | PASS |
| S10 | Scripts | Commentaires | PASS |
| B1 | Bonus | Workflow GitHub Actions et check obligatoire | PASS |
| B2 | Bonus | Installation et usage de `deployer` | PASS |
| B3 | Bonus | Argument facultatif de `stats.sh` | PASS |
| R1 | Documentation | README conforme aux résultats réels | PASS avec réserves (A1, A2, A6) |
| R2 | Documentation | Trois captures obligatoires présentes | PASS avec réserve (A3) |
| R3 | Documentation | Contributions exactes | PASS avec réserve (A4) |
| R4 | Documentation | Workflow Git documenté | PASS |
| R5 | Documentation | Conflit Git documenté | PASS avec réserve (A7) |

Bilan : 43 tests, dont 42 PASS (5 avec réserve), 0 FAIL, 0 BLOCKED et 1 NOT RUN.

## 9. Anomalies constatées

Aucune anomalie ne bloque le fonctionnement.
Toutes sont documentaires et de gravité **mineure**.

| N° | Anomalie | Gravité | Fichier | Proposition |
|---|---|---|---|---|
| A1 | Le README liste Docker parmi les prérequis, mais n'explique pas comment l'installer. Sur la VM neuve, Docker était absent : il a fallu l'installer avec `apt-get install docker.io`. | Mineure | `README.md` | Ajouter la commande d'installation de Docker pour Ubuntu. |
| A2 | Chaque déploiement affiche `curl: (56) Recv failure: Connection reset by peer` avant `Tentative 1/10 échouée.`. Le README ne mentionne que la seconde ligne. | Mineure | `README.md` | Indiquer que cette ligne `curl` peut apparaître et qu'elle est normale. |
| A3 | Les captures `deploy.png`, `curl-scrubas.png` et `stats.png` sont en réalité des fichiers JPEG (signature `FF D8 FF E0`) avec l'extension `.png`. Elles s'affichent correctement sur GitHub. | Mineure | `docs/screenshots/` | Les réenregistrer en PNG ou les renommer en `.jpg`. |
| A4 | Le tableau des contributions ne mentionne pas @sekiedo comme relecteur des modèles GitHub (#3, PR #4), alors qu'il a demandé des corrections puis approuvé cette PR. | Mineure | `README.md` | Ajouter « Modèles GitHub (#3) » dans la colonne Relecteur de @sekiedo. |
| A5 | Deux commits de la PR #23, `Add files via upload` et `Update README.md`, ne suivent pas la convention `type: description`. L'historique de `main` n'est pas touché : le Squash les a remplacés par un commit conforme. | Mineure | Historique de la PR #23 | Aucune correction possible sans réécrire l'historique. À citer comme limite. |
| A6 | L'arborescence du README ne contient ni `docs/workflow-git.md` ni `docs/conflit-git.md`, et le README ne renvoie pas vers ces documents. | Mineure | `README.md` | Ajouter ces deux fichiers dans l'arborescence et un lien vers chacun. |
| A7 | Les sections 16 à 18 de `docs/conflit-git.md` indiquent encore « restent à collecter » pour les captures 09 et 10, et « En attente » pour le check `build`, l'approbation et la fusion. Ces étapes sont terminées. | Mineure | `docs/conflit-git.md` | Mettre à jour ces sections, en accord avec @hugofds78. |

Ces anomalies concernent des fichiers qui sortent du périmètre de l'issue #13.
Elles sont signalées à @hugofds78 et n'ont pas été corrigées dans cette Pull Request.

## 10. Preuves

| Preuve | Emplacement |
|---|---|
| Ruleset « Protect main » | Page `Rules` du dépôt, ruleset 28732734 |
| Membres et rôles | Pages `People` et `Teams` de l'organisation Scrubas |
| PR, revues et commits | Onglet Pull requests (#4, #15 à #24) |
| Bilan du conflit Git | [Commentaire final de l'issue #12](https://github.com/Scrubas/projet-final/issues/12#issuecomment-7764006035) |
| Résultats Linux, Docker et scripts | Extraits du journal reproduits dans les sections 3 à 6 |
| Captures de fonctionnement | `docs/screenshots/deploy.png`, `curl-scrubas.png`, `stats.png` |

Aucune nouvelle capture n'a été ajoutée au dépôt.
Les sorties de terminal citées dans ce rapport sont copiées
depuis le journal d'exécution réel, sans modification
autre que des coupures signalées par `...`.

## 11. Conclusion

Le projet Scrubas est **conforme** aux exigences du projet final.

- **GitHub** : `main` est protégée par un Ruleset actif. Il impose
  une Pull Request, une approbation, des conversations résolues,
  le check `build` et un historique linéaire. Les cinq membres
  ont contribué, relu et corrigé des Pull Requests.
- **Linux** : le projet s'installe sur une Ubuntu 24.04 neuve
  en suivant le README. Le domaine `scrubas.test` répond
  avec le code 200 sur le port 8081.
- **Docker** : l'image se construit, le conteneur `site` publie
  le port 8081 et ne contient que les fichiers du site.
- **Scripts** : le déploiement, le redéploiement, les statistiques
  et la gestion des erreurs fonctionnent. Les quatre indicateurs
  correspondent aux journaux. Les quatre refus Git de `deploy.sh`
  retournent le code 1 sans remplacer le conteneur en place.
- **Bonus** : GitHub Actions, la commande `deployer`
  et l'argument de `stats.sh` sont opérationnels.

Les sept anomalies relevées sont mineures et documentaires.
Aucune ne remet en cause le fonctionnement du projet.
Leur correction est proposée à @hugofds78.

Un seul point n'a pas été testé directement : un push direct
sur `main`, interdit par les consignes (test G13, NOT RUN).
