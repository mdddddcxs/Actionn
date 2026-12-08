# Enregistrer ACTION sur votre GitHub

Le compte administrateur ACTION ne donne pas l’autorisation d’écrire sur GitHub. Connectez votre compte directement sur **github.com**. Ne communiquez pas votre mot de passe, vos codes à deux facteurs ni un jeton personnel à la boutique ou par messagerie.

## Sur téléphone, depuis l’aperçu source

1. Ouvrez **Administration → Mise en ligne → Sauvegarde GitHub** et touchez **Connecter mon compte GitHub**. Accès direct dans votre aperçu : `/connexion-admin?retour=github`.
2. Copiez le code à usage unique de votre propre session. Ouvrez **github.com/login/device**, vérifiez le domaine et autorisez **GitHub CLI** pour cette opération. Revenez à la page ACTION.
3. Vérifiez le pseudo GitHub affiché et le nom `action-boutique`, puis touchez **Enregistrer sur mon GitHub**. Le dépôt créé est privé. Un dépôt existant non créé par cet outil ne sera jamais écrasé : choisissez un autre nom si nécessaire.
4. La confirmation et le lien vers GitHub s’affichent après vérification de la branche `main`, de son commit et du caractère privé du dépôt.

Le code d’autorisation expire. S’il expire ou si le serveur redémarre, recommencez la connexion. Les fichiers temporaires de la CLI sont isolés de toute session système puis supprimés ; le jeton de travail n’est conservé ni en base, ni dans le dépôt, ni dans le navigateur. Le service abandonne la session après le transfert, lors d’une annulation ou à l’expiration. Vous pouvez aussi révoquer l’autorisation de GitHub CLI depuis https://github.com/settings/applications (cela peut affecter vos autres sessions CLI).

## Si le dépôt existant ne contient que les fichiers de la racine

Ne chargez pas le ZIP comme un simple fichier GitHub. Extrayez **tous** ses dossiers dans un dossier vide. Dans GitHub Desktop, clonez le dépôt privé existant (par exemple `mdddddcxs/ACTION`), copiez-y la totalité du contenu extrait sans créer un sous-dossier `ACTION/ACTION`, puis vérifiez la présence de `src/app/page.tsx`, `public/covers/`, `private/pdfs/`, `scripts/`, `supabase/` et `drizzle/`. Faites un commit sur la branche voulue et utilisez **Push origin**. Cette méthode conserve l’historique distant. Le navigateur GitHub limite à 100 les fichiers par téléversement ; sa sélection mobile peut omettre les dossiers. Le bouton automatisé de l’admin crée, lui, un dépôt neuf et ne prend pas possession d’un dépôt homonyme existant.

## Contenu de la sauvegarde

Liste blanche : sources Next.js, bibliothèques, schéma et migrations Drizzle, dépendances verrouillées, ressources graphiques, documentation de déploiement, les **cinq e-books initiaux** et leurs extraits. Le dépôt doit rester privé : ce n’est pas un site GitHub Pages. Le fichier `.env.example` contient des noms de variables, pas leurs valeurs.

Exclus : les vrais `.env`, `.vercel`, les clés, les sessions, l’historique de commandes, les clients, les exports de base et les nouveaux fichiers téléversés par les utilisateurs. Cette opération n’est **pas** une sauvegarde de la base PostgreSQL ou de Supabase Storage, ni un déploiement Vercel. Les sauvegardes de ces services restent distinctes.

## Copie portable et restauration

Depuis l’admin de l’instance source, téléchargez la **copie Git (.bundle)** ou le ZIP du projet. Le bundle se restaure hors ligne : `git clone --branch main action-boutique.bundle action-boutique`. Le ZIP doit être décompressé ; envoyer le ZIP seul sur GitHub ne crée pas un dépôt source utilisable par Vercel.

Sur votre ordinateur, une autre méthode est de restaurer le bundle, d’ouvrir ce dossier, de vous connecter avec `gh auth login` puis d’exécuter `gh repo create action-boutique --private --source=. --remote=github --push`. Cette commande crée un nouveau dépôt privé dans votre compte. Une fois celui-ci vérifié, vous pourrez l’importer dans Vercel ou le relier à votre projet Vercel existant.

## Maintenance de l’instance source

Pour préparer une nouvelle version : `python3 scripts/github-snapshot.py`. Ce script reconstruit le ZIP, ajoute uniquement les fichiers autorisés dans une copie Git isolée, vérifie le bundle et teste un clonage hors ligne. Il conserve l’historique des snapshots précédents. Les résultats, hors de `public/`, sont dans `private/releases/`.

Le transfert assisté nécessite Git et GitHub CLI sur l’hôte source. Le CLI officiel est détecté dans le PATH ou `~/.local/bin` ; sur l’aperçu Linux x64, son installateur vérifie la somme SHA-256 de la distribution avant utilisation. Les fonctions Vercel ne lancent pas ce processus interactif ; faites la sauvegarde depuis l’instance qui possède réellement le projet et le bundle. Aucun jeton GitHub n’est nécessaire pour exploiter la boutique. Facultatif : un `GITHUB_TOKEN` serveur préautorisé peut servir à identifier directement le compte ; ne jamais le préfixer par `NEXT_PUBLIC_` ni le committer.
