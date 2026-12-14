# STL Export PLUS

*[English version](README.md)*

Extension SketchUp qui exporte les objets sélectionnés dans **un seul fichier
STL**, en un clic, pour l'impression 3D : **1 dans le modèle = 1 dans le
fichier** (aucun facteur d'échelle), en binaire ou en ASCII, avec une **pose
au sol** facultative faite seulement dans le fichier.

## Installation

Extensions > Gestionnaire d'extensions > Installer l'extension, choisir
`build/stl_export_plus.rbz`. Testé avec SketchUp 2021 (Windows). Détails :
[docs/INSTALL.fr.md](docs/INSTALL.fr.md).

Manuel complet : [docs/MANUEL.fr.md](docs/MANUEL.fr.md) · Changements : [CHANGELOG.md](CHANGELOG.md)

## Utilisation

1. Sélectionner les objets à exporter (groupes, composants, faces).
2. Cliquer sur **Export STL** (barre d'outils *STL Export PLUS*, ou
   Extensions > STL Export PLUS > Export STL).
3. La fenêtre d'enregistrement de Windows s'ouvre à côté du `.skp`, avec un
   nom qui commence par le nom du `.skp`. Windows demande avant de remplacer
   un fichier.
4. Une fenêtre ne s'affiche que s'il y a un problème (objets non fermés…).

Rien de sélectionné : un message le signale. Un raccourci clavier peut être
donné à la commande *Export STL* dans Fenêtre > Préférences > Raccourcis.

## Réglages

**Settings** (barre d'outils ou menu) ouvre une fenêtre ; les valeurs et la
taille de la fenêtre sont gardées d'une session à l'autre.

- **Unit** : *Model unit* (par défaut) écrit les nombres tels qu'ils sont dans
  le modèle : un modèle dessiné en mètres à l'échelle x1000 donne une pièce
  en millimètres pour le trancheur. Millimètres, centimètres, mètres, pouces
  ou pieds convertissent les longueurs.
- **Format** : *Binary* (par défaut, fichier plus léger) ou *ASCII* (texte).
- **Place on the ground (Z = 0)** : *Off*, *Each object* (chaque objet
  sélectionné descend seul à Z = 0) ou *Whole selection* (la sélection
  descend d'un bloc). Fait seulement dans le fichier : le modèle n'est pas
  modifié, et les groupes et composants sont déplacés entiers.

## Ce qui est exporté

- Les faces visibles de la sélection, groupes et composants compris (les
  objets imbriqués ne sont pas fusionnés : leurs triangles sont écrits tels
  quels).
- Les objets cachés, ou sur une balise masquée, ou dans un dossier de
  balises masqué, sont ignorés.
- Les objets en miroir (échelle négative) sont écrits avec leurs faces dans
  le bon sens.
- Un objet qui n'est pas un solide fermé est exporté quand même et signalé
  avec son nom et le nombre d'arêtes ouvertes.
- Les faces retournées dans le modèle (face arrière à l'extérieur) sont
  écrites telles quelles : les corriger dans SketchUp (Inverser les faces /
  Orienter les faces).

## Crédits

L'export STL vient de *SketchUp to DXF STL Converter* (`skp_to_dxf`) de
Nathan Bromham et Konrad Shroeder, licence Apache 2.0 : voir
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Licence

MIT : voir [LICENSE](LICENSE).
