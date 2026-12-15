# STL Export PLUS — User manual

*[Version française](MANUEL.fr.md)* · Installation: [INSTALL.en.md](INSTALL.en.md)

## Export

1. Select what to print: groups, components, faces. Several objects go into
   **one** file.
2. Click **Export STL** (toolbar or Extensions > STL Export PLUS). The
   **export window** opens with your last settings.
3. Check the top line (it follows the selection while the window is open):

   | Line | Meaning |
   |------|---------|
   | red — *0 objects selected.* | Nothing to export (nothing selected, or only hidden objects, edges...). The Export buttons are greyed. |
   | green — *3 objects selected, all solid.* | Every selected object is a closed solid. |
   | orange — *3 objects selected, 1 not solid.* | Some objects have holes or extra faces: a slicer may repair them or print them wrongly. You can export anyway, or cancel and fix them. |

   An *object* is a selected group or component (with everything nested in
   it); loose selected faces count as one object.
4. Choose a button:
   - **Cancel** (or Esc): nothing is exported.
   - **Save...**: the file is written where you choose.
   - **Save and open**: the file is written where you choose, then opened
     in the slicer chosen in the window.
   - **Open in slicer** (the slicer chosen in the window; Enter): no
     save dialog. The file is written next to the `.skp`, named
     `_auto-` + the name below (e.g. `_auto-Support_Foot.stl`: easy to
     spot, listed first when sorted by name), **replacing** the file of the previous send without question,
     then opened in the slicer. If the model was never saved (no folder
     yet), the save dialog opens.
5. With *Save...* and *Save and open*, the Windows save dialog opens:
   - folder: the folder of the `.skp` (any folder if the model was never
     saved);
   - name: `<skp name>.stl` (or `.3mf`), or `<skp name>_<object name>.stl`
     when one named object is exported. Change it as you like.
   - Windows asks before replacing an existing file.

Messages:

| Message | Cause |
|---------|-------|
| The file could not be written | Folder missing, no write access, or file open in another program (the old file is kept). |
| The file was written, but no slicer is chosen / could not be started | Choose the program in the *Slicer* list (Other program... > Browse). |

## Settings

The settings are saved when you export (not when you cancel), and the size
of the window is kept between sessions.

### Unit

| Choice | Numbers written in the file |
|--------|-----------------------------|
| **Model unit** (default) | As in the model: 1 in the model = 1 in the file. |
| Millimeters, Centimeters, Meters, Inches, Feet | Lengths converted to that unit. |

Slicers read STL numbers as millimeters. A part drawn in meters at scale
x1000 (1 m in SketchUp = 1 mm real) is exported with *Model unit* and comes
out at the right size. The 3MF declares millimeters with the same numbers:
the part has the same size in the slicer as with the STL.

### Format

- **STL binary** (default): smaller file, read by every slicer. All the
  objects in one mesh.
- **STL ASCII**: text file, readable in a text editor.
- **3MF**: each selected group or component is a separate object in the
  slicer, with its name. The file is 3 to 6 times smaller than a binary STL.
  - **Colors** (3MF only): each face keeps its SketchUp color; a face without
    material takes the color of its group or component, else the default face
    color of the model. Nothing painted: no colors are written.

### Place on the ground (Z = 0)

- **Off**: the objects keep their position.
- **Each object**: each selected object is moved down to Z = 0 on its own.
- **Whole selection**: the selection is moved down as one block (its lowest
  point at Z = 0), the gaps between objects are kept.

This is done in the file only: the model is not changed. A group or
component is always moved whole, with everything it contains.

### Slicer

**Open in** lists the slicers found on the PC (Bambu Studio, PrusaSlicer,
OrcaSlicer, Snapmaker Orca) and *Other program...* to choose any program
(Browse...). The buttons *Save and open* and *Open in slicer* use it.

With Bambu Studio (tested with version 2.9):
- a **3MF** opens as a **new project**: Bambu Studio offers to save the
  current project first; when the 3MF has colors, its window *Import
  Model: Simplify Colors* opens first: **Next** matches the colors to your
  filaments, **Skip** keeps them as they are;
- an **STL** is **added to the current plate**, without question;
- turn on **single instance** in the preferences of Bambu Studio: the file
  then goes to the open window instead of a new one;
- to update a part already placed, export to the same file (*Open in slicer*
  always writes to the same file), then right-click the part > **Reload
  from disk**: it keeps its position and settings.

## What is exported

- The visible faces of the selection, with the groups and components they
  contain at any depth. Nested objects are not merged: their triangles are
  written as they are.
- Skipped: hidden objects, objects on hidden tags, objects in hidden tag
  folders, edges, guides, texts, dimensions.
- Mirrored objects (negative scale, *Flip Along*) are written the right way
  out.

## Limitations

- Faces turned inside out in the model (back face outside) are written as
  they are: use Reverse Faces / Orient Faces in SketchUp first.
- Solids to subtract (Solid Batch / Solid Progress) are exported like the
  other objects: run the boolean operations before exporting.
- The top line is checked again when the selection changes, not when the
  geometry is edited with the window open (close and reopen the window).
- A very big model blocks SketchUp while it is exported (about 1.5 s for
  60 000 triangles).
