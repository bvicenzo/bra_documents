# frozen_string_literal: true

module BraDocuments
  # One number part of a document: the person number of a CPF, or the company and the
  # matrix or subsidiary numbers of a CNPJ. Resolves the value given to a generator into
  # its characters, or into random ones when no value is given.
  #
  #   BraDocuments::NumberPart.new(description: 'Person', size: 9, kind: :cpf).resolve('111.444.777')
  #   # => ["1", "1", "1", "4", "4", "4", "7", "7", "7"]
  #
  # Only nil or an empty String count as not given. A given value may hold the part's
  # characters among mask characters and spaces; anything else, or the wrong number of
  # characters, raises ArgumentError.
  class NumberPart
    KINDS = {
      cpf: {
        accepted: /\A[0-9.\-\s]*\z/,
        random_characters: [*'0'..'9'].freeze,
        size_rule: 'be a number with %<size>d digits'
      },
      cnpj: {
        accepted: %r{\A[A-Za-z0-9./\-\s]*\z},
        random_characters: [*'A'..'Z', *'0'..'9'].freeze,
        size_rule: 'have %<size>d letters or digits'
      }
    }.freeze

    def initialize(description:, size:, kind:)
      unless KINDS.has_key?(kind)
        raise ArgumentError, "Kind \"#{kind}\" is not known. Known kinds: #{KINDS.keys.join(', ')}."
      end

      @description = description
      @size = size
      @kind = kind
    end

    def resolve(value)
      return random_characters if value.nil?
      raise ArgumentError, "#{description} number must be a String." unless value.is_a?(String)
      return random_characters if value.empty?

      raise_size_error unless rules[:accepted].match?(value)

      raw_value = Formatter.raw(value, kind:).upcase
      raise_size_error unless raw_value.size == size

      raw_value.chars
    end

    private

    attr_reader :description, :size, :kind

    def rules
      KINDS[kind]
    end

    def random_characters
      Array.new(size) { rules[:random_characters].sample }
    end

    def raise_size_error
      raise ArgumentError, "#{description} number must #{Kernel.format(rules[:size_rule], size:)}."
    end
  end
end
