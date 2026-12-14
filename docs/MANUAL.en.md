# STL Export PLUS — User manual

*[Version française](MANUEL.fr.md)* · Installation: [INSTALL.en.md](INSTALL.en.md)

## Export in one click

1. Select what to print: groups, components, faces. Several objects go into
   **one** STL file.
2. Click **Export STL** (toolbar or Extensions > STL Export PLUS).
3. The Windows save dialog opens:
   - folder: the folder of the `.skp` (any folder if the model was never
     saved);
   - name: `<skp name>.stl`, or `<skp name>_<object name>.stl` when one named
     object is exported. Change it as you like.
   - Windows asks before replacing an existing file.
4. The file is written with the saved settings. Nothing more shows up,
   unless there is a problem to report.

Messages instead of an export:

| Message | Cause |
|---------|-------|
| Nothing is selected | Select the objects first. |
| Nothing to export: the selection holds no visible face | Only edges, or only hidden objects, are selected. |
| The file could not be written | Folder missing, no write access, or file open in another program (the old file is kept). |

## Settings

Button **Settings**. **OK** saves, **Cancel** (or Esc) closes without
saving. The values and the size of the window are kept between sessions.

### Unit

| Choice | Numbers written in the file |
|--------|-----------------------------|
| **Model unit** (default) | As in the model: 1 in the model = 1 in the file. |
| Millimeters, Centimeters, Meters, Inches, Feet | Lengths converted to that unit. |

Slicers read STL numbers as millimeters. A part drawn in meters at scale
x1000 (1 m in SketchUp = 1 mm real) is exported with *Model unit* and comes
out at the right size.

### Format

- **Binary** (default): smaller file, read by every slicer.
- **ASCII**: text file, readable in a text editor.

### Place on the ground (Z = 0)

- **Off**: the objects keep their position.
- **Each object**: each selected object is moved down to Z = 0 on its own.
- **Whole selection**: the selection is moved down as one block (its lowest
  point at Z = 0), the gaps between objects are kept.

This is done in the file only: the model is not changed. A group or
component is always moved whole, with everything it contains.

## What is exported

- The visible faces of the selection, with the groups and components they
  contain at any depth. Nested objects are not merged: their triangles are
  written as they are.
- Skipped: hidden objects, objects on hidden tags, objects in hidden tag
  folders, edges, guides, texts, dimensions.
- Mirrored objects (negative scale, *Flip Along*) are written the right way
  out.

## Problems reported

After the export, a window lists the problems found, the file is written
anyway:

- `<object>: not a closed solid, N open edges (exported anyway).` — the
  object has holes or extra faces; a slicer may repair it or print it
  wrongly. Fix it in SketchUp (e.g. with a solid inspector) and export again.
  The name is the path in the selection: `Outer > Inner`.
- `Loose geometry (N faces not in a group or component): not closed, N open
  edges.` — selected faces that are not in a group.

## Limitations

- Faces turned inside out in the model (back face outside) are written as
  they are: use Reverse Faces / Orient Faces in SketchUp first.
- Solids to subtract (Solid Batch / Solid Progress) are exported like the
  other objects: run the boolean operations before exporting.
- A very big model blocks SketchUp while it is exported (about 1.5 s for
  60 000 triangles).
