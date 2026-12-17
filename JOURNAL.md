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

### Export 3MF (v1.1.0 en cours) — étape 0, vérification des prémisses

Décision : unité 3MF toujours « millimeter », mêmes nombres que le STL (option A).

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 12:30 | `stl_export_plus/zip_writer.rb` (nouveau) | Écrivain ZIP minimal (Zlib, deflate, CRC32, sans ZIP64), sans API SketchUp |
| 12:30 | `stl_export_plus/threemf.rb` (nouveau) | Paquet 3MF : sommets partagés, triangles dégénérés supprimés, noms échappés, couleurs `basematerials` ou `m:colorgroup` |
| 12:32 | `tools/make_3mf_samples.rb` (nouveau) | 6 fichiers d'essai dans `tools/results/3mf-samples/` ; archives relues sans erreur par .NET et `unzip -t` |
| 12:40 | — | Essai dans Bambu Studio (utilisateur) : taille, objets séparés et nommés, couleurs par objet et par face OK avec `basematerials` et `m:colorgroup` → choix `basematerials` (cœur du standard) |

### Export 3MF — intégration au plugin

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 12:42 | `stl_export_plus/exporter.rb` | Couleur par triangle (matériau de la face, sinon celui hérité du groupe/composant parent) ; `write_3mf` : un objet par partie, mêmes nombres que le STL, faces sans matériau = couleur de face par défaut du modèle |
| 12:42 | `stl_export_plus/settings.rb` | `format` accepte `3mf` ; nouvelle clé `colors` (on/off, défaut on) |
| 12:42 | `stl_export_plus/main.rb` | Chargement de `zip_writer` et `threemf` ; extension `.stl` / `.3mf` selon le format ; textes d'aide |
| 12:42 | `stl_export_plus/version.rb` | 1.1.0 |
| 12:44 | `stl_export_plus/html/settings.html` | Formats « STL binary / STL ASCII / 3MF », case « Colors » (active en 3MF), aide par format, « Done in the exported file only » |
| 12:45 | `tools/run_tests.rb` | Tests 3MF : lecture ZIP (CRC) et XML, unité, sommets partagés, volume, miroir, imbrication, pose au sol, noms XML/accents, couleurs (face, héritée, par défaut, désactivées) |
| 12:46 | — | Tests : 63/63 PASS ; vitesse 57 440 triangles : 3MF 1,32 s, 458 Ko (STL binaire 2,8 Mo) ; archives relues par .NET ; aucun nouveau `.dmp` |
| 12:48 | `tools/dialog_capture.rb` | Capture en mode 3MF (sélecteur CSS `[value=3mf]` invalide remplacé par `setRadio`) |
| 12:55 | — | Test manuel 3MF par l'utilisateur : OK |

### Ouverture dans le trancheur après l'export (v1.2.0, livrée avec le 3MF)

Essais du 2026-12-14 avec Bambu Studio 2.9.2 en instance unique (`bambu-studio.exe <fichier>`) : une seule fenêtre, ouverte ou démarrée ; un 3MF s'ouvre comme nouveau projet (Bambu Studio propose d'enregistrer le projet en cours) ; un STL s'ajoute au plateau sans question. « Reload from disk » existe. Les extensions `.3mf` / `.stl` sont associées à PrusaSlicer dans Windows : le programme doit être lancé explicitement.

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 13:05 | `stl_export_plus/slicers.rb` (nouveau) | Détection des trancheurs (registre Uninstall HKLM 64/32 bits et HKCU : Bambu Studio, PrusaSlicer, OrcaSlicer, Snapmaker Orca ; `DisplayIcon` au chemin doublé corrigé), choix du programme, texte de l'effet (Bambu), lancement sans attendre |
| 13:05 | `stl_export_plus/settings.rb` | `open_in` (auto, none, bambu, prusa, orca, snapmaker, other ; défaut auto = premier trouvé) et `open_other` (chemin, base64) |
| 13:05 | `stl_export_plus/main.rb` | Après l'écriture : question Yes/No « Open … in … ? » avec les avertissements dans la même fenêtre ; message si le programme ne démarre pas |
| 13:06 | `stl_export_plus/dialog.rb`, `html/settings.html` | Section « After export » : liste des trancheurs trouvés + Other (Browse...) + None ; hauteur 700 |
| 13:08 | `tools/run_tests.rb` | Tests : chemins `DisplayIcon`, détection, choix, effet, question, lancement d'un faux programme (`.bat`, chemin avec espace et accent), réglages |
| 13:11 | — | Tests : 79/79 PASS (4 trancheurs trouvés) ; aucun nouveau `.dmp` |
| 13:12 | `stl_export_plus/version.rb` | 1.2.0 |
| 13:15 | — | Test manuel par l'utilisateur : OK |

