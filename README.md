# Poillissime

Application mobile Flutter offline pour gerer une association d epargne et de
credit avec un administrateur unique.

## MVP inclus

- Creation du compte admin, connexion par mot de passe ou PIN, session locale.
- Stockage offline Hive chiffre avec cle conservee dans secure storage.
- CRUD membres avec photo optionnelle.
- Cotisations avec historique, filtres par mois/date, modification et suppression.
- Credits, remboursements, solde restant et statut automatique.
- Page detail membre avec resume financier complet.
- Reunions, prise de presence, retards, absences et cotisation par reunion.
- Amendes automatiques: retard 500 FBU, absence 1000 FBU.
- Onglet amendes avec filtres et paiement.
- Export PDF global, individuel et reunion.
- Navigation par drawer lateral.
- Dashboard avec caisse estimee, epargne, credits, amendes et presences.

## Commandes utiles

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Le build Android peut demander l acces a `dl.google.com` pour telecharger les
artefacts Gradle/AndroidX manquants.
