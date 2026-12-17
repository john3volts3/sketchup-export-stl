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
  vérifier l'état de la sélection, choisir le nom du fichier, ouvrir le
  fichier dans le trancheur (Bambu Studio surtout, aussi PrusaSlicer,
  OrcaSlicer, Snapmaker Orca).

## 3. Objectifs et critères de succès

- Export en un clic avec les derniers réglages.
- Fichier STL directement utilisable : bonne échelle, normales vers
  l'extérieur, rien de caché exporté.
- Signaler les problèmes (objets non fermés) avant l'export, sans le bloquer.
- Éviter l'import répétitif dans le trancheur (v1.2.0).

## 4. Périmètre

**Inclus** : export STL (binaire ou ASCII) ou 3MF (objets séparés, couleurs)
d'une sélection en un seul fichier, choix de l'unité, pose au sol dans le
fichier, fenêtre d'export unique, état de la sélection, ouverture dans le
trancheur.

**Exclu** : macOS (décision du 2026-12-15 : Windows seulement) ; DXF ; OBJ, STEP, AMF ; projet Bambu Studio complet (filaments,
réglages : format propriétaire, décision du 2026-12-14) ; un fichier par
objet ; opérations booléennes (les solides à
soustraire de Solid Batch / Solid Progress sont du ressort de l'utilisateur :
décision du 2026-12-14) ; modification du modèle ; réparation des faces
retournées.

## 5. Exigences fonctionnelles

