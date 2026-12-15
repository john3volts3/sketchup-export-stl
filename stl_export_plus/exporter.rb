# encoding: UTF-8
# STL Export PLUS - collection of the triangles of the selection and writing
# of the STL file (binary or ASCII).
#
# The walk of the selection (faces of the groups and components, nested
# transformations, triangulation of each face) comes from the STL part of
# "SketchUp to DXF STL Converter" (skp_to_dxf.rb) by Nathan Bromham and
# Konrad Shroeder, Apache License 2.0 - see THIRD_PARTY_NOTICES.md.
# Changes: binary format, hidden objects and hidden tags skipped, mirrored
# objects fixed, normals computed from the triangles, check of the solids,
# placing on the ground, module instead of global functions and variables.

module StlExportPlus
  module Exporter
    # One top-level object of the selection (or all the loose faces):
    # coords = 9 floats (inches, world coordinates) per triangle,
    # colors = '#RRGGBB' or nil (no material) per triangle.
    # open = true when the part (or something nested in it) is not a closed solid.
    Part = Struct.new(:name, :coords, :colors, :open) do
      def triangles
        coords.size / 9
      end

      def min_z
        z = nil
        i = 2
        while i < coords.size
          z = coords[i] if z.nil? || coords[i] < z
          i += 3
        end
        z
      end
    end

    Result = Struct.new(:parts, :warnings) do
      def triangles
        parts.inject(0) { |s, p| s + p.triangles }
      end
    end

    LOOSE = 'Loose geometry'.freeze

    # Triangles of the visible faces of the given entities (selection).
    # Positions of the active context are already world coordinates in the
    # SketchUp Ruby API (also when a group is open for edit).
    # geometry false = check only (export window): same parts and warnings,
    # no triangles computed (parts have empty coords).
    def self.collect(entities, geometry = true)
      @geometry = geometry
      @layers = {}
      @checked = {}
      warnings = []
      parts = []
      loose = []
      identity = Geom::Transformation.new
      entities.each do |e|
        next unless visible?(e)

        if e.is_a?(Sketchup::Face)
          loose << e
        elsif instance?(e)
          coords = []
          colors = []
          name = label(e)
          @part_open = false
          found = walk(e.definition, e.transformation, coords, colors, e.material, warnings, name)
          parts << Part.new(name, coords, colors, @part_open) if found > 0
        end
      end
      unless loose.empty?
        coords = []
        colors = []
        loose.each { |f| add_face(f, identity, false, coords, colors, nil) } if @geometry
        open = open_edges(loose)
        parts << Part.new(LOOSE, coords, colors, open > 0)
        warnings << "#{LOOSE} (#{loose.size} face#{loose.size == 1 ? '' : 's'} not in a group or component): not closed, #{open} open edges." if open > 0
      end
      Result.new(parts, warnings)
    end

    def self.instance?(e)
      e.is_a?(Sketchup::Group) || e.is_a?(Sketchup::ComponentInstance)
    end

    def self.label(e)
      return e.name unless e.name.to_s.empty?

      e.is_a?(Sketchup::Group) ? 'Group' : "<#{e.definition.name}>"
    end

    # inherited: material of the nearest parent group or component, painted
    # on the faces that have none (as SketchUp shows them).
    # Returns the number of visible faces found (nested ones included).
    def self.walk(definition, tform, coords, colors, inherited, warnings, path)
      flip = mirrored?(tform)
      faces = []
      found = 0
      definition.entities.each do |e|
        next unless visible?(e)

        if e.is_a?(Sketchup::Face)
          faces << e
          add_face(e, tform, flip, coords, colors, inherited) if @geometry
        elsif instance?(e)
          found += walk(e.definition, tform * e.transformation, coords, colors, e.material || inherited, warnings,
                        "#{path} > #{label(e)}")
        end
      end
      check_solid(definition, faces, warnings, path) unless faces.empty?
      found + faces.size
    end

    # Each definition is checked once: every edge of its visible faces must
    # border exactly two visible faces.
    # The part being walked is marked open (@part_open) also when the
    # definition was already checked for another instance.
    def self.check_solid(definition, faces, warnings, path)
      key = definition.entityID
      if @checked.key?(key)
        @part_open = true if @checked[key] > 0
        return
      end

      open = open_edges(faces)
      @checked[key] = open
      return unless open > 0

      @part_open = true
      warnings << "#{path}: not a closed solid, #{open} open edges."
    end

    def self.open_edges(faces)
      set = {}
      faces.each { |f| set[f] = true }
      edges = {}
      faces.each { |f| f.edges.each { |ed| edges[ed] = true } }
      edges.keys.count { |ed| ed.faces.count { |f| set[f] } != 2 }
    end

    # Determinant of the 3x3 part < 0: the object is mirrored and its
    # triangles must be turned over to keep the outside out.
    def self.mirrored?(t)
      m = t.to_a
      det = m[0] * (m[5] * m[10] - m[6] * m[9]) -
            m[4] * (m[1] * m[10] - m[2] * m[9]) +
            m[8] * (m[1] * m[6] - m[2] * m[5])
      det < 0
    end

    def self.add_face(face, tform, flip, coords, colors, inherited)
      color = hex(face.material || inherited)
      mesh = face.mesh(0)
      points = mesh.points.map { |p| p.transform(tform) }
      mesh.polygons.each do |poly|
        next unless poly.size == 3

        a = points[poly[0].abs - 1]
        b = points[poly[1].abs - 1]
        c = points[poly[2].abs - 1]
        b, c = c, b if flip
        coords.push(a.x.to_f, a.y.to_f, a.z.to_f, b.x.to_f, b.y.to_f, b.z.to_f, c.x.to_f, c.y.to_f, c.z.to_f)
        colors << color
      end
    end

    def self.hex(material)
      return nil unless material

      c = material.color
      format('#%02X%02X%02X', c.red, c.green, c.blue)
    end

    def self.visible?(e)
      return false if e.respond_to?(:hidden?) && e.hidden?

      layer_visible?(e.layer)
    end

    # A tag is visible when it and all its folders (SketchUp 2021+) are visible.
    def self.layer_visible?(layer)
      return true unless layer

      @layers ||= {}
      return @layers[layer] if @layers.key?(layer)

      ok = layer.visible?
      folder = layer.respond_to?(:folder) ? layer.folder : nil
      while ok && folder
        ok = folder.visible?
        folder = folder.respond_to?(:folder) ? folder.folder : nil
      end
      @layers[layer] = ok
    end

    # Z offset (inches) of each part for the ground setting.
    def self.ground_offsets(parts, ground)
      case ground
      when 'object' then parts.map { |p| -p.min_z }
      when 'selection'
        low = parts.map(&:min_z).min
        parts.map { -low }
      else parts.map { 0.0 }
      end
    end

    # Writes the file (first to path.tmp, then renamed: an existing file is
    # only replaced by a complete one). name: solid name (ASCII header).
    # Returns the triangle count.
    def self.write(path, parts, settings, name, model = Sketchup.active_model)
      tmp = "#{path}.tmp"
      count = if settings['format'] == '3mf'
                write_3mf(tmp, parts, settings, name, model)
              else
                write_file(tmp, parts, settings, name, model)
              end
      File.rename(tmp, path)
      count
    ensure
      File.delete(tmp) if tmp && File.exist?(tmp)
    end

    # 3MF: one object per part, unit "millimeter" with the same numbers as
    # the STL. Colors (setting on, at least one painted face): faces without
    # material take the default front face color of the model.
    def self.write_3mf(path, parts, settings, name, model)
      scale = Units.scale(settings['unit'], model)
      offsets = ground_offsets(parts, settings['ground'])
      painted = settings['colors'] == 'on' && parts.any? { |p| p.colors && p.colors.any? }
      default = painted ? default_color(model) : nil
      objects = parts.each_with_index.map do |part, k|
        dz = offsets[k]
        coords = part.coords.each_with_index.map { |v, i| (i % 3 == 2 ? v + dz : v) * scale }
        colors = painted ? part.colors.map { |c| c || default } : nil
        { name: part.name, coords: coords, colors: colors }
      end
      ThreeMF.write(path, objects, title: name.to_s, application: "#{NAME} #{VERSION}")
      parts.inject(0) { |s, p| s + p.triangles }
    end

    def self.default_color(model)
      c = model.rendering_options['FaceFrontColor']
      c ? format('#%02X%02X%02X', c.red, c.green, c.blue) : '#FFFFFF'
    end

    def self.write_file(path, parts, settings, name, model)
      scale = Units.scale(settings['unit'], model)
      offsets = ground_offsets(parts, settings['ground'])
      ascii = settings['format'] == 'ascii'
      name = ascii_name(name)
      count = parts.inject(0) { |s, p| s + p.triangles }
      File.open(path, 'wb') do |f|
        if ascii
          f.write("solid #{name}\n")
        else
          f.write("STL Export PLUS - #{name}"[0, 80].ljust(80, ' '))
          f.write([count].pack('V'))
        end
        buffer = String.new.force_encoding(Encoding::BINARY) # no String.new(encoding:) (Ruby 2.3): SketchUp 2017
        parts.each_with_index do |part, k|
          dz = offsets[k]
          c = part.coords
          i = 0
          while i < c.size
            v = [c[i], c[i + 1], c[i + 2] + dz, c[i + 3], c[i + 4], c[i + 5] + dz, c[i + 6], c[i + 7], c[i + 8] + dz]
            v.map! { |x| x * scale }
            n = normal(v)
            if ascii
              buffer << format("facet normal %.7e %.7e %.7e\n outer loop\n", *n)
              buffer << format("  vertex %.7e %.7e %.7e\n  vertex %.7e %.7e %.7e\n  vertex %.7e %.7e %.7e\n", *v)
              buffer << " endloop\nendfacet\n"
            else
              buffer << (n + v).pack('e12') << "\0\0"
            end
            if buffer.bytesize > 1_000_000
              f.write(buffer)
              buffer.clear
            end
            i += 9
          end
        end
        f.write(buffer)
        f.write("endsolid #{name}\n") if ascii
      end
      count
    end

    def self.normal(v)
      ux = v[3] - v[0]
      uy = v[4] - v[1]
      uz = v[5] - v[2]
      wx = v[6] - v[0]
      wy = v[7] - v[1]
      wz = v[8] - v[2]
      nx = uy * wz - uz * wy
      ny = uz * wx - ux * wz
      nz = ux * wy - uy * wx
      len = Math.sqrt(nx * nx + ny * ny + nz * nz)
      len > 0 ? [nx / len, ny / len, nz / len] : [0.0, 0.0, 0.0]
    end

    def self.ascii_name(name)
      s = name.to_s.encode('ASCII', invalid: :replace, undef: :replace, replace: '_').gsub(/\s+/, '_')
      s.empty? ? 'model' : s
    end
  end
end
