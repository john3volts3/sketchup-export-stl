---
name: sketchup-plugin
description: Directives de developpement obligatoires pour plugins SketchUp (Ruby API) — structure, API, workflow, livraison, FSD
user-invocable: true
---

# Directives de developpement — Plugins SketchUp (Ruby API)

## 1. Structure d'un plugin SketchUp

```
nom_plugin.rb                    # Loader principal (point d'entree)
nom_plugin/
  main.rb                        # Logique principale
  version.rb                     # Constante VERSION
  icons/
    nom_16.png                   # Icone toolbar 16x16
    nom_24.png                   # Icone toolbar 24x24
```

- Module Ruby : `NomPlugin` en CamelCase (ex: `MonPlugin`, `ToolBox`)
- Fichiers/dossiers : `nom_plugin.rb`, `nom_plugin/` en snake_case (ex: `mon_plugin.rb`, `tool_box/`)
- Le loader `.rb` utilise `SketchupExtension` + `Sketchup.register_extension`
- Le `main.rb` contient la logique, les menus et la toolbar
- Guard `unless @loaded` pour eviter les doublons de menu/toolbar au reload

## 2. Coherence de nommage

- Le **nom affiche** du plugin (ex: `Mon Plugin`) doit etre **strictement identique** dans :
  - Le champ `name` du `SketchupExtension.new` (Extension Manager)
  - Le sous-menu dans `Extensions` (`UI.menu('Extensions').add_submenu('Mon Plugin')`)
  - Le titre de la toolbar (`UI::Toolbar.new('Mon Plugin')`)
  - Le namespace du registre SketchUp (`Sketchup.read_default('MonPlugin', ...)`)
  - Les logs console (`puts "[Mon Plugin] ..."`)
- **Ne JAMAIS** utiliser des variantes (abrege, casse differente, traduction) entre ces emplacements.

## 3. Recherche API obligatoire avant implementation

**Avant d'ecrire du code**, surtout pour des operations geometriques complexes :

1. **Rechercher les methodes API disponibles** dans la documentation SketchUp Ruby API.
2. Lister 2-3 approches possibles avec avantages/inconvenients.
3. **Privilegier les algorithmes eprouves** (ex: pattern Eneroth Solid Tools pour les booleennes) plutot que des approches custom.
4. Ne commencer a coder qu'apres validation de l'approche par l'utilisateur.

**Ne PAS** tenter des approches booleennes geometriques personnalisees — elles echouent presque toujours. Utiliser des algorithmes deja valides comme reference.

## 4. API SketchUp — Points critiques

### Creation de geometrie

- `entities.add_line(pt1, pt2)` : cree un edge mais ne declenche PAS la detection de faces
- `entities.add_face(points)` : cree une face explicitement
- **`edge.find_faces`** : INDISPENSABLE apres `add_line` pour la detection/creation de faces
- `edge.split(0.5)` : coupe un edge en deux au milieu

### Detection de geometrie sur une face

- **`face.classify_point(point)`** : 1=PointInside, 2=PointOnVertex, 4=PointOnEdge, 8=PointOutside, 16=PointNotOnPlane

### Pattern fiable pour forcer la re-detection de faces

```ruby
pt1 = edge.start.position.clone
pt2 = edge.end.position.clone
edge.erase!
new_edge = entities.add_line(pt1, pt2)
new_edge.find_faces if new_edge
```

### Operations undoable

```ruby
model.start_operation('NomOperation', true)
begin
  # ... modifications ...
  model.commit_operation
rescue => e
  model.abort_operation
  UI.messagebox("Error: #{e.message}", MB_OK)
end
```

### Operations transparentes — batch rapide avec undo unique

```ruby
first_op = true
items.each do |item|
  model.start_operation('Batch Op', true, false, !first_op)
  first_op = false
  # ... operation sur item ...
  model.commit_operation
end
```

### Barre de statut — progression

```ruby
Sketchup.status_text = "Mon Plugin — Etape #{current}/#{total} (#{pct}%)"
```

Attention : pendant une longue boucle Ruby, la barre d'etat n'est **pas redessinee**. Pour une vraie progression (fenetre + Cancel), voir 8 bis « Progression et Cancel pendant un long calcul ».

### Contexte actif

- Toujours utiliser `model.active_entities` (pas `model.entities`) pour travailler dans le contexte d'edition actuel

## 4 bis. Unites — toujours l'unite du modele

