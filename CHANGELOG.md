# Changelog

## 1.2.0 — 2026-12-14

- **3MF export**: one object per selected group or component, with its name;
  millimeters with the same numbers as the STL (same size in the slicer);
  shared vertices (file 3 to 6 times smaller than a binary STL).
- **Colors** in the 3MF: color of each face, else of its group or component,
  else the default face color of the model.
- **One button, one window**: *Export STL* opens the export window (all the
  settings) with **Cancel**, **Export only** and **Export then open in
  <slicer>**. The *Settings* button is removed.
- **Open in the slicer** after the export: Bambu Studio, PrusaSlicer,
  OrcaSlicer and Snapmaker Orca found on the PC, or any program (Browse).
- **Selection line** at the top of the window, following the selection:
  red (0 objects, Export greyed), green (all solid), orange (some not solid,
  export still possible). No more problem window after the export, no more
  error message when nothing is selected.
- Fixed: the save dialog could open again and again (SketchUp timer bug);
  one export now opens one save dialog.

## 1.0.0 — 2026-12-14

First release.

- **Export STL**: one click exports the selection to one STL file with the
  saved settings; Windows save dialog next to the `.skp`, name starting with
  the `.skp` name. Nothing selected: error message.
- **Settings** window: unit (model unit by default, 1 = 1; mm, cm, m, in,
  ft), format (binary by default, or ASCII), place on the ground (off, each
  object, whole selection — in the file only). Values and window size kept
  between sessions.
- Hidden objects, objects on hidden tags or in hidden tag folders skipped.
- Mirrored objects written the right way out; normals computed from the
  triangles.
- Objects that are not closed solids exported and reported (name, number of
  open edges); a window shows up only when there are problems.
- File written whole or not at all (an existing file is only replaced by a
  complete one).
- Toolbar and Extensions menu: *Export STL* and *Settings*; "STL+" icon.
- STL export adapted from *SketchUp to DXF STL Converter* (Apache 2.0).
