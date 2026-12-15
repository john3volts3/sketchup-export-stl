# encoding: UTF-8
# STL Export PLUS - 3MF package (3MF Core Specification 1.x).
# Plain Ruby: no SketchUp API. The numbers are written as given and the unit
# is always "millimeter" (the same numbers as the STL, read the same way by
# the slicers: decision of 2026-12-14).

module StlExportPlus
  module ThreeMF
    NS_CORE = 'http://schemas.microsoft.com/3dmanufacturing/core/2015/02'.freeze
    NS_MATERIAL = 'http://schemas.microsoft.com/3dmanufacturing/material/2015/02'.freeze

    # <<- and gsub instead of <<~ (Ruby 2.3): SketchUp 2017 runs Ruby 2.2.
    CONTENT_TYPES = <<-XML.gsub(/^ {6}/, '').freeze
      <?xml version="1.0" encoding="UTF-8"?>
      <Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
       <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
       <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>
      </Types>
    XML

    RELS = <<-XML.gsub(/^ {6}/, '').freeze
      <?xml version="1.0" encoding="UTF-8"?>
      <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
       <Relationship Target="/3D/3dmodel.model" Id="rel0" Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>
      </Relationships>
    XML

    # objects: [{ name:, coords: 9 floats per triangle (final numbers),
    #             colors: nil or one '#RRGGBB' (or nil) per triangle }, ...]
    # color_mode: :base (core <basematerials>) or :group (materials extension
    # <m:colorgroup>); used only when an object has colors.
    def self.write(path, objects, title: 'model', application: 'STL Export PLUS', color_mode: :base)
      model = model_xml(objects, title, application, color_mode)
      ZipWriter.write(path, [['[Content_Types].xml', CONTENT_TYPES], ['_rels/.rels', RELS], ['3D/3dmodel.model', model]])
    end

    def self.model_xml(objects, title, application, color_mode)
      palette = objects.flat_map { |o| o[:colors] || [] }.compact.uniq
      group = color_mode == :group
      x = String.new
      x << %(<?xml version="1.0" encoding="UTF-8"?>\n)
      x << %(<model unit="millimeter" xml:lang="en-US" xmlns="#{NS_CORE}")
      x << %( xmlns:m="#{NS_MATERIAL}") if group && !palette.empty?
      x << ">\n"
      x << %( <metadata name="Title">#{esc(title)}</metadata>\n)
      x << %( <metadata name="Application">#{esc(application)}</metadata>\n)
      x << " <resources>\n"
      index = {}
      unless palette.empty?
        if group
          x << %(  <m:colorgroup id="1">\n)
          palette.each_with_index { |c, i| index[c] = i; x << %(   <m:color color="#{c.upcase}"/>\n) }
          x << "  </m:colorgroup>\n"
        else
          x << %(  <basematerials id="1">\n)
          palette.each_with_index { |c, i| index[c] = i; x << %(   <base name="#{c.upcase}" displaycolor="#{c.upcase}"/>\n) }
          x << "  </basematerials>\n"
        end
      end
      ids = []
      objects.each_with_index do |obj, k|
        id = k + 2
        ids << id
        object_xml(x, id, obj, index)
      end
      x << " </resources>\n <build>\n"
      ids.each { |id| x << %(  <item objectid="#{id}"/>\n) }
      x << " </build>\n</model>\n"
      x
    end

    # Vertices shared between triangles (same position to 1e-6), triangles
    # that become degenerate are dropped.
    def self.object_xml(x, id, obj, index)
      coords = obj[:coords]
      colors = obj[:colors]
      default = nil
      if colors && !index.empty?
        count = Hash.new(0)
        colors.each { |c| count[c] += 1 if c }
        top = count.max_by { |_c, n| n }
        default = top ? top.first : nil # no &. (Ruby 2.3): SketchUp 2017 runs Ruby 2.2
      end
      verts = {}
      vlist = String.new
      tlist = String.new
      i = 0
      t = 0
      while i < coords.size
        v = [0, 3, 6].map do |o|
          key = [(coords[i + o] * 1e6).round, (coords[i + o + 1] * 1e6).round, (coords[i + o + 2] * 1e6).round]
          verts[key] ||= begin
            vlist << %(     <vertex x="#{num(coords[i + o])}" y="#{num(coords[i + o + 1])}" z="#{num(coords[i + o + 2])}"/>\n)
            verts.size
          end
        end
        unless v[0] == v[1] || v[1] == v[2] || v[0] == v[2]
          c = colors && colors[t]
          prop = c && c != default ? %( pid="1" p1="#{index[c]}") : ''
          tlist << %(     <triangle v1="#{v[0]}" v2="#{v[1]}" v3="#{v[2]}"#{prop}/>\n)
        end
        i += 9
        t += 1
      end
      attrs = default ? %( pid="1" pindex="#{index[default]}") : ''
      x << %(  <object id="#{id}" type="model" name="#{esc(obj[:name])}"#{attrs}>\n   <mesh>\n    <vertices>\n)
      x << vlist << "    </vertices>\n    <triangles>\n" << tlist << "    </triangles>\n   </mesh>\n  </object>\n"
    end

    def self.num(v)
      s = format('%.6f', v)
      s = s.sub(/0+\z/, '').sub(/\.\z/, '') if s.include?('.')
      s == '-0' ? '0' : s
    end

    def self.esc(s)
      s.to_s.encode('UTF-8', invalid: :replace, undef: :replace)
       .gsub('&', '&amp;').gsub('<', '&lt;').gsub('>', '&gt;').gsub('"', '&quot;').gsub("'", '&apos;')
    end
  end
end
