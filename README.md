# STL Export PLUS

*[Version française](README.fr.md)*

SketchUp extension that exports the selected objects to **one STL or 3MF file**
for 3D printing, and can open it straight in your slicer (Bambu Studio,
PrusaSlicer, OrcaSlicer...). **1 in the model = 1 in the file** (no scaling),
STL binary or ASCII, 3MF with each object kept apart, named and in its colors,
optional **placing on the ground** done in the file only.

## Install

Download `stl_export_plus.rbz` from [SketchUcation](https://sketchucation.com/extensions/STL_Export_PLUS) (listed as *STL/3MF Export PLUS*), the GitHub release page or `build/`, then Extensions > Extension Manager > Install Extension and choose it.
SketchUp 2017 or later, Windows (tested with 2017 and 2021; macOS not supported). Details: [docs/INSTALL.en.md](docs/INSTALL.en.md).

Full manual: [docs/MANUAL.en.md](docs/MANUAL.en.md) · Changes: [CHANGELOG.md](CHANGELOG.md)

## Use

1. Select the objects to export (groups, components, faces).
2. Click **Export STL** (toolbar *STL Export PLUS*, or Extensions > STL Export PLUS > Export STL).
   The export window opens with your last settings. Its top line checks the
   selection:
   - red: *0 objects selected.* (the Export buttons are greyed);
   - green: *3 objects selected, all solid.*;
   - orange: *3 objects selected, 1 not solid.* (you can export anyway).

   The line follows the selection while the window is open.
3. Click **Open in slicer** (the slicer chosen in the window): no save
   dialog, the file is written next to the `.skp` as
   `_auto-<usual name>.stl` (replaced at each send, listed first) and opened in the slicer. Or click
   **Save...** / **Save and open** to choose where the file goes. Cancel (or
   Esc) closes the window.
4. With *Save...* / *Save and open*, the Windows save dialog opens next to
   the `.skp`, with a name that starts with the name of the `.skp`. Windows
   asks before replacing a file.

A shortcut key can be given to the command *Export STL* in Window >
Preferences > Shortcuts.

## Settings (in the export window)

The values and the size of the window are kept between sessions.

- **Unit**: *Model unit* (default) writes the numbers as they are in the
  model: a model drawn in meters at scale x1000 gives a part in millimeters
  for the slicer. Millimeters, centimeters, meters, inches or feet convert
  the lengths.
- **Format**: *STL binary* (default, smaller file), *STL ASCII* (text) or
  **3MF**: one object per selected group or component, with its name, the
  same size in the slicer as the STL, and with **Colors** ticked the SketchUp
  colors of the faces (a face without material takes the color of its group
  or component).
- **Place on the ground (Z = 0)**: *Off*, *Each object* (each selected object
  is moved down to Z = 0 on its own) or *Whole selection* (moved down as one
  block). Done in the file only: the model is not changed, and groups and
  components are moved whole.
- **Slicer - Open in**: the slicers found on the PC (Bambu Studio,
  PrusaSlicer, OrcaSlicer, Snapmaker Orca) or *Other program...* (Browse).
  With Bambu Studio, a 3MF opens as a new project (Bambu Studio offers to save
  the current one) and an STL is added to the current plate. Turn on *single
  instance* in the preferences of Bambu Studio to reuse its open window. To
  update a part already on the plate, send it again with *Open in slicer* (same
  file) and use *Reload from disk* in the slicer.

## What is exported

- The visible faces of the selection, groups and components included (nested
  objects are not merged: their triangles are written as they are).
- Hidden objects, objects on hidden tags or in hidden tag folders are skipped.
- Mirrored objects (negative scale) are written with their faces the right
  way out.
- An object that is not a closed solid can be exported anyway (orange line).
- Faces turned inside out in the model (back face outside) are written as
  they are: fix them in SketchUp (Reverse Faces / Orient Faces).

## Credits

By **DRO**, developed with **Claude** (Anthropic).

The STL export comes from *SketchUp to DXF STL Converter* (`skp_to_dxf`) by
Nathan Bromham and Konrad Shroeder, Apache License 2.0: see
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## License

MIT: see [LICENSE](LICENSE).