### Un bouton, une fenêtre (v1.2.0, demande de l'utilisateur)

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 13:20 | `stl_export_plus/main.rb` | Bouton Export : ouvre la fenêtre d'export ; `run_export(ouvrir)` appelé par la fenêtre ; question après export supprimée, trancheur lancé directement ; avertissements après le lancement ; bouton et menu Settings supprimés |
| 13:20 | `stl_export_plus/dialog.rb` | Fenêtre « STL Export PLUS - Export » : rappel `export(json, ouvrir)`, export lancé par minuteur ; `preferences_key` `StlExportPlusExport`, 500 × 680 |
| 13:20 | `stl_export_plus/settings.rb`, `slicers.rb` | `open_in` sans `none` |
| 13:21 | `stl_export_plus/html/settings.html` | Section « Slicer » (Open in, Other + Browse, aide Bambu selon le format) ; boutons Cancel / Export only / Export then open in <trancheur> (grisé sans programme), Entrée et Échap |
| 13:22 | `stl_export_plus/icons/settings_*.png`, `tools/make_icons.ps1` | Icône Settings supprimée |
| 13:23 | `tools/run_tests.rb`, `tools/dialog_capture.rb` | Tests adaptés (choix par défaut de la fenêtre, plus de question) ; capture du nouveau titre |
| 13:24 | — | Tests : 80/80 PASS ; aucun nouveau `.dmp` ; fenêtre capturée (3 boutons sur une ligne) |

### Correction : fenêtres d'enregistrement ouvertes sans fin

