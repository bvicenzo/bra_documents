# frozen_string_literal: true

module BraDocuments
  class Matcher
    FORMATS = {
      cpf: {
        raw: /\A(?!([0-9])\1{10})\d{11}\z/,
        formatted: /\A(?!([0-9])(?:[.-]?\1){10}\z)(\d{3}\.){2}\d{3}-\d{2}\z/
      },
      cnpj: {
        raw: /\A(?!([A-Za-z0-9])(?i:\1){11}\d{2})[A-Za-z0-9]{12}\d{2}\z/,
        formatted: %r{
          \A
          (?! # disallow all characters being the same, ignoring case
            ([A-Za-z0-9])
            (?: [.\-/]? (?i:\1) ){11}
            [.\-/]? \d{2}
          )
          [A-Za-z0-9]{2} \.
          [A-Za-z0-9]{3} \.
          [A-Za-z0-9]{3} /
          [A-Za-z0-9]{4} -
          \d{2}
          \z
        }x
      }
    }.freeze

    class << self
      # Macthes with Brazilian CPF and CNPJ documents.
      #
      #   BraDocuments::Matcher.match?('11111111111', kind: :cpf, mode: :raw)
      #   # => false
      #
      #   BraDocuments::Matcher.match?('12345678888', kind: :cpf, mode: :raw)
      #   # => true
      #
      #   BraDocuments::Matcher.match?('111.111.111-11', kind: :cpf, mode: :formatted)
      #   # => false
      #
      #   BraDocuments::Matcher.match?('11111111111111', kind: :cnpj, mode: :raw)
      #   # => false
      #
      #   BraDocuments::Matcher.match?('11111B11111111', kind: :cnpj, mode: :raw)
      #   # => true
      #
      #   BraDocuments::Matcher.match?('11111a11111111', kind: :cnpj, mode: :raw)
      #   # => true
      #
      #   BraDocuments::Matcher.match?('90.978.812/0001-07', kind: :cnpj, mode: :formatted)
      #   # => true
      #
      #   BraDocuments::Matcher.match?('90.97A.812/0001-07', kind: :cnpj, mode: :formatted)
      #   # => true
      #
      #   BraDocuments::Matcher.match?('90.97b.812/0001-07', kind: :cnpj, mode: :formatted)
      #   # => true
      #
      #   BraDocuments::Matcher.match?('dd.ccc.bbb/AAAA-00', kind: :cnpj, mode: :formatted)
      #   # => true
      def match?(number, kind:, mode:)
        raise ArgumentError, "\"#{number.inspect}\" must be a String." unless number.is_a?(String)

        unless known_format?(kind)
          raise(
            ArgumentError,
            "Unknown document kind \"#{kind.inspect}\". Known documents: #{known_formats.join(', ')}."
          )
        end

        unless known_mode?(mode)
          raise(
            ArgumentError,
            "Unknown document format mode \"#{mode.inspect}\". Known modes: #{known_modes.join(', ')}."
          )
        end

        formats_to_match(kind, mode).any? { |format| format.match?(number) }
      end

      private

      def known_formats
        @known_formats ||= FORMATS.keys
      end

      def known_modes
        @known_modes ||= FORMATS[known_formats.first].keys << :any
      end

      def known_format?(format)
        known_formats.include?(format)
      end

      def known_mode?(mode)
        known_modes.include?(mode)
      end

      def formats_to_match(kind, mode)
        document_formats = FORMATS[kind]

        mode == :any ? document_formats.values : [document_formats[mode]]
      end
    end
  end
end
