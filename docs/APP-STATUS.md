<p align="left">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../design/logo/amiludo-logo-horizontal-dark.png">
    <img src="../design/logo/amiludo-logo-horizontal.png" width="360" alt="amiLudo - La boîte">
  </picture>
</p>

# Application — état réel

Alpha **0.4.0**. Nom : amiLudo. Le code Flutter est dans `app/`, l’application web est publiée sous `/app/`, et les anciennes maquettes restent à la racine du site.

## Disponible

- **Partie** :
  - scores locaux, manches, catégories, objectifs ;
  - journal annulable, ressources et statuts, notes ;
  - horloges par table, outils de hasard, équipes par noms, joueurs du salon ou doigts ;
  - outil Temps en plein écran : minuteur, chronomètre avec temps intermédiaires, sablier retournable au toucher, au balayage ou par retournement physique sur Android/iOS et dans les navigateurs compatibles (formes arrondie/anguleuse, écoulement visible ou remplissage simple), horloge face à face avec incrément. Le sablier conserve la quantité de sable lors du retournement. Le capteur est désactivable, filtré contre les secousses et arrêté hors de l’écran actif. Dans le navigateur, le bouton « Activer les mouvements » demande l’autorisation lorsqu’elle est requise ; les lectures absentes ou refusées sont signalées, et le geste tactile reste disponible. Les modes et leur état sont sauvegardés localement.
- **Personnalisation** : thèmes et profils, builders de packs (dés, rôles, calculs déclaratifs, personnages par listes ou boosters) et galerie installable. Voir [PACKS.md](PACKS.md).
- **Ludothèque et amis** :
  - étagères de jeux, profils d’amis avec goûts, temps disponible et avis par jeu ;
  - suggestions « On joue à quoi ce soir ? » ;
  - souvenirs avec photos et galerie chiffrée.
- **Partage hors ligne** : session complète en QR code animé à codage fontaine.
- **Salons** :
  - code court, QR ou lien ;
  - même Wi‑Fi sans serveur, avec découverte UDP et WebSocket ;
  - ou à distance par Supabase Realtime ;
  - l’hôte accepte ou refuse chaque joueur.
- **Comptes facultatifs** :
  - inscription, connexion par mot de passe ou par lien magique (lien ou code reçu par e-mail) ;
  - mot de passe oublié, changement de mot de passe, prénom ;
  - le rôle `admin` est porté par `app_metadata.role`, que seul le serveur peut attribuer ;
  - écran « Gérer les comptes » réservé aux admins : liste, invitation par e-mail, rôle admin, blocage, suppression. Une action sur son propre compte est refusée.
- **Soirées** : date, lieu, places, jeux prévus, réponses oui / peut-être / non, liste d’attente, invitation par lien, code ou QR. Sans serveur, l’hôte note les réponses.
- **Stockage** : SQLite, historique, CSV et sauvegardes JSON.

Le catalogue compte **170 fonctions : 113 cochées, 57 prévues ou incomplètes**. Les trois packs initiaux sont des exemples originaux du projet. La publication communautaire passe par la relecture des pull requests.

## Serveur

Projet Supabase facultatif, fourni au build par `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` et `AMILUDO_LINK_BASE` (variables du dépôt GitHub dans la CI).

Côté base, le schéma est dans `server/supabase/migrations` :
- table `evenings` protégée par RLS ;
- fonctions `publish_evening`, `get_evening` et `answer_evening`, réservées aux comptes connectés ;
- fonction Edge `admin-users` (`server/supabase/functions`) : elle vérifie le rôle admin de l’appelant, puis passe par l’API d’administration de Supabase Auth.

Sans ces variables, l’app reste entièrement locale. Le salon Wi‑Fi n’existe pas dans le navigateur.

## Vérifications

- **Tests** : 203 tests Flutter, plus 6 tests navigateur pour les mouvements physiques, les autorisations, le refus et l’absence de capteur. Ces derniers se lancent avec `flutter test --platform chrome test/browser_motion_test.dart` depuis `app/`.
  - Partie, hasard et données : scores, imports, stockage, temps, tirages, profils, packs, ludothèque, amis, suggestions, souvenirs, partage QR.
  - Salons : protocole, puis vrais sockets en boucle locale.
  - Soirées, comptes, gestion des comptes et liens.
  - Un test d’architecture vérifie les dépendances entre couches.
- **CI** : le workflow analyse le code et lance les tests avant de compiler le web et l’APK Android.
- **Version en ligne contrôlée** : la page répond, le bundle pointe vers le bon projet Supabase, les réglages d’auth sont joignables, et un appel anonyme aux soirées est refusé.

Restent à faire :
- les essais sur vrais téléphones : découverte Wi‑Fi, caméra, multitouch, veille, sons, vibrations ;
- Safari et les lecteurs d’écran.

## Limites connues

**Salons** :
- le code du salon est le seul contrôle d’accès ;
- le canal à distance est public et le WebSocket local n’est pas chiffré.

Un secret d’hôte et des canaux privés sont prévus avant une ouverture large (voir la feuille de route).

**E-mails de compte** :
- ils partent par l’envoi intégré de Supabase : 2 e-mails par heure, en anglais ;
- le plan gratuit n’autorise pas les modèles personnalisés sans SMTP dédié ;
- les modèles français aux couleurs d’amiLudo sont prêts : `python3 server/supabase/auth_emails.py` produit le JSON à envoyer sur `/v1/projects/<ref>/config/auth` une fois le SMTP configuré.

**Données** :
- le document `Workspace` regroupe toutes les données de l’appareil et il est réécrit à chaque modification ;
- un découpage par fonctionnalité est prévu.

**Traduction** : l’anglais est partiel, et certains textes et messages d’erreur restent en français.

**Règles et calculs** :
- les règles distantes sont des liens, sans analyse des livrets ;
- les calculs disponibles ne vérifient pas toutes les règles d’un jeu ;
- une partie garde la copie de son pack.

**Plateformes** :
- iOS natif demande macOS, Xcode et une signature Apple, et n’est pas distribué. Le site est utilisable sur iPhone et iPad.
- Les APK sont des versions de test : exporter une sauvegarde avant toute mise à jour.
- Aucune alarme en arrière-plan n’est garantie.

Les identifiants de stockage, les formats de fichiers et les paquets natifs historiques sont conservés pour la continuité des données.
