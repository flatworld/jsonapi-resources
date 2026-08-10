module JSONAPI
  class Error
    attr_accessor :title, :detail, :id, :href, :code, :source, :links, :status, :meta

    # Rack 3.0+ renamed :unprocessable_entity to :unprocessable_content.
    # Keep both symbols resolving to 422 across Rack 2 and Rack 3.
    STATUS_SYMBOL_ALIASES = {
      unprocessable_entity: :unprocessable_content,
      unprocessable_content: :unprocessable_entity
    }.freeze

    def self.status_code_for(status_symbol)
      return nil if status_symbol.nil?

      code = lookup_status_code(status_symbol)
      if code.nil? && STATUS_SYMBOL_ALIASES.key?(status_symbol)
        code = lookup_status_code(STATUS_SYMBOL_ALIASES[status_symbol])
      end
      code&.to_s
    end

    def self.lookup_status_code(status_symbol)
      if Rack::Utils.respond_to?(:status_code)
        begin
          return Rack::Utils.status_code(status_symbol)
        rescue ArgumentError
          return nil
        end
      end

      Rack::Utils::SYMBOL_TO_STATUS_CODE[status_symbol]
    end
    private_class_method :lookup_status_code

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
