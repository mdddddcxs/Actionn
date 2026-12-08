# ACTION — Le savoir qui fait avancer.

Plateforme de vente de produits numériques (e-books PDF) pour la Côte d'Ivoire et l'Afrique
francophone. Paiement **Mobile Money uniquement** (Orange Money, MTN MoMo, Moov Money, Wave)
via **GeniusPay**, livraison automatique sur **WhatsApp Business Cloud API**.

## Sauvegarde GitHub privée

Depuis l’instance source : **Administration → Mise en ligne → Sauvegarde GitHub**. Connectez votre compte sur le site officiel GitHub, puis enregistrez la version vérifiée dans votre dépôt privé. Le code et les cinq guides initiaux sont inclus, jamais les secrets ou les données clients. Voir [GITHUB.md](./GITHUB.md) pour la copie Git portable et la restauration.

## Télécharger et rouvrir le site complet

**Administration → Mise en ligne → Télécharger le site complet (ZIP)**. L’archive préserve toutes les sous-arborescences et contient un inventaire vérifiable, les cinq PDF, les images et une copie des réglages éditoriaux. Extrayez tout avant d’ouvrir `OUVRIR.html` (aperçu public, hors ligne). `LIRE-EN-PREMIER.txt` explique comment démarrer la vraie application avec PostgreSQL et comment importer les dossiers dans un dépôt GitHub privé existant, sans écraser son historique.

Pour le lancement local complet, Docker Desktop / Compose v2 : `docker compose up -d --build --wait`, puis http://localhost:3030. Les accès sont créés sur VOTRE machine dans `.action-local/ACCES-LOCAL.txt`, jamais expédiés dans le ZIP. La variante Node + PostgreSQL est documentée dans le même guide.

Pour reconstruire la distribution depuis l’instance source : `npx tsx scripts/portable/capture-store.ts` capture le catalogue et les seuls réglages marchands exposés dans la vitrine ; `python3 scripts/package-vercel.py` fabrique et vérifie le ZIP. La copie HTML déjà livrée provient d’un véritable rendu navigateur. Après un changement visuel, sur un poste de fabrication avec Playwright + Chromium, démarrez la boutique sur 127.0.0.1:3000 puis régénérez-la avec `node --import tsx scripts/portable/capture-preview.mjs`. Le navigateur de capture n’est pas requis pour lancer le site ni pour ouvrir la copie fournie.

## Stack (scaffold respecté)

- Next.js 16 (App Router) + React 19 + TypeScript
- PostgreSQL via **Drizzle ORM** (compatible Supabase — voir `supabase/policies.sql`)
- Tailwind CSS v4 — charte : navy `#102B50`, blanc, bleu clair `#EAF1F8`, vert `#16A36A`
- Polices : Manrope Variable (titres) + Inter Variable (texte)

## Tout gérer sans toucher au code — `/admin/reglages`

- **Réglages du site** : textes du hero (sur-titre, titre, partie verte, texte), **affiche
  publicitaire** (image du hero, bannière finale, image « livraison WhatsApp » — remplaçables
  par upload), bandeau d'annonce (vide = masqué), numéro WhatsApp public.
- **Catégories** : créer, renommer, supprimer (bloquée si utilisée par des produits).
- **Ajouter un e-book** : `/admin/produits` → « + Nouveau produit » (titre, prix, description,
  couverture, aperçus, PDF privé). Tout est enregistré en base, aucune ligne de code à modifier.
- **Codes promo, commandes, clients, export CSV** : dans les onglets du même tableau de bord.

## Les 5 e-books (couvertures + PDF complets)

`node scripts/ebooks/build.mjs` régénère tout : couvertures photo (`public/covers/*.jpg`),
PDF illustrés dans le stockage privé (`private/pdfs/*.pdf`, 26 à 31 pages), 3 aperçus de pages
réelles par guide (`public/previews/`) et met à jour le catalogue (nombre de pages vérifié).
Le contenu de chaque guide se modifie dans `scripts/ebooks/content-*.mjs`.
Un PDF n'a pas d'animation : la richesse visuelle vient des photos, schémas, tableaux, graphiques,
scripts en bulles et checklists. Les animations sont sur le site (entrées en fondu, livres au survol).

