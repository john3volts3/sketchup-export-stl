# STL Export PLUS — Installation

*[English version](INSTALL.en.md)*

## Prérequis

- SketchUp 2017 ou plus récent, pour **Windows**.
- macOS n'est pas pris en charge.

### Compatibilité

| SketchUp | Ruby | Statut |
|----------|------|--------|
| 2017 | 2.2 | **Testé** (tests automatiques et fenêtre d'export) |
| 2018 | 2.2 | Très probable : même Ruby et même type de fenêtre que 2017 |
| 2019, 2020 | 2.5 | Très probable : entre les deux versions testées |
| 2021 | 2.7 | **Testé** (tests automatiques et usage quotidien) |
| 2022, 2023 | 2.7 | Très probable : même Ruby que 2021 |
| 2024 et plus récent | 3.2 | Probable : le code n'utilise rien de ce que Ruby 3 a retiré ; non testé |
| 2016 et plus ancien | — | Non pris en charge (pas de fenêtre `UI::HtmlDialog`) |

Les dossiers de balises (un dossier masqué écarte ses objets) existent à
partir de SketchUp 2021 ; les versions plus anciennes n'en ont simplement pas.

## Installation

1. Récupérer `stl_export_plus.rbz` : [SketchUcation](https://sketchucation.com/extensions/STL_Export_PLUS)
   (fiche *STL/3MF Export PLUS*), la page des versions GitHub, ou le dossier
   `build/` du projet.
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
