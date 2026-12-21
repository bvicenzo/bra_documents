# frozen_string_literal: true

module BraDocuments
  # One number part of a document: the person number of a CPF, or the company and the
  # matrix or subsidiary numbers of a CNPJ. Resolves the value given to a generator into
  # its characters, or into random ones when no value is given.
  #
  #   BraDocuments::NumberPart.new(description: 'Person', size: 9, kind: :cpf).resolve('111.444.777')
  #   # => ["1", "1", "1", "4", "4", "4", "7", "7", "7"]
  class NumberPart
    RANDOM_CHARACTERS = { cpf: [*'0'..'9'].freeze, cnpj: [*'A'..'Z', *'0'..'9'].freeze }.freeze

    def initialize(description:, size:, kind:)
      @description = description
      @size = size
      @kind = kind
    end

    def resolve(value)
      raw_value = Formatter.raw(value.to_s, kind:)
      return random_characters if raw_value.empty?

      raise ArgumentError, "#{description} number must be a number with #{size} digits." unless raw_value.size == size

      raw_value.chars
    end

    private

    attr_reader :description, :size, :kind

    def random_characters
      Array.new(size) { RANDOM_CHARACTERS[kind].sample }
    end
  end
end
