# encoding: UTF-8
# STL Export PLUS - development tool: -RubyStartup test script used by
#   powershell -File tools\run_sketchup.ps1 -Script tools\run_tests.rb -Report tools\results\tests.txt -Deploy
# The plugin is loaded by SketchUp (deployed copy). The model is never saved.

require 'fileutils'

UI.start_timer(4, false) {
  out = File.open(ENV['STLXP_REPORT'], 'w:UTF-8')
  log = ->(s) { out.puts(s); out.flush }
  fails = 0
  check = lambda { |label, ok, detail = ''|
    fails += 1 unless ok
    log.call("#{ok ? 'PASS' : 'FAIL'} #{label}#{detail.to_s.empty? ? '' : " - #{detail}"}")
  }
  near = ->(a, b, tol = 1e-3) { (a - b).abs <= tol * [1.0, b.abs].max }
  begin
    mod = StlExportPlus
    ex = mod::Exporter
    model = Sketchup.active_model
    model.options['UnitsOptions']['LengthUnit'] = 4 # m
    m = 1.0 / 0.0254 # inches per meter
    dir = File.join(File.dirname(ENV['STLXP_REPORT']), 'stl')
    FileUtils.mkdir_p(dir)
    log.call("SketchUp #{Sketchup.version}, plugin #{mod::VERSION}, model unit #{mod::Units.model_name}")

    # Box group (model unit = m), faces oriented outwards.
    box = lambda { |ents, x, y, z, sx, sy, sz, name = ''|
      g = ents.add_group
      pts = [[x, y, z], [x + sx, y, z], [x + sx, y + sy, z], [x, y + sy, z]].map { |p| Geom::Point3d.new(p.map { |v| v * m }) }
      f = g.entities.add_face(pts)
      f.reverse! if f.normal.z < 0
      f.pushpull(sz * m)
      g.name = name
      g
    }
    read_stl = lambda { |path|
      data = File.binread(path)
      tris = []
      normals = []
      if data.start_with?('solid')
        v = data.scan(/vertex\s+(\S+)\s+(\S+)\s+(\S+)/).map { |a| a.map(&:to_f) }
        v.each_slice(3) { |t| tris << t }
        normals = data.scan(/facet normal\s+(\S+)\s+(\S+)\s+(\S+)/).map { |a| a.map(&:to_f) }
      else
        n = data[80, 4].unpack1('V')
        n.times do |i|
          a = data[84 + 50 * i, 48].unpack('e12')
          normals << a[0, 3]
          tris << [a[3, 3], a[6, 3], a[9, 3]]
        end
      end
      { data: data, tris: tris, normals: normals }
    }
    volume = lambda { |tris|
      tris.sum do |a, b, c|
        (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6.0
      end
    }
    bounds = lambda { |tris|
      pts = tris.flatten(1)
      (0..2).map { |k| [pts.map { |p| p[k] }.min, pts.map { |p| p[k] }.max] }
    }
    settings = ->(h = {}) { { 'unit' => 'model', 'format' => 'binary', 'ground' => 'off' }.merge(h) }
    export = lambda { |sel, file, opts = {}|
      res = ex.collect(sel)
      path = File.join(dir, file)
      ex.write(path, res.parts, settings.call(opts), 'Test model', model)
      [res, read_stl.call(path), path]
    }
    ents = model.active_entities

    # --- Basic cube, ASCII and binary --------------------------------------
    a = box.call(ents, 0, 0, 5, 10, 10, 10, 'Cube A')
    res, stl, = export.call([a], 'cube_ascii.stl', 'format' => 'ascii')
    check.call('ascii: 12 triangles', stl[:tris].size == 12, stl[:tris].size)
    check.call('ascii: volume +1000 (outward normals)', near.call(volume.call(stl[:tris]), 1000.0), volume.call(stl[:tris]).round(4))
    bb = bounds.call(stl[:tris])
    check.call('ascii: model unit, 1 = 1', near.call(bb[2][0], 5) && near.call(bb[2][1], 15) && near.call(bb[0][1], 10), bb.inspect)
    check.call('ascii: unit normals', stl[:normals].all? { |n| near.call(Math.sqrt(n.sum { |x| x * x }), 1.0) })
    check.call('ascii: solid / endsolid', stl[:data].start_with?('solid Test_model') && stl[:data].rstrip.end_with?('endsolid Test_model'))
    check.call('cube: no warning', res.warnings.empty?, res.warnings.inspect)

    _, stl, path = export.call([a], 'cube_bin.stl')
    check.call('binary: header not "solid"', !stl[:data].start_with?('solid'), stl[:data][0, 30].inspect)
    check.call('binary: file size 84 + 50 x 12', File.size(path) == 84 + 50 * 12, File.size(path))
    check.call('binary: volume +1000', near.call(volume.call(stl[:tris]), 1000.0), volume.call(stl[:tris]).round(4))
    check.call('no .tmp left', Dir.glob(File.join(dir, '*.tmp')).empty?)
    _, stl, = export.call([a], 'cube_bin.stl')
    check.call('binary: existing file replaced', stl[:tris].size == 12)

    # --- Units --------------------------------------------------------------
    { 'mm' => 15_000.0, 'cm' => 1500.0, 'm' => 15.0, 'in' => 15 / 0.0254, 'ft' => 15 / 0.3048 }.each do |unit, zmax|
      _, stl, = export.call([a], "cube_#{unit}.stl", 'unit' => unit)
      check.call("unit #{unit}", near.call(bounds.call(stl[:tris])[2][1], zmax), bounds.call(stl[:tris])[2][1])
    end
    model.options['UnitsOptions']['LengthUnit'] = 2
    check.call('model unit mm: scale 25.4', near.call(mod::Units.scale('model', model), 25.4))
    model.options['UnitsOptions']['LengthUnit'] = 4

    # --- Mirrored -----------------------------------------------------------
    b = a.copy
    b.transform!(Geom::Transformation.scaling(ORIGIN, -1, 1, 1))
    _, stl, = export.call([b], 'mirrored.stl')
    bb = bounds.call(stl[:tris])
    check.call('mirrored: volume +1000', near.call(volume.call(stl[:tris]), 1000.0), volume.call(stl[:tris]).round(4))
    check.call('mirrored: position x -10..0', near.call(bb[0][0], -10) && near.call(bb[0][1], 0), bb[0].inspect)
    c = a.copy
    c.transform!(Geom::Transformation.scaling(ORIGIN, -1, -1, 1)) # two mirrors = rotation
    _, stl, = export.call([c], 'mirrored2.stl')
    check.call('mirrored twice: volume +1000', near.call(volume.call(stl[:tris]), 1000.0), volume.call(stl[:tris]).round(4))

    # --- Nested groups and components ---------------------------------------
    g = ents.add_group
    g.name = 'Outer'
    box.call(g.entities, 30, 0, 0, 1, 1, 1, 'Inner')
    ci = box.call(g.entities, 40, 0, 0, 1, 1, 1).to_component
    g.entities.add_instance(ci.definition, Geom::Transformation.translation([0, 5 * m, 0]))
    res, stl, = export.call([g], 'nested.stl')
    check.call('nested: one part, 36 triangles', res.parts.size == 1 && stl[:tris].size == 36, "#{res.parts.size} parts, #{stl[:tris].size}")
    check.call('nested: volume 3', near.call(volume.call(stl[:tris]), 3.0), volume.call(stl[:tris]).round(5))
    check.call('nested: no warning', res.warnings.empty?, res.warnings.inspect)

    # --- Hidden objects, hidden tags, hidden tag folders --------------------
    h = box.call(ents, 50, 0, 0, 1, 1, 1, 'Hidden')
    h.hidden = true
    check.call('hidden object skipped', ex.collect([h]).parts.empty?)
    g2 = ents.add_group
    box.call(g2.entities, 60, 0, 0, 1, 1, 1)
    box.call(g2.entities, 62, 0, 0, 1, 1, 1).hidden = true
    check.call('hidden nested object skipped', ex.collect([g2]).triangles == 12, ex.collect([g2]).triangles)
    tag = model.layers.add('STLXP hidden tag')
    t1 = box.call(ents, 70, 0, 0, 1, 1, 1)
    t1.layer = tag
    tag.visible = false
    check.call('object on hidden tag skipped', ex.collect([t1]).parts.empty?)
    g3 = ents.add_group
    box.call(g3.entities, 75, 0, 0, 1, 1, 1).layer = tag
    box.call(g3.entities, 77, 0, 0, 1, 1, 1)
    check.call('nested object on hidden tag skipped', ex.collect([g3]).triangles == 12, ex.collect([g3]).triangles)
    if model.layers.respond_to?(:add_folder)
      folder = model.layers.add_folder('STLXP folder')
      tag2 = model.layers.add('STLXP tag in folder')
      folder.add_layer(tag2)
      t2 = box.call(ents, 80, 0, 0, 1, 1, 1)
      t2.layer = tag2
      check.call('tag folder visible: exported', ex.collect([t2]).triangles == 12)
      folder.visible = false
      check.call('object in hidden tag folder skipped', ex.collect([t2]).parts.empty?)
    else
      log.call('SKIP tag folders (not in this SketchUp)')
    end

    # --- Open (non-solid) objects and loose faces ---------------------------
    o = box.call(ents, 90, 0, 0, 1, 1, 1, 'Open box')
    o.entities.grep(Sketchup::Face).first.erase!
    res, stl, = export.call([o], 'open.stl')
    check.call('open box: exported (10 triangles)', stl[:tris].size == 10, stl[:tris].size)
    check.call('open box: warning with its name', res.warnings.size == 1 && res.warnings[0].include?('Open box') &&
                                                   res.warnings[0].include?('4 open edges'), res.warnings.inspect)
    pts = [[0, 0, 30], [1, 0, 30], [1, 1, 30], [0, 1, 30]].map { |p| Geom::Point3d.new(p.map { |v| v * m }) }
    lf = ents.add_face(pts)
    res, stl, = export.call([lf], 'loose.stl')
    check.call('loose face: exported', res.parts.size == 1 && res.parts[0].name == ex::LOOSE && stl[:tris].size == 2)
    check.call('loose face: warning', res.warnings.size == 1 && res.warnings[0].include?('4 open edges'), res.warnings.inspect)
    check.call('edges only: nothing to export', ex.collect([lf.edges.first]).parts.empty?)
    lf.erase!

    # --- Place on the ground -------------------------------------------------
    p2 = box.call(ents, 20, 0, 20, 2, 2, 5, 'High')
    _, stl, = export.call([a, p2], 'ground_object.stl', 'ground' => 'object')
    z1 = bounds.call(stl[:tris][0, 12])[2]
    z2 = bounds.call(stl[:tris][12, 12])[2]
    check.call('ground each object: both on Z = 0', near.call(z1[0] + 1, 1) && near.call(z2[0] + 1, 1) && near.call(z2[1], 5),
               "#{z1.inspect} #{z2.inspect}")
    _, stl, = export.call([a, p2], 'ground_selection.stl', 'ground' => 'selection')
    z1 = bounds.call(stl[:tris][0, 12])[2]
    z2 = bounds.call(stl[:tris][12, 12])[2]
    check.call('ground whole selection: block moved', near.call(z1[0] + 1, 1) && near.call(z2[0], 15), "#{z1.inspect} #{z2.inspect}")
    _, stl, = export.call([a, p2], 'ground_off.stl')
    check.call('ground off: positions kept', near.call(bounds.call(stl[:tris])[2][0], 5))
    check.call('model not changed by the ground setting', near.call(a.bounds.min.z / m, 5) && near.call(p2.bounds.min.z / m, 20))
    _, stl, = export.call([g], 'ground_nested.stl', 'ground' => 'object')
    check.call('ground nested: group kept whole', near.call(volume.call(stl[:tris]), 3.0) && near.call(bounds.call(stl[:tris])[2][0] + 1, 1))

    # --- Group open for edit (active path) ----------------------------------
    w = ents.add_group
    w.name = 'Opened'
    q = box.call(w.entities, 0, 0, 0, 1, 1, 1, 'Inside')
    w.transform!(Geom::Transformation.translation([100 * m, 0, 0]))
    if model.respond_to?(:active_path=)
      model.active_path = [w]
      inner = model.active_entities.grep(Sketchup::Group).first
      _, stl, = export.call([inner], 'active_path.stl')
      bb = bounds.call(stl[:tris])
      check.call('group open for edit: world position', near.call(bb[0][0], 100) && near.call(bb[0][1], 101), bb[0].inspect)
      model.active_path = nil
    else
      log.call('SKIP active path (SketchUp < 2020)')
    end
    _, stl, = export.call([w], 'closed_path.stl')
    check.call('outer group closed: world position', near.call(bounds.call(stl[:tris])[0][0], 100))

    # --- File errors, names, settings --------------------------------------
    begin
      ex.write(File.join(dir, 'no_such_dir', 'x.stl'), ex.collect([a]).parts, settings.call, 'x', model)
      check.call('write error raised', false)
    rescue StandardError => e
      check.call('write error raised', true, e.class)
    end
    check.call('ascii name', ex.ascii_name('Pièce été 2') == 'Pi_ce__t__2', ex.ascii_name('Pièce été 2'))
    orig = mod::Settings.load
    mod::Settings.save('unit' => 'mm', 'format' => 'ascii', 'ground' => 'object')
    check.call('settings saved', mod::Settings.load == { 'unit' => 'mm', 'format' => 'ascii', 'ground' => 'object' })
    mod::Settings.save('unit' => 'xx', 'format' => 'yy', 'ground' => 'zz')
    check.call('invalid settings ignored', mod::Settings.load['unit'] == 'mm')
    mod::Settings.save(orig)
    check.call('settings restored', mod::Settings.load == orig, orig.inspect)

    # --- Speed ---------------------------------------------------------------
    sp = ents.add_group
    sp.name = 'Speed'
    circle = sp.entities.add_circle(ORIGIN, Z_AXIS, 5 * m, 360)
    face = sp.entities.add_face(circle)
    face.reverse! if face.normal.z < 0
    face.pushpull(1 * m)
    big = ents.add_group
    40.times { |i| big.entities.add_instance(sp.definition, Geom::Transformation.translation([0, 0, 2 * i * m])) }
    t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    res = ex.collect([big])
    t1 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    ex.write(File.join(dir, 'speed.stl'), res.parts, settings.call, 'speed', model)
    t2 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    ex.write(File.join(dir, 'speed_ascii.stl'), res.parts, settings.call('format' => 'ascii'), 'speed', model)
    t3 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    log.call(format('INFO speed: %d triangles, collect %.2f s, binary %.2f s, ascii %.2f s',
                    res.triangles, t1 - t0, t2 - t1, t3 - t2))

    # --- Menu ---------------------------------------------------------------
    check.call('commands defined', mod.respond_to?(:export) && mod::Dialog.respond_to?(:show))
  rescue Exception => e # rubocop:disable Lint/RescueException
    fails += 1
    log.call("FAIL exception #{e.class}: #{e.message}\n#{e.backtrace.first(8).join("\n")}")
  end
  log.call(fails.zero? ? 'ALL PASSED' : "#{fails} FAILED")
  log.call('DONE tests')
  out.close
  UI.start_timer(0.5, false) { Sketchup.quit }
}