## Campagnes : un lien par e-book

Chaque guide a sa page de pré-achat : `/commander/<slug>` (guide déjà sélectionné, paiement visible).
Dans l'admin → Produits, le bouton **« Lien campagne »** copie ce lien. Option : `?code=CODEPROMO`
applique automatiquement un code promo.

## E-mail de secours (numéro WhatsApp erroné)

- Le client peut laisser son e-mail à la commande ; il peut ensuite récupérer son lien avec son
  numéro **ou** son e-mail depuis la page de confirmation.
- Admin → commande : corriger le numéro / l'e-mail, générer un **lien de secours** et l'envoyer
  par e-mail (ouvre votre messagerie) ou sur WhatsApp. Fonctionne sans aucune configuration.
- Envoi automatique par e-mail en plus de WhatsApp : renseigner `RESEND_API_KEY` et `EMAIL_FROM`
  (compte Resend + domaine vérifié).

## Mise en ligne sur Vercel

Voir **[DEPLOIEMENT.md](./DEPLOIEMENT.md)** ou **Administration → Mise en ligne** pour obtenir le ZIP privé et le parcours depuis un téléphone. Aucune clé ni compte client n'est livré dans l'archive. Sans base distante la publication reste une vitrine explicite en lecture seule.

## Démarrage local

Node.js 22.x, PostgreSQL et les variables serveur dans `.env` (exemple : `.env.example`). Sur une **base neuve** : `npm ci`, `npx tsx scripts/prepare-database.ts`, puis `npm run dev`. Le secret de session et les premiers identifiants sont configurés par le propriétaire. Aucun compte administrateur par défaut.

## Ce qui fonctionne réellement (sans configuration externe)