**REGLE OBLIGATOIRE** — Toute longueur saisie ou affichee par le plugin (dialogue, VCB, rapport) est dans **l'unite par defaut du modele** choisie par l'utilisateur : dans un document en metres, `1` = 1 m ; en mm, `1` = 1 mm. Ne jamais imposer des mm ni des pouces.

- Lire l'unite : `model.options['UnitsOptions']['LengthUnit']` (0 in, 1 ft, 2 mm, 3 cm, 4 m, 5 yd) et convertir explicitement vers les pouces internes avec un facteur (in 1, ft 12, mm 1/25.4, cm 1/2.54, m 1/0.0254, yd 36).
- Afficher le nom de l'unite a cote des champs (`m`, `mm`...) **sauf si l'utilisateur l'a masque** : si `model.options['UnitsOptions']['SuppressUnitsDisplay']` est vrai (Infos sur le modele > Unites > case « Afficher le format d'unite » decochee), n'afficher AUCUN nom d'unite nulle part (champs, apercus, aides, rapports, barre d'etat) — seulement les nombres. Lire ce reglage a chaque ouverture du dialogue (il depend du modele). Obligatoire sans que l'utilisateur ait a le demander.
- **Ne JAMAIS** convertir un texte saisi avec `to_f` en le traitant comme des pouces (`"5".to_f` = 5 pouces = 12,7 cm) : c'est l'erreur qui a rendu les parametres de Path Bend sans effet (2026-12-07). Ne pas supposer que `UI.inputbox` renvoie une `Length` : convertir soi-meme (facteur ci-dessus, ou `String#to_l` qui lit dans l'unite du modele).
- Accepter la virgule decimale (`0,2`).
- Memoriser les valeurs telles que saisies (en unites du modele), comme Vis Filets.
- Beaucoup de modeles de l'utilisateur sont dessines a l'echelle x1000 (petites pieces a imprimer) : les valeurs par defaut doivent rester raisonnables dans l'unite du modele.
- Dialogues de parametres : preferer un `UI::HtmlDialog` avec un schema ou les champs sont places sur les cotes (modele Vis Filets / Screw Former) plutot que `UI.inputbox`.

## 5. Tolerances geometriques

- Les tolerances pour les checks geometriques (coplanarite, distance) doivent etre **proportionnelles au rayon/taille** de l'objet, pas absolues.
- Coplanarite : normaliser les vecteurs avant le dot product (`v.normalize!` puis `v.dot(normal).abs < 0.01`)
- Distance : `[tolerance_base, rayon * 0.005].max`
- Une tolerance absolue de 0.1 echoue pour les grands objets (r>300).

## 6. Workflow de developpement

### Copie directe dans les plugins

```bash
cp nom_plugin/main.rb "%APPDATA%/SketchUp/SketchUp 2021/SketchUp/Plugins/nom_plugin/main.rb"
```

**Toujours copier les fichiers modifies vers le dossier plugins** apres chaque modification.

### Rechargement sans redemarrer SketchUp

```ruby
load 'nom_plugin/main.rb'
```

**Quand le reload suffit** : modification de logique, methodes, algorithmes.
**Quand il FAUT redemarrer** : icones, nouveaux boutons/menus, loader, version.rb.

### Construction du .RBZ

```powershell
Compress-Archive -Path 'nom_plugin.rb','nom_plugin' -DestinationPath 'build/nom_plugin.zip' -Force
Rename-Item 'build/nom_plugin.zip' 'nom_plugin.rbz' -Force
```

### Chemin plugins SketchUp

```
%APPDATA%/SketchUp/SketchUp 2021/SketchUp/Plugins/
```

## 7. Cercles et ArcCurve

- Les cercles/arcs sont des objets `Sketchup::ArcCurve` — si on `erase!` leurs edges et qu'on les retrace avec `add_line`, l'objet ArcCurve est detruit.
- Pour preserver les cercles/arcs, sauvegarder les parametres AVANT d'effacer, puis recreer avec `entities.add_arc(...)`.
- `entities.weld(edges)` regroupe des edges libres en Curve (disponible depuis SketchUp 2020.1).
- **Reparer des cercles/arcs casses en vrais cercles natifs** (ArcCurve, inference du centre) ou toucher a des cercles/cylindres : **charger le skill `/sketchup-native-circles`** (methode de Re-Cercle). `weld` ne donne qu'une Curve simple, sans inference : secours uniquement.

## 8. Erreurs courantes a eviter

1. Ne JAMAIS compter sur `add_line` pour declencher la creation de faces → toujours appeler `find_faces`
2. Ne JAMAIS supprimer des edges de trous en pensant les retracer — les faces du trou disparaissent aussi
3. `entityID` change quand une entite est detruite/recree par `find_faces`
4. `face.plane` retourne `[a, b, c, d]` — utiliser pour tester la coplanarite entre faces

## 8 bis. Pieges SketchUp 2021 verifies (Alphanum Series, 2026-12-08)

### Fenetres HtmlDialog = Chrome 64
- Le navigateur de SketchUp 2021 est **Chrome 64** (`navigator.userAgent`). Tester ce qui n'existe pas encore en 64 :
  - `gap` en `display:flex` est **ignore** (support Chrome 84) → elements colles. Utiliser des marges ou une mise en page « en ligne » (`inline-block` + `margin`).
  - `<input type="color">` n'ouvre **aucun** selecteur. Faire une palette en HTML (pastille + grille de couleurs + champ `#RRGGBB`).
  - `<input list>` + `<datalist>` ne propose que les entrees qui commencent comme le texte deja saisi → pour une liste complete (polices...), utiliser un vrai `<select>`.
  - Un `<fieldset>` s'elargit a la largeur de son contenu insecable (barre de defilement horizontale) → `fieldset{min-width:0}` et contenu qui peut revenir a la ligne.
- Controle visuel : capturer la fenetre (PowerShell `EnumWindows` + `CopyFromScreen` sur le titre du dialogue) pendant un test automatique, puis lire le PNG.

### Reglages des outils natifs (3D Text...)
- `Sketchup.read_default` ne lit que la partie privee des preferences : les reglages des outils natifs (`SharedPreferences.json` > `Shared for All Computers` > `ThreeDText`) sont **inaccessibles** par l'API, sous aucun nom de section.
- SketchUp ne les ecrit dans le JSON qu'au demarrage, a la fermeture ou a des moments non maitrisables (ni `write_default`, ni fermeture de dialogue, ni changement d'outil, ni operation ne forcent l'ecriture) → ne **jamais** promettre de « suivre » un reglage d'outil natif ; faire choisir la valeur dans le plugin.
- `Entities#add_3d_text` pose le **bas de la boite englobante** a y = 0, pas la ligne de base (« g » et « - » seuls sont decales). Pour aligner des textes generes separement : mesurer le decalage de S dans un groupe jetable contenant `"H   S"` (bas du H = ligne de base), puis deplacer S. Police inconnue : `add_3d_text` substitue une police par defaut **sans erreur**. Un groupe reste vide (texte d'espaces) → SketchUp le supprime aussitot (`valid?` faux).

### Boite englobante en cache
- Apres `entities.transform_entities(...)` a l'interieur d'un groupe/composant, `definition.bounds` et `instance.bounds` restent **anciens** (meme apres `commit_operation`) : boite de selection fausse et mesures fausses. Appeler `definition.invalidate_bounds` ; pour mesurer, preferer les positions des sommets.

### Performance (mesure sur 120 nombres 3D Text, Alphanum Series 1.1.0)
- **Mesurer avant d'optimiser** : envelopper les methodes du module dans un script de test (`define_singleton_method` + `Process.clock_gettime`) et `prepend` sur `Sketchup::Group#explode` ; l'hypothese de depart etait fausse (le plus lent n'etait pas `add_3d_text`).
- `Entities#transform_entities` (mise a l'echelle de la geometrie d'un groupe) est **lent** : ~30 ms par groupe. Plus rapide : generer la geometrie une fois dans un groupe temporaire, puis `grp.entities.add_instance(tmp.definition, transformation).explode` (~6 ms) — la transformation (meme une echelle non uniforme) est integree a la geometrie, sans boite englobante en cache.
- Generer **une seule fois** chaque texte / glyphe distinct et le copier ; mettre en cache les mesures (largeurs, ligne de base).
- `DefinitionList#remove` est **tres lent** (~140 ms par definition, 18 s pour 120). Ranger les groupes temporaires dans **un groupe conteneur** et l'effacer d'un coup a la fin : SketchUp supprime lui-meme leurs definitions (aucune definition laissee au modele). Vider et reutiliser un groupe (`entities.clear!`) est plus lent que creer un groupe neuf.
- Verifier qu'une optimisation ne change pas le resultat : signature (nom, bornes des sommets, nombre de faces de chaque groupe) avant / apres.

### Progression et Cancel pendant un long calcul
- Pendant une boucle Ruby, SketchUp ne redessine **rien** (ni la vue, ni la barre d'etat, ni les dialogues) → l'utilisateur croit que c'est bloque. Solution verifiee : decouper le travail en **tranches de ~0,2 s** enchainees par `UI.start_timer(0, false)` ; chaque tranche dans `model.start_operation(nom, true, false, tranche > 0)` (operations transparentes chainees = **un seul Undo** pour tout, verifie sur 60 tranches).
- Fenetre de progression = `UI::HtmlDialog` **non modale** (`show`) : **`show_modal` bloque Ruby sous Windows** (le travail ne continue pas). Mise a jour par `execute_script` entre les tranches ; un clic sur un bouton (Cancel) arrive bien a Ruby entre deux tranches. N'ouvrir la fenetre que si le travail depasse ~0,5 s.
- **Cancel** = ne plus programmer de tranche, puis `Sketchup.undo` (efface toutes les tranches deja validees, laisse intact ce qui precedait). Garde-fou : si l'objet cree n'est plus `valid?` (l'utilisateur a fait Ctrl+Z lui-meme), ne pas refaire `Sketchup.undo` (cela annulerait une action precedente de l'utilisateur). Faire le travail du Cancel depuis un minuteur, pas directement dans le rappel du dialogue.
- Mettre un `<title>` dans le HTML d'un `HtmlDialog` charge par `set_html` : sinon la fenetre peut s'appeler « SketchUp » au debut.
- Exemple complet : Alphanum Series (`builder.rb` `Builder::Job#step`, `place_tool.rb`, `progress.rb`).

### Minuteur + fenetre modale = boucle sans fin (STL Export PLUS, 2026-12-14)
- Un minuteur **non repetitif** (`UI.start_timer(0, false)`) dont le bloc ouvre une fenetre **modale** (`UI.savepanel`, `UI.openpanel`, `UI.messagebox`) **se relance sans fin** : une nouvelle fenetre toutes les ~0,5 s, SketchUp a tuer dans le Gestionnaire des taches. Reproduit et verifie en SketchUp 2021.
- Parade obligatoire : le minuteur s'arrete lui-meme **en premier**, et un verrou empeche toute re-entree :
  ```ruby
  timer = nil
  timer = UI.start_timer(0, false) do
    UI.stop_timer(timer) if timer
    run_export   # garde : return if @busy ; @busy = true ... ensure @busy = false
  end
  ```
- Cas typique : depuis un rappel d'`HtmlDialog`, lancer une action qui ouvre la fenetre d'enregistrement. Test automatique (STL Export PLUS) : `tools/timer_loop_test.rb` + `tools/close_windows.ps1` ferment les vraies fenetres d'enregistrement (WM_CLOSE) et les comptent.

### Suivre la selection dans une fenetre
- Les `SelectionObserver` de SketchUp 2021 ne signalent pas tout : `selection.remove(e)` ne declenche aucun evenement (verifie). Pour qu'une fenetre suive la selection : minuteur **repetitif** de 0,5 s qui compare `selection.to_a.map(&:entityID)` a la derniere valeur et ne recalcule que si elle a change ; l'arreter dans `set_on_closed`. Le calcul doit rester rapide (ex. controle des solides sans triangulation : 0,16 s pour 57 000 triangles).

### Verifier la mise en page d'un HtmlDialog
- La capture d'ecran (`CopyFromScreen`) prend **ce qui est devant** : si l'utilisateur travaille sur le PC, ses propres fenetres (donnees privees) se retrouvent dans l'image. Ne capturer que sur un poste inoccupe, et effacer toute capture qui montre autre chose.
- Methode sure : mesurer dans la page et renvoyer a Ruby par un rappel (`document.documentElement.scrollHeight`, `window.innerHeight`, `getBoundingClientRect()`, `className`, `disabled`).
- Ecran de l'utilisateur : 1440 x 900 points (affichage 200 %) : une fenetre de plus de ~850 de haut ne tient pas.
- `querySelector('input[value=3mf]')` leve une erreur (valeur sans guillemets commencant par un chiffre) : ecrire `[value="3mf"]`.

### Ouvrir un fichier dans un autre programme (trancheur)
- `pid = Process.spawn(exe, chemin)` puis `Process.detach(pid)` : fonctionne avec espaces et accents dans le chemin (verifie avec un faux programme `.bat` et `chcp 65001`). Ne pas compter sur l'association de fichiers de Windows (`.stl` / `.3mf` peuvent ouvrir un autre trancheur que celui voulu).
- Programmes installes : cles `Uninstall` (HKLM, HKLM\WOW6432Node, HKCU) via `require 'win32/registry'` ; `DisplayIcon` peut contenir le chemin deux fois (`C:\OrcaSlicer\C:\OrcaSlicer\orca-slicer.exe`) : garder le dernier `X:\`.
- Bambu Studio 2.9 avec « instance unique » : un 3MF s'ouvre comme nouveau projet (propose d'enregistrer l'ancien), un STL s'ajoute au plateau. Sans instance unique : une nouvelle fenetre a chaque fois.

### Compatibilite SketchUp 2017+ (STL Export PLUS 1.4.0, 2026-12-15)
- Versions installees chez l'utilisateur : **2021 Pro** (usage reel, ne jamais la casser) et **2017 Make** (dossier donne par la cle `HKLM\SOFTWARE\SketchUp\SketchUp 2017\InstallLocation`, tests seulement) ; 2023 sans licence (inutilisable). `run_sketchup.ps1 -Version 2017` fonctionne (reglages 2017 dans le registre, pas de `PrivatePreferences.json`).
- Ruby par version : 2017/2018 = 2.2.4, 2019/2020 = 2.5, 2021-2023 = 2.7, 2024+ = 3.2. Chrome des HtmlDialog : 52 en 2017, 64 en 2021.
- **Interdit pour rester compatible 2017 (Ruby 2.2)** : `<<~` (→ `<<-TXT.gsub(/^ {n}/, '')`), `&.`, `Array#sum` (→ `inject(0)`), `String#unpack1` (→ `unpack(...).first`), `String.new(encoding:)` (→ `String.new.force_encoding`), `rescue` directement dans un bloc `do...end` (→ `begin/rescue/end`), `Hash#slice`, `Array#tally`, `transform_values`, `match?`. Une seule erreur de syntaxe = plugin non charge (fenetre « Load Errors »).
- La fenetre « Load Errors » est modale et **bloque `-RubyStartup`** : la lire puis la fermer par Win32 (`FindWindow(null, 'Load Errors')`, `WM_GETTEXT` sur l'Edit, `WM_CLOSE`), sans capture d'ecran. En PowerShell, passer `[NullString]::Value` (pas `$null`, converti en chaine vide) pour la classe.
- Diagnostic rapide : script `-RubyStartup` qui compile chaque fichier (`RubyVM::InstructionSequence.compile`) et teste `respond_to?` des methodes et API utilisees.
- SketchUp 2017 : `model.define_singleton_method(...)` casse le modele (« wrong argument type (expected Sketchup::Model) ») → dans les tests, enregistrer vraiment le modele (`model.save`) au lieu de simuler `model.path`. `model.path` peut contenir des `\` : comparer les chemins apres `File.expand_path`.
- Absents de 2017 : dossiers de balises (2021), `model.active_path=` (2020) → tests gardes par `respond_to?`.
- Methode sure : tag git « point de retour » + branche dediee ; remplacements strictement equivalents verifies en comparant les sorties ancien/nouveau (empreinte SHA-256) ; tests 2021 **avant** 2017.
- **Signal sonore avant chaque lancement de SketchUp par un test** (l'utilisateur ne regarde pas toujours l'ecran) : deja dans `run_sketchup.ps1` de STL Export PLUS.

### Ruby / tests automatiques
- Ruby 2.7 : `File.dirname(chemin, niveau)` n'existe pas (Ruby 3.1) → imbriquer `File.dirname`.
- **Ne jamais appeler `Sketchup.quit` depuis un rappel d'HtmlDialog** (`add_action_callback`) : plantage de SketchUp (BugSplat, `msvcrt-ruby270`). Fermer le dialogue, puis quitter depuis `UI.start_timer`.
- Lanceur de tests sans intervention : `tools/run_sketchup.ps1` (Path Bend, Alphanum Series) : `-RubyStartup`, rapport termine par `DONE`, ecran d'accueil coupe puis retabli, sauvegarde de `PrivatePreferences.json`. Verifier apres chaque lancement qu'aucun `SketchUp*.dmp` n'est apparu dans `%TEMP%`.
- Noms de polices du registre (`HKLM\...\Windows NT\CurrentVersion\Fonts`) en Windows-1252 → `encode('UTF-8', invalid: :replace, undef: :replace)`.

### Couleur « subtract » des plugins de solides
- Solid Batch / Solid Progress reperent les solides a soustraire par leur couleur (RVB seul), stockee dans `Sketchup.read_default('SolidBatch' | 'SolidProcedural', 'subtract_color_r|g|b')`. Regle commune (Hole Correcting, Solid Hollow, Alphanum Series) : Solid Batch d'abord (`Object.const_defined?(:SolidBatch)`), sinon Solid Progress (`:SolidProcedural`, repli sur la valeur de Solid Batch), rouge par defaut ; ne lire que le reglage, jamais leur code.

## 9. Specification fonctionnelle (FSD)

- Maintenir un fichier `FSD.md` a la racine de chaque projet plugin SketchUp.
- Le FSD decrit les fonctionnalites du plugin, son algorithme, ses entrees/sorties et ses limitations.
- Mettre a jour le FSD a chaque changement fonctionnel.

## 10. Livraison

Quand l'utilisateur demande une **livraison**, suivre `/livraison` (liste commune a tous les projets). Precisions pour SketchUp :

- **Version** : `version.rb` ; reprise par `SketchupExtension#version` (visible dans le gestionnaire d'extensions)
- **Build** : verifier la syntaxe Ruby
- **Paquet** : reconstruire le `.rbz` dans `build/` (section 6)
- **Deploiement** : copier les fichiers modifies dans le dossier plugins SketchUp : `%APPDATA%/SketchUp/SketchUp 2021/SketchUp/Plugins/` (rechargement ou redemarrage : section 6)
- **Git sur NAS** : methode PowerShell (cf. CLAUDE.md global)

## 11. Sanitisation des fichiers copies depuis l'environnement personnel

**REGLE OBLIGATOIRE** — Si jamais on copie dans un repo (surtout public/GitHub) un fichier depuis le dossier personnel de l'utilisateur (`~/.claude/`, `C:/Users/<nom>/`, etc.), **toujours** rechercher et remplacer les informations personnelles avant le commit.

**Note :** Elle s'applique a la copie du skill faite a la livraison (cf. `/livraison`, etape 7) comme a **tout** fichier copie depuis l'environnement personnel vers un repo.

**Pourquoi :** Les fichiers de config personnels contiennent souvent des chemins en dur avec le nom d'utilisateur Windows, des chemins reseau internes, des identifiants Git, etc. Committer ces fichiers tels quels fuite ces informations dans le repo public.

**Procedure :**

1. Apres copie du fichier dans le repo, rechercher les patterns sensibles :
   ```
   grep -E "C:/Users/<nom>|Users/|192\.168|<github_user>|@gmail|@hotmail|<drive>:/<dev_folder>" path/to/file
   ```
2. Remplacer chaque chemin en dur par un placeholder portable :
   - `C:/Users/<nom>/AppData/Roaming/SketchUp/SketchUp 2021/SketchUp/Plugins/` → `%APPDATA%/SketchUp/SketchUp <version>/SketchUp/Plugins/`
   - Ajouter une variante macOS si pertinent : `~/Library/Application Support/SketchUp <version>/SketchUp/Plugins/`
   - Chemins reseau (`\\192.168.x.x\...`) → description generique
3. Re-grep apres sanitisation pour confirmer qu'il ne reste rien.
4. **Seulement apres** : `git add` puis commit.

**Liste defensive a verifier (non exhaustive) :**

- Nom d'utilisateur Windows (`C:/Users/<nom>`)
- Chemins reseau internes (`\\192.168.`, `192.168.`)
- Identifiant GitHub/Git
- Patterns d'email (`@gmail`, `@hotmail`, `@outlook`)
- Chemins absolus personnels (chemins de developpement avec lettre de lecteur, repertoire home complet)

**Important :**

- **Ne JAMAIS modifier le fichier source** dans `~/.claude/skills/` ou autre dossier perso. La copie locale peut conserver les chemins en dur (elle reste sur la machine de dev). Seule la copie dans le repo doit etre sanitisee.
- Si un check post-sanitisation revele encore une fuite, **ne pas commit** et corriger d'abord.
