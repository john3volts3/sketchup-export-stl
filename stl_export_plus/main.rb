# encoding: UTF-8
# STL Export PLUS - menu, toolbar and the export (from the export window).

require 'sketchup.rb'

module StlExportPlus
  PLUGIN_DIR = File.dirname(__FILE__) unless defined?(PLUGIN_DIR)
  NAME = 'STL Export PLUS'.freeze unless defined?(NAME)

  %w[version settings zip_writer threemf exporter slicers dialog].each do |f|
    load File.join(PLUGIN_DIR, "#{f}.rb")
  end

  # Toolbar and menu: opens the export window (settings and Export buttons).
  # Nothing selected: the window says so (red line, Export buttons greyed).
  def self.export
    return unless Sketchup.active_model

    Dialog.show
  end

  # Called by the export window (settings saved, window closed): exports the
  # selection. mode (button clicked):
  #   'save'      save dialog, then write;
  #   'save_open' save dialog, write, then open the file in the slicer;
  #   'open'      no save dialog: written next to the .skp under the default
  #               name (replaced each time), then opened in the slicer. Model
  #               never saved (no folder): the save dialog is shown.
  # A call made while an export is running is ignored (no loop possible).
  def self.run_export(mode)
    if @exporting
      puts "[#{NAME}] Export already running: call ignored."
      return
    end
    @exporting = true
    begin
      export_selection(MODES.include?(mode.to_s) ? mode.to_s : 'save')
    ensure
      @exporting = false
    end
  end

  MODES = %w[save save_open open].freeze unless defined?(MODES)

  def self.export_selection(mode)
    model = Sketchup.active_model
    return unless model

    selection = model.selection.to_a
    if selection.empty?
      UI.messagebox("#{NAME}\n\nNothing is selected: select the objects to export first.")
      return
    end

    settings = Settings.load
    result = Exporter.collect(selection)
    if result.parts.empty?
      UI.messagebox("#{NAME}\n\nNothing to export: the selection holds no visible face.")
      return
    end

    ext = settings['format'] == '3mf' ? '.3mf' : '.stl'
    path = mode == 'open' ? auto_path(model, result, ext) : nil
    path ||= ask_path(model, result, ext)
    return unless path

    begin
      Exporter.write(path, result.parts, settings, solid_name(model), model)
    rescue StandardError => e
      UI.messagebox("#{NAME}\n\nThe file could not be written:\n#{path}\n\n#{e.message}")
      return
    end
    puts "[#{NAME}] #{result.triangles} triangles written to #{path}"
    # The problems were shown in the export window before the export.
    open_in_slicer(path, Slicers.target(settings)) if mode != 'save'
  rescue StandardError => e
    UI.messagebox("#{NAME}\n\nError: #{e.message}")
    puts "[#{NAME}] #{e.class}: #{e.message}\n#{e.backtrace.first(5).join("\n")}"
  end

  # Default file name: the .skp name, plus the object name when one named
  # object is exported.
  def self.default_file(model, result, ext)
    base = model.path.empty? ? 'untitled' : File.basename(model.path, '.*')
    names = result.parts.map(&:name).reject { |n| n == Exporter::LOOSE || n == 'Group' || n.start_with?('<') }
    base = "#{base}_#{names.first}" if result.parts.size == 1 && names.size == 1
    "#{base.gsub(%r{[\\/:*?"<>|]}, '_')}#{ext}"
  end

  # Button "Open in slicer": next to the .skp, default name with the prefix
  # AUTO_PREFIX (easy to spot, listed first when sorted by name), no question
  # (an existing file is replaced, so "Reload from disk" in the slicer gets
  # the new version). nil when the model was never saved (no folder).
  AUTO_PREFIX = '_auto-'.freeze unless defined?(AUTO_PREFIX)

  def self.auto_path(model, result, ext)
    return nil if model.path.empty?

    File.join(File.dirname(model.path), "#{AUTO_PREFIX}#{default_file(model, result, ext)}")
  end

  # Windows save dialog, next to the .skp, name starting with the .skp name.
  def self.ask_path(model, result, ext)
    dir = model.path.empty? ? '' : File.dirname(model.path)
    file = default_file(model, result, ext)
    path = UI.savepanel("Export #{ext[1..-1].upcase}", dir, file)
    return nil unless path

    return path if File.extname(path).casecmp(ext).zero?

    # Extension added here: Windows did not check this name, ask before replacing.
    path = "#{path}#{ext}"
    if File.exist?(path)
      answer = UI.messagebox("#{File.basename(path)} already exists.\nDo you want to replace it?", MB_YESNO)
      return nil unless answer == IDYES
    end
    path
  end

  def self.solid_name(model)
    model.path.empty? ? 'model' : File.basename(model.path, '.*')
  end

  def self.open_in_slicer(path, slicer)
    unless slicer
      UI.messagebox("#{NAME}\n\nThe file was written, but no slicer is chosen: choose one in the Slicer list.")
      return
    end
    Slicers.open(slicer['exe'], path)
  rescue StandardError => e
    UI.messagebox("#{NAME}\n\nThe file was written, but #{slicer['name']} could not be started:\n#{e.message}\n\n" \
                  'Choose the program in the Slicer list.')
  end

  unless defined?(@loaded) && @loaded
    cmd_export = UI::Command.new('Export STL') { export }
    cmd_export.tooltip = "#{NAME}: Export STL"
    cmd_export.status_bar_text = 'Export the selected objects to one STL or 3MF file, then open it in the slicer if wanted.'
    cmd_export.small_icon = File.join(PLUGIN_DIR, 'icons', 'export_16.png')
    cmd_export.large_icon = File.join(PLUGIN_DIR, 'icons', 'export_24.png')

    menu = UI.menu('Extensions').add_submenu(NAME)
    menu.add_item(cmd_export)

    toolbar = UI::Toolbar.new(NAME)
    toolbar.add_item(cmd_export)
    toolbar.restore

    @loaded = true
  end
end
