module JSONAPI
  class Error
    attr_accessor :title, :detail, :id, :href, :code, :source, :links, :status, :meta

    # Rack 3.0+ deprecated :unprocessable_entity in favor of :unprocessable_content.
    DEPRECATED_STATUS_SYMBOLS = {
      unprocessable_entity: :unprocessable_content
    }.freeze

    def self.status_code_for(status_symbol)
      return nil if status_symbol.nil?

      if Rack::Utils.respond_to?(:status_code)
        begin
          return Rack::Utils.status_code(status_symbol)&.to_s
        rescue ArgumentError
          if DEPRECATED_STATUS_SYMBOLS.key?(status_symbol)
            begin
              return Rack::Utils.status_code(DEPRECATED_STATUS_SYMBOLS[status_symbol])&.to_s
            rescue ArgumentError
              return nil
            end
          end
          return nil
        end
      end

      code = Rack::Utils::SYMBOL_TO_STATUS_CODE[status_symbol]
      if code.nil? && DEPRECATED_STATUS_SYMBOLS.key?(status_symbol)
        code = Rack::Utils::SYMBOL_TO_STATUS_CODE[DEPRECATED_STATUS_SYMBOLS[status_symbol]]
      end
      code&.to_s
    end

    def initialize(options = {})
      @title          = options[:title]
      @detail         = options[:detail]
      @id             = options[:id]
      @href           = options[:href]
      @code           = if JSONAPI.configuration.use_text_errors
                          TEXT_ERRORS[options[:code]]
                        else
                          options[:code]
                        end
      @source         = options[:source]
      @links          = options[:links]

      @status         = self.class.status_code_for(options[:status])
      @meta           = options[:meta]
    end

    def to_hash
      hash = {}
      instance_variables.each {|var| hash[var.to_s.delete('@')] = instance_variable_get(var) unless instance_variable_get(var).nil? }
      hash
    end
  end

  class Warning
    attr_accessor :title, :detail, :code
    def initialize(options = {})
      @title          = options[:title]
      @detail         = options[:detail]
      @code           = if JSONAPI.configuration.use_text_errors
                          TEXT_ERRORS[options[:code]]
                        else
                          options[:code]
                        end
    end

    def to_hash
      hash = {}
      instance_variables.each {|var| hash[var.to_s.delete('@')] = instance_variable_get(var) unless instance_variable_get(var).nil? }
      hash
    end
  end
end
