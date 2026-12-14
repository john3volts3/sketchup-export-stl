# encoding: UTF-8
# STL Export PLUS - development tool (not shipped): writes 3MF test files to
# open in the slicers (premise check of the 3MF export), with the Ruby of the PC:
#   ruby tools\make_3mf_samples.rb
# Files: tools\results\3mf-samples\*.3mf

require 'fileutils'
require_relative '../stl_export_plus/zip_writer'
require_relative '../stl_export_plus/threemf'

module Samples
  # Cube with outward triangles (counter-clockwise seen from outside).
  # Returns [coords, face names per triangle].
  def self.cube(x, y, z, s)
    p = [[0, 0, 0], [s, 0, 0], [s, s, 0], [0, s, 0], [0, 0, s], [s, 0, s], [s, s, s], [0, s, s]]
        .map { |a, b, c| [x + a, y + b, z + c] }
    tris = { bottom: [[0, 2, 1], [0, 3, 2]], top: [[4, 5, 6], [4, 6, 7]], front: [[0, 1, 5], [0, 5, 4]],
             back: [[3, 7, 6], [3, 6, 2]], left: [[0, 4, 7], [0, 7, 3]], right: [[1, 2, 6], [1, 6, 5]] }
    coords = []
    faces = []
    tris.each do |face, list|
      list.each do |t|
        t.each { |i| coords.concat(p[i]) }
        faces << face
      end
    end
    [coords, faces]
  end

  def self.run
    dir = File.join(__dir__, 'results', '3mf-samples')
    FileUtils.mkdir_p(dir)
    w = ->(file, objects, mode = :base) { StlExportPlus::ThreeMF.write(File.join(dir, file), objects, title: file, color_mode: mode) }

    c20, = cube(0, 0, 0, 20)
    w.call('1_cube_20mm.3mf', [{ name: 'Cube 20 mm', coords: c20 }])

    a, = cube(0, 0, 0, 20)
    b, = cube(30, 0, 0, 10)
    w.call('2_two_objects.3mf', [{ name: 'Cube A 20 mm', coords: a }, { name: 'Pièce B & <10 mm>', coords: b }])

    red = Array.new(12, '#E02020')
    blue = Array.new(12, '#2050E0')
    two = [{ name: 'Red cube', coords: a, colors: red }, { name: 'Blue cube', coords: b, colors: blue }]
    w.call('3a_object_colors_basematerials.3mf', two, :base)
    w.call('3b_object_colors_colorgroup.3mf', two, :group)

    c, faces = cube(0, 0, 0, 20)
    colors = faces.map { |f| f == :top ? '#E02020' : '#A0A0A0' }
    one = [{ name: 'Gray cube, red top', coords: c, colors: colors }]
    w.call('4a_face_colors_basematerials.3mf', one, :base)
    w.call('4b_face_colors_colorgroup.3mf', one, :group)

    Dir.glob(File.join(dir, '*.3mf')).sort.each { |f| puts "#{File.basename(f)}  #{File.size(f)} bytes" }
  end
end

Samples.run
