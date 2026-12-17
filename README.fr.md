# STL Export PLUS

*[English version](README.md)*

Extension SketchUp qui exporte les objets sélectionnés dans **un seul fichier
STL ou 3MF** pour l'impression 3D, et peut l'ouvrir directement dans votre
trancheur (Bambu Studio, PrusaSlicer, OrcaSlicer…). **1 dans le modèle = 1
dans le fichier** (aucun facteur d'échelle), STL binaire ou ASCII, 3MF avec
chaque objet séparé, nommé et dans ses couleurs, **pose au sol** facultative
faite seulement dans le fichier.

## Installation

Télécharger `stl_export_plus.rbz` sur [SketchUcation](https://sketchucation.com/extensions/STL_Export_PLUS) (fiche *STL/3MF Export PLUS*), la page des versions GitHub ou dans `build/`, puis Extensions > Gestionnaire d'extensions > Installer l'extension et le choisir. SketchUp 2017 ou plus récent, Windows (testé avec 2017 et 2021 ; macOS non pris en charge). Détails :
[docs/INSTALL.fr.md](docs/INSTALL.fr.md).

Manuel complet : [docs/MANUEL.fr.md](docs/MANUEL.fr.md) · Changements : [CHANGELOG.md](CHANGELOG.md)

## Utilisation

1. Sélectionner les objets à exporter (groupes, composants, faces).
2. Cliquer sur **Export STL** (barre d'outils *STL Export PLUS*, ou
   Extensions > STL Export PLUS > Export STL). La fenêtre d'export s'ouvre
   avec les derniers réglages. Sa ligne du haut contrôle la sélection :
   - rouge : *0 objects selected.* (les boutons d'export sont grisés) ;
   - vert : *3 objects selected, all solid.* ;
   - orange : *3 objects selected, 1 not solid.* (l'export reste possible).

   La ligne suit la sélection tant que la fenêtre est ouverte.
3. Cliquer sur **Open in slicer** (le trancheur choisi dans la fenêtre) :
   pas de fenêtre d'enregistrement, le fichier est écrit à côté
   du `.skp` sous le nom `_auto-<nom habituel>.stl` (remplacé à chaque
   envoi, en tête de liste) et ouvert dans le
   trancheur. Ou cliquer sur **Save...** / **Save and open** pour choisir
   où va le fichier. Cancel (ou Échap) ferme la fenêtre.
4. Avec *Save...* / *Save and open*, la fenêtre d'enregistrement de Windows
   s'ouvre à côté du `.skp`, avec un nom qui commence par le nom du `.skp`.
   Windows demande avant de remplacer un fichier.

Un raccourci clavier peut être donné à la commande *Export STL* dans
Fenêtre > Préférences > Raccourcis.

## Réglages (dans la fenêtre d'export)

Les valeurs et la taille de la fenêtre sont gardées d'une session à l'autre.

- **Unit** : *Model unit* (par défaut) écrit les nombres tels qu'ils sont dans
  le modèle : un modèle dessiné en mètres à l'échelle x1000 donne une pièce
  en millimètres pour le trancheur. Millimètres, centimètres, mètres, pouces
  ou pieds convertissent les longueurs.
- **Format** : *STL binary* (par défaut, fichier plus léger), *STL ASCII*
  (texte) ou **3MF** : un objet par groupe ou composant sélectionné, avec son
  nom, à la même taille dans le trancheur que le STL, et, avec **Colors**
  cochée, les couleurs SketchUp des faces (une face sans matière prend la
  couleur de son groupe ou composant).
- **Place on the ground (Z = 0)** : *Off*, *Each object* (chaque objet
  sélectionné descend seul à Z = 0) ou *Whole selection* (la sélection
  descend d'un bloc). Fait seulement dans le fichier : le modèle n'est pas
  modifié, et les groupes et composants sont déplacés entiers.
- **Slicer - Open in** : les trancheurs trouvés sur le PC (Bambu Studio,
  PrusaSlicer, OrcaSlicer, Snapmaker Orca) ou *Other program...* (Browse).
  Avec Bambu Studio, un 3MF s'ouvre comme nouveau projet (Bambu Studio
  propose d'enregistrer le projet en cours) et un STL s'ajoute au plateau.
  Activer l'*instance unique* dans les préférences de Bambu Studio pour
  réutiliser sa fenêtre ouverte. Pour mettre à jour une pièce déjà placée,
  la renvoyer avec *Open in slicer* (même fichier) puis *Reload from disk* dans
  le trancheur.

## Ce qui est exporté

- Les faces visibles de la sélection, groupes et composants compris (les
  objets imbriqués ne sont pas fusionnés : leurs triangles sont écrits tels
  quels).
- Les objets cachés, ou sur une balise masquée, ou dans un dossier de
  balises masqué, sont ignorés.
- Les objets en miroir (échelle négative) sont écrits avec leurs faces dans
  le bon sens.
- Un objet qui n'est pas un solide fermé peut être exporté quand même
  (ligne orange).
- Les faces retournées dans le modèle (face arrière à l'extérieur) sont
  écrites telles quelles : les corriger dans SketchUp (Inverser les faces /
  Orienter les faces).

## Crédits

Par **DRO**, développé avec **Claude** (Anthropic).

L'export STL vient de *SketchUp to DXF STL Converter* (`skp_to_dxf`) de
Nathan Bromham et Konrad Shroeder, licence Apache 2.0 : voir
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Licence

MIT : voir [LICENSE](LICENSE).