- Boutique complète : accueil, catalogue (recherche instantanée, filtres, tri), fiches produits,
  FAQ, pages légales, contact (messages enregistrés et visibles dans l'admin).
- Achat express : formulaire court (nom, pays, WhatsApp, consentement), choix Mobile Money,
  code promo (`BIENVENUE10` : −10 %), commande enregistrée en base avec référence `ACT-XXXXXXXX`.
- Confirmation de commande avec suivi en temps réel, re-vérification serveur GeniusPay,
  liens de téléchargement temporaires (72 h) après vérification du numéro WhatsApp.
- Admin complet : tableau de bord (statistiques réelles), produits (CRUD + uploads),
  catégories, commandes (confirmation manuelle avec référence obligatoire, relance livraison,
  annulation), codes promo, clients, export CSV, journal d'audit.
- Stockage privé des PDF : cinq éditions incluses ; nouveaux téléversements dans le bucket privé Supabase sur Vercel.
- Sécurité : sessions admin signées HMAC + scrypt, rate limiting, validation Zod côté serveur,
  webhook HMAC vérifié (anti-rejeu 5 min, environnement, montant, devise, référence, idempotence),
  aucune donnée client accessible publiquement.

## Ce qui nécessite une configuration externe (clairement signalé dans l'UI)

| Intégration | Variables | État sans configuration |
| --- | --- | --- |
| GeniusPay | `GENIUSPAY_API_KEY`, `GENIUSPAY_API_SECRET`, `GENIUSPAY_WEBHOOK_SECRET`, `GENIUSPAY_BASE_URL` | Commandes enregistrées « en attente », finalisation manuelle admin. Le site l'affiche honnêtement. |
| WhatsApp Cloud API | `WHATSAPP_ACCESS_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_BUSINESS_ACCOUNT_ID`, `WHATSAPP_API_VERSION` | Livraisons marquées « en attente de configuration », relançables depuis l'admin. |
| Modèle WhatsApp approuvé | `WHATSAPP_TEMPLATE_NAME`, `WHATSAPP_TEMPLATE_LANGUAGE` | 3 variables de corps : `{{1}}` prénom, `{{2}}` titre, `{{3}}` lien. Approbation Meta requise. |
| Meta Pixel / CAPI | `NEXT_PUBLIC_META_PIXEL_ID`, `META_CAPI_TOKEN` | Aucun pixel chargé, aucun événement envoyé. |
| Numéro WhatsApp public | `NEXT_PUBLIC_WHATSAPP_NUMBER` | Boutons WhatsApp masqués ; formulaire de contact actif. |
| Fichiers PDF réels | Upload admin → stockage privé | Badge « PDF manquant », aucune fausse promesse de disponibilité. |

## GeniusPay — notes d'intégration (doc officielle geniuspay.ci/docs/api)

- Auth : headers `X-API-Key` / `X-API-Secret`. Base : `https://geniuspay.ci/api/v1/merchant`.
- **Restriction des moyens de paiement** : possible via `payment_method`
  (`wave`, `orange_money`, `mtn_money`, `moov_money`). ACTION n'envoie jamais `card`/`paystack`.
  La disponibilité réelle par pays dépend de l'activation du compte marchand — à confirmer
  auprès de GeniusPay (CI : Wave, MTN, Orange ; Moov selon activation).
- Montant minimum : 200 FCFA. Sandbox : clés `pk_sandbox_…` / `sk_sandbox_…`.
- Webhook : `X-Webhook-Signature = HMAC-SHA256(timestamp + "." + payload, whsec_…)` ;
  anti-rejeu 5 min ; événements `payment.success|failed|cancelled|expired|refunded`.
  Créer le webhook dans le dashboard GeniusPay → URL `https://votre-domaine/api/webhooks/geniuspay`.
- La confirmation repose sur webhook signé **ou** re-vérification `GET /payments/{reference}`.
  La redirection navigateur n'est jamais une preuve de paiement.

## Architecture

```
src/db/schema.ts            11 tables : settings, products, categories, customers, orders,
                            order_items, payments, deliveries, coupons, admins, audit_logs
src/lib/geniuspay.ts        Client API + vérification signature webhook
src/lib/whatsapp.ts         Cloud API (modèle approuvé, 3 variables)
src/lib/delivery.ts         Livraison idempotente + jetons hachés 72 h
src/lib/payments.ts         Application transactionnelle des statuts (verrous, doublons)
src/lib/marketing.ts        Meta CAPI (identifiants hachés SHA-256 uniquement)
src/app/api/checkout        Création commande + initiation paiement
src/app/api/webhooks/…      Confirmation officielle GeniusPay
src/app/api/download/…      Téléchargement privé sécurisé
src/app/admin/…             Tableau de bord protégé côté serveur
supabase/policies.sql       RLS prêtes pour la migration Supabase
```

Produits : `type` (`ebook` / `video` / `pack`) prêt pour les formations vidéo et offres groupées ;
`compare_at_price` pour les offres réelles ; produits complémentaires par catégorie.

## Mise en production — checklist

1. Renseigner les clés GeniusPay **sandbox**, créer le webhook, tester un paiement de bout en bout.
2. Faire approuver le modèle WhatsApp par Meta ; renseigner le jeton permanent.
3. Téléverser les vrais PDF via l'admin (stockage privé) et vérifier le nombre de pages.
4. Changer `ADMIN_PASSWORD` + `SESSION_SECRET`, définir `APP_URL` (domaine HTTPS).
5. Configurer le Pixel + CAPI (test event code), vérifier `Purchase` uniquement après paiement confirmé.
6. Migrer vers Supabase si souhaité : appliquer les migrations Drizzle, activer les sauvegardes,
   bucket privé `action-library-private`.
7. Passer les clés GeniusPay en **live** seulement après validation complète en sandbox.