# frozen_string_literal: true

module BraDocuments
  class Formatter
    RAW_TRANSFORM_PATTERNS = { cpf: /[^0-9]/, cnpj: /[^A-Za-z0-9]/ }.freeze
    FORMATS = {
      cpf: { pattern: /\A(\d{3})(\d{3})(\d{3})(\d{2})\z/, mask: '%s.%s.%s-%s' },
      cnpj: {
        pattern: /\A([A-Za-z0-9]{2})([A-Za-z0-9]{3})([A-Za-z0-9]{3})([A-Za-z0-9]{4})(\d{2})\z/,
        mask: '%s.%s.%s/%s-%s'
      }
    }.freeze

    class << self
      # Formats a raw CPF or CNPJ with its own mask.
      #
      # BraDocuments::Formatter.format('86027265892', as: :cpf) # => "860.272.658-92"
      # BraDocuments::Formatter.format('53855973879456', as: :cnpj) # => "53.855.973/8794-56"
      #
      # Raises ArgumentError when the number is not a String, the format is unknown
      # or the number does not fit the raw mask of the format.
      def format(number, as:)
        ensure_string!(number)
        ensure_known!('Format', as, FORMATS)

        format_data = FORMATS[as]
        match = format_data[:pattern].match(number)
        raise ArgumentError, "#{number.inspect} is not a raw #{as.upcase}." unless match

        Kernel.format(format_data[:mask], *match.captures).upcase
      end

      # Removes the mask characters from a CPF (keeping digits) or a CNPJ (keeping letters and digits).
      #
      # BraDocuments::Formatter.raw('860.272.658-92') # => "86027265892"
      # BraDocuments::Formatter.raw('53.855.973/8794-56', kind: :cnpj) # => "53855973879456"
      #
      # Raises ArgumentError when the number is not a String or the kind is unknown.
      def raw(number, kind: :cpf)
        ensure_string!(number)
        ensure_known!('Kind', kind, RAW_TRANSFORM_PATTERNS)

        number.gsub(RAW_TRANSFORM_PATTERNS[kind], '')
      end

      private

      def ensure_string!(number)
        raise ArgumentError, "\"#{number.inspect}\" must be a String." unless number.is_a?(String)
      end

      def ensure_known!(label, value, known)
        return if known.has_key?(value)

        raise ArgumentError, "#{label} \"#{value}\" is not known. Known #{label.downcase}s: #{known.keys.join(', ')}."
      end
    end
  end
end
