# encoding: UTF-8
# STL Export PLUS - menu, toolbar and the one-click export.

require 'sketchup.rb'

module StlExportPlus
  PLUGIN_DIR = File.dirname(__FILE__) unless defined?(PLUGIN_DIR)
  NAME = 'STL Export PLUS'.freeze unless defined?(NAME)

  %w[version settings exporter dialog].each do |f|
    load File.join(PLUGIN_DIR, "#{f}.rb")
  end

  # One-click export of the selection with the saved settings.
  def self.export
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

    path = ask_path(model, result)
    return unless path

    begin
      Exporter.write(path, result.parts, settings, solid_name(model), model)
    rescue StandardError => e
      UI.messagebox("#{NAME}\n\nThe file could not be written:\n#{path}\n\n#{e.message}")
      return
    end
    puts "[#{NAME}] #{result.triangles} triangles written to #{path}"
    report(result.warnings) unless result.warnings.empty?
  rescue StandardError => e
    UI.messagebox("#{NAME}\n\nError: #{e.message}")
    puts "[#{NAME}] #{e.class}: #{e.message}\n#{e.backtrace.first(5).join("\n")}"
  end

  # Windows save dialog, next to the .skp, name starting with the .skp name.
  def self.ask_path(model, result)
    dir = model.path.empty? ? '' : File.dirname(model.path)
    base = model.path.empty? ? 'untitled' : File.basename(model.path, '.*')
    names = result.parts.map(&:name).reject { |n| n == Exporter::LOOSE || n == 'Group' || n.start_with?('<') }
    base = "#{base}_#{names.first}" if result.parts.size == 1 && names.size == 1
    file = "#{base.gsub(%r{[\\/:*?"<>|]}, '_')}.stl"
    path = UI.savepanel('Export STL', dir, file)
    return nil unless path

    return path if File.extname(path).casecmp('.stl').zero?

    # Extension added here: Windows did not check this name, ask before replacing.
    path = "#{path}.stl"
    if File.exist?(path)
      answer = UI.messagebox("#{File.basename(path)} already exists.\nDo you want to replace it?", MB_YESNO)
      return nil unless answer == IDYES
    end
    path
  end

  def self.solid_name(model)
    model.path.empty? ? 'model' : File.basename(model.path, '.*')
  end

  def self.report(warnings)
    shown = warnings.first(30)
    shown << "... and #{warnings.size - 30} more." if warnings.size > 30
    UI.messagebox("The STL file was written, with these problems:\n\n#{shown.join("\n")}", MB_MULTILINE, NAME)
  end

  unless defined?(@loaded) && @loaded
    cmd_export = UI::Command.new('Export STL') { export }
    cmd_export.tooltip = "#{NAME}: Export STL"
    cmd_export.status_bar_text = 'Export the selected objects to one STL file with the saved settings.'
    cmd_export.small_icon = File.join(PLUGIN_DIR, 'icons', 'export_16.png')
    cmd_export.large_icon = File.join(PLUGIN_DIR, 'icons', 'export_24.png')

    cmd_settings = UI::Command.new('Settings') { Dialog.show }
    cmd_settings.tooltip = "#{NAME}: Settings"
    cmd_settings.status_bar_text = 'Unit, format (binary or ASCII) and placing on the ground of the STL export.'
    cmd_settings.small_icon = File.join(PLUGIN_DIR, 'icons', 'settings_16.png')
    cmd_settings.large_icon = File.join(PLUGIN_DIR, 'icons', 'settings_24.png')

    menu = UI.menu('Extensions').add_submenu(NAME)
    menu.add_item(cmd_export)
    menu.add_item(cmd_settings)

    toolbar = UI::Toolbar.new(NAME)
    toolbar.add_item(cmd_export)
    toolbar.add_item(cmd_settings)
    toolbar.restore

    @loaded = true
  end
end
