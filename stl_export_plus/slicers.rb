# encoding: UTF-8
# STL Export PLUS - slicers found on the PC (Windows uninstall entries) and
# opening of the exported file in the chosen one.

module StlExportPlus
  module Slicers
    # id, name shown, DisplayName pattern, program file.
    KNOWN = [
      ['bambu', 'Bambu Studio', /\ABambu ?Studio/i, 'bambu-studio.exe'],
      ['prusa', 'PrusaSlicer', /\APrusaSlicer/i, 'prusa-slicer.exe'],
      ['orca', 'OrcaSlicer', /\AOrcaSlicer/i, 'orca-slicer.exe'],
      ['snapmaker', 'Snapmaker Orca', /\ASnapmaker[_ ]Orca/i, 'snapmaker-orca.exe']
    ].freeze

    UNINSTALL = 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'.freeze
    UNINSTALL32 = 'SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall'.freeze

    # [{ 'id', 'name', 'exe' }] of the known slicers found, in KNOWN order.
    # Read again when refresh is true (the settings window does it).
    def self.installed(refresh = false)
      @installed = nil if refresh
      @installed ||= detect
    end

    def self.detect
      entries = uninstall_entries
      KNOWN.map do |id, name, pattern, file|
        exe = nil
        entries.each do |display, location, icon|
          next unless display =~ pattern

          exe = candidates(location, icon, file).find { |p| File.file?(p) }
          break if exe
        end
        exe ? { 'id' => id, 'name' => name, 'exe' => exe } : nil
      end.compact
    rescue StandardError => e
      puts "[#{NAME}] Slicer detection failed: #{e.class}: #{e.message}"
      []
    end

    # [[DisplayName, InstallLocation, DisplayIcon]] of the uninstall entries.
    def self.uninstall_entries
      require 'win32/registry'
      list = []
      [[Win32::Registry::HKEY_LOCAL_MACHINE, UNINSTALL], [Win32::Registry::HKEY_LOCAL_MACHINE, UNINSTALL32],
       [Win32::Registry::HKEY_CURRENT_USER, UNINSTALL]].each do |root, path|
        begin
          root.open(path) do |reg|
            reg.each_key do |key, _|
              begin
                reg.open(key) do |k|
                  name = value(k, 'DisplayName')
                  list << [name, value(k, 'InstallLocation'), value(k, 'DisplayIcon')] unless name.empty?
                end
              rescue Win32::Registry::Error
                next
              end
            end
          end
        rescue Win32::Registry::Error
          next
        end
      end
      list
    end

    def self.value(key, name)
      key[name].to_s.encode('UTF-8', invalid: :replace, undef: :replace)
    rescue Win32::Registry::Error
      ''
    end

    def self.candidates(location, icon, file)
      list = []
      list << File.join(location, file) unless location.to_s.strip.empty?
      exe = exe_from_icon(icon)
      if exe
        list << exe if File.basename(exe).casecmp(file).zero?
        list << File.join(File.dirname(exe), file)
      end
      list.map { |p| p.tr('\\', '/') }.uniq
    end

    # DisplayIcon -> program path: quotes and ",0" removed; a value holding
    # the path twice ("C:\X\C:\X\x.exe", seen with OrcaSlicer) gives the last one.
    def self.exe_from_icon(icon)
      s = icon.to_s.strip.delete('"').sub(/,\s*-?\d+\z/, '')
      start = s.rindex(/[A-Za-z]:[\\\/]/)
      start ? s[start..-1] : nil
    end

    # Slicer of the button "Export then open in": { 'name', 'exe', 'id' } or
    # nil. open_in 'auto' (never chosen) = first slicer found.
    def self.target(settings)
      choice = settings['open_in']
      case choice
      when 'other'
        exe = settings['open_other'].to_s
        exe.empty? ? nil : { 'id' => 'other', 'name' => File.basename(exe, '.*'), 'exe' => exe }
      when 'auto' then installed.first
      else installed.find { |s| s['id'] == choice }
      end
    end

    # What the slicer does with the file (tested with Bambu Studio 2.9).
    def self.effect(slicer, path)
      return '' unless slicer && slicer['id'] == 'bambu'

      if File.extname(path).casecmp('.3mf').zero?
        'It opens as a new project (Bambu Studio offers to save the current one).'
      else
        'It is added to the current plate.'
      end
    end

    # Starts the program with the file, without waiting for it.
    def self.open(exe, path)
      raise "Program not found: #{exe}" unless File.file?(exe)

      pid = Process.spawn(exe.tr('/', '\\'), path.tr('/', '\\'))
      Process.detach(pid)
      pid
    end
  end
end
