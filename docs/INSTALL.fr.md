# STL Export PLUS — Installation

*[English version](INSTALL.en.md)*

## Prérequis

- SketchUp 2021 pour Windows (testé). Les autres versions ne sont pas encore
  testées.
- macOS n'est pas pris en charge.

## Installation

1. Récupérer `stl_export_plus.rbz` (dossier `build/` du projet, ou page des
   versions).
2. Dans SketchUp : **Extensions > Gestionnaire d'extensions > Installer
   l'extension**.
3. Choisir `stl_export_plus.rbz` et accepter.
4. La barre d'outils **STL Export PLUS** (un bouton : *Export STL*) et le
   menu **Extensions > STL Export PLUS** apparaissent. Si la barre n'est pas
   visible : Affichage > Barres d'outils > STL Export PLUS.

## Trancheur (facultatif)

Les trancheurs installés sur le PC sont trouvés tout seuls (Bambu Studio,
PrusaSlicer, OrcaSlicer, Snapmaker Orca). Pour Bambu Studio, activer
l'**instance unique** dans ses préférences : le fichier exporté va alors
dans la fenêtre Bambu Studio ouverte au lieu d'en ouvrir une nouvelle.

## Raccourci clavier (facultatif)

Fenêtre > Préférences > Raccourcis, filtrer sur `Export STL`, attribuer une
touche à *Extensions/STL Export PLUS/Export STL*.

## Mise à jour

Installer le nouveau `.rbz` de la même façon, puis redémarrer SketchUp.

## Désinstallation

Extensions > Gestionnaire d'extensions > STL Export PLUS > Désinstaller. Les
réglages restent dans les préférences de SketchUp (section `StlExportPlus`) ;
ils ne gênent pas.

## Installation manuelle (sans le gestionnaire d'extensions)

Copier `stl_export_plus.rb` et le dossier `stl_export_plus/` dans
`%APPDATA%\SketchUp\SketchUp 2021\SketchUp\Plugins\`, puis redémarrer
SketchUp.
