# FSD — STL Export PLUS

## Fichiers

| Fichier | Rôle |
|---------|------|
| `stl_export_plus.rb` | Chargeur (`SketchupExtension`) |
| `stl_export_plus/main.rb` | Menu, barre d'outils, commande d'export en un clic |
| `stl_export_plus/exporter.rb` | Collecte des triangles (et de leur couleur), écriture du STL, préparation du 3MF |
| `stl_export_plus/threemf.rb` | Paquet 3MF (XML du modèle), sans API SketchUp |
| `stl_export_plus/zip_writer.rb` | Écrivain ZIP minimal (Zlib), sans API SketchUp |
| `stl_export_plus/slicers.rb` | Trancheurs installés, ouverture du fichier exporté |
| `stl_export_plus/settings.rb` | Réglages (`Sketchup.read_default/write_default`, section `StlExportPlus`) et conversion d'unités |
| `stl_export_plus/dialog.rb`, `html/settings.html` | Fenêtre d'export : réglages et boutons (`UI::HtmlDialog`, `preferences_key` `StlExportPlusExport`) |
| `stl_export_plus/icons/` | Icône imprimante « bed slinger » vue de face, 16 et 24 px dessinées au pixel (générées par `tools/make_icons.ps1`) |
| `tools/run_sketchup.ps1`, `tools/run_tests.rb` | Tests automatiques dans SketchUp |
| `tools/make_3mf_samples.rb` | Fichiers 3MF d'essai pour les trancheurs (Ruby du PC) |
| `tools/dialog_capture.rb`, `tools/capture_window.ps1` | Capture de la fenêtre d'export |
| `tools/timer_loop_test.rb`, `tools/close_windows.ps1` | Vérifie qu'un export n'ouvre qu'une fenêtre d'enregistrement (fenêtres fermées automatiquement) |

## Commande « Export STL » (seul bouton de la barre d'outils et du menu)

