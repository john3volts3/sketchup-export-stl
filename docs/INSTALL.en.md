# STL Export PLUS — Installation

*[Version française](INSTALL.fr.md)*

## Requirements

- SketchUp 2021 for Windows (tested). Other versions are not tested yet.
- macOS is not supported.

## Install

1. Get `stl_export_plus.rbz` (folder `build/` of the project, or the release
   page).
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
