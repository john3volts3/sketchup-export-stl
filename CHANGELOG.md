# Changelog

## Unreleased

- Published on SketchUcation (2026-12-17), listed as **STL/3MF Export PLUS**:
  https://sketchucation.com/extensions/STL_Export_PLUS (version 1.4.1, code unchanged). Download link added to the
  README and the install guides.

## 1.4.1 — 2026-12-15

- Author shown in the Extension Manager: **DRO & Claude (Anthropic)**;
  description updated (STL or 3MF, open in the slicer).
- Manual: Bambu Studio's *Simplify Colors* window when a 3MF has colors.
- SketchUcation listing prepared: `docs/sketchucation/` (page text, icons,
  screenshots made by `tools/make_screenshots.rb` on a demo model).

## 1.4.0 — 2026-12-15

- **SketchUp 2017 and later** (Windows): the plugin no longer used Ruby 2.3+
  features, so SketchUp 2017 (Ruby 2.2) failed to load it ("Load Errors").
  Same behaviour and same files as before in SketchUp 2021. Tested with
  SketchUp 2017 and 2021; compatibility table in the install guide.

## 1.3.0 — 2026-12-15

- **Open in slicer without a save dialog** (new main button, Enter): the
  file is written next to the `.skp` as `_auto-<usual name>` (easy to spot, listed first), replacing the file
  of the previous send, then opened in the slicer, so *Reload from disk*
  picks up the changes. A model never saved still gets the save dialog.
- Buttons renamed: **Cancel** · **Save...** · **Save and open** ·
  **Open in slicer** (were *Export only* / *Export then open in*).
- New toolbar icon: a bed slinger 3D printer seen from the front (frame,
  print head, orange part, blue bed), drawn pixel by pixel in 16 and 24 px.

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
