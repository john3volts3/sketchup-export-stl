# encoding: UTF-8
# STL Export PLUS - development tool: opens the export window and saves PNGs
# of it to check its layout and that it follows the selection:
#   tools\results\dialog.png    an open box and a closed box selected (warning)
#   tools\results\dialog-ok.png then only the closed box selected (updated live)
#   powershell -File tools\run_sketchup.ps1 -Script tools\dialog_capture.rb -Report tools\results\dialog.txt -Deploy

UI.start_timer(4, false) {
  report = ENV['STLXP_REPORT']
  out = File.open(report, 'w:UTF-8')
  tools = File.dirname(File.expand_path(__FILE__))
  results = File.dirname(report)
  capture = lambda { |file|
    png = File.join(results, file)
    pid = Process.spawn('powershell', '-WindowStyle', 'Hidden', '-ExecutionPolicy', 'Bypass', '-File', File.join(tools, 'capture_window.ps1'),
                        '-Title', 'STL Export PLUS - Export', '-Out', png, [:out, :err] => [png.sub('.png', '.log'), 'w'])
    Process.detach(pid)
    out.puts("dialog capture: #{png}")
  }
  model = Sketchup.active_model
  model.options['UnitsOptions']['LengthUnit'] = 4
  box = lambda { |x, name|
    g = model.active_entities.add_group
    f = g.entities.add_face([x, 0, 0], [x + 10, 0, 0], [x + 10, 10, 0], [x, 10, 0])
    f.reverse! if f.normal.z < 0
    f.pushpull(10)
    g.name = name
    g
  }
  closed = box.call(0, 'Closed box')
  open = box.call(20, 'Open box')
  open.entities.grep(Sketchup::Face).first.erase!
  model.selection.add(closed)
  model.selection.add(open)
  StlExportPlus::Dialog.show
  dlg = StlExportPlus::Dialog.instance_variable_get(:@dialog)
  UI.start_timer(2.5, false) { dlg.execute_script("setRadio('format', '3mf'); update()") }
  UI.start_timer(4, false) { capture.call('dialog.png') }
  UI.start_timer(7, false) { model.selection.remove(open) }
  UI.start_timer(9, false) { capture.call('dialog-ok.png') } # keep the mouse away from the taskbar
  UI.start_timer(13, false) {
    dlg.close if dlg && dlg.visible?
    out.puts('DONE dialog')
    out.close
    UI.start_timer(0.5, false) { Sketchup.quit }
  }
}
