# Publier ACTION sur Vercel

**Copie complète et portable :** récupérez `ACTION-site-complet.zip` dans **Administration → Mise en ligne**. Extrayez tous les dossiers ensemble. `OUVRIR.html` donne un aperçu hors ligne ; `LIRE-EN-PREMIER.txt` explique la restauration complète depuis une base neuve. `MANIFESTE.json` permet de contrôler les fichiers avec `node scripts/portable/verifier.mjs`. Un ZIP contenant uniquement des fichiers racine, ou seulement les cinq PDF, ne suffit pas au déploiement. Gardez le dépôt et cette archive privés.

## Depuis un téléphone, sans terminal

1. Dans l’aperçu ACTION, ouvrez **Administration → Mise en ligne → Télécharger le projet ZIP**. Ce fichier est **privé** : il contient les cinq livres complets. Ne le mettez ni dans `public/` ni dans un dépôt Git public.
2. Connectez-vous à **votre compte Vercel** sur https://vercel.com/drop et importez l’archive complète comme **projet Next.js**, pas comme site statique. Autre possibilité : importer un dépôt Git **privé** depuis https://vercel.com/new. La racine contient `package.json` et `vercel.json`. Utilisez Node.js 22.x (22.13 ou plus récent).
3. Sans base distante, l’URL fournie ouvre une **vitrine en lecture seule**. Les couvertures, les fiches et leurs extraits sont accessibles. Pas de formulaire client, de paiement, de connexion admin ni de PDF complet public. La route de santé du commerce répond 503 en mode vitrine, intentionnellement.
4. Pour activer la boutique, configurez les variables de **Production** ci-dessous dans Vercel → Settings → Environment Variables, puis **Deployments → Redeploy**. La première publication configurée prépare les tables, les 5 éditions et l’admin. Aucune commande ni donnée client de test ne sera copiée.
5. Ouvrez **votre domaine Vercel** suivi de `/connexion-admin`, puis **Produits → Modifier → Ouvrir et relire le PDF**. Le compte Vercel et le compte ACTION sont deux comptes distincts. Le mot de passe du prototype n’est pas déployé.

## Variables serveur

| Variable | Valeur attendue |
| --- | --- |
| `DATABASE_URL` | Connexion PostgreSQL hébergée d’une **base dédiée neuve**. Pour Supabase : Project → Connect → **Session Pooler**, port 5432, URL avec TLS `sslmode=require`. Ne jamais utiliser l’adresse locale de l’aperçu. La variable Marketplace `POSTGRES_URL` est aussi reconnue. |
| `DATABASE_URL_UNPOOLED` | Optionnelle si `DATABASE_URL` utilise déjà une connexion de session. Si vous utilisez le pooler transactionnel au runtime, renseignez ici une connexion de session dédiée pour les migrations. |
| `SESSION_SECRET` | Secret aléatoire et stable (au moins 32 caractères, généré avec un gestionnaire de mots de passe). Ne pas utiliser le mot de passe administrateur. |
| `ADMIN_EMAIL` et `ADMIN_PASSWORD` | Votre adresse, et un **nouveau mot de passe unique** d’au moins 12 caractères. Lus uniquement pour initialiser le premier administrateur d’une base neuve. Le mot de passe est haché avec scrypt. Une fois le compte créé, le mot de passe initial peut être retiré des variables. |
| `SUPABASE_URL` et `SUPABASE_SECRET_KEY` | Requises pour déposer **de nouveaux fichiers** depuis l’admin sur Vercel. L’ancienne clé `SUPABASE_SERVICE_ROLE_KEY` est aussi acceptée. Ces clés restent exclusivement côté serveur. Ne jamais utiliser le préfixe `NEXT_PUBLIC_`. |
| `APP_URL` | En cas de domaine personnalisé : origine définitive en HTTPS, sans chemin. Sinon le domaine de production Vercel est utilisé pour les retours et les liens de livraison. |

Les secrets se saisissent dans Vercel, jamais dans la conversation ni dans un fichier versionné. Garder Production et Preview séparées. Les previews Vercel sont toujours en mode catalogue.

## Après avoir rattaché un déploiement temporaire

