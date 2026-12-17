# STL Export PLUS — SketchUcation Plugin Page Content

This file holds the text of the SketchUcation PluginStore listing. Copy-paste
each section into the matching field of the PluginStore Dev Tool. Pictures:
`icon_54.png`, `icon_512.png` and `screenshots/` in this folder.

> **2026-12-15**: page prepared for the first publication (version 1.4.1).
> The SketchUcation site was being redesigned that day (login not reachable):
> publish when the Dev Tool works again.
>
> **2026-12-17**: the site is back (author area: Dashboard > Plugins, texts in
> Markdown). Plugin created: id `STL_Export_PLUS`, name on SketchUcation
> **STL/3MF Export PLUS**; details, texts, `.rbz` 1.4.1, 54×54 logo and
> gallery (01b, 04, 05, chosen by the author) in place. **Published on
> 2026-12-17** (in the catalogue at once, no approval step). The page has no
> field for `icon_512.png`.

---

## Metadata

- **Plugin name:** STL/3MF Export PLUS (on SketchUcation; id `STL_Export_PLUS`)
- **Version:** 1.4.1
- **Author:** DRO (developed with Claude, Anthropic)
- **Category:** Import/Export, 3D Printing
- **Compatibility:** v2017, v2018, v2019, v2020, v2021/22, v2023, v2024, v2025, v2026
- **Dependencies:** None
- **License:** Free (MIT)
- **Platforms:** Windows only (macOS is not supported)
- **Icon:** `icon_54.png` (list), `icon_512.png` (page)
- **Short description (255 chars max):** One click from SketchUp to your slicer: exports the selection to one STL or 3MF file (1 in the model = 1 in the file, named objects and colors in 3MF) and opens it in Bambu Studio, PrusaSlicer or OrcaSlicer.

---

## Overview

### Description

**One click from SketchUp to your slicer.** Select the objects to print,
click **Open in slicer**: the file is written and opened at once in Bambu
Studio, PrusaSlicer, OrcaSlicer or the slicer of your choice. No save dialog,
no import.

**Key strengths:**

- **Automatic transfer to the slicer** — No folder or name to choose: the
  file goes next to your `.skp` and straight into the slicer. Change the
  model, click again, and *Reload from disk* in the slicer: the part keeps
  its place and settings. Bambu Studio, PrusaSlicer, OrcaSlicer and
  Snapmaker Orca are found automatically.
- **3MF and STL** — **3MF** keeps each object apart, **named** and **in its
  SketchUp colors**, in a file 3 to 6 times smaller than STL. **STL**
  (binary or ASCII) puts everything in one mesh, read by every slicer.
- **Several objects, all on the build plate** — With *Place on the ground:
  Each object*, every object is put at Z = 0 in the file, even if it floats
  or sits on another one in the model: they all land on the plate, ready to
  print. The model itself is never changed.
- **Right size, no scaling** — 1 in the model = 1 in the file.
- **Checked before the export** — A green, orange or red line tells you at
  once if every object is a closed solid.

SketchUp's own export works, but for 3D printing it is a lot of small steps:
choose the format, the unit, the folder, a name, then open the slicer, find
the file and import it. And you find out only in the slicer that a part was
not a closed solid. STL Export PLUS does all of it from one window: it checks
the selection before the export, writes one STL or 3MF file with the right
size, and opens it straight in your slicer.

### Features

- **Open in slicer** — One click: the file is written next to the `.skp`
  (named `_auto-<model name>`, replaced at each send) and opened in your
  slicer. Change the model, send it again, and use *Reload from disk* in the
  slicer: the part keeps its place and settings.
- **Slicers found automatically** — Bambu Studio, PrusaSlicer, OrcaSlicer and
  Snapmaker Orca are found on the PC; any other slicer can be chosen once
  (Browse).
- **STL or 3MF** — STL binary or ASCII (all objects in one mesh), or 3MF with
  each object kept apart, **named** and **in its SketchUp colors** (face
  color, else the color of its group or component). 3MF files are 3 to 6
  times smaller than binary STL.
- **Right size, no scaling** — 1 in the model = 1 in the file, in the model
  unit by default (or mm, cm, m, in, ft). Handy for models drawn at a large
  scale for precision.
- **Selection check before the export** — A colored line at the top of the
  window follows the selection: green (all solid), orange (some objects are
  not closed solids: you can still export, or fix them first), red (nothing to
  export).
- **Place on the ground** — Optional: each object, or the whole selection, put
  at Z = 0 in the file only. The model is never changed.
- **Clean output** — Hidden objects and hidden tags (and tag folders) are
  skipped; mirrored objects are written the right way out; nested groups and
  components are not merged.
- **Safe** — The file is written whole or not at all: an existing file is only
  replaced by a complete one.
- **Save...** / **Save and open** — Choose the folder and name yourself when
  you want to keep a copy.

### Compatibility

| SketchUp | Status |
|---|---|
| 2017 | Tested (automatic tests and export window) |
| 2018, 2019, 2020 | Very likely (between the two tested versions) |
| 2021 | Tested (automatic tests and daily use) |
| 2022, 2023 | Very likely (same Ruby as 2021) |
| 2024 and later | Likely (not tested) |
| macOS | Not supported |

Works in SketchUp Pro and SketchUp Make 2017.

### Requirements

- SketchUp 2017 or later, **Windows**
- A slicer for *Open in slicer* (optional: *Save...* works without one)
- No dependencies

### Installation

