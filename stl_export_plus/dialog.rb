# encoding: UTF-8
# STL Export PLUS - export window (UI::HtmlDialog): settings and the buttons
# Cancel / Export only / Export then open in <slicer>. The size and position
# of the window are kept by SketchUp (preferences_key), the values by Settings.
# The window shows the check of the selection (open solids...) and follows
# the selection while it is open.

require 'json'

module StlExportPlus
  module Dialog
    def self.show
      model = Sketchup.active_model
      return UI.messagebox('No active model.') unless model

      if @dialog && @dialog.visible?
        @dialog.bring_to_front
        return
      end
      dlg = UI::HtmlDialog.new(
        dialog_title: "#{NAME} - Export",
        preferences_key: 'StlExportPlusExport',
        scrollable: true,
        resizable: true,
        width: 500,
        height: 660,
        min_width: 380,
        min_height: 360,
        style: UI::HtmlDialog::STYLE_DIALOG
      )
      dlg.set_file(File.join(PLUGIN_DIR, 'html', 'settings.html'))
      dlg.add_action_callback('ready') do |_c|
        dlg.execute_script("init(#{JSON.generate(init_data)})")
        dlg.execute_script("showCheck(#{JSON.generate(check_data)})")
      end
      dlg.add_action_callback('export') do |_c, json, open_slicer|
        Settings.save(JSON.parse(json))
        dlg.close
        # The save dialog of Windows is not opened from inside this callback.
        # SketchUp bug: a non-repeating timer whose block opens a modal window
        # (save dialog, message) fires again and again. The timer is stopped
        # first, before anything else.
        timer = nil
        timer = UI.start_timer(0, false) do
          UI.stop_timer(timer) if timer
          StlExportPlus.run_export(open_slicer == true)
        end
      end
      dlg.add_action_callback('cancel') { |_c| dlg.close }
      dlg.add_action_callback('browse') do |_c, current|
        dir = current.to_s.empty? ? ENV['ProgramFiles'].to_s : File.dirname(current)
        path = UI.openpanel('Choose the slicer program', dir, 'Programs|*.exe||')
        dlg.execute_script("setOther(#{JSON.generate(path.to_s.tr('\\', '/'))})") if path
      end
      dlg.set_on_closed { unwatch }
      dlg.show
      @dialog = dlg
      watch(model)
    end

    def self.init_data
      model = Sketchup.active_model
      values = Settings.load
      slicers = Slicers.installed(true)
      open_in = values['open_in']
      open_in = slicers.empty? ? 'other' : slicers.first['id'] if open_in == 'auto'
      open_in = 'other' unless open_in == 'other' || slicers.any? { |s| s['id'] == open_in }
      {
        'values' => values,
        'slicers' => slicers,
        'open_in' => open_in,
        'model_unit' => Units.show?(model) ? Units.model_name(model) : '',
        'version' => VERSION
      }
    end

    # Check of the selection for the window, one line: empty (red, nothing to
    # export), ok (green, all solid) or warn (orange, some not solid).
    def self.check_data(model = Sketchup.active_model)
      selection = model ? model.selection.to_a : []
      parts = selection.empty? ? [] : Exporter.collect(selection, false).parts
      n = parts.size
      return { 'state' => 'empty', 'text' => '0 objects selected.' } if n.zero?

      open = parts.count(&:open)
      objects = "#{n} object#{n == 1 ? '' : 's'}"
      return { 'state' => 'ok', 'text' => "#{objects} selected, all solid." } if open.zero?

      { 'state' => 'warn', 'text' => "#{objects} selected, #{open} not solid." }
    rescue StandardError => e
      { 'state' => 'warn', 'text' => "The selection could not be checked: #{e.message}" }
    end

    # The window follows the selection: every 0.5 s the selection is compared
    # with the last one checked and checked again when it changed. (The
    # selection observers of SketchUp 2021 miss some changes, e.g. an object
    # removed from the selection.)
    def self.watch(model)
      unwatch
      @watched = model.selection
      @last_ids = @watched.to_a.map(&:entityID)
      @poll = UI.start_timer(0.5, true) { poll }
    end

    def self.unwatch
      UI.stop_timer(@poll) if @poll
      @poll = nil
      @watched = nil
    end

    def self.poll
      return unwatch unless @dialog && @dialog.visible? && @watched

      ids = @watched.to_a.map(&:entityID)
      return if ids == @last_ids

      @last_ids = ids
      @dialog.execute_script("showCheck(#{JSON.generate(check_data(@watched.model))})")
    rescue StandardError => e
      puts "[#{NAME}] Selection check stopped: #{e.class}: #{e.message}"
      unwatch
    end
  end
end
