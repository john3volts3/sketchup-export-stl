# Changelog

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
