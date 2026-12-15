# encoding: UTF-8
# STL Export PLUS - development tool: -RubyStartup test script used by
#   powershell -File tools\run_sketchup.ps1 -Script tools\run_tests.rb -Report tools\results\tests.txt -Deploy
# The plugin is loaded by SketchUp (deployed copy). The test model is saved only
# in tools\results (test of "Open in slicer", next to the .skp).

require 'fileutils'
require 'zlib'
require 'rexml/document'

UI.start_timer(4, false) {
  out = File.open(ENV['STLXP_REPORT'], 'w:UTF-8')
  log = ->(s) { out.puts(s); out.flush }
  fails = 0
  check = lambda { |label, ok, detail = ''|
    fails += 1 unless ok
    log.call("#{ok ? 'PASS' : 'FAIL'} #{label}#{detail.to_s.empty? ? '' : " - #{detail}"}")
  }
  near = ->(a, b, tol = 1e-3) { (a - b).abs <= tol * [1.0, b.abs].max }
  # Ruby 2.2 (SketchUp 2017): no Array#tally, Hash#slice, Array#sum.
  tally = lambda { |list| list.each_with_object(Hash.new(0)) { |x, h| h[x] += 1 } }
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
        n = data[80, 4].unpack('V').first
        n.times do |i|
          a = data[84 + 50 * i, 48].unpack('e12')
          normals << a[0, 3]
          tris << [a[3, 3], a[6, 3], a[9, 3]]
        end
      end
      { data: data, tris: tris, normals: normals }
    }
    volume = lambda { |tris|
      tris.inject(0.0) do |sum, (a, b, c)|
        sum +
        (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6.0
      end
    }
    bounds = lambda { |tris|
      pts = tris.flatten(1)
      (0..2).map { |k| [pts.map { |p| p[k] }.min, pts.map { |p| p[k] }.max] }
    }
    settings = ->(h = {}) { { 'unit' => 'model', 'format' => 'binary', 'ground' => 'off', 'colors' => 'on' }.merge(h) }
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
    check.call('ascii: unit normals', stl[:normals].all? { |n| near.call(Math.sqrt(n.inject(0.0) { |s, x| s + x * x }), 1.0) })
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

    # --- 3MF ------------------------------------------------------------------
    read_zip = lambda { |path|
      data = File.binread(path)
      eocd = data.rindex([0x06054b50].pack('V'))
      count, _size, pos = data[eocd + 10, 10].unpack('vVV')
      files = {}
      count.times do
        f = data[pos, 46].unpack('VvvvvvvVVVvvvvvVV')
        name = data[pos + 46, f[10]]
        lh = data[f[16], 30].unpack('VvvvvvVVVvv')
        raw = data[f[16] + 30 + lh[9] + lh[10], f[8]]
        body = f[4] == 8 ? Zlib::Inflate.new(-Zlib::MAX_WBITS).inflate(raw) : raw
        raise "CRC error in #{name}" unless Zlib.crc32(body) == f[7]

        files[name] = body
        pos += 46 + f[10] + f[11] + f[12]
      end
      files
    }
    # -> { files:, unit:, objects: [{ name:, tris: [[a, b, c]], colors: [hex per triangle] or nil }], palette: }
    parse3mf = lambda { |path|
      files = read_zip.call(path)
      doc = REXML::Document.new(files['3D/3dmodel.model'].force_encoding('UTF-8'))
      palette = []
      doc.root.each_recursive { |e| palette << e.attributes['displaycolor'] if e.name == 'base' }
      objects = []
      doc.root.each_recursive do |e|
        next unless e.name == 'object'

        verts = []
        tris = []
        cols = []
        default = e.attributes['pindex'] && palette[e.attributes['pindex'].to_i]
        e.each_recursive do |c|
          if c.name == 'vertex'
            verts << %w[x y z].map { |k| c.attributes[k].to_f }
          elsif c.name == 'triangle'
            tris << %w[v1 v2 v3].map { |k| verts[c.attributes[k].to_i] }
            cols << (c.attributes['p1'] ? palette[c.attributes['p1'].to_i] : default)
          end
        end
        objects << { name: e.attributes['name'], verts: verts.size, tris: tris, colors: default ? cols : nil }
      end
      { files: files, unit: doc.root.attributes['unit'], objects: objects, palette: palette }
    }
    m3 = ->(sel, file, opts = {}) { export3 = ex.collect(sel); path = File.join(dir, file)
                                     ex.write(path, export3.parts, settings.call({ 'format' => '3mf' }.merge(opts)), 'Test model', model)
                                     [export3, parse3mf.call(path), path] }

    _, r3, path = m3.call([a], 'cube.3mf')
    check.call('3mf: package parts', r3[:files].keys.sort == ['3D/3dmodel.model', '[Content_Types].xml', '_rels/.rels'], r3[:files].keys.inspect)
    check.call('3mf: unit millimeter', r3[:unit] == 'millimeter', r3[:unit])
    o = r3[:objects]
    check.call('3mf: one object named, 8 vertices, 12 triangles', o.size == 1 && o[0][:name] == 'Cube A' && o[0][:verts] == 8 && o[0][:tris].size == 12,
               o.map { |x| [x[:name], x[:verts], x[:tris].size] }.inspect)
    check.call('3mf: volume +1000', near.call(volume.call(o[0][:tris]), 1000.0), volume.call(o[0][:tris]).round(4))
    bb = bounds.call(o[0][:tris])
    check.call('3mf: model unit, same numbers as STL', near.call(bb[2][0], 5) && near.call(bb[2][1], 15), bb.inspect)
    check.call('3mf: no colors without materials', r3[:palette].empty? && o[0][:colors].nil?)
    check.call('no .tmp left (3mf)', Dir.glob(File.join(dir, '*.tmp')).empty?)
    _, r3, = m3.call([a], 'cube_mm.3mf', 'unit' => 'mm')
    check.call('3mf: unit mm -> numbers x1000, still millimeter', r3[:unit] == 'millimeter' && near.call(bounds.call(r3[:objects][0][:tris])[2][1], 15_000.0))
    _, r3, = m3.call([b], 'mirrored.3mf')
    check.call('3mf: mirrored volume +1000', near.call(volume.call(r3[:objects][0][:tris]), 1000.0), volume.call(r3[:objects][0][:tris]).round(4))
    _, r3, = m3.call([g], 'nested.3mf')
    check.call('3mf: nested = one object, volume 3', r3[:objects].size == 1 && near.call(volume.call(r3[:objects][0][:tris]), 3.0))
    _, r3, = m3.call([a, p2], 'ground.3mf', 'ground' => 'object')
    zs = r3[:objects].map { |x| bounds.call(x[:tris])[2][0] }
    check.call('3mf: two objects, each on the ground', r3[:objects].size == 2 && zs.all? { |z| near.call(z + 1, 1) }, zs.inspect)
    nm = box.call(ents, 0, 50, 0, 1, 1, 1, %(Pièce & <B> "x" 'y'))
    _, r3, = m3.call([nm], 'name.3mf')
    check.call('3mf: name with accents and XML characters', r3[:objects][0][:name] == %(Pièce & <B> "x" 'y'), r3[:objects][0][:name].inspect)

    red = model.materials.add('STLXP red')
    red.color = Sketchup::Color.new(224, 32, 32)
    blue = model.materials.add('STLXP blue')
    blue.color = Sketchup::Color.new(32, 80, 224)
    pc = box.call(ents, 0, 0, 40, 10, 10, 10, 'Painted')
    pc.entities.grep(Sketchup::Face).max_by { |f| f.bounds.center.z }.material = red
    pc.material = blue
    g4 = ents.add_group
    g4.name = 'Mixed'
    box.call(g4.entities, 20, 0, 40, 1, 1, 1).material = red
    box.call(g4.entities, 22, 0, 40, 1, 1, 1)
    _, r3, = m3.call([pc, g4], 'colors.3mf')
    front = model.rendering_options['FaceFrontColor']
    deflt = format('#%02X%02X%02X', front.red, front.green, front.blue)
    c1 = r3[:objects][0][:colors] || []
    c2 = r3[:objects][1][:colors] || []
    check.call('3mf colors: face color and inherited object color', c1.count('#E02020') == 2 && c1.count('#2050E0') == 10, tally.call(c1).inspect)
    check.call('3mf colors: nested inherited, unpainted = default face color', c2.count('#E02020') == 12 && c2.count(deflt) == 12,
               "#{tally.call(c2).inspect} default #{deflt}")
    _, r3, = m3.call([pc, g4], 'colors_off.3mf', 'colors' => 'off')
    check.call('3mf colors off: no colors written', r3[:palette].empty? && r3[:objects].all? { |x| x[:colors].nil? })
    _, stl, = export.call([pc], 'painted.stl')
    check.call('STL unchanged by colors', stl[:tris].size == 12 && File.size(File.join(dir, 'painted.stl')) == 684)

    # --- File errors, names, settings --------------------------------------
    begin
      ex.write(File.join(dir, 'no_such_dir', 'x.stl'), ex.collect([a]).parts, settings.call, 'x', model)
      check.call('write error raised', false)
    rescue StandardError => e
      check.call('write error raised', true, e.class)
    end
    check.call('ascii name', ex.ascii_name('Pièce été 2') == 'Pi_ce__t__2', ex.ascii_name('Pièce été 2'))
    orig = mod::Settings.load
    mod::Settings.save('unit' => 'mm', 'format' => '3mf', 'ground' => 'object', 'colors' => 'off')
    check.call('settings saved', mod::Settings.load.select { |k, _| %w[unit format ground colors].include?(k) } == { 'unit' => 'mm', 'format' => '3mf', 'ground' => 'object', 'colors' => 'off' })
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
    ex.write(File.join(dir, 'speed.3mf'), res.parts, settings.call('format' => '3mf'), 'speed', model)
    t4 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    ex.collect([big], false)
    t5 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    log.call(format('INFO speed: %d triangles, collect %.2f s, binary %.2f s, ascii %.2f s, 3mf %.2f s (%d KB), check only %.2f s',
                    res.triangles, t1 - t0, t2 - t1, t3 - t2, t4 - t3, File.size(File.join(dir, 'speed.3mf')) / 1024, t5 - t4))

    # --- Slicers (open after export) -----------------------------------------
    sl = mod::Slicers
    check.call('icon path: quotes and index removed', sl.exe_from_icon('"C:\\X Y\\a.exe",0') == 'C:\\X Y\\a.exe')
    check.call('icon path: doubled path (OrcaSlicer)',
               sl.exe_from_icon('C:\\OrcaSlicer\\C:\\OrcaSlicer\\orca-slicer.exe') == 'C:\\OrcaSlicer\\orca-slicer.exe')
    found = sl.installed(true)
    log.call("INFO slicers found: #{found.map { |x| "#{x['name']} = #{x['exe']}" }.join(' | ')}")
    check.call('slicers found exist', found.all? { |x| File.file?(x['exe']) })
    check.call('slicers in known order', found.map { |x| x['id'] } == sl::KNOWN.map(&:first) & found.map { |x| x['id'] })
    check.call('stored "none" (v1.2 draft) = default', mod::Settings::ALLOWED['open_in'].include?('none') == false)
    check.call('target auto = first found', sl.target('open_in' => 'auto') == found.first)
    check.call('target other', sl.target('open_in' => 'other', 'open_other' => 'C:/Tools/My Slicer.exe')['name'] == 'My Slicer')
    check.call('target other empty', sl.target('open_in' => 'other', 'open_other' => '').nil?)
    bambu = { 'id' => 'bambu', 'name' => 'Bambu Studio', 'exe' => 'x' }
    check.call('effect 3mf (Bambu)', sl.effect(bambu, 'a.3MF').include?('new project'))
    check.call('effect stl (Bambu)', sl.effect(bambu, 'a.stl').include?('added to the current plate'))
    check.call('no effect for other slicers', sl.effect({ 'id' => 'prusa' }, 'a.stl').empty?)
    init = mod::Dialog.init_data
    check.call('window: auto = first slicer found', init['open_in'] == (found.empty? ? 'other' : found.first['id']), init['open_in'])
    check.call('commands: export window and run_export', mod.respond_to?(:run_export) && !mod.respond_to?(:after_export))
    # Fake slicer: a .bat that writes the path it receives.
    fake_dir = File.join(dir, 'fake slicer')
    FileUtils.mkdir_p(fake_dir)
    fake = File.join(fake_dir, 'fake slicer.bat')
    got = File.join(fake_dir, 'received.txt')
    File.delete(got) if File.exist?(got)
    File.write(fake, "@echo off\r\nchcp 65001 >nul\r\necho %~1> \"%~dp0received.txt\"\r\n")
    target = File.join(dir, 'Pièce test.3mf')
    File.binwrite(target, 'x')
    sl.open(fake, target)
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 10
    sleep 0.2 until File.exist?(got) || Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline
    sleep 0.3
    received = File.exist?(got) ? File.binread(got).force_encoding('UTF-8').strip : ''
    check.call('open: program started with the file (space, accent)', received == target.tr('/', '\\'), received.inspect)
    begin
      sl.open(File.join(fake_dir, 'missing.exe'), target)
      check.call('open: missing program raises', false)
    rescue StandardError => e
      check.call('open: missing program raises', e.message.include?('Program not found'), e.message)
    end
    orig2 = mod::Settings.load
    mod::Settings.save('open_in' => 'other', 'open_other' => 'C:/Programmes é/slicer.exe')
    v = mod::Settings.load
    check.call('settings: open_in and program path (accent) kept', v['open_in'] == 'other' && v['open_other'] == 'C:/Programmes é/slicer.exe', v.inspect)
    mod::Settings.save(orig2)
    check.call('settings restored (open_in)', mod::Settings.load == orig2)

    # --- Check only (export window) --------------------------------------------
    openbox = ents.grep(Sketchup::Group).find { |x| x.name == 'Open box' }
    sel = [a, g, openbox, h, nm]
    full = ex.collect(sel)
    quick = ex.collect(sel, false)
    check.call('check only: same parts as the export', quick.parts.map(&:name) == full.parts.map(&:name), quick.parts.map(&:name).inspect)
    check.call('check only: same warnings as the export', quick.warnings == full.warnings, quick.warnings.inspect)
    check.call('check only: no triangles computed', quick.parts.all? { |x| x.coords.empty? })
    check.call('check only: open part flagged', quick.parts.map(&:open) == [false, false, true, false], quick.parts.map(&:open).inspect)
    cd = mod::Dialog
    model.selection.clear
    d = cd.check_data(model)
    check.call('window check: nothing selected = red 0 objects', d == { 'state' => 'empty', 'text' => '0 objects selected.' }, d.inspect)
    model.selection.add(a)
    d = cd.check_data(model)
    check.call('window check: 1 solid = green', d == { 'state' => 'ok', 'text' => '1 object selected, all solid.' }, d.inspect)
    model.selection.add(p2)
    model.selection.add(openbox)
    d = cd.check_data(model)
    check.call('window check: 1 of 3 not solid = orange', d == { 'state' => 'warn', 'text' => '3 objects selected, 1 not solid.' }, d.inspect)
    model.selection.clear
    model.selection.add(h)
    d = cd.check_data(model)
    check.call('window check: only hidden objects = red 0 objects', d['state'] == 'empty', d.inspect)
    oc = ents.add_group
    oc.name = 'Two open copies'
    oc.entities.add_instance(openbox.definition, IDENTITY)
    oc2 = ents.add_group
    oc2.entities.add_instance(openbox.definition, IDENTITY)
    model.selection.clear
    model.selection.add([oc, oc2])
    d = cd.check_data(model)
    check.call('window check: same open definition twice = 2 not solid', d['text'] == '2 objects selected, 2 not solid.', d.inspect)
    model.selection.clear

    # --- Export guard: no second export while one is running ----------------
    calls = 0
    original_savepanel = UI.method(:savepanel)
    begin
      UI.define_singleton_method(:savepanel) do |*_args|
        calls += 1
        mod.run_export('save') # re-entry (like a timer firing again): must be ignored
        nil                    # Cancel in the save dialog
      end
      model.selection.clear
      model.selection.add(a)
      mod.run_export('save')
      check.call('export guard: one save dialog per export', calls == 1, calls)
      mod.run_export('save')
      check.call('export guard released after the export', calls == 2, calls)
      # Model never saved: "Open in" asks where (save dialog).
      mod.run_export('open')
      check.call('open, model not saved: save dialog shown', calls == 3, calls)
    ensure
      UI.define_singleton_method(:savepanel, original_savepanel)
      model.selection.clear
    end

    # --- "Open in <slicer>": next to the .skp, no save dialog ---------------
    named = Struct.new(:path).new(File.join(dir, 'Mon modèle.skp'))
    one = ex.collect([a])
    check.call('default name: skp + object', mod.default_file(named, one, '.stl') == "Mon modèle_#{a.name}.stl",
               mod.default_file(named, one, '.stl'))
    check.call('default name: unsaved model', mod.default_file(Struct.new(:path).new(''), one, '.3mf').start_with?('untitled'))
    check.call('auto path: next to the .skp, prefix _auto-', mod.auto_path(named, one, '.stl') == File.join(dir, "_auto-Mon modèle_#{a.name}.stl"),
               mod.auto_path(named, one, '.stl'))
    check.call('auto path: nil when the model is not saved', mod.auto_path(Struct.new(:path).new(''), one, '.stl').nil?)
    check.call('modes of the export window', mod::MODES == %w[save save_open open])
    skp = File.join(dir, 'Open test.skp')
    expected = File.join(dir, "_auto-Open test_#{a.name}.stl")
    File.delete(expected) if File.exist?(expected)
    opened = []
    panels = 0
    orig3 = mod::Settings.load
    original_savepanel = UI.method(:savepanel)
    original_open = sl.method(:open)
    begin
      mod::Settings.save('format' => 'binary', 'open_in' => 'other', 'open_other' => 'C:/Fake/slicer.exe')
      UI.define_singleton_method(:savepanel) { |*_args| panels += 1; nil }
      sl.define_singleton_method(:open) { |exe, path| opened << [exe, path]; 0 }
      # The test model is really saved (SketchUp 2017 refuses a singleton method on the model).
      File.delete(skp) if File.exist?(skp)
      model.save(skp)
      check.call('test model saved next to the results', File.exist?(skp) && File.expand_path(model.path) == File.expand_path(skp), model.path)
      model.selection.clear
      model.selection.add(a)
      mod.run_export('open')
      size1 = File.exist?(expected) ? File.size(expected) : 0
      check.call('open: no save dialog', panels.zero?, panels)
      check.call('open: file written next to the .skp', size1 > 84, expected)
      # model.path may use backslashes: paths compared after File.expand_path.
      check.call('open: slicer started with that file',
                 opened.map { |e, f| [e, File.expand_path(f)] } == [['C:/Fake/slicer.exe', File.expand_path(expected)]], opened.inspect)
      File.binwrite(expected, 'old')
      mod.run_export('open')
      check.call('open again: file replaced without question', panels.zero? && File.size(expected) == size1 && opened.size == 2)
      check.call('open: no temporary file left', !File.exist?("#{expected}.tmp"))
      mod.run_export('save')
      check.call('save: save dialog, slicer not started', panels == 1 && opened.size == 2)
    ensure
      sl.define_singleton_method(:open, original_open)
      UI.define_singleton_method(:savepanel, original_savepanel)
      mod::Settings.save(orig3)
      model.selection.clear
    end
    check.call('settings restored (open test)', mod::Settings.load == orig3)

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