1. Download `stl_export_plus.rbz`
2. In SketchUp: **Window > Extension Manager > Install Extension**
3. Select the downloaded `.rbz` file
4. The *STL Export PLUS* toolbar (a 3D printer icon) and the menu
   **Extensions > STL Export PLUS > Export STL** appear

### Quick Start

1. Select the objects to print
2. Click the **STL Export PLUS** button (3D printer icon)
3. Check the colored line at the top, choose the format (STL or 3MF)
4. Click **Open in slicer**: the slicer opens with your parts

Tip for Bambu Studio: turn on *single instance* in its preferences, so the
file goes to the open window instead of a new one.

### Credits

By **DRO**, developed with **Claude** (Anthropic).

The STL export is adapted from *SketchUp to DXF STL Converter*
(`skp_to_dxf`) by Nathan Bromham and Konrad Shroeder, Apache License 2.0
(notice included).

### Source code

https://github.com/john3volts3/sketchup-export-stl

---

## Release Notes

**v1.4.1** (2026-12-15)
- Author shown in the Extension Manager: DRO & Claude (Anthropic); updated
  description

**v1.4.0** (2026-12-15)
- Works in SketchUp 2017 and later (Ruby 2.2); same behaviour in 2021

**v1.3.0** (2026-12-15)
- **Open in slicer** without a save dialog: file `_auto-<name>` next to the
  `.skp`, replaced at each send (*Reload from disk* picks up the changes)
- Buttons: Cancel · Save... · Save and open · Open in slicer
- New toolbar icon (3D printer)

**v1.2.0** (2026-12-14)
- 3MF export: named objects, colors, smaller files
- Opens the file in Bambu Studio, PrusaSlicer, OrcaSlicer, Snapmaker Orca or
  any program
- One button, one window; selection line (green / orange / red) before the
  export

**v1.0.0** (2026-12-14)
- First release: STL binary or ASCII, model unit (1 = 1), place on the
  ground, hidden objects skipped, mirrored objects fixed, open objects
  reported

---

## Documentation (copy-paste this into the Documentation field)

## The export window

Click the **STL Export PLUS** button (or **Extensions > STL Export PLUS >
Export STL**). The window opens with your last settings.

**Selection line** (top):
- green — *3 objects selected, all solid.*
- orange — *3 objects selected, 1 not solid.* (holes or extra faces: a slicer
  may repair or misprint them; you can still export)
- red — *0 objects selected.* (the export buttons are greyed)

**Settings:**
- **Unit** — Model unit (default: 1 in the model = 1 in the file), or mm, cm,
  m, in, ft. Slicers read the numbers as millimeters.
- **Format** — STL binary, STL ASCII, or 3MF (with **Colors**).
- **Place on the ground** — Off, Each object, or Whole selection (in the file
  only).
- **Slicer** — The slicers found on the PC, or *Other program...* (Browse).

**Buttons:**
- **Cancel** (Esc)
- **Save...** — Windows save dialog (next to the `.skp`, name starting with
  the model name)
- **Save and open** — Save dialog, then open in the slicer
- **Open in slicer** (Enter) — No save dialog: `_auto-<name>` next to the
  `.skp`, replaced each time, then opened in the slicer. A model never saved
  gets the save dialog.

## File name

`<model name>.stl` (or `.3mf`), or `<model name>_<object name>.stl` when one
named group or component is exported. *Open in slicer* adds `_auto-` in
front, so these files are easy to spot and listed first.

## Troubleshooting

- **"0 objects selected"** — Select groups, components or faces; hidden
  objects and objects on hidden tags do not count.
- **Orange line** — Some objects are not closed solids (holes, extra faces).
  Fix them (e.g. with Solid Inspector) or export anyway.
- **The slicer does not start** — Choose its program in the Slicer list
  (*Other program...* > Browse).
- **Bambu Studio opens a new window each time** — Turn on *single instance*
  in its preferences.
- **Bambu Studio shows "Import Model: Simplify Colors"** — Normal for a 3MF
  with colors: click **Next** to match the colors to your filaments, or
  **Skip**.
- **A 3MF replaces the Bambu Studio project** — Bambu Studio opens a 3MF as a
  new project (it offers to save the current one); an STL is added to the
  current plate.

## Credits

By DRO, developed with Claude (Anthropic). STL export adapted from
*SketchUp to DXF STL Converter* (`skp_to_dxf`) by Nathan Bromham and Konrad
Shroeder, Apache License 2.0.

---

## Screenshots

In `screenshots/` (made by `tools/make_screenshots.rb` on a demo model; each
picture shows only the SketchUp or Bambu Studio window):

1. `01-export-window.png` — The export window, all solid (green line)
2. `01b-export-window-each-object.png` — Place on the ground: Each object
3. `02-export-window-warning.png` — An open object in the selection (orange line)
4. `03-sketchup.png` — The demo model in SketchUp
5. `04-bambu-studio-import.png` — *Open in slicer*: Bambu Studio receives the
   3MF with its colors
6. `05-bambu-studio-plate.png` — *Open in slicer* with an STL: the part is on
   the plate at once, at its real size (80 x 50 x 30 mm, as in SketchUp)

(For `05`, the default filament of Bambu Studio was set to green.)

## Publication checklist

1. Log in to the PluginStore Dev Tool (plugins.sketchucation.com) with the
   SketchUcation account
2. New plugin: fill the Metadata, Overview, Release Notes and Documentation
   from this file; upload `icon_54.png` / `icon_512.png` and the screenshots
3. Upload `build/stl_export_plus.rbz` (version 1.4.1)
4. Submit for approval by the SketchUcation administrators
5. Optional: a topic in the SketchUcation forum (Plugins) with the link
