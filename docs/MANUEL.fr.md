# STL Export PLUS — Manuel utilisateur

*[English version](MANUAL.en.md)* · Installation : [INSTALL.fr.md](INSTALL.fr.md)

## Export

1. Sélectionner ce qu'il faut imprimer : groupes, composants, faces.
   Plusieurs objets vont dans **un seul** fichier.
2. Cliquer sur **Export STL** (barre d'outils ou Extensions > STL Export
   PLUS). La **fenêtre d'export** s'ouvre avec les derniers réglages.
3. Regarder la ligne du haut (elle suit la sélection tant que la fenêtre est
   ouverte) :

   | Ligne | Signification |
   |-------|---------------|
   | rouge — *0 objects selected.* | Rien à exporter (rien de sélectionné, ou seulement des objets cachés, des arêtes…). Les boutons d'export sont grisés. |
   | verte — *3 objects selected, all solid.* | Chaque objet sélectionné est un solide fermé. |
   | orange — *3 objects selected, 1 not solid.* | Des objets ont des trous ou des faces en trop : un trancheur peut les réparer ou les imprimer de travers. L'export reste possible ; sinon, annuler et les corriger. |

   Un *objet* est un groupe ou composant sélectionné (avec tout ce qu'il
   contient) ; les faces isolées sélectionnées comptent pour un objet.
4. Choisir un bouton :
   - **Cancel** (ou Échap) : rien n'est exporté.
   - **Save...** : le fichier est écrit à l'endroit choisi.
   - **Save and open** : le fichier est écrit à l'endroit choisi, puis
     ouvert dans le trancheur choisi dans la fenêtre.
   - **Open in slicer** (le trancheur choisi dans la fenêtre ;
     Entrée) : pas de fenêtre d'enregistrement. Le fichier est écrit à côté
     du `.skp`, sous le nom `_auto-` + le nom ci-dessous (ex. :
     `_auto-Support_Pied.stl` : facile à repérer, en tête de liste par
     ordre alphabétique), en **remplaçant** sans question celui
     de l'envoi précédent, puis ouvert dans le trancheur. Si le modèle n'a
     jamais été enregistré (pas encore de dossier), la fenêtre
     d'enregistrement s'ouvre.
5. Avec *Save...* et *Save and open*, la fenêtre d'enregistrement de
   Windows s'ouvre :
   - dossier : celui du `.skp` (n'importe lequel si le modèle n'a jamais été
     enregistré) ;
   - nom : `<nom du skp>.stl` (ou `.3mf`), ou `<nom du skp>_<nom de l'objet>.stl`
     quand un seul objet nommé est exporté. Modifiable à volonté.
   - Windows demande avant de remplacer un fichier existant.

Messages :

| Message | Cause |
|---------|-------|
| The file could not be written | Dossier absent, pas de droit d'écriture, ou fichier ouvert dans un autre programme (l'ancien fichier est conservé). |
| The file was written, but no slicer is chosen / could not be started | Choisir le programme dans la liste *Slicer* (Other program... > Browse). |

## Réglages

Les réglages sont enregistrés à l'export (pas en cas d'annulation) et la
taille de la fenêtre est gardée d'une session à l'autre.

### Unit (unité)

| Choix | Nombres écrits dans le fichier |
|-------|-------------------------------|
| **Model unit** (par défaut) | Comme dans le modèle : 1 dans le modèle = 1 dans le fichier. |
| Millimeters, Centimeters, Meters, Inches, Feet | Longueurs converties dans cette unité. |

Les trancheurs lisent les nombres d'un STL comme des millimètres. Une pièce
dessinée en mètres à l'échelle x1000 (1 m dans SketchUp = 1 mm réel) est
exportée avec *Model unit* et sort à la bonne taille. Le 3MF annonce des
millimètres avec les mêmes nombres : la pièce a la même taille dans le
trancheur qu'avec le STL.

### Format

- **STL binary** (par défaut) : fichier plus léger, lu par tous les
  trancheurs. Tous les objets en un seul maillage.
- **STL ASCII** : fichier texte, lisible dans un éditeur.
- **3MF** : chaque groupe ou composant sélectionné est un objet séparé dans
  le trancheur, avec son nom. Le fichier est 3 à 6 fois plus léger qu'un STL
  binaire.
  - **Colors** (3MF seulement) : chaque face garde sa couleur SketchUp ;
    une face sans matière prend la couleur de son groupe ou composant, sinon
    la couleur de face par défaut du modèle. Rien de peint : aucune couleur
    n'est écrite.

### Place on the ground (pose au sol, Z = 0)

- **Off** : les objets gardent leur position.
- **Each object** : chaque objet sélectionné descend seul à Z = 0.
- **Whole selection** : la sélection descend d'un bloc (son point le plus bas
  à Z = 0), les écarts entre objets sont gardés.

C'est fait seulement dans le fichier : le modèle n'est pas modifié. Un
groupe ou un composant est toujours déplacé entier, avec tout son contenu.

### Slicer (trancheur)

**Open in** liste les trancheurs trouvés sur le PC (Bambu Studio,
PrusaSlicer, OrcaSlicer, Snapmaker Orca) et *Other program...* pour choisir
n'importe quel programme (Browse...). Les boutons *Save and open* et
*Open in slicer* l'utilisent.

Avec Bambu Studio (testé en version 2.9) :
- un **3MF** s'ouvre comme **nouveau projet** : Bambu Studio propose
  d'abord d'enregistrer le projet en cours ; si le 3MF a des couleurs, sa
  fenêtre *Import Model: Simplify Colors* s'ouvre d'abord : **Next** associe
  les couleurs à vos filaments, **Skip** les garde telles quelles ;
- un **STL** est **ajouté au plateau** en cours, sans question ;
- activer l'**instance unique** dans les préférences de Bambu Studio : le
  fichier va alors dans la fenêtre ouverte au lieu d'en ouvrir une nouvelle ;
- pour mettre à jour une pièce déjà placée, exporter vers le même fichier
  (*Open in slicer* écrit toujours le même fichier), puis clic droit sur la pièce > **Reload from disk** : elle garde sa
  position et ses réglages.

## Ce qui est exporté

- Les faces visibles de la sélection, avec les groupes et composants
  qu'elle contient à toute profondeur. Les objets imbriqués ne sont pas
  fusionnés : leurs triangles sont écrits tels quels.
- Ignorés : objets cachés, objets sur une balise masquée ou dans un dossier
  de balises masqué, arêtes, guides, textes, cotes.
- Les objets en miroir (échelle négative, *Retourner selon*) sont écrits
  dans le bon sens.

## Limitations

- Les faces retournées dans le modèle (face arrière à l'extérieur) sont
  écrites telles quelles : utiliser Inverser les faces / Orienter les faces
  dans SketchUp avant.
- Les solides à soustraire (Solid Batch / Solid Progress) sont exportés
  comme les autres objets : faire les opérations booléennes avant l'export.
- La ligne du haut est recalculée quand la sélection change, pas quand la
  géométrie est modifiée fenêtre ouverte (fermer et rouvrir la fenêtre).
- Un très gros modèle bloque SketchUp pendant l'export (environ 1,5 s pour
  60 000 triangles).
