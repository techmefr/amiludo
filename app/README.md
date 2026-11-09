<p align="left">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../design/logo/amiludo-logo-horizontal-dark.png">
    <img src="../design/logo/amiludo-logo-horizontal.png" width="360" alt="amiLudo - La boîte">
  </picture>
</p>

# amiLudo — Flutter app (alpha)

Application Android, iOS et web. Flutter 3.47.9 / Dart 3.13.7. Code en couches fonctionnelles et techniques. Les maquettes HTML restent dans ../prototype.

## Lancer

```sh
flutter pub get
flutter run -d chrome
```

Pour les navigateurs, les composants SQLite et le worker Drift sont inclus dans web/. Les polices sont embarquées avec leurs licences OFL ; aucun chargement de police externe au démarrage.

## Vérifier

```sh
flutter analyze
flutter test
```

Après une modification des tables Drift : `dart run build_runner build`. Les sources générées sont versionnées pour que le projet se lance directement.

## Construire

À la racine du dépôt : `bash scripts/build_web.sh`. APP_BASE_PATH permet de changer le chemin public ; la valeur par défaut est /amiludo/app/. Le script produit un cache hors connexion à partir des fichiers compilés. Une première ouverture connectée et la fin du téléchargement sont nécessaires avant une utilisation sans réseau. Le navigateur peut effacer ses données : exporter une sauvegarde reste utile.

Android : `flutter build apk --debug` pour une installation de test, avec Android SDK et JDK 17. Le workflow GitHub produit cet APK en artefact. Il ne s’agit pas d’une version signée pour les boutiques. Le projet iOS nécessite macOS, Xcode et une identité de signature pour distribuer une application native ; il n’est pas compilé sur Linux.

## Périmètre réel

- Parties locales de 1 à 32 participants ; noms réutilisables et revanche.
- Scores décimaux et négatifs, manches, catégories, journal, annulation et rétablissement, classements et égalités, objectifs individuels et coopératifs, ressources et notes.
- Minuteur libre, temps par tour, réserves par joueur, incrément et pause ; réglages conservés par table.
- Dés polyédriques multiples, verrouillage, expressions et symboles ; tirage sécurisé, équipes, ordre, roue pondérée, pièce, nombres, sac sans remise et rôles secrets.
- Six modèles intégrés réellement utilisés et éditeur de modèles JSON.
- Historique réel, import/export de parties et modèles, CSV, sauvegarde complète, restauration et suppression confirmée.
- Univers Playroom / Cyberdeck / Orbital / Carnet, onze palettes, sept polices locales, formes, densité, lecture agrandie, animations, profils de style et import/export.
- Interface française et principaux contrôles en anglais. La traduction exhaustive et les tests de lecteurs d’écran restent à compléter.

- Ludothèque, amis, suggestions de jeux, souvenirs et partage de session en QR code animé.
- Salons à rejoindre par code, lien ou QR (même Wi‑Fi ou à distance), comptes facultatifs et soirées avec inscriptions.

Les tournois, les cadences avancées, les formules arbitraires et les intégrations ne sont pas implémentés. Le catalogue global distingue ces fonctionnalités planifiées.

## Fonctions en ligne

Elles sont facultatives : passer `--dart-define=SUPABASE_URL=…`, `--dart-define=SUPABASE_PUBLISHABLE_KEY=…` et `--dart-define=AMILUDO_LINK_BASE=…`. `scripts/build_web.sh` les lit depuis l’environnement. Sans ces valeurs, l’app reste locale.

Le salon Wi‑Fi demande les permissions réseau sur Android, et `NSLocalNetworkUsageDescription` sur iOS.

## Données et limites

Drift/SQLite enregistre un document de bibliothèque versionné dans une transaction ; les écritures sont sérialisées et les erreurs de sauvegarde sont visibles. Une sauvegarde incompatible est rejetée avant remplacement. Les changements de score peuvent être annulés après rechargement. Les outils aléatoires gardent leur résultat pendant leur ouverture ; leurs configurations ne constituent pas encore une bibliothèque de préréglages.

Les horloges utilisent une horloge monotone pendant l’exécution et un délai persistant pour la reprise. L’application ne promet pas d’alarme sonore lorsque le système suspend ou ferme le navigateur. Le maintien de l’écran allumé dépend des autorisations de la plateforme. La sélection par doigts dépend du matériel. Une roue pondérée affiche des secteurs égaux ; les poids modifient le tirage et sont explicitement indiqués dans son formulaire.

Une police de secours pour les symboles est également embarquée, et la roue respecte la réduction des animations.

Packs et builders : voir [PACKS.md](../docs/PACKS.md). Les calculs déclaratifs limités et la génération de personnages par listes/boosters sont disponibles dans l’alpha 0.2.0.

L’alpha 0.3.0 ajoute Playroom, une palette Confettis, des illustrations originales et des titres plus chaleureux. L’alpha 0.4.0 ajoute la ludothèque, les amis, les salons et les soirées.
