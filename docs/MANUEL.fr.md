# STL Export PLUS — Manuel utilisateur

*[English version](MANUAL.en.md)* · Installation : [INSTALL.fr.md](INSTALL.fr.md)

## Export en un clic

1. Sélectionner ce qu'il faut imprimer : groupes, composants, faces.
   Plusieurs objets vont dans **un seul** fichier STL.
2. Cliquer sur **Export STL** (barre d'outils ou Extensions > STL Export
   PLUS).
3. La fenêtre d'enregistrement de Windows s'ouvre :
   - dossier : celui du `.skp` (n'importe lequel si le modèle n'a jamais été
     enregistré) ;
   - nom : `<nom du skp>.stl`, ou `<nom du skp>_<nom de l'objet>.stl` quand
     un seul objet nommé est exporté. Modifiable à volonté.
   - Windows demande avant de remplacer un fichier existant.
4. Le fichier est écrit avec les réglages enregistrés. Rien d'autre ne
   s'affiche, sauf s'il y a un problème à signaler.

Messages à la place d'un export :

| Message | Cause |
|---------|-------|
| Nothing is selected | Sélectionner d'abord les objets. |
| Nothing to export: the selection holds no visible face | Seulement des arêtes, ou seulement des objets cachés, sont sélectionnés. |
| The file could not be written | Dossier absent, pas de droit d'écriture, ou fichier ouvert dans un autre programme (l'ancien fichier est conservé). |

## Réglages

Bouton **Settings**. **OK** enregistre, **Cancel** (ou Échap) ferme sans
enregistrer. Les valeurs et la taille de la fenêtre sont gardées d'une
session à l'autre.

### Unit (unité)

| Choix | Nombres écrits dans le fichier |
|-------|-------------------------------|
| **Model unit** (par défaut) | Comme dans le modèle : 1 dans le modèle = 1 dans le fichier. |
| Millimeters, Centimeters, Meters, Inches, Feet | Longueurs converties dans cette unité. |

Les trancheurs lisent les nombres d'un STL comme des millimètres. Une pièce
dessinée en mètres à l'échelle x1000 (1 m dans SketchUp = 1 mm réel) est
exportée avec *Model unit* et sort à la bonne taille.

### Format

- **Binary** (par défaut) : fichier plus léger, lu par tous les trancheurs.
- **ASCII** : fichier texte, lisible dans un éditeur.

### Place on the ground (pose au sol, Z = 0)

- **Off** : les objets gardent leur position.
- **Each object** : chaque objet sélectionné descend seul à Z = 0.
- **Whole selection** : la sélection descend d'un bloc (son point le plus bas
  à Z = 0), les écarts entre objets sont gardés.

C'est fait seulement dans le fichier : le modèle n'est pas modifié. Un
groupe ou un composant est toujours déplacé entier, avec tout son contenu.

## Ce qui est exporté

- Les faces visibles de la sélection, avec les groupes et composants
  qu'elle contient à toute profondeur. Les objets imbriqués ne sont pas
  fusionnés : leurs triangles sont écrits tels quels.
- Ignorés : objets cachés, objets sur une balise masquée ou dans un dossier
  de balises masqué, arêtes, guides, textes, cotes.
- Les objets en miroir (échelle négative, *Retourner selon*) sont écrits
  dans le bon sens.

## Problèmes signalés

Après l'export, une fenêtre liste les problèmes trouvés ; le fichier est
écrit quand même :

- `<objet>: not a closed solid, N open edges (exported anyway).` — l'objet a
  des trous ou des faces en trop ; un trancheur peut le réparer ou
  l'imprimer de travers. Le corriger dans SketchUp (par exemple avec un
  inspecteur de solides) et exporter à nouveau. Le nom est le chemin dans la
  sélection : `Extérieur > Intérieur`.
- `Loose geometry (N faces not in a group or component): not closed, N open
  edges.` — des faces sélectionnées qui ne sont pas dans un groupe.

## Limitations

- Les faces retournées dans le modèle (face arrière à l'extérieur) sont
  écrites telles quelles : utiliser Inverser les faces / Orienter les faces
  dans SketchUp avant.
- Les solides à soustraire (Solid Batch / Solid Progress) sont exportés
  comme les autres objets : faire les opérations booléennes avant
  l'export.
- Un très gros modèle bloque SketchUp pendant l'export (environ 1,5 s pour
  60 000 triangles).
