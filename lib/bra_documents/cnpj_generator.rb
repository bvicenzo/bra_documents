# frozen_string_literal: true

# Libs are following this issue: https://github.com/rails/rails/issues/37835
# Rules to generate a CPF https://www.geradorcpf.com/algoritmo_do_cpf.htm

module BraDocuments
  class CNPJGenerator < NationalRegisterBase
    COMPANY_NUMBER_SIZE = 8
    MATRIX_SUBSIDIARY_SIZE = 4
    ALPHANUM_UPPER = [*'A'..'Z', *'0'..'9'].freeze
    COMPANY_NUMBER = NumberPart.new(description: 'Company', size: COMPANY_NUMBER_SIZE, kind: :cnpj)
    MATRIX_SUBSIDIARY_NUMBER = NumberPart.new(
      description: 'Matrix or subsidiary',
      size: MATRIX_SUBSIDIARY_SIZE,
      kind: :cnpj
    )
    private_constant :COMPANY_NUMBER, :MATRIX_SUBSIDIARY_NUMBER

    class << self
      # Generates a random CNPJ document number or add verifying digits to one if it's given.
      # It can return only numbers or formatted with mask
      #
      #  BraDocuments::CNPJGenerator.generate
      #  # => "62885807804809"
      #
      #  BraDocuments::CNPJGenerator.generate(formatted: true)
      #  # => "53.855.973/0664-39"
      #
      #  BraDocuments::CNPJGenerator.generate(company_number: '53855973')
      #  # => "53855973879456"
      #
      #  BraDocuments::CNPJGenerator.generate(company_number: '53855973', formatted: true)
      #  # => "53.855.973/8189-02"
      #
      #  BraDocuments::CNPJGenerator.generate(company_number: '53855973', matrix_subsidiary_number: '0001')
      #  # => "53855973000179"
      #
      #  BraDocuments::CNPJGenerator.generate(
      #    company_number: '53855973',
      #    matrix_subsidiary_number: '0001',
      #    formatted: true
      #    )
      #  # => "53.855.973/0001-79"
      def generate(company_number: nil, matrix_subsidiary_number: nil, formatted: false)
        numbers = COMPANY_NUMBER.resolve(company_number) + MATRIX_SUBSIDIARY_NUMBER.resolve(matrix_subsidiary_number)

        full_number = complete!(numbers)

        formatted ? Formatter.format(full_number, as: :cnpj) : full_number
      end

      # Returns if a CNPJ has a valid verification digit.
      #
      #   BraDocuments::CNPJGenerator.valid_verification_digit?(document: '11.111.111/1111-11')
      #   # => false
      #
      #   BraDocuments::CNPJGenerator.valid_verification_digit?(document: '20.163.606/0001-55')
      #   # => true
      #
      #   BraDocuments::CNPJGenerator.valid_verification_digit?(document: '29432530000190')
      #   # => true
      def valid_verification_digit?(document:)
        raw_document = Formatter.raw(document, kind: :cnpj)
        return false unless Matcher.match?(raw_document, kind: :cnpj, mode: :raw)

        company_number = raw_document.slice(0..(COMPANY_NUMBER_SIZE - 1))
        matrix_subsidiary_number = raw_document
          .slice(COMPANY_NUMBER_SIZE..(COMPANY_NUMBER_SIZE + MATRIX_SUBSIDIARY_SIZE - 1))
        verified_digit = raw_document.slice(-2..-1)

        generate(company_number: company_number, matrix_subsidiary_number: matrix_subsidiary_number)
          .end_with?(verified_digit)
      end

      private

      def verification_digit_multiplicators_for(numbers)
        (2..(numbers.size - 7)).to_a.reverse + (2..9).to_a.reverse
      end
    end
  end
end
