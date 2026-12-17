# STL Export PLUS — Installation

*[Version française](INSTALL.fr.md)*

## Requirements

- SketchUp 2017 or later, for **Windows**.
- macOS is not supported.

### Compatibility

| SketchUp | Ruby | Status |
|----------|------|--------|
| 2017 | 2.2 | **Tested** (automatic tests and export window) |
| 2018 | 2.2 | Very likely: same Ruby and same kind of window as 2017 |
| 2019, 2020 | 2.5 | Very likely: between the two tested versions |
| 2021 | 2.7 | **Tested** (automatic tests and daily use) |
| 2022, 2023 | 2.7 | Very likely: same Ruby as 2021 |
| 2024 and later | 3.2 | Likely: the code uses nothing removed in Ruby 3; not tested |
| 2016 and older | — | Not supported (no `UI::HtmlDialog` window) |

Tag folders (hidden folders skip their objects) exist from SketchUp 2021 on;
older versions simply have none.

## Install

1. Get `stl_export_plus.rbz`: [SketchUcation](https://sketchucation.com/extensions/STL_Export_PLUS)
   (listed as *STL/3MF Export PLUS*), the GitHub release page, or the folder
   `build/` of the project.
2. In SketchUp: **Extensions > Extension Manager > Install Extension**.
3. Choose `stl_export_plus.rbz` and accept.
4. The toolbar **STL Export PLUS** (one button: *Export STL*) and the menu
   **Extensions > STL Export PLUS** appear. If the toolbar is not shown:
   View > Toolbars > STL Export PLUS.

## Slicer (optional)

The slicers installed on the PC are found by themselves (Bambu Studio,
PrusaSlicer, OrcaSlicer, Snapmaker Orca). For Bambu Studio, turn on
**single instance** in its preferences: the exported file then goes to the
open Bambu Studio window instead of a new one.

## Shortcut key (optional)

Window > Preferences > Shortcuts, filter `Export STL`, give a key to
*Extensions/STL Export PLUS/Export STL*.

## Update

Install the new `.rbz` the same way; restart SketchUp.

## Uninstall

Extensions > Extension Manager > STL Export PLUS > Uninstall. The settings
stay in the SketchUp preferences (section `StlExportPlus`); they do no harm.

## Manual install (without the Extension Manager)

Copy `stl_export_plus.rb` and the folder `stl_export_plus/` into
`%APPDATA%\SketchUp\SketchUp 2021\SketchUp\Plugins\`, then restart SketchUp.
