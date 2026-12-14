# encoding: UTF-8
# STL Export PLUS - development tool: checks that the export started from the
# export window opens the Windows save dialog only once (SketchUp bug: a
# non-repeating timer whose block opens a modal window fires again and again).
#   powershell -File tools\run_sketchup.ps1 -Script tools\timer_loop_test.rb -Report tools\results\timer.txt -Deploy
# 1. Reference: a bare UI.start_timer(0, false) opening UI.savepanel (the bug).
# 2. The plugin: click on "Export only" in the export window.
# The save dialogs are closed (Cancel) by tools\close_windows.ps1.

UI.start_timer(4, false) {
  report = ENV['STLXP_REPORT']
  out = File.open(report, 'w:UTF-8')
  log = ->(s) { out.puts(s); out.flush }
  tools = File.dirname(File.expand_path(__FILE__))
  results = File.dirname(report)
  closer = lambda { |name, seconds|
    file = File.join(results, "closed-#{name}.txt")
    File.delete(file) if File.exist?(file)
    Process.detach(Process.spawn('powershell', '-WindowStyle', 'Hidden', '-ExecutionPolicy', 'Bypass', '-File',
                                 File.join(tools, 'close_windows.ps1'), '-Titles', 'Export STL,Export 3MF,Loop test',
                                 '-Out', file, '-Seconds', seconds.to_s))
    file
  }
  count = ->(file) { File.exist?(file) ? File.read(file).to_i : 0 }

  model = Sketchup.active_model
  g = model.active_entities.add_group
  f = g.entities.add_face([0, 0, 0], [10, 0, 0], [10, 10, 0], [0, 10, 0])
  f.reverse! if f.normal.z < 0
  f.pushpull(10)
  model.selection.add(g)

  # 1. Reference: the bare timer (savepanel calls counted, stopped after 6).
  ref_calls = 0
  ref_file = closer.call('reference', 9)
  ref_timer = UI.start_timer(0, false) do
    ref_calls += 1
    UI.stop_timer(ref_timer) if ref_calls >= 6 # safety: end the loop of the reference
    UI.savepanel('Loop test', '', 'x.stl')
  end

  UI.start_timer(11, false) {
    log.call("reference (bare timer + modal): #{ref_calls} save dialogs, #{count.call(ref_file)} closed")

    # 2. The plugin: export window, click on "Export only".
    plugin_calls = 0
    original = UI.method(:savepanel)
    UI.define_singleton_method(:savepanel) do |*args|
      plugin_calls += 1
      original.call(*args)
    end
    plugin_file = closer.call('plugin', 9)
    StlExportPlus::Dialog.show
    dlg = StlExportPlus::Dialog.instance_variable_get(:@dialog)
    UI.start_timer(3, false) { dlg.execute_script("$('export').click()") }
    UI.start_timer(13, false) {
      UI.define_singleton_method(:savepanel, original)
      ok = plugin_calls == 1
      log.call("plugin (Export only): #{plugin_calls} save dialog(s), #{count.call(plugin_file)} closed")
      log.call(ok ? 'PASS one save dialog per export' : 'FAIL save dialog opened more than once')
      log.call(ref_calls > 1 ? 'INFO the bare timer repeats: SketchUp bug reproduced' : 'INFO the bare timer did not repeat')
      log.call('DONE timer')
      out.close
      UI.start_timer(0.5, false) { Sketchup.quit }
    }
  }
}