| ID | Exigence | Priorité | Statut |
|----|----------|----------|--------|
| EF-01 | Rien de sélectionné : pas d'export. v1.0.0 : message d'erreur ; v1.2.0 : la fenêtre s'ouvre avec la ligne rouge « 0 objects selected. » et les boutons d'export grisés | indispensable | livrée en v1.0.0, modifiée en v1.2.0 |
| EF-02 | Toute la sélection dans un seul fichier STL | indispensable | livrée en v1.0.0 |
| EF-03 | Fenêtre d'enregistrement Windows, dossier du `.skp` ; modèle non enregistré : dossier au choix | indispensable | livrée en v1.0.0 |
| EF-04 | Nom proposé commençant par le nom du `.skp` | important | livrée en v1.0.0 |
| EF-05 | Fichier existant : confirmation avant remplacement | indispensable | livrée en v1.0.0 |
| EF-06 | Unité par défaut = unité du modèle (1 = 1), sans facteur d'échelle ; autres unités au choix | indispensable | livrée en v1.0.0 |
| EF-07 | Format STL binaire ou ASCII au choix (3MF : EF-17) | indispensable | livrée en v1.0.0 |
| EF-08 | Pose au sol facultative : chaque objet ou toute la sélection, dans le fichier seulement, groupes déplacés entiers | important | livrée en v1.0.0 |
| EF-09 | Objets cachés, sur balise masquée ou dossier de balises masqué : ignorés | indispensable | livrée en v1.0.0 |
| EF-10 | Objets en miroir : orientation des faces corrigée | indispensable | livrée en v1.0.0 |
| EF-11 | Objet non fermé : exportable, signalé (v1.2.0 : avant l'export, EF-21) | important | livrée en v1.0.0, modifiée en v1.2.0 |
| EF-12 | Groupes et composants imbriqués : pas de fusion | indispensable | livrée en v1.0.0 |
| EF-13 | Fenêtre d'erreurs après l'export seulement s'il y a des problèmes | important | livrée en v1.0.0, remplacée en v1.2.0 par EF-21 |
| EF-14 | Bouton « Export » et bouton « Settings » (barre d'outils + menu Extensions) | indispensable | livrée en v1.0.0, remplacée en v1.2.0 par EF-20 |
| EF-15 | Réglages et taille de la fenêtre gardés entre les sessions | indispensable | livrée en v1.0.0 |
| EF-16 | Icône « STL+ » lisible | souhaitable | livrée en v1.0.0, remplacée en v1.3.0 par EF-22 |
| EF-17 | Export 3MF : un objet nommé par élément de la sélection, sommets partagés ; unité « millimeter » avec les mêmes nombres que le STL (même taille dans le trancheur) | important | livrée en v1.2.0 |
| EF-18 | Couleurs 3MF (case Colors) : couleur de la face, sinon héritée du groupe/composant, sinon couleur de face par défaut ; aucune couleur si rien n'est peint | important | livrée en v1.2.0 |
| EF-19 | Ouverture du fichier dans le trancheur après l'export : trancheurs installés détectés (Bambu Studio, PrusaSlicer, OrcaSlicer, Snapmaker Orca) ou autre programme choisi | important | livrée en v1.2.0 |
| EF-20 | Un seul bouton : la fenêtre d'export (réglages) s'ouvre au clic, boutons Cancel / Export only / Export then open in <trancheur> ; plus de question après l'export | indispensable | livrée en v1.2.0 |
| EF-21 | Ligne d'état de la sélection en haut de la fenêtre : rouge (0 objet), verte (N objets, tous solides), orange (N objets, M non solides) ; suit la sélection | important | livrée en v1.2.0 |
| EF-22 | Icône : imprimante 3D « bed slinger » vue de face (cadre, tête, pièce orange, plateau bleu), lisible en 16 et 24 px ; remplace l'icône « STL+ » (EF-16) | souhaitable | livrée en v1.3.0 |
| EF-24 | Auteur affiché « DRO & Claude (Anthropic) » (Gestionnaire d'extensions, README, fiche SketchUcation) ; licence au nom de DRO | important | livrée en v1.4.1 |
| EF-25 | Dossier de publication SketchUcation (`docs/sketchucation/`) : texte de la fiche champ par champ, icônes 54 et 512 px, captures d'écran faites sur un modèle de démo (seules les fenêtres SketchUp / Bambu Studio) | important | livrée en v1.4.1 |
| EF-23 | Ouvrir directement dans le trancheur sans fenêtre d'enregistrement : bouton « Open in slicer » (principal) ; fichier à côté du .skp, nom proposé habituel précédé de « _auto- » (repérable, en tête de liste), remplacé à chaque envoi ; modèle jamais enregistré → fenêtre d'enregistrement. Boutons : Cancel / Save... / Save and open / Open in slicer | important | livrée en v1.3.0 |

## 6. Exigences non fonctionnelles

| ID | Exigence |
|----|----------|
| NF-01 | SketchUp 2017 et plus récent, Windows : testé en 2017 (Ruby 2.2, Chrome 52) et 2021 (Ruby 2.7, Chrome 64) ; autres versions jugées très probables / probables (tableau dans INSTALL) ; la version 2021 ne doit jamais être cassée pour 2017 |
| NF-02 | Libellés à l'écran en anglais |
| NF-03 | Le modèle n'est jamais modifié par l'export |
| NF-04 | Fichier écrit entier ou pas du tout (un fichier existant n'est remplacé que par un fichier complet) |
| NF-05 | Licence compatible avec une publication publique (MIT + mention Apache 2.0 de skp_to_dxf) |
| NF-06 | Aucune boucle ni blocage : une seule fenêtre d'enregistrement par export (verrou, minuteur arrêté avant toute fenêtre modale) |
| NF-07 | Le contrôle de la sélection reste rapide (sans calcul des triangles : 0,16 s pour 57 000 triangles) |

## 7. Contraintes et dépendances

- Code d'export repris de `skp_to_dxf` (Apache 2.0), mention dans
  `THIRD_PARTY_NOTICES.md`.
- Logique de pose au sol reprise de Place to Ground (même auteur), appliquée
  au fichier et non au modèle.
- Aucune dépendance externe (ZIP du 3MF écrit avec `Zlib`, inclus dans Ruby).
- Ouverture dans Bambu Studio : réglage « instance unique » de Bambu Studio
  activé (sinon une nouvelle fenêtre à chaque ouverture).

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
- EF-17, EF-18 : relecture automatique du ZIP et du XML (volume, unité,
  objets, noms, couleurs) ; fichiers d'essai ouverts dans Bambu Studio
  (taille, objets nommés, couleurs par objet et par face).
- EF-19 : lancement d'un faux programme (chemin avec espace et accent) ;
  test manuel avec Bambu Studio (3MF = nouveau projet, STL = ajouté).
- EF-20, NF-06 : vraies fenêtres d'enregistrement fermées automatiquement :
  une seule par export ; test manuel.
- EF-21 : trois états testés automatiquement, suivi de la sélection vérifié
  dans la fenêtre ; test manuel.
- NF-01 : tests automatiques dans SketchUp 2017 (102, sans les 3 qui
  demandent une fonction absente de 2017) et 2021 (105) ; fenêtre d'export
  mesurée dans les deux versions.
- EF-23 : tests automatiques (aucune fenêtre d'enregistrement, fichier à
  côté du .skp, trancheur lancé avec ce fichier, fichier remplacé au second
  envoi, modèle non enregistré → fenêtre d'enregistrement) ; boutons sur une
  ligne et visibles (mesure dans la fenêtre) ; test manuel avec Bambu Studio.

## 9. Questions ouvertes et décisions

- 2026-12-14 : moteur = code de skp_to_dxf corrigé, plutôt que l'export
  STL intégré de SketchUp (pas de contrôle des objets cachés, de la pose au
  sol sans modifier le modèle ni des avertissements).
- 2026-12-14 : solides à soustraire non traités (l'utilisateur exporte des
  solides finis).
- 2026-12-14 : pose au sol dans le fichier seulement, deux modes.
- 2026-12-14 : test manuel OK (EF-01, EF-03, EF-05, EF-13 à EF-15), dont la confirmation de Windows avant de remplacer un fichier.
- 2026-12-14 : 3MF, unité toujours « millimeter » avec les mêmes nombres que
  le STL (option A) ; couleurs en `basematerials` (cœur du standard), après
  essai réussi des deux méthodes dans Bambu Studio.
- 2026-12-14 : ouverture dans le trancheur par `bambu-studio.exe <fichier>`
  (les extensions sont associées à PrusaSlicer dans Windows) ; d'abord une
  question après l'export, puis, à la demande de l'utilisateur, un seul
  bouton et une fenêtre avec Export only / Export then open.
- 2026-12-14 : problèmes affichés avant l'export, sur une seule ligne
  colorée, sans liste (demande de l'utilisateur).
- 2026-12-14 : la fenêtre suit la sélection par comparaison toutes les 0,5 s
  (l'observateur de sélection de SketchUp 2021 ne voit pas tout).
- 2026-12-15 : « Open in <trancheur> » sans fenêtre d'enregistrement. Un
  trancheur ne reçoit qu'un chemin de fichier (pas d'interface pour lui
  envoyer la géométrie) : le fichier est écrit à côté du .skp, nom fixe
  remplacé à chaque envoi (choix de l'utilisateur, plutôt qu'un nom avec
  l'heure : *Reload from disk* suit les modifications) ; modèle jamais
  enregistré → demander où. Rien changé pour le `result.json` de Bambu
  Studio (jamais constaté).
- Ouvert : barre de progression pour les très gros modèles, si nécessaire.
- 2026-12-15 : macOS non pris en charge (la recherche et l'ouverture des
  trancheurs dépendent de Windows ; pas de Mac pour tester) ; publication
  envisagée sur SketchUcation pour Windows.
- 2026-12-15 : compatibilité SketchUp 2017 (seule autre version disponible ;
  2017 n'est pas prioritaire, ne pas casser 2021) : point de retour
  `v1.3.0-ok-2021`, travail sur la branche `compat-2017`, remplacements
  strictement équivalents (sortie 3MF et réglages comparés octet par octet),
  tests 2021 avant 2017. Autres versions : probabilité indiquée dans INSTALL.
- 2026-12-15 : auteur sur SketchUcation = **DRO** (comme Solid Batch, déjà publié) ;
  le nom du compte SketchUcation n'apparaît nulle part ; les auteurs des autres
  plugins ne sont pas modifiés (décision de l'utilisateur). Dépôt GitHub à
  passer en public après la livraison 1.4.1 (historique vérifié : adresse
  noreply, aucun chemin personnel).
- 2026-12-17 : fiche SketchUcation publiée sous le nom **STL/3MF Export PLUS**
  (choix de l'utilisateur ; id `STL_Export_PLUS`) ; galerie réduite à 3 images
  (01b, 04, 05 : les plus utiles pour comprendre le plugin). L'extension garde
  le nom « STL Export PLUS » dans SketchUp.
- Ouvert : SketchUp 2018–2020 et 2022 et plus (non testés, jugés très
  probables / probables).

## 10. Historique des livraisons

| Date | Version | Exigences livrées |
|------|---------|-------------------|
| 2026-12-14 | v1.0.0 | EF-01 à EF-16, NF-01 à NF-05 (première version, SketchUp 2021) |
| 2026-12-14 | v1.2.0 | EF-17 à EF-21, NF-06, NF-07 ; EF-01, EF-11 modifiées ; EF-13, EF-14 remplacées (la v1.1.0, 3MF seul, n'a pas été livrée séparément) |
| 2026-12-15 | v1.3.0 | EF-22 (icône bed slinger), EF-23 (Open in slicer sans fenêtre d'enregistrement, fichier `_auto-`) ; EF-16 remplacée |
| 2026-12-15 | v1.4.0 | NF-01 modifiée : SketchUp 2017 et plus récent (testé 2017 et 2021 ; point de retour `v1.3.0-ok-2021`) |
| 2026-12-15 | v1.4.1 | EF-24 (auteur DRO & Claude), EF-25 (dossier de publication SketchUcation) |
| 2026-12-17 | v1.4.1 | Publication sur SketchUcation (fiche « STL/3MF Export PLUS ») ; code inchangé |
