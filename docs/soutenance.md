# Soutenance du projet Scrubas

## 1. Présentation

- Dépôt : https://github.com/Scrubas/projet-final
- Issue : #14
- Responsable : hugofds78
- Relecteur : MeteoreStars
- Durée : 10 minutes
- État : validation technique terminée, préparation collective en cours

L'objectif est de démontrer la maîtrise de GitHub, Linux,
Bash et Docker par les cinq membres de l'équipe.

## 2. Déroulement de la soutenance

Répartition confirmée par les cinq membres.
La répétition collective chronométrée reste à organiser.

| Temps | Intervention | Membre |
|---|---|---|
| 00:00 - 01:00 | Workflow GitHub et résolution du conflit | hugofds78 |
| 01:00 - 02:00 | Dockerfile, intégration continue et protections de main | sekiedo |
| 02:00 - 04:00 | Installation, documentation et validation | kobeissiy-cyber |
| 04:00 - 05:00 | Site web et modification en direct | MeteoreStars |
| 05:00 - 06:00 | Redéploiement du site | hugofds78 |
| 06:00 - 07:00 | Statistiques de fréquentation | nsemkoub-blip |
| 07:00 - 10:00 | Questions techniques | Toute l'équipe |

## 3. Préparation de l'environnement

Avant la soutenance :

- Préparer un environnement Ubuntu dédié aux démonstrations.
- Vérifier que Git, Docker et curl sont disponibles.
- Vérifier que le moteur Docker est démarré.
- Précharger l'image de base php:8.4-apache.
- Vérifier que le port 8081 est disponible.
- Préparer les pages GitHub et les captures utiles.
- Vérifier que le projet ne remplace aucun conteneur
  appartenant à un autre environnement.
- Effectuer une répétition chronométrée.

Commandes de vérification :

```bash
git --version
docker --version
curl --version
docker info
docker ps -a
```

## 4. GitHub, Docker et intégration continue — 2 minutes

### Workflow Git — hugofds78 (1 minute)

Présenter :

- Les issues et l'attribution des responsabilités.
- Les branches dédiées.
- Les commits significatifs.
- Les Pull Requests et les revues.
- L'application des protections de main pendant le conflit.
- La résolution réelle du conflit entre les PR #23 et #24.

Références :

- Ancêtre commun : c5e9d92.
- Fusion de la PR #23 : f286e48.
- Commit de résolution : 7ef883c.
- Dernier commit documentaire : b0916aa.
- Fusion définitive de la PR #24 : 2df2fe6.

Documents :

- [Workflow Git](workflow-git.md)
- [Résolution du conflit](conflit-git.md)
- [Conflit sur GitHub](screenshots/conflit-05-conflit-github.png)
- [Conflit dans le terminal](screenshots/conflit-06-conflit-terminal.png)
- [Résolution manuelle](screenshots/conflit-08-resolution.png)
- [Conflit résolu et build réussi](screenshots/conflit-09-pr-b-resolue.png)
- [Approbation et fusion](screenshots/conflit-10-approbation.png)

### Docker, intégration continue et protections — sekiedo (1 minute)

Expliquer :

- L'image de base php:8.4-apache.
- Le rôle du Dockerfile et du .dockerignore.
- La copie du dossier site/ dans /var/www/html/.
- La correspondance entre le port 8081 du serveur
  et le port 80 du conteneur.
- Le workflow GitHub Actions et le check build obligatoire.
- Les protections de main : Pull Request obligatoire,
  une approbation, conversations résolues, check build réussi,
  Squash and merge et historique linéaire.

Le check build vérifie la construction de l'image.
Il ne remplace pas les tests fonctionnels du site.

## 5. Installation, documentation et validation — 2 minutes

Intervenant : kobeissiy-cyber.

Sur un environnement de démonstration dédié, avec les
prérequis installés :

```bash
mkdir -p ~/serveur
git clone https://github.com/Scrubas/projet-final.git ~/serveur/projet-final
cd ~/serveur/projet-final
git status
```

Le dossier de destination doit être absent ou vide
avant le clonage.

Configurer scrubas.test conformément au README :

```bash
grep -q "scrubas.test" /etc/hosts || echo "127.0.0.1 scrubas.test" | sudo tee -a /etc/hosts
getent hosts scrubas.test
```

Lancer le déploiement :

```bash
./scripts/deploy.sh
```

Vérifier le résultat :

```bash
docker ps --filter 'name=^/site$'
curl -sS -o /dev/null -w 'HTTP %{http_code}\n' http://scrubas.test:8081/
```

Résultats attendus : déploiement réussi et HTTP 200.

