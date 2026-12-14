# encoding: UTF-8
# STL Export PLUS - settings kept between sessions (SketchUp preferences) and
# conversion of the export unit.

module StlExportPlus
  module Settings
    PREF = 'StlExportPlus'.freeze

    ALLOWED = {
      'unit' => %w[model mm cm m in ft],    # model = the model unit: 1 in the model = 1 in the file
      'format' => %w[binary ascii],
      'ground' => %w[off object selection]  # place on Z = 0 in the file: off, each object, whole selection
    }.freeze

    DEFAULTS = { 'unit' => 'model', 'format' => 'binary', 'ground' => 'off' }.freeze

    def self.load
      DEFAULTS.each_with_object({}) do |(key, default), h|
        value = Sketchup.read_default(PREF, key, default).to_s
        h[key] = ALLOWED[key].include?(value) ? value : default
      end
    end

    def self.save(values)
      DEFAULTS.each_key do |key|
        value = values[key].to_s
        Sketchup.write_default(PREF, key, value) if ALLOWED[key].include?(value)
      end
    end
  end

  module Units
    # Inches per model unit (Model Info > Units > LengthUnit).
    FACTORS = { 0 => 1.0, 1 => 12.0, 2 => 1.0 / 25.4, 3 => 1.0 / 2.54, 4 => 1.0 / 0.0254, 5 => 36.0 }.freeze
    NAMES = { 0 => 'in', 1 => 'ft', 2 => 'mm', 3 => 'cm', 4 => 'm', 5 => 'yd' }.freeze
    # Inches per export unit.
    EXPORT_FACTORS = { 'mm' => 1.0 / 25.4, 'cm' => 1.0 / 2.54, 'm' => 1.0 / 0.0254, 'in' => 1.0, 'ft' => 12.0 }.freeze

    def self.code(model = Sketchup.active_model)
      model.options['UnitsOptions']['LengthUnit'].to_i
    end

    def self.model_name(model = Sketchup.active_model)
      NAMES[code(model)] || 'in'
    end

    # False when Model Info > Units > "Display units format" is unchecked.
    def self.show?(model = Sketchup.active_model)
      !model.options['UnitsOptions']['SuppressUnitsDisplay']
    end

    # Numbers written in the file per inch, for the unit setting.
    def self.scale(unit, model = Sketchup.active_model)
      inches = unit == 'model' ? FACTORS[code(model)] || 1.0 : EXPORT_FACTORS[unit] || 1.0
      1.0 / inches
    end
  end
end
