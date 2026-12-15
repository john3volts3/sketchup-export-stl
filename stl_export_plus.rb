# encoding: UTF-8
# STL Export PLUS - loader.
# Exports the selected objects to one STL file (binary or ASCII), in the model
# unit, with an optional placing on the ground (Z = 0) done in the file only.

require 'sketchup.rb'
require 'extensions.rb'

module StlExportPlus
  unless defined?(@ext_loaded) && @ext_loaded
    PLUGIN_DIR = File.join(File.dirname(__FILE__), 'stl_export_plus')
    require File.join(PLUGIN_DIR, 'version')

    ext = SketchupExtension.new('STL Export PLUS', File.join(PLUGIN_DIR, 'main'))
    ext.description = 'Exports the selected objects to one STL (binary or ASCII) or 3MF file (named objects, ' \
                      'colors) in the model unit: 1 in the model = 1 in the file, then opens it in the slicer ' \
                      '(Bambu Studio, PrusaSlicer, OrcaSlicer...) in one click. Hidden objects are skipped, ' \
                      'mirrored objects are fixed, open (non-solid) objects are reported before the export.'
    ext.version   = VERSION
    ext.creator   = 'DRO & Claude (Anthropic)'
    ext.copyright = '(c) 2026 DRO'
    Sketchup.register_extension(ext, true)

    @ext_loaded = true
  end
end