Présenter également l'installation des prérequis
décrite dans le [README](../README.md) et les résultats
du [rapport de validation finale](validation.md).

La validation a été effectuée dans une VM Ubuntu 24.04.5 LTS
neuve et dédiée : 43 cas de test, dont 42 PASS (5 avec réserve),
0 FAIL, 0 BLOCKED et 1 NOT RUN.

Le seul test non exécuté est la tentative de push direct
sur main, interdite par les règles du projet.

## 6. Mise à jour en direct — 2 minutes

Intervenants : MeteoreStars et hugofds78.

### Scénario proposé

Pour éviter une modification artificielle de main sur
GitHub après le rendu, préparer deux clones locaux isolés :

- Un dépôt source servant d'origine locale.
- Un dépôt serveur récupérant les modifications du premier.

Il s'agit d'une démonstration du mécanisme de mise à jour,
et non d'une nouvelle fusion sur le dépôt GitHub officiel.

Si une mise à jour réelle via GitHub est exigée, elle devra
respecter l'ensemble du workflow de Pull Request et de revue.

### Préparation avant la soutenance

Dans l'environnement de démonstration :

```bash
atelier=$(mktemp -d "$HOME/scrubas-demo.XXXXXX")
git clone --branch main --single-branch https://github.com/Scrubas/projet-final.git "$atelier/installation"
git clone "$atelier/installation" "$atelier/source"
git -C "$atelier/source" remote remove origin
git clone "$atelier/source" "$atelier/serveur"
```

Conserver le chemin de l'atelier dans le terminal dédié.

Le dépôt source ne possède plus de remote GitHub.
Le dépôt serveur utilise uniquement le dépôt source local
comme origin.

### Modification du site — MeteoreStars

Dans le dépôt source local :

```bash
cd "$atelier/source"
nano site/index.html
git diff -- site/index.html
git add site/index.html
git commit -m "feat: modifie le titre du site pour la démonstration"
```

Modifier un contenu visible du site, par exemple le titre.
Aucun push vers le dépôt officiel n'est nécessaire.

### Déploiement — hugofds78

Dans le dépôt serveur isolé :

```bash
cd "$atelier/serveur"
git branch --show-current
git status
./scripts/deploy.sh
git log -1 --oneline
curl -sS -o /dev/null -w 'HTTP %{http_code}\n' http://scrubas.test:8081/
```

Montrer la mise à jour dans la page web.

Le script récupère main depuis son origine locale,
reconstruit l'image, remplace le conteneur site et
vérifie la réponse HTTP.

Cette démonstration a été testée individuellement avec succès
le 16 décembre 2026. La répétition collective reste à réaliser.

## 7. Statistiques — 1 minute

Intervenant : nsemkoub-blip.

Générer plusieurs requêtes vers le site de démonstration :

```bash
cd "$atelier/serveur"

for i in 1 2 3 4; do
    curl -sS -o /dev/null http://scrubas.test:8081/
done

curl -sS -o /dev/null -w 'HTTP %{http_code}\n' \
    http://scrubas.test:8081/page-inexistante

./scripts/stats.sh
```

Expliquer les quatre indicateurs :

- Nombre total de requêtes.
- Nombre d'erreurs HTTP 404.
- Adresse IP la plus active.
- Page la plus demandée.

Les valeurs dépendent des requêtes réellement effectuées.
L'adresse IP observée peut être celle de la passerelle Docker
et non celle du poste client.
Les statistiques sont réinitialisées lors du remplacement
du conteneur, puisque ses anciens journaux disparaissent.

## 8. Fonctionnalités bonus

À présenter si le temps le permet :

- La commande globale deployer.
- Le check GitHub Actions obligatoire.
- L'argument facultatif de stats.sh.

Documentation complémentaire :

- [Commande deployer](deployer.md)

## 9. Questions techniques — 3 minutes

Chaque membre doit pouvoir expliquer ses contributions
et les principales commandes du projet.

Questions à préparer :

- Quelle est la différence entre une image et un conteneur ?
- Pourquoi utiliser un Dockerfile ?
- Pourquoi le port 8081 est-il relié au port 80 ?
- Comment fonctionne le domaine scrubas.test ?
- Pourquoi deploy.sh exige-t-il une branche main propre ?
- Pourquoi utiliser git pull --ff-only ?
- Comment stats.sh exploite-t-il les journaux Apache ?
- Comment un conflit Git a-t-il été résolu ?
- Pourquoi utiliser Squash and merge ?
- Quelle est la différence entre un build réussi et
  un test fonctionnel réussi ?

