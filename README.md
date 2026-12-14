# STL Export PLUS

*[Version française](README.fr.md)*

SketchUp extension that exports the selected objects to **one STL file** in one
click, for 3D printing: **1 in the model = 1 in the file** (no scaling), binary
or ASCII, with an optional **placing on the ground** done in the file only.

## Install

Extensions > Extension Manager > Install Extension, choose `build/stl_export_plus.rbz`.
Tested with SketchUp 2021 (Windows). Details: [docs/INSTALL.en.md](docs/INSTALL.en.md).

Full manual: [docs/MANUAL.en.md](docs/MANUAL.en.md) · Changes: [CHANGELOG.md](CHANGELOG.md)

## Use

1. Select the objects to export (groups, components, faces).
2. Click **Export STL** (toolbar *STL Export PLUS*, or Extensions > STL Export PLUS > Export STL).
3. The Windows save dialog opens next to the `.skp`, with a name that starts
   with the name of the `.skp`. Windows asks before replacing a file.
4. A window shows up only if there is a problem (open objects...).

Nothing selected: a message says so. A shortcut key can be given to the
command *Export STL* in Window > Preferences > Shortcuts.

## Settings

**Settings** (toolbar or menu) opens a window; the values and the size of the
window are kept between sessions.

- **Unit**: *Model unit* (default) writes the numbers as they are in the
  model: a model drawn in meters at scale x1000 gives a part in millimeters
  for the slicer. Millimeters, centimeters, meters, inches or feet convert
  the lengths.
- **Format**: *Binary* (default, smaller file) or *ASCII* (text).
- **Place on the ground (Z = 0)**: *Off*, *Each object* (each selected object
  is moved down to Z = 0 on its own) or *Whole selection* (moved down as one
  block). Done in the file only: the model is not changed, and groups and
  components are moved whole.

## What is exported

- The visible faces of the selection, groups and components included (nested
  objects are not merged: their triangles are written as they are).
- Hidden objects, objects on hidden tags or in hidden tag folders are skipped.
- Mirrored objects (negative scale) are written with their faces the right
  way out.
- An object that is not a closed solid is exported anyway and reported with
  its name and the number of open edges.
- Faces turned inside out in the model (back face outside) are written as
  they are: fix them in SketchUp (Reverse Faces / Orient Faces).

## Credits

The STL export comes from *SketchUp to DXF STL Converter* (`skp_to_dxf`) by
Nathan Bromham and Konrad Shroeder, Apache License 2.0: see
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## License

MIT: see [LICENSE](LICENSE).
