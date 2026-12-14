# encoding: UTF-8
# STL Export PLUS - settings window (UI::HtmlDialog). The size and position of
# the window are kept by SketchUp (preferences_key), the values by Settings.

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
        dialog_title: "#{NAME} - Settings",
        preferences_key: 'StlExportPlusDlg',
        scrollable: true,
        resizable: true,
        width: 440,
        height: 600,
        min_width: 380,
        min_height: 360,
        style: UI::HtmlDialog::STYLE_DIALOG
      )
      dlg.set_file(File.join(PLUGIN_DIR, 'html', 'settings.html'))
      dlg.add_action_callback('ready') { |_c| dlg.execute_script("init(#{JSON.generate(init_data)})") }
      dlg.add_action_callback('save') do |_c, json|
        Settings.save(JSON.parse(json))
        dlg.close
      end
      dlg.add_action_callback('cancel') { |_c| dlg.close }
      dlg.show
      @dialog = dlg
    end

    def self.init_data
      model = Sketchup.active_model
      {
        'values' => Settings.load,
        'model_unit' => Units.show?(model) ? Units.model_name(model) : '',
        'version' => VERSION
      }
    end
  end
end
