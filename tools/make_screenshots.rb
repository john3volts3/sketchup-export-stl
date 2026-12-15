# encoding: UTF-8
# STL Export PLUS - development tool: screenshots for the SketchUcation page.
#   powershell -File tools\run_sketchup.ps1 -Script tools\make_screenshots.rb -Report tools\results\screenshots.txt -Deploy
# Builds a demo model (mm, painted and named parts, one open part), saves it
# in tools\results\demo, then captures with tools\print_window.ps1 (the
# window draws itself: other windows never appear):
#   01 export window, all solid (green line)
#   01b the same with "Each object" (place on the ground) checked
#   02 export window with an open part (orange line)
#   03 SketchUp window (model, toolbar)
#   04 Bambu Studio with the STL sent by "Open in slicer" (only when Bambu
#      Studio is not already running: the user's session is never touched)
# The settings of the plugin are restored at the end.

require 'fileutils'

UI.start_timer(4, false) {
  out = File.open(ENV['STLXP_REPORT'], 'w:UTF-8')
  log = ->(s) { out.puts(s); out.flush }
  tools = File.dirname(File.expand_path(__FILE__))
  results = File.dirname(ENV['STLXP_REPORT'])
  shots = File.join(results, 'screenshots')
  demo_dir = File.join(results, 'demo')
  FileUtils.mkdir_p(shots)
  FileUtils.mkdir_p(demo_dir)
  mod = StlExportPlus
  orig = mod::Settings.load
  finish = lambda do |msg|
    log.call(msg)
    mod::Settings.save(orig)
    log.call('settings restored') if mod::Settings.load == orig
    log.call('DONE screenshots')
    out.close
    UI.start_timer(1, false) { Sketchup.quit }
  end
  capture = lambda do |process, title, name, contains|
    file = File.join(shots, name)
    File.delete(file) if File.exist?(file)
    args = ['powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', File.join(tools, 'print_window.ps1'),
            '-Process', process, '-Title', title, '-Out', file]
    args << '-Contains' if contains == true
    args << '-Largest' if contains == :largest
    args.push('-Contains', '-PressEnter') if contains == :enter
    Process.detach(Process.spawn(*args, [:out, :err] => [file.sub('.png', '.log'), 'w']))
    file
  end

  begin
    model = Sketchup.active_model
    # The new model comes from the user's template: erase its content (shapes,
    # texts) so that only the demo parts are in the pictures.
    model.entities.clear!
    model.options['UnitsOptions']['LengthUnit'] = 2 # mm
    mm = 1.0 / 25.4
    ents = model.active_entities
    mat = lambda do |name, rgb|
      m = model.materials[name] || model.materials.add(name)
      m.color = Sketchup::Color.new(*rgb)
      m
    end
    box = lambda do |name, x, y, z, sx, sy, sz, material, open = false|
      g = ents.add_group
      pts = [[x, y, z], [x + sx, y, z], [x + sx, y + sy, z], [x, y + sy, z]].map { |p| Geom::Point3d.new(p.map { |v| v * mm }) }
      f = g.entities.add_face(pts)
      f.reverse! if f.normal.z < 0
      f.pushpull(sz * mm)
      g.entities.grep(Sketchup::Face).find { |fc| fc.normal.z > 0.9 }.erase! if open
      g.name = name
      g.material = material
      g
    end
    base = box.call('Base plate', 0, 0, 0, 80, 50, 5, mat.call('Blue', [40, 90, 200]))
    peg = ents.add_group
    circle = peg.entities.add_circle(Geom::Point3d.new(20 * mm, 25 * mm, 5 * mm), Z_AXIS, 8 * mm, 48)
    face = peg.entities.add_face(circle)
    face.reverse! if face.normal.z < 0
    face.pushpull(25 * mm)
    peg.name = 'Peg'
    peg.material = mat.call('Orange', [245, 130, 32])
    clip = box.call('Clip', 50, 15, 5, 20, 20, 12, mat.call('Green', [60, 170, 90]))
    lid = box.call('Lid (open)', 100, 10, 0, 30, 30, 10, mat.call('Grey', [150, 150, 150]), true)
    view = model.active_view
    view.camera = Sketchup::Camera.new([-90 * mm, -140 * mm, 120 * mm], [60 * mm, 25 * mm, 5 * mm], Z_AXIS)
    view.zoom_extents
    skp = File.join(demo_dir, 'Bracket.skp')
    File.delete(skp) if File.exist?(skp)
    model.save(skp)
    log.call("demo model saved: #{model.path}")
    model.selection.clear
    model.selection.add([base, peg, clip])
    mod::Settings.save('unit' => 'model', 'format' => '3mf', 'ground' => 'off', 'colors' => 'on', 'open_in' => 'bambu')
    mod::Dialog.show
  rescue StandardError => e
    finish.call("FAIL setup #{e.class}: #{e.message}\n#{e.backtrace.first(5).join("\n")}")
    next
  end

  dialog_title = "#{mod::NAME} - Export"
  UI.start_timer(4, false) {
    capture.call('SketchUp', dialog_title, '01-export-window.png', false)
    UI.start_timer(4, false) {
      d = mod::Dialog.instance_variable_get(:@dialog)
      d.execute_script("document.querySelector('input[name=ground][value=object]').click()") if d
      UI.start_timer(3, false) {
      capture.call('SketchUp', dialog_title, '01b-export-window-each-object.png', false)
      UI.start_timer(4, false) {
      Sketchup.active_model.selection.add(Sketchup.active_model.active_entities.grep(Sketchup::Group).find { |g| g.name == 'Lid (open)' })
      UI.start_timer(3, false) {
        capture.call('SketchUp', dialog_title, '02-export-window-warning.png', false)
        UI.start_timer(4, false) {
          d = mod::Dialog.instance_variable_get(:@dialog)
          d.close if d
          Sketchup.active_model.selection.remove(Sketchup.active_model.active_entities.grep(Sketchup::Group).find { |g| g.name == 'Lid (open)' })
          Sketchup.active_model.selection.clear
          UI.start_timer(2, false) {
            capture.call('SketchUp', 'Bracket.skp - SketchUp', '03-sketchup.png', true)
            UI.start_timer(4, false) {
              running = `tasklist /FI "IMAGENAME eq bambu-studio.exe" /NH`.include?('bambu-studio.exe')
              if running
                finish.call('SKIP 04: Bambu Studio is already running (the user session is not touched)')
              else
                m = Sketchup.active_model
                m.selection.add(m.active_entities.grep(Sketchup::Group).reject { |g| g.name == 'Lid (open)' })
                # STL: Bambu Studio adds it to the plate at once (a 3MF with colors
                # first opens its "Simplify Colors" dialog). Ground off: the parts
                # keep their places.
                mod::Settings.save(mod::Settings.load.merge('format' => 'binary', 'ground' => 'off'))
                mod.run_export('open')
                log.call('Bambu Studio started with the STL (Open in slicer)')
                UI.start_timer(40, false) {
                  UI.start_timer(1, false) {
                  capture.call('bambu-studio', '', '04-bambu-studio.png', :largest)
                  UI.start_timer(6, false) {
                    system('taskkill /IM bambu-studio.exe /F >nul 2>&1')
                    finish.call('Bambu Studio closed')
                  }
                  }
                }
              end
            }
          }
        }
      }
      }
      }
    }
  }
}