## 10. Stratégie de secours

En cas de problème Internet ou GitHub :

- Présenter les preuves déjà enregistrées.
- Utiliser l'environnement de démonstration local
  et l'image Docker préchargée si disponibles.
- Expliquer précisément les opérations réalisées.
- Ne pas présenter une manipulation non exécutée comme réussie.

## 11. Validation finale du rendu

L'issue #13 a été clôturée après la revue indépendante
de nsemkoub-blip et la fusion de la PR #26
dans le commit `fb2633c`.

- [x] PR #23 fusionnée.
- [x] PR #24 fusionnée.
- [x] Dix captures du conflit collectées.
- [x] Rapport de validation finale disponible.
- [x] PR #26 fusionnée et issue #13 fermée.
- [x] Répartition des interventions entre les cinq membres confirmée.
- [ ] Environnement effectif de soutenance validé.
- [x] Répétition technique individuelle effectuée.
- [ ] Répétition collective chronométrée effectuée.
- [ ] Dépôt du lien sur Boostcamp par chaque membre.

### Résultats de la validation finale

| Indicateur | Résultat |
|---|---:|
| Cas de test | 43 |
| PASS | 42 |
| Dont PASS avec réserve | 5 |
| FAIL | 0 |
| BLOCKED | 0 |
| NOT RUN | 1 |

Version fonctionnelle testée : `2df2fe6`.

Le rapport de validation reste conservé dans son état historique.
Les modifications documentaires ultérieures ne constituent pas
une nouvelle exécution des 43 cas de test.

### Traitement des anomalies documentaires

| Anomalie | Traitement |
|---|---|
| A1 | Installation des outils et de Docker documentée |
| A2 | Message curl temporaire expliqué |
| A3 | Trois captures converties en PNG, pixels identiques |
| A4 | Contribution de sekiedo ajoutée |
| A5 | Historique conservé, aucune réécriture |
| A6 | Arborescence et liens documentaires actualisés |
| A7 | Résultats et preuves du conflit actualisés |

L'anomalie A5 concerne deux anciens messages de commit.
Le Squash and merge a préservé un historique conforme sur main.

La répétition collective et les dépôts individuels sur Boostcamp
restent à confirmer avant la clôture définitive de l'issue #14.


## 12. Résultats de la répétition technique

Date : 16 décembre 2026.
Environnement : Ubuntu WSL2 existant, Docker context default.
Version officielle testée : 2df2fe6.

Un nouveau clone du dépôt GitHub a été réalisé.
L'environnement Linux était déjà installé : ce test
ne constitue pas une installation sur un système neuf.

Trois clones ont été créés dans un atelier isolé :

- installation : clone depuis GitHub ;
- source : dépôt local sans remote ;
- serveur : clone dont l'origine est le dépôt source local.

### Résultats observés

| Vérification | Résultat |
|---|---|
| Clonage depuis GitHub | PASS |
| Résolution de scrubas.test | PASS, 127.0.0.1 |
| Premier déploiement | PASS, 4,243 secondes |
| Réponse HTTP initiale | PASS, HTTP 200 |
| Modification locale du titre | PASS |
| Commit de démonstration | 96eb1b6 |
| Récupération du nouveau commit | PASS |
| Redéploiement | PASS, 8,421 secondes |
| Remplacement du conteneur | PASS |
| Affichage du nouveau titre | PASS |
| Quatre requêtes vers l'accueil | HTTP 200 |
| Requête vers une page inexistante | HTTP 404 |
| Statistiques | PASS |
| Restauration du conteneur initial | PASS |

Les deux déploiements ont réussi après une première
tentative HTTP échouée pendant le démarrage d'Apache.

### Statistiques observées

```text
Requêtes : 7
Erreurs 404 : 1
IP la plus active : 172.17.0.1
Page la plus demandée : /
```

### Préservation de l'environnement

L'ancien conteneur site a été temporairement renommé.
Après les tests, le conteneur de démonstration a été supprimé
et le conteneur original a retrouvé son nom et son état arrêté.

Les autres conteneurs n'ont pas été modifiés.
Les journaux de démonstration ont été sauvegardés localement.

Aucune modification du site ni aucun commit de démonstration
n'ont été publiés sur le dépôt GitHub officiel.

### Limites

- Répétition collective chronométrée : non réalisée.
- Installation sur un système Linux entièrement neuf :
  non réalisée pendant cette répétition.
- Le rapport de validation finale n'était pas disponible
  lors de cette répétition ; il a depuis été intégré par la PR #26.
- La répartition des interventions a depuis été confirmée
  par les cinq membres.
