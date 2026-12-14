# encoding: UTF-8
# STL Export PLUS - minimal ZIP writer (deflate, CRC32) for the 3MF package.
# Plain Ruby + Zlib: no SketchUp API, no ZIP64 (archives under 4 GB).

require 'zlib'

module StlExportPlus
  module ZipWriter
    LIMIT = 0xFFFFFFFF

    # entries: [[name (ASCII), data (String)], ...] written in that order.
    def self.write(path, entries, time = Time.now)
      dos_time = (time.hour << 11) | (time.min << 5) | (time.sec / 2)
      dos_date = ((time.year - 1980) << 9) | (time.month << 5) | time.day
      central = []
      offset = 0
      File.open(path, 'wb') do |f|
        entries.each do |name, data|
          name = name.to_s.b
          data = data.to_s.b
          crc = Zlib.crc32(data)
          z = Zlib::Deflate.new(Zlib::DEFAULT_COMPRESSION, -Zlib::MAX_WBITS)
          packed = z.deflate(data, Zlib::FINISH)
          z.close
          method = 8
          if packed.bytesize >= data.bytesize
            packed = data
            method = 0
          end
          raise 'File too big for a 3MF package (4 GB).' if offset + packed.bytesize > LIMIT

          local = [0x04034b50, 20, 0, method, dos_time, dos_date, crc,
                   packed.bytesize, data.bytesize, name.bytesize, 0].pack('VvvvvvVVVvv')
          f.write(local)
          f.write(name)
          f.write(packed)
          central << [0x02014b50, 20, 20, 0, method, dos_time, dos_date, crc,
                      packed.bytesize, data.bytesize, name.bytesize, 0, 0, 0, 0, 0, offset].pack('VvvvvvvVVVvvvvvVV') + name
          offset += local.bytesize + name.bytesize + packed.bytesize
        end
        directory = central.join
        f.write(directory)
        f.write([0x06054b50, 0, 0, entries.size, entries.size, directory.bytesize, offset, 0].pack('VvvvvVVv'))
      end
    end
  end
end
