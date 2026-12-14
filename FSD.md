# FSD — STL Export PLUS

## Fichiers

| Fichier | Rôle |
|---------|------|
| `stl_export_plus.rb` | Chargeur (`SketchupExtension`) |
| `stl_export_plus/main.rb` | Menu, barre d'outils, commande d'export en un clic |
| `stl_export_plus/exporter.rb` | Collecte des triangles et écriture du STL |
| `stl_export_plus/settings.rb` | Réglages (`Sketchup.read_default/write_default`, section `StlExportPlus`) et conversion d'unités |
| `stl_export_plus/dialog.rb`, `html/settings.html` | Fenêtre de réglages (`UI::HtmlDialog`, `preferences_key` `StlExportPlusDlg`) |
| `stl_export_plus/icons/` | Icônes 16 et 24 px (générées par `tools/make_icons.ps1`) |
| `tools/run_sketchup.ps1`, `tools/run_tests.rb` | Tests automatiques dans SketchUp |

## Commande « Export STL »

1. Sélection vide → message, fin.
2. `Exporter.collect(selection)` → parties + avertissements. Aucune face
   visible → message, fin (avant de demander le fichier).
3. `UI.savepanel('Export STL', dossier du .skp, nom proposé)`. Nom proposé :
   `<nom du skp>.stl`, ou `<nom du skp>_<nom de l'objet>.stl` si un seul
   objet nommé est exporté ; `untitled.stl` si le modèle n'est pas
   enregistré (dossier non imposé). Annuler → fin. Si l'utilisateur a tapé
   un nom sans `.stl`, l'extension est ajoutée et le plugin demande avant de
   remplacer un fichier existant (Windows n'a pas vu ce nom).
4. `Exporter.write` : écriture dans `<fichier>.tmp` puis renommage ; en cas
   d'erreur le `.tmp` est effacé et un message donne la cause.
5. Avertissements éventuels → `UI.messagebox(..., MB_MULTILINE)` (30 lignes
   au plus).

## Collecte (`Exporter.collect`)

- Chaque élément de premier niveau de la sélection donne une **partie**
  (groupe ou composant) ; toutes les faces isolées sélectionnées forment une
  partie `Loose geometry`. Les arêtes seules et les autres entités sont
  ignorées.
- Parcours récursif des définitions avec la transformation cumulée. Les
  positions du contexte actif sont déjà en coordonnées monde dans l'API
  (aussi quand un groupe est ouvert) : point de départ = identité.
- Visibilité : `hidden?` faux et balise visible, ainsi que tous ses dossiers
  de balises (`Layer#folder`, SketchUp 2021+). Mis en cache par balise.
- Triangulation : `face.mesh(0)`, polygones à 3 sommets, indices en valeur
  absolue (le signe marque une arête cachée).
- Miroir : déterminant 3x3 de la transformation cumulée < 0 → ordre des
  sommets inversé (b, c échangés).
- Contrôle de solide, une fois par définition : chaque arête des faces
  visibles doit border exactement deux faces visibles. Sinon avertissement
  `<chemin>: not a closed solid, N open edges (exported anyway).` Les
  faces isolées sont contrôlées de la même façon entre elles.

## Écriture (`Exporter.write`)

- Échelle : nombres par pouce = 1 / (pouces par unité) ; unité `model` =
  unité du modèle (`UnitsOptions/LengthUnit` : in, ft, mm, cm, m, yd).
- Pose au sol (décalage en Z appliqué avant l'échelle) :
  `object` → chaque partie : `-min z` de la partie ; `selection` →
  `-min z` de toutes les parties ; `off` → 0. Le modèle n'est pas modifié.
- Normale de chaque facette = produit vectoriel normalisé (0,0,0 si
  triangle dégénéré).
- Binaire : en-tête 80 octets `STL Export PLUS - <nom>` (ne commence pas
  par `solid`), nombre de triangles (uint32 LE), 12 float32 LE + 2 octets
  par triangle.
- ASCII : `solid <nom>` … `endsolid <nom>`, nombres `%.7e`. Nom = nom du
  `.skp` en ASCII (caractères non ASCII et espaces → `_`).
- Écriture par blocs de 1 Mo.

## Réglages

| Clé | Valeurs | Défaut |
|-----|---------|--------|
| `unit` | model, mm, cm, m, in, ft | model |
| `format` | binary, ascii | binary |
| `ground` | off, object, selection | off |

Valeur inconnue lue ou reçue → ignorée (valeur par défaut). La fenêtre
affiche « Model unit (m) », sans nom d'unité si l'affichage du format
d'unité est désactivé dans le modèle.

## Limitations

- Faces retournées dans le modèle : écrites telles quelles.
- Pas de barre de progression : un très gros modèle bloque SketchUp le
  temps de l'export (voir la mesure de vitesse des tests).
- Les solides à soustraire (Solid Batch / Solid Progress) sont exportés
  comme les autres objets.