1. La fenêtre s'ouvre toujours ; sélection vide → ligne rouge, boutons d'export grisés.
2. Fenêtre d'export (`Dialog`, `UI::HtmlDialog` « STL Export PLUS - Export ») :
   réglages + boutons **Cancel**, **Save...** (mode `save`), **Save and
   open** (`save_open`) et **Open in slicer** (`open`, bouton principal) ;
   les deux derniers sont grisés si aucun programme n'est choisi ; Entrée =
   Open in, sinon Save... ; Échap = Cancel. Un bouton d'export enregistre les
   réglages, ferme la fenêtre et lance `StlExportPlus.run_export(mode)` par
   `UI.start_timer(0)` (la fenêtre d'enregistrement n'est pas ouverte depuis
   le rappel du dialogue). Le minuteur s'arrête lui-même en premier
   (`UI.stop_timer`) : sinon, défaut de SketchUp, un minuteur dont le bloc
   ouvre une fenêtre modale se relance sans fin. `run_export` ignore en plus
   tout appel fait pendant un export en cours (verrou).
   En haut de la fenêtre, une ligne d'état de la sélection (`Dialog.check_data`,
   `Exporter.collect(selection, false)` = contrôle sans calcul des triangles,
   0,16 s pour 57 000 triangles) :
   - rouge « 0 objects selected. » (rien de visible à exporter) : les deux
     boutons d'export sont grisés ;
   - vert « N objects selected, all solid. » ;
   - orange « N objects selected, M not solid. » (M = objets de premier
     niveau dont une partie n'est pas un solide fermé) : l'export reste
     possible.
   La fenêtre compare la sélection toutes les 0,5 s (minuteur répétitif) et
   refait le contrôle si elle a changé : les observateurs de sélection de
   SketchUp 2021 ne signalent pas tout (retrait d'un objet). Une modification
   de la géométrie sans changement de sélection n'est pas vue avant la
   réouverture de la fenêtre. Après l'export, plus de fenêtre d'avertissement.
3. `run_export` : sélection vide → message ; `Exporter.collect(selection)` → parties + avertissements. Aucune face
   visible → message, fin (avant de demander le fichier).
4. Mode `open` et modèle enregistré : pas de fenêtre d'enregistrement,
   fichier `StlExportPlus.auto_path` = dossier du `.skp` + `_auto-` (`AUTO_PREFIX`,
   fichier repérable, en tête par ordre alphabétique) + nom proposé
   (`default_file`, voir ci-dessous), **remplacé sans question** à chaque
   envoi (ainsi *Reload from disk* dans le trancheur relit la nouvelle
   version). Modèle jamais enregistré (pas de dossier) : la fenêtre
   d'enregistrement s'ouvre comme pour `save`.
   Modes `save` et `save_open` :
   `UI.savepanel('Export STL' | 'Export 3MF', dossier du .skp, nom proposé)`.
   Extension `.stl` ou `.3mf` selon le format. Nom proposé :
   `<nom du skp>.<ext>`, ou `<nom du skp>_<nom de l'objet>.<ext>` si un seul
   objet nommé est exporté ; `untitled.<ext>` si le modèle n'est pas
   enregistré (dossier non imposé). Annuler → fin. Si l'utilisateur a tapé
   un nom sans l'extension, elle est ajoutée et le plugin demande avant de
   remplacer un fichier existant (Windows n'a pas vu ce nom).
5. `Exporter.write` : écriture dans `<fichier>.tmp` puis renommage ; en cas
   d'erreur le `.tmp` est effacé et un message donne la cause.
6. Modes `save_open` et `open` : `Slicers.open` = `Process.spawn(exe, fichier)`
   détaché, sans question ; aucun trancheur ou échec → message qui renvoie à
   la liste Slicer.

## Trancheurs (`Slicers`)

- Détection : clés `Uninstall` (HKLM 64 bits, HKLM WOW6432Node, HKCU),
  `DisplayName` reconnu (Bambu Studio, PrusaSlicer, OrcaSlicer, Snapmaker
  Orca) ; programme cherché dans `InstallLocation`, puis `DisplayIcon`
  (guillemets et `,0` retirés ; si le chemin est écrit deux fois, comme pour
  OrcaSlicer, le dernier est gardé). Gardé seulement s'il existe. Relu à
  chaque ouverture de la fenêtre d'export.
- `open_in` : `auto` (jamais choisi) = premier trouvé dans l'ordre ci-dessus
  (aucun trouvé → `other`) ; `other` = programme `open_other` (Browse...).
- Aide sous la liste (Bambu Studio) : 3MF → nouveau projet, STL → ajouté au
  plateau.
- Comportement vérifié avec Bambu Studio 2.9.2 en instance unique : un
  3MF ouvre un nouveau projet (proposition d'enregistrer le projet en cours),
  un STL s'ajoute au plateau. Sans instance unique, chaque ouverture lance
  une nouvelle fenêtre.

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
  `<chemin>: not a closed solid, N open edges.` (le détail reste dans
  `Result#warnings` ; la fenêtre n'affiche que le nombre d'objets). Les
  faces isolées sont contrôlées de la même façon entre elles.
- Couleur de chaque triangle : `#RRGGBB` du matériau de la face (recto),
  sinon du matériau hérité du groupe ou composant parent le plus proche
  (comme l'affichage de SketchUp), sinon `nil`. Faces isolées : matériau de
  la face seulement.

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

## Écriture 3MF (`Exporter.write_3mf`, `ThreeMF`, `ZipWriter`)

- Même échelle et même pose au sol que le STL ; l'unité déclarée est
  **toujours `millimeter`** (mêmes nombres que le STL, même taille dans le
  trancheur : décision du 2026-12-14).
- Une partie = un `<object type="model">` nommé (UTF-8, caractères XML
  échappés) + un `<item>` de `<build>` sans transformation.
- Sommets partagés : clé = coordonnées arrondies à 1e-6 ; triangles
  devenus dégénérés supprimés. Nombres : 6 décimales au plus, zéros finaux
  retirés.
- Couleurs (réglage `colors` = on et au moins un triangle coloré) :
  `<basematerials id="1">` (cœur du standard, choisi après essai dans Bambu
  Studio), un `<base>` par couleur ; l'objet prend la couleur la plus
  fréquente (`pid`/`pindex`), les autres triangles `pid="1" p1="i"`. Faces
  sans matériau = couleur de face par défaut du modèle
  (`rendering_options['FaceFrontColor']`). Sinon aucune couleur écrite.
- Paquet : `[Content_Types].xml`, `_rels/.rels`, `3D/3dmodel.model`,
  compressés (deflate), CRC32, sans ZIP64 (moins de 4 Go).
- Métadonnées : `Title` = nom du `.skp`, `Application` = `STL Export PLUS <version>`.

## Réglages

| Clé | Valeurs | Défaut |
|-----|---------|--------|
| `unit` | model, mm, cm, m, in, ft | model |
| `format` | binary, ascii (STL), 3mf | binary |
| `ground` | off, object, selection | off |
| `colors` | on, off (3MF seulement) | on |
| `open_in` | auto, bambu, prusa, orca, snapmaker, other | auto |
| `open_other` | chemin du programme (base64 dans les préférences) | vide |

Valeur inconnue lue ou reçue → ignorée (valeur par défaut). La fenêtre
affiche « Model unit (m) », sans nom d'unité si l'affichage du format
d'unité est désactivé dans le modèle.

## Limitations

- SketchUp 2017 et plus récent (Windows) : le code reste compatible avec
  Ruby 2.2 (SketchUp 2017/2018) — pas de `<<~`, `&.`, `Array#sum`,
  `String#unpack1`, `String.new(encoding:)`, ni de `rescue` directement dans
  un bloc `do ... end`. Vérifié par les tests automatiques dans SketchUp 2017
  et 2021 (tableau de compatibilité : `docs/INSTALL.fr.md`).

- Faces retournées dans le modèle : écrites telles quelles.
- Pas de barre de progression : un très gros modèle bloque SketchUp le
  temps de l'export (voir la mesure de vitesse des tests).
- Les solides à soustraire (Solid Batch / Solid Progress) sont exportés
  comme les autres objets.