Le lien confidentiel « Claim deployment » fourni par Vercel rattache l’aperçu à votre espace. Il n’importe ni la base locale ni les secrets. Une publication CLI temporaire contient le résultat du build, pas forcément un dépôt source relié. **Pour activer la boutique, faites un nouveau build depuis le projet source**, après avoir configuré les variables : reliez votre dépôt privé au projet revendiqué, ou exécutez `npx vercel link` depuis le ZIP décompressé, sélectionnez ce projet, puis `npx vercel deploy --prod`. Un simple redéploiement des anciens fichiers précompilés ne lance pas les migrations. Pour un parcours sans terminal, l’import du ZIP dans Vercel Drop connecté crée un projet source distinct ; ajoutez-y les variables puis relancez son build.

## Fonctionnement du déploiement

- Vercel détecte Next.js App Router. Le fichier `vercel.json` lance `scripts/vercel-build.mjs`. TypeScript n’est pas ignoré pendant le build.
- `drizzle/` contient les migrations **versionnées**. L’initialisation prend un verrou PostgreSQL pour éviter les installations concurrentes. **Aucun `push --force`**. Les tables de l’application ont RLS activée, sans accès par Data API anonyme. Le backend utilise une connexion PostgreSQL privée avec les droits nécessaires, jamais un compte applicatif public.
- Le catalogue initial n’est importé qu’une fois. Aucun redéploiement ne réinitialise les prix, les contenus, les comptes, les ventes ou les coupons. Si la base existe déjà sans journal Drizzle, l’installation s’arrête plutôt que d’écraser les données.
- Une base existante contenant de vraies commandes requiert une migration **privée** planifiée, une sauvegarde vérifiée et une reprise de l’historique de schéma. Le ZIP n’est pas une sauvegarde de cette base.
- Les cinq éditions initiales restent dans `private/pdfs`, incluses dans les fonctions par `outputFileTracingIncludes`. Elles ne sont jamais servies par le CDN public. Le bootstrap vérifie les fichiers avant de les déclarer présents.
- Les nouveaux fichiers vont dans le bucket **privé** `action-library-private` de Supabase. Le build configuré vérifie/crée le bucket. Ne pas lui ajouter de policy publique de lecture ou d’écriture. L’admin dépose directement le fichier sur une URL d’upload signée ; le serveur contrôle taille et signature binaire avant de le rattacher à la fiche. Les gros PDF (jusqu’à 30 Mio) ne traversent donc pas la limite de requête des fonctions Vercel.
- L’aperçu conserve le mode disque local. Vercel n’essaie **jamais** de modifier le disque local pendant une requête. Sans stockage connecté, les PDF initiaux restent lisibles ; le nouvel upload est clairement bloqué.
- Un lien payant doit passer les vérifications de commande, de jeton, de durée et de quota. Pour un fichier Supabase seulement, la route délivre ensuite une URL signée très courte. Les images publiques n’ont pas accès au préfixe privé des livres.

## Paiement et livraison

Renseigner les vraies clés GeniusPay **sandbox** et déclarer `https://VOTRE-DOMAINE/api/webhooks/geniuspay`. Faire confirmer les opérateurs Mobile Money autorisés par votre compte marchand. Tester une transaction complète (et l’échec) avant la production. Activer les identifiants WhatsApp et le modèle approuvé ; pour l’e-mail, activer Resend avec un expéditeur vérifié. Sans ces identifiants, aucun paiement, SMS, e-mail ou message WhatsApp externe n’est simulé comme réel.

## Depuis un ordinateur

Après connexion à votre compte : `npx vercel login`, `npx vercel link`, puis `npx vercel deploy --prod`. Un fichier `.env` local **n’est pas** transféré. Pour l’automatisation, utiliser le coffre de secrets du CI pour `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID`.

L’option officielle `npx vercel deploy --temporary` peut publier un aperçu à réclamer, sans authentification. Ne la lancer que depuis une copie du projet dépourvue de `.env` et de toute donnée client. Le lien de réclamation est confidentiel et l’aperçu expire s’il n’est pas rattaché à un compte. Un build temporaire ne remplace pas la configuration d’une base hébergée ni la publication du projet source pour ses mises à jour.

## Contrôle avant campagne

- L’accueil, les cinq couvertures, les fiches et les aperçus s’affichent sur le domaine final.
- En mode boutique, `/api/health` répond `200` avec `ok: true` ; `/admin` exige une session ; `/private/pdfs/...` reste inaccessible.
- Un guide ajouté depuis l’admin reste présent après un redéploiement. Une commande impayée n’ouvre pas de téléchargement.
- Tester les notifications avec les fournisseurs. Vérifier sauvegardes, consentements, politique de confidentialité, CGV et offre d’hébergement autorisant l’usage commercial avant de lancer la campagne.