Signalé par l'utilisateur : après Export only / Export then open, la fenêtre d'enregistrement de Windows se rouvrait toutes les ~0,5 s, SketchUp à fermer par le Gestionnaire des tâches. Cause : défaut de SketchUp, un minuteur non répétitif (`UI.start_timer(0, false)`) dont le bloc ouvre une fenêtre modale se relance sans fin.

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 13:30 | `stl_export_plus/dialog.rb` | Le minuteur de l'export s'arrête lui-même en premier (`UI.stop_timer`) |
| 13:30 | `stl_export_plus/main.rb` | Verrou : `run_export` ignore un appel pendant un export en cours (corps déplacé dans `export_selection`) |
| 13:31 | `tools/run_tests.rb` | Test du verrou (faux `UI.savepanel` qui relance l'export) |
| 13:32 | `tools/close_windows.ps1`, `tools/timer_loop_test.rb` (nouveaux) | Reproduction réelle : vraies fenêtres d'enregistrement fermées automatiquement (Annuler) et comptées |
| 13:34 | — | Reproduction : minuteur nu = fenêtre rouverte en boucle (arrêtée à 6 par sécurité) ; plugin corrigé = 1 seule fenêtre |
| 13:35 | — | Tests : 82/82 PASS ; aucun nouveau `.dmp` |
| 13:37 | — | Test manuel par l'utilisateur : OK |

### État de la sélection dans la fenêtre d'export (demande de l'utilisateur)

Les problèmes (objets non solides) sont montrés avant de décider d'exporter, et non plus après l'export. Version finale demandée : une seule ligne en haut, rouge (0 objet), verte (N objets, tous solides), orange (N objets, M non solides), sans liste.

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 13:40 | `stl_export_plus/exporter.rb` | `collect(entities, geometry = false)` = contrôle seul (sans triangles) ; `walk` renvoie le nombre de faces visibles ; `Part#open` (objet non solide, aussi pour une définition déjà contrôlée) ; texte d'avertissement sans « (exported anyway) » |
| 13:40 | `stl_export_plus/main.rb` | Fenêtre d'avertissement après l'export supprimée (`report`, `problem_lines`) |
| 13:41 | `stl_export_plus/dialog.rb` | `check_data` (ligne d'état) ; suivi de la sélection par comparaison toutes les 0,5 s (l'observateur de sélection de SketchUp 2021 ne voit pas le retrait d'un objet : vérifié par un diagnostic) ; `init_data` supprimée par erreur lors de ce changement puis rétablie ; hauteur 660 |
| 13:42 | `stl_export_plus/html/settings.html` | Ligne d'état en haut (couleur selon l'état), boutons d'export grisés si rien à exporter ; schéma de pose au sol réduit |
| 13:43 | `tools/run_tests.rb`, `tools/dialog_capture.rb` | Tests : contrôle seul = mêmes parties et avertissements que l'export, objets non solides comptés (même définition deux fois), trois états de la ligne |
| 13:45 | — | Captures d'écran abandonnées : l'utilisateur travaillait sur le PC et ses fenêtres passaient devant (captures supprimées) ; mise en page vérifiée par mesure dans la fenêtre (boutons à 586 sur 608 points visibles) |
| 13:51 | — | Tests : 91/91 PASS ; aucun nouveau `.dmp` |
| 13:58 | `stl_export_plus/main.rb` | Rien de sélectionné au clic sur Export : la fenêtre s'ouvre quand même (ligne rouge, boutons grisés) au lieu du message d'erreur (demande de l'utilisateur) ; déployé, vérification automatique impossible (SketchUp ouvert par l'utilisateur) |

### Livraison v1.2.0

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 13:59 | — | Test manuel confirmé par l'utilisateur (« Tests OK, livraison ») |
| 14:00 | `PRD.md` | EF-17 à EF-21, NF-06, NF-07 « livrée en v1.2.0 » ; EF-01, EF-11 modifiées ; EF-13, EF-14 remplacées ; décisions ; historique |
| 14:00 | `README.md`, `README.fr.md`, `docs/MANUAL.en.md`, `docs/MANUEL.fr.md`, `docs/INSTALL.en.md`, `docs/INSTALL.fr.md` | Fenêtre d'export unique, ligne d'état, 3MF et couleurs, trancheur (instance unique, Reload from disk) |
| 14:00 | `CHANGELOG.md`, `FSD.md` | Section 1.2.0 ; FSD à jour (fenêtre toujours ouverte) |
| 14:01 | — | Tests finaux, SketchUp fermé : 91/91 PASS ; boucle du minuteur : 1 fenêtre d'enregistrement ; sans sélection : ligne rouge et boutons grisés, puis verte après sélection ; aucun nouveau `.dmp` |
| 14:02 | `~/.claude/skills/sketchup-plugin/SKILL.md` (hors dépôt, sauvegardé avant) | Nouveaux pièges : minuteur + fenêtre modale en boucle, observateur de sélection incomplet, captures d'écran, mesure de la mise en page, lancement d'un programme externe, Bambu Studio |
| 14:03 | `docs/claude-skills/sketchup-plugin/SKILL.md` | Copie du skill, chemins personnels remplacés |
| 14:03 | `build/stl_export_plus.rbz` | Paquet reconstruit (12 fichiers) ; fichiers déployés identiques au dépôt |

## Session du 2026-12-15

### Nouvelle icône « bed slinger »

Demande : remplacer l'icône « STL+ » par une imprimante bed slinger bien lisible. Deux propositions dessinées (A vue de face, B vue de profil avec flèches) ; A retenue par l'utilisateur.

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 10:56 | `tools/make_icons.ps1` | Dessin « STL+ » remplacé par des grilles de pixels 24 et 16 px : cadre en portique, axe X et tête, pièce orange, plateau bleu plus large que le cadre, base |
| 10:56 | `stl_export_plus/icons/export_16.png`, `export_24.png` | Régénérées (mêmes noms, `main.rb` inchangé) |
| 10:57 | — | Icônes copiées dans le dossier Plugins de SketchUp 2021 (identiques au dépôt) ; redémarrage de SketchUp nécessaire |
| 10:58 | `PRD.md`, `FSD.md`, `CHANGELOG.md` | EF-22 (validée) ; description de l'icône ; section Unreleased |

### « Open in <trancheur> » sans fenêtre d'enregistrement

Demande : pouvoir envoyer directement au trancheur sans passer par la sauvegarde. Un trancheur ne reçoit qu'un chemin de fichier : le fichier est donc écrit automatiquement. Choix de l'utilisateur : à côté du `.skp`, nom fixe (le nom proposé habituel) remplacé à chaque envoi (plutôt qu'un nom avec l'heure, pour que *Reload from disk* suive) ; modèle jamais enregistré → fenêtre d'enregistrement ; 3 boutons d'action ; rien pour `result.json`.

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 11:40 | `stl_export_plus/main.rb` | `run_export(mode)` (`save` / `save_open` / `open`, `MODES`, valeur inconnue = `save`) ; nom proposé sorti de `ask_path` dans `default_file` ; `auto_path` (dossier du `.skp`, nil si modèle non enregistré) |
| 11:41 | `stl_export_plus/dialog.rb` | Le rappel `export` transmet le mode au lieu de vrai/faux |
| 11:43 | `stl_export_plus/html/settings.html` | Boutons Cancel / Save... / Save and open / Open in <trancheur> (principal, Entrée) ; ligne d'aide « Open in » et info-bulles |
| 11:45 | `tools/run_tests.rb` | Tests : nom et chemin automatiques, `open` sans fenêtre d'enregistrement, trancheur lancé avec le fichier, fichier remplacé, modèle non enregistré → fenêtre d'enregistrement, `save` sans trancheur |
| 11:55 | — | Tests : 105/105 PASS ; aucun nouveau `.dmp` |
| 12:05 | `stl_export_plus/html/settings.html` | Mesure dans la fenêtre (484 × 608) : 4 boutons sur deux lignes et bouton principal caché → « Save and open » sans nom du trancheur, aide raccourcie à une ligne (détail en info-bulle), boutons un peu moins larges (padding 9, marge 6) ; nouvelle mesure : 4 boutons sur une ligne, bas à 603 sur 608 |
| 12:10 | `PRD.md`, `FSD.md`, `docs/MANUAL.en.md`, `docs/MANUEL.fr.md`, `README.md`, `README.fr.md`, `CHANGELOG.md` | EF-23 (validée), décision ; FSD modes et `auto_path` ; manuels et README (nouveaux boutons, Reload from disk) ; CHANGELOG Unreleased |
| 12:25 | `stl_export_plus/html/settings.html` | Bouton principal toujours « Open in slicer » (sans le nom du trancheur, déjà choisi au-dessus ; évite un nom trop long) ; aide « Open in slicer: ... » ; mesure : 4 boutons sur une ligne, aide sur une ligne |
| 12:26 | `README.md`, `README.fr.md`, `docs/MANUAL.en.md`, `docs/MANUEL.fr.md`, `CHANGELOG.md`, `FSD.md`, `PRD.md` | Libellé « Open in slicer » |
| 12:40 | `stl_export_plus/main.rb` | Fichier de « Open in slicer » préfixé `_auto-` (`AUTO_PREFIX`) : repérable, en tête de liste par nom (demande de l'utilisateur) ; nom de *Save...* inchangé |
| 12:40 | `stl_export_plus/html/settings.html`, `tools/run_tests.rb` | Aide et info-bulle (`_auto-`) ; tests avec le préfixe |
| 12:42 | `README.md`, `README.fr.md`, `docs/MANUAL.en.md`, `docs/MANUEL.fr.md`, `FSD.md`, `PRD.md`, `CHANGELOG.md` | Préfixe `_auto-` documenté |
| 12:50 | — | Tests : 105/105 PASS (fichier `_auto-…` à côté du .skp) ; aide sur une ligne, 4 boutons sur une ligne ; aucun nouveau `.dmp` ; déployé |

### Livraison v1.3.0

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 13:00 | — | Test manuel confirmé par l'utilisateur (« Test OK, livraison ») ; macOS : non (décision), tester SketchUp 2017+ plus tard |
| 13:01 | `stl_export_plus/version.rb` | Version 1.3.0 |
| 13:01 | `PRD.md` | EF-22, EF-23 « livrée en v1.3.0 », EF-16 remplacée ; macOS exclu ; SketchUp 2017+ à tester avant SketchUcation ; historique |
| 13:01 | `CHANGELOG.md`, `docs/INSTALL.en.md`, `docs/INSTALL.fr.md` | Section 1.3.0 ; « macOS n'est pas pris en charge » |
| 13:02 | `build/stl_export_plus.rbz` | Paquet reconstruit (12 fichiers, ZIP vérifié) ; fichiers déployés identiques au dépôt. Tests 105/105 PASS sur ce code (seul `version.rb` a changé depuis, syntaxe vérifiée) |
| 13:02 | — | Skill `sketchup-plugin` inchangé depuis la copie du 2026-12-14 : pas de nouvelle copie |

### Compatibilité SketchUp 2017 (branche `compat-2017`)

Demande : tester en SketchUp 2017 (seule autre version disponible ; 2023 sans licence) et indiquer dans la doc la probabilité pour les autres versions. Consignes : 2017 pas prioritaire, ne pas casser 2021 ; point de retour avant tout changement.

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 14:40 | — | Diagnostic dans SketchUp 2017 (17.2, Ruby 2.2.4, Chrome 52) : fenêtre « Load Errors » (lue puis fermée par WM_CLOSE, sans capture) : `settings.rb` (`rescue` dans un bloc `do`) et `threemf.rb` (`<<~`, `&.`) ne compilent pas → plugin non chargé ; `Array#sum`, `String#unpack1` absents ; API (HtmlDialog, unités, registre, Zlib) présentes |
| 14:50 | — | Tag `v1.3.0-ok-2021` (point de retour, poussé) ; branche `compat-2017` |
| 14:55 | `stl_export_plus/threemf.rb` | `<<~XML` → `<<-XML.gsub(/^ {6}/, '')` ; `&.first` → test explicite |
| 14:55 | `stl_export_plus/exporter.rb` | `parts.sum(&:triangles)` → `inject` (3 endroits) ; `String.new(encoding:)` → `String.new.force_encoding` |
| 14:55 | `stl_export_plus/settings.rb` | `begin/rescue` dans le bloc ; `unpack1` → `unpack(...).first` |
| 14:56 | — | Équivalence vérifiée avec Ruby 3.3 : ancien et nouveau code, mêmes entrées → même SHA-256 (XML 3MF avec/sans couleurs, constantes, réglages lus, cas d'erreur) |
| 15:00 | `tools/run_tests.rb` | Compatible Ruby 2.2 (`tally`, `slice`, `sum`, `unpack1`) ; modèle de test réellement enregistré dans `tools/results` au lieu d'une méthode ajoutée à `model` (refusée par SketchUp 2017 : « expected Sketchup::Model ») ; chemins comparés après `File.expand_path` |
| 15:05 | `tools/run_sketchup.ps1` | Signal sonore avant le lancement de SketchUp (demande de l'utilisateur) |
| 15:10 | — | Tests : 2021 105/105, 2017 102/102 (3 tests sautés : dossiers de balises et `active_path=` absents de 2017) ; fenêtre d'export en 2017 : données chargées, 4 boutons sur une ligne, visibles ; aucun `.dmp` |
| 15:15 | `docs/INSTALL.en.md`, `docs/INSTALL.fr.md`, `README.md`, `README.fr.md`, `FSD.md`, `PRD.md`, `CHANGELOG.md` | Tableau de compatibilité (2017 et 2021 testés, autres versions jugées), NF-01, décision, CHANGELOG Unreleased |

### Livraison v1.4.0

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 15:15 | — | Test manuel confirmé par l'utilisateur en 2021 et 2017 (« test ok ») |
| 15:16 | `stl_export_plus/version.rb` | Version 1.4.0 |
| 15:16 | `CHANGELOG.md`, `PRD.md` | Section 1.4.0 ; historique (NF-01 : SketchUp 2017 et plus récent) |
| 15:17 | `build/stl_export_plus.rbz` | Paquet reconstruit (12 fichiers, ZIP vérifié) ; déployé dans SketchUp 2021 et 2017, identique au dépôt. Tests sur ce code : 2021 105/105, 2017 102/102 (seul `version.rb` a changé depuis, syntaxe vérifiée) |
| 15:18 | `~/.claude/skills/sketchup-plugin/SKILL.md` (hors dépôt, sauvegardé avant) | Section « Compatibilité SketchUp 2017+ » : Ruby par version, tournures interdites pour Ruby 2.2, fenêtre « Load Errors », modèle et méthode singleton en 2017, méthode sûre (tag + branche + comparaison), signal sonore |
| 15:18 | `docs/claude-skills/sketchup-plugin/SKILL.md` | Copie du skill, chemins personnels remplacés |
| 15:19 | — | Branche `compat-2017` fusionnée dans `main` ; tag `v1.4.0` |

### Préparation de la publication SketchUcation

Demande : dossier de publication (docs, captures), dépôt GitHub public, auteur = pseudo + Claude. Site SketchUcation en cours de refonte (connexion impossible ce jour ; page « Page not found » sur une ancienne adresse). Auteur décidé : **DRO** (auteur de Solid Batch sur SketchUcation) ; autres plugins non modifiés.

| Heure | Fichier | Modification |
|-------|---------|--------------|
| 15:50 | — | Historique git vérifié avant mise en public : 4 commits, adresse noreply de GitHub, aucun chemin personnel, aucune IP ni e-mail |
| 16:20 | `stl_export_plus.rb` | `ext.creator = 'DRO & Claude (Anthropic)'`, `ext.copyright = '(c) 2026 DRO'`, description (STL ou 3MF, ouverture dans le trancheur) |
| 16:21 | `README.md`, `README.fr.md` | Ligne de crédits DRO / Claude |
| 16:25 | `tools/make_icons.ps1`, `docs/sketchucation/icon_54.png`, `icon_512.png` | Icônes de la fiche (dessin 24 px agrandi ×2 et ×21, pixels nets) ; icônes de la barre d'outils inchangées (empreintes vérifiées) |
| 16:30 | `tools/print_window.ps1` (nouveau) | Capture d'UNE fenêtre par PrintWindow (PW_RENDERFULLCONTENT), limitée aux fenêtres du programme visé : aucune autre fenêtre dans l'image |
| 16:32 | `tools/make_screenshots.rb` (nouveau) | Modèle de démo « Bracket » (mm, pièces nommées et colorées, une pièce ouverte), captures 01 à 04 ; Bambu Studio seulement s'il n'est pas déjà ouvert ; réglages restaurés |
| 16:40 | `docs/sketchucation/SKETCHUCATION.md` (nouveau) | Fiche PluginStore champ par champ (modèle de Solid Batch) : métadonnées, description courte 207 car., présentation, compatibilité, notes de version, documentation, captures, liste des étapes |
| 16:42 | `docs/claude-skills/sketchup-plugin/SKILL.md` | Ligne sur les licences SketchUp de l'utilisateur rendue générique (avant mise en public) |
| 16:43 | `CHANGELOG.md`, `PRD.md` | Unreleased ; EF-24, EF-25, décision |
| 16:50 | `tools/print_window.ps1` | Recadrage automatique (SketchUp 2021 se dessine à sa taille logique, bords invisibles noirs), option `-Largest`, liste des fenêtres en cas d'échec, option `-PressEnter` |
| 16:55 | `tools/make_screenshots.rb` | Efface le contenu du modèle de départ de l'utilisateur avant la démo (cône et textes avec liens personnels sur la 1re capture, supprimée) ; capture 01b « Each object » ; resélection avant l'envoi (sinon message « Nothing is selected ») ; STL envoyé à Bambu Studio pour la capture du plateau |
| 17:00 | `tools/run_sketchup.ps1` | Signal sonore seulement avant SketchUp 2017 (l'utilisateur doit y cliquer), plus avant 2021 ni Bambu Studio |
| 17:05 | `docs/sketchucation/screenshots/` | 6 captures : 01, 01b, 02 (fenêtre d'export), 03 (modèle de démo), 04 (import 3MF en couleurs dans Bambu Studio), 05 (STL sur le plateau, 80 x 50 x 30 mm) |
| 17:10 | `stl_export_plus/version.rb` | 1.4.1 |
| 17:12 | `docs/MANUAL.en.md`, `docs/MANUEL.fr.md` | Fenêtre *Simplify Colors* de Bambu Studio à l'import d'un 3MF en couleurs |
| 17:13 | `CHANGELOG.md`, `PRD.md` | Section 1.4.1 ; EF-24, EF-25 livrées en v1.4.1 ; historique |

Livraison **v1.4.1** : tests 105/105 (2021) et 102/102 (2017) sur le code de l'auteur ; test utilisateur OK dans SketchUp 2021.

| 17:20 | — | Dépôt GitHub passé en **public** (accord de l'utilisateur) ; release GitHub `v1.4.1` avec `stl_export_plus.rbz` |

## Session du 2026-12-17

### Publication SketchUcation

Site SketchUcation de retour (bandeau d'incident de sécurité toujours affiché). Nouvel espace auteur : Dashboard > Plugins ; fiche en Markdown (Overview, Quick start, Documentation, Release notes), envoi du `.rbz`, logo 54×54, galerie.

| Heure | Fichier | Modification |
|-------|---------|--------------|
| — | `docs/sketchucation/SKETCHUCATION.md` | Description principale réécrite à la demande de l'utilisateur : points forts en tête (transfert automatique dans le trancheur, 3MF et STL, tous les objets posés sur le plateau avec *Each object*, bonne taille, contrôle avant export) ; note d'état du 2026-12-17 |
| — | — | SketchUcation : extension `STL_Export_PLUS` créée **non publiée** ; enregistrés : nom, version 1.4.1, résumé, lien GitHub, emplacement dans SketchUp, versions 2017 à 2026, catégories Import/Export et 3D Printing, Overview (+ « All features »), Quick start, Documentation, Release notes |
| — | — | Envoi du `.rbz`, du logo et des captures non fait : l'extension Chrome n'accepte pas les fichiers du dossier du projet (à faire par l'utilisateur ou après autorisation) |
| — | — | Fichiers envoyés par l'utilisateur : `.rbz` 1.4.1 (19,1 Ko, taille identique au paquet local), logo 54×54, galerie 01b, 04, 05 ; nom de la fiche changé par l'utilisateur en **STL/3MF Export PLUS** ; liste de contrôle du site complète (« ready to go live ») |
| — | `docs/sketchucation/SKETCHUCATION.md` | Nom sur SketchUcation et état de la fiche |
| — | — | Fiche **publiée** par l'utilisateur (« Published », au catalogue le 17 Dec 2026, sans étape d'approbation). Constat : le catalogue affiche le nom du compte SketchUcation comme auteur (champ *Author name* du profil auteur = nom du compte), contraire à la décision « auteur DRO » |
| — | `docs/sketchucation/SKETCHUCATION.md`, `PRD.md` | Publication, nom de la fiche, galerie à 3 images ; historique des livraisons |
| — | — | Profil auteur SketchUcation : *Author name* nom du compte → **DRO** (accord de l'utilisateur) ; vaut pour ses 5 extensions ; catalogue vérifié : « By DRO » |
| — | `README.md`, `README.fr.md`, `docs/INSTALL.en.md`, `docs/INSTALL.fr.md`, `CHANGELOG.md` | Lien de téléchargement SketchUcation (https://sketchucation.com/extensions/STL_Export_PLUS) ; CHANGELOG : section Unreleased (publication, code inchangé) |
