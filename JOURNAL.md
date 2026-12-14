# Journal des modifications — STL Export PLUS

## Session du 2026-12-14

Création du projet (cadre Plugin SketchUp, SketchUp 2021).

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 11:42 | dépôt git | `git init` (branche main) |
| 11:45 | `stl_export_plus.rb`, `stl_export_plus/version.rb` | Chargeur et version 1.0.0 |
| 11:45 | `stl_export_plus/settings.rb` | Réglages gardés entre sessions (unité, format, pose au sol) et conversion d'unités |
| 11:45 | `stl_export_plus/exporter.rb` | Collecte des triangles (repris de skp_to_dxf, corrigé : objets cachés, miroir, normales, contrôle des solides) et écriture binaire / ASCII, pose au sol dans le fichier |
| 11:45 | `stl_export_plus/main.rb` | Menu Extensions et barre d'outils (Export STL, Settings), export en un clic, fenêtre d'avertissements |
| 11:45 | `stl_export_plus/dialog.rb`, `html/settings.html` | Fenêtre de réglages HtmlDialog (taille gardée par `preferences_key`) |
| 11:50 | `tools/make_icons.ps1`, `stl_export_plus/icons/*.png` | Icônes « STL+ » (16 px dessinée au pixel) et réglages |
| 11:55 | `tools/run_sketchup.ps1` | Lanceur de tests repris d'Alphanum Series |
| 11:55 | `tools/run_tests.rb` | Tests automatiques : ASCII/binaire, unités, miroir, imbrication, objets cachés, balises, solides ouverts, faces isolées, pose au sol, groupe ouvert, erreurs, réglages, vitesse |
| 12:00 | `README.md`, `README.fr.md`, `PRD.md`, `FSD.md`, `LICENSE`, `THIRD_PARTY_NOTICES.md`, `.gitignore` | Documentation initiale |
| 11:53 | — | Tests automatiques SketchUp 2021 : 48/48 PASS ; vitesse : 57 440 triangles, collecte 0,95 s, binaire 0,32 s, ASCII 0,88 s ; aucun nouveau `SketchUp*.dmp` |
| 11:55 | `tools/capture_window.ps1`, `tools/dialog_capture.rb` | Capture de la fenêtre de réglages (outil repris d'Alphanum Series), console PowerShell masquée |
| 11:55 | `stl_export_plus/dialog.rb` | Hauteur 600 (boutons OK/Cancel coupés à 520) ; `preferences_key` renommée `StlExportPlusDlg` (l'ancienne clé gardait la taille 520 de l'essai) |
| 11:55 | `stl_export_plus/exporter.rb` | Avertissement faces isolées : singulier/pluriel (« 1 face ») |
| 11:56 | — | Tests relancés : 48/48 PASS, aucun nouveau `.dmp` |

### Livraison v1.0.0

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 12:10 | — | Test manuel confirmé par l'utilisateur (dont la confirmation de Windows avant de remplacer un fichier) |
| 12:10 | `PRD.md` | EF-01 à EF-16 et NF-01 à NF-05 « livrée en v1.0.0 », historique des livraisons |
| 12:10 | `CHANGELOG.md` | Création, section 1.0.0 |
| 12:10 | `docs/MANUAL.en.md`, `docs/MANUEL.fr.md` | Manuel utilisateur anglais / français |
| 12:10 | `docs/INSTALL.en.md`, `docs/INSTALL.fr.md` | Guide d'installation anglais / français |
| 12:10 | `README.md`, `README.fr.md` | Liens vers l'installation, le manuel et le CHANGELOG |
| 12:12 | `build/stl_export_plus.rbz` | Paquet construit (11 fichiers) ; fichiers déployés dans Plugins identiques au dépôt |
| 12:12 | `docs/claude-skills/sketchup-plugin/SKILL.md` | Copie du skill de cadre, chemins personnels remplacés par `%APPDATA%` |
