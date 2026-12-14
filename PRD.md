# PRD — STL Export PLUS

## 1. Contexte et problème

L'utilisateur exporte ses pièces SketchUp en STL pour l'impression 3D avec le
plugin open source `skp_to_dxf` (modifié pour proposer STL par défaut). Chaque
export passe par plusieurs boîtes de dialogue, le format est uniquement ASCII,
les objets cachés sont exportés, les objets en miroir sortent retournés et
aucun contrôle des solides n'est fait.

## 2. Utilisateurs et usages

- Concepteur de pièces techniques pour l'impression 3D, modèles souvent
  dessinés en mètres à l'échelle x1000 (1 m dans SketchUp = 1 mm réel).
- Usage : sélectionner la pièce finie (solides déjà combinés), un clic,
  choisir le nom du fichier, ouvrir le STL dans le trancheur.

## 3. Objectifs et critères de succès

- Export en un clic avec les derniers réglages.
- Fichier STL directement utilisable : bonne échelle, normales vers
  l'extérieur, rien de caché exporté.
- Signaler les problèmes (objets non fermés) sans bloquer l'export.

## 4. Périmètre

**Inclus** : export STL d'une sélection en un seul fichier, binaire ou ASCII,
choix de l'unité, pose au sol dans le fichier, fenêtre de réglages,
signalement des objets non fermés.

**Exclu** : DXF ; un fichier par objet ; opérations booléennes (les solides à
soustraire de Solid Batch / Solid Progress sont du ressort de l'utilisateur :
décision du 2026-12-14) ; modification du modèle ; réparation des faces
retournées.

## 5. Exigences fonctionnelles

| ID | Exigence | Priorité | Statut |
|----|----------|----------|--------|
| EF-01 | Rien de sélectionné : message d'erreur, pas d'export | indispensable | livrée en v1.0.0 |
| EF-02 | Toute la sélection dans un seul fichier STL | indispensable | livrée en v1.0.0 |
| EF-03 | Fenêtre d'enregistrement Windows, dossier du `.skp` ; modèle non enregistré : dossier au choix | indispensable | livrée en v1.0.0 |
| EF-04 | Nom proposé commençant par le nom du `.skp` | important | livrée en v1.0.0 |
| EF-05 | Fichier existant : confirmation avant remplacement | indispensable | livrée en v1.0.0 |
| EF-06 | Unité par défaut = unité du modèle (1 = 1), sans facteur d'échelle ; autres unités au choix | indispensable | livrée en v1.0.0 |
| EF-07 | Format binaire ou ASCII au choix | indispensable | livrée en v1.0.0 |
| EF-08 | Pose au sol facultative : chaque objet ou toute la sélection, dans le fichier seulement, groupes déplacés entiers | important | livrée en v1.0.0 |
| EF-09 | Objets cachés, sur balise masquée ou dossier de balises masqué : ignorés | indispensable | livrée en v1.0.0 |
| EF-10 | Objets en miroir : orientation des faces corrigée | indispensable | livrée en v1.0.0 |
| EF-11 | Objet non fermé : exporté avec avertissement | important | livrée en v1.0.0 |
| EF-12 | Groupes et composants imbriqués : pas de fusion | indispensable | livrée en v1.0.0 |
| EF-13 | Fenêtre d'erreurs seulement s'il y a des problèmes | important | livrée en v1.0.0 |
| EF-14 | Bouton « Export » et bouton « Settings » (barre d'outils + menu Extensions) | indispensable | livrée en v1.0.0 |
| EF-15 | Réglages et taille de la fenêtre gardés entre les sessions | indispensable | livrée en v1.0.0 |
| EF-16 | Icône « STL+ » lisible | souhaitable | livrée en v1.0.0 |

## 6. Exigences non fonctionnelles

| ID | Exigence |
|----|----------|
| NF-01 | SketchUp 2021 (Ruby 2.7, Chrome 64) ; 2017 à 2027 plus tard |
| NF-02 | Libellés à l'écran en anglais |
| NF-03 | Le modèle n'est jamais modifié par l'export |
| NF-04 | Fichier écrit entier ou pas du tout (un fichier existant n'est remplacé que par un fichier complet) |
| NF-05 | Licence compatible avec une publication publique (MIT + mention Apache 2.0 de skp_to_dxf) |

## 7. Contraintes et dépendances

- Code d'export repris de `skp_to_dxf` (Apache 2.0), mention dans
  `THIRD_PARTY_NOTICES.md`.
- Logique de pose au sol reprise de Place to Ground (même auteur), appliquée
  au fichier et non au modèle.
- Aucune dépendance externe.

## 8. Critères d'acceptation

- EF-06 : un cube de 10 dans un modèle en mètres donne des coordonnées de 0
  à 10 dans le fichier (test automatique).
- EF-07 : binaire = 84 + 50 octets par triangle ; ASCII commence par
  `solid` (test automatique).
- EF-08 : deux objets à des hauteurs différentes sont tous deux à Z = 0
  (chaque objet) ou gardent leur écart (toute la sélection) ; le modèle
  n'a pas bougé (test automatique).
- EF-09, EF-10, EF-11, EF-12 : tests automatiques (volume signé positif,
  objets cachés absents, avertissement avec le nom de l'objet).
- EF-01, EF-03, EF-05, EF-13, EF-14, EF-15 : test manuel dans SketchUp.

## 9. Questions ouvertes et décisions

- 2026-12-14 : moteur = code de skp_to_dxf corrigé, plutôt que l'export
  STL intégré de SketchUp (pas de contrôle des objets cachés, de la pose au
  sol sans modifier le modèle ni des avertissements).
- 2026-12-14 : solides à soustraire non traités (l'utilisateur exporte des
  solides finis).
- 2026-12-14 : pose au sol dans le fichier seulement, deux modes.
- 2026-12-14 : test manuel OK (EF-01, EF-03, EF-05, EF-13 à EF-15), dont la confirmation de Windows avant de remplacer un fichier.
- Ouvert : barre de progression pour les très gros modèles, si nécessaire.

## 10. Historique des livraisons

| Date | Version | Exigences livrées |
|------|---------|-------------------|
| 2026-12-14 | v1.0.0 | EF-01 à EF-16, NF-01 à NF-05 (première version, SketchUp 2021) |
