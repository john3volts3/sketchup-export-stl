# encoding: UTF-8
# STL Export PLUS - development tool: opens the settings window and saves a
# PNG of it (tools\results\dialog.png) to check its layout.
#   powershell -File tools\run_sketchup.ps1 -Script tools\dialog_capture.rb -Report tools\results\dialog.txt -Deploy

UI.start_timer(4, false) {
  report = ENV['STLXP_REPORT']
  out = File.open(report, 'w:UTF-8')
  Sketchup.active_model.options['UnitsOptions']['LengthUnit'] = 4
  StlExportPlus::Dialog.show
  dlg = StlExportPlus::Dialog.instance_variable_get(:@dialog)
  UI.start_timer(2.5, false) { dlg.execute_script("document.querySelector('input[value=selection]').click()") }
  UI.start_timer(4, false) {
    tools = File.dirname(File.expand_path(__FILE__))
    png = File.join(File.dirname(report), 'dialog.png')
    pid = Process.spawn('powershell', '-WindowStyle', 'Hidden', '-ExecutionPolicy', 'Bypass', '-File', File.join(tools, 'capture_window.ps1'),
                        '-Title', 'STL Export PLUS - Settings', '-Out', png, [:out, :err] => [png.sub('.png', '.log'), 'w'])
    Process.detach(pid)
    out.puts("dialog capture: #{png}")
  }
  UI.start_timer(9, false) {
    dlg.close if dlg && dlg.visible?
    out.puts('DONE dialog')
    out.close
    UI.start_timer(0.5, false) { Sketchup.quit }
  }
}
