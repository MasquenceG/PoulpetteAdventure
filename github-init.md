# 🔗 Connecter GitHub à Azure — guide pas à pas

Ce guide explique comment relier ce dépôt GitHub à ta Static Web App Azure
`swa-poulpetteadventure` (groupe de ressources `rg-minisites`) pour que les
déploiements se fassent automatiquement. **À faire une seule fois, ~10 minutes.**

> ✅ **C'est déjà fait.** Le secret est en place et les deux environnements sont
> alimentés : `staging` depuis le 29 août 2026, `main` (production) depuis le
> 2 septembre 2026. Ce guide reste ici pour référence — utile si le jeton doit
> être réinitialisé, ou si le dépôt est recréé un jour.

## Comment ça marche (en 2 phrases)

À chaque push sur les branches `staging` ou `main`, GitHub Actions (la « pipeline »,
déjà écrite dans `.github/workflows/deploy.yml`) construit le jeu puis l'envoie vers
Azure. Pour avoir le droit de le faire, la pipeline a besoin d'un **jeton de
déploiement** secret que tu vas copier d'Azure vers GitHub.

## Étape 1 — Récupérer le jeton de déploiement dans Azure

1. Va sur [portal.azure.com](https://portal.azure.com) et connecte-toi.
2. Dans la barre de recherche en haut, tape `swa-poulpetteadventure` et clique sur la
   Static Web App.
3. Dans la page de la Static Web App, clique sur le bouton **« Gérer le jeton de
   déploiement »** (ou *Manage deployment token*) en haut de la vue d'ensemble.
4. Copie le jeton affiché (longue chaîne de caractères). ⚠️ Ne le colle nulle part
   d'autre que dans l'étape 2 — c'est un secret.

## Étape 2 — Enregistrer le jeton comme secret dans GitHub

1. Va sur la page du dépôt : `https://github.com/MasquenceG/PoulpetteAdventure`.
2. Clique sur l'onglet **Settings** (roue dentée, tout à droite).
3. Dans le menu de gauche : **Secrets and variables** → **Actions**.
4. Clique sur le bouton vert **New repository secret**.
5. Remplis :
   - **Name** : `AZURE_STATIC_WEB_APPS_API_TOKEN` (exactement ce nom, copie-colle-le)
   - **Secret** : colle le jeton copié à l'étape 1.
6. Clique **Add secret**.

C'est tout pour la connexion ! 🎉

## Étape 3 — Vérifier que ça fonctionne

1. Quand une des branches `staging` ou `main` reçoit un push, va dans l'onglet
   **Actions** du dépôt GitHub.
2. Tu verras un workflow « Deploy to Azure Static Web Apps » en cours (rond jaune),
   puis réussi (✅ vert) au bout de 2-3 minutes.
3. Retourne sur la Static Web App dans le portail Azure → **Environnements** :
   - le push sur `staging` crée/alimente l'environnement nommé **staging** ;
   - le push sur `main` alimente l'environnement de **production**.
4. Les URLs du jeu sont affichées dans cette même page « Environnements ».

## En cas de problème

| Symptôme | Cause probable | Solution |
| --- | --- | --- |
| Workflow rouge ❌ avec une erreur mentionnant `deployment token` | Secret absent ou mal nommé | Refaire l'étape 2 en vérifiant le nom exact `AZURE_STATIC_WEB_APPS_API_TOKEN` |
| Workflow rouge sur l'étape « Build » | Erreur de compilation du jeu | Me montrer le log de l'onglet Actions, je corrigerai |
| Le jeu ne s'affiche pas à l'URL | Mauvais environnement regardé | Vérifier la page « Environnements » de la SWA : staging et production ont des URLs différentes |
| Jeton compromis / fuité | — | Dans Azure, « Gérer le jeton de déploiement » → **Réinitialiser**, puis refaire l'étape 2 avec le nouveau jeton |

## Rappel du fonctionnement des branches

- `staging` → environnement **staging** (on y déploie toujours en premier).
- `main` → **production** (uniquement quand tu me demandes de passer en prod ;
  je fusionnerai alors `staging` dans `main`).
- Les branches `claude/...` sont les branches de travail des sessions Claude
  Code : elles ne déclenchent aucun déploiement, elles sont mergées dans
  `staging` une fois le travail validé.
- Les branches `assets/...` transportent les sprites produits par la session
  locale ; elles ne déploient rien non plus.
