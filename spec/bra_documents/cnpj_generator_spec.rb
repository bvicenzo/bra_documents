# frozen_string_literal: true

RSpec.describe BraDocuments::CNPJGenerator do
  describe '.generate' do
    context 'when the company number is not informed' do
      context 'and the matrix or subsidiary number is not informed' do
        context 'and the formatted option is not informed' do
          it 'generates a random raw CNPJ with valid check digits', :aggregate_failures do
            cnpj = described_class.generate

            expect(cnpj).to be_a_raw_cnpj
            expect(described_class).to be_valid_verification_digit(document: cnpj)
          end
        end

        context 'and the formatted option is false' do
          it 'generates a random raw CNPJ with valid check digits', :aggregate_failures do
            cnpj = described_class.generate(formatted: false)

            expect(cnpj).to be_a_raw_cnpj
            expect(described_class).to be_valid_verification_digit(document: cnpj)
          end
        end

        context 'and the formatted option is true' do
          it 'generates a random formatted CNPJ with valid check digits', :aggregate_failures do
            cnpj = described_class.generate(formatted: true)

            expect(cnpj).to be_a_formatted_cnpj
            expect(described_class).to be_valid_verification_digit(document: cnpj)
          end
        end
      end

      context 'and the matrix or subsidiary number is informed' do
        context 'but it does not have 4 alphanumeric characters' do
          it 'raises ArgumentError' do
            expect { described_class.generate(matrix_subsidiary_number: '!OO1') }
              .to raise_error(ArgumentError, 'Matrix or subsidiary number must be a number with 4 digits.')
          end
        end

        context 'and it has 4 alphanumeric characters' do
          context 'and the formatted option is not informed' do
            it 'generates a raw CNPJ with a random company number', :aggregate_failures do
              cnpj = described_class.generate(matrix_subsidiary_number: '0001')

              expect(cnpj).to match(/\A[A-Z0-9]{8}0001\d{2}\z/)
              expect(described_class).to be_valid_verification_digit(document: cnpj)
            end
          end

          context 'and the formatted option is false' do
            it 'generates a raw CNPJ with a random company number', :aggregate_failures do
              cnpj = described_class.generate(matrix_subsidiary_number: '0001', formatted: false)

              expect(cnpj).to match(/\A[A-Z0-9]{8}0001\d{2}\z/)
              expect(described_class).to be_valid_verification_digit(document: cnpj)
            end
          end

          context 'and the formatted option is true' do
            it 'generates a formatted CNPJ with a random company number', :aggregate_failures do
              cnpj = described_class.generate(matrix_subsidiary_number: '0001', formatted: true)

              expect(cnpj).to match(%r{\A[A-Z0-9]{2}\.[A-Z0-9]{3}\.[A-Z0-9]{3}/0001-\d{2}\z})
              expect(described_class).to be_valid_verification_digit(document: cnpj)
            end
          end
        end
      end
    end

    context 'when the company number is informed' do
      context 'but it does not have 8 alphanumeric characters' do
        it 'raises ArgumentError' do
          expect { described_class.generate(company_number: 'ANZZENV') }
            .to raise_error(ArgumentError, 'Company number must be a number with 8 digits.')
        end
      end

      context 'and it has 8 alphanumeric characters among mask characters' do
        it 'appends the check digits to the alphanumeric characters' do
          expect(described_class.generate(company_number: 'AN.ZZE.NVM', matrix_subsidiary_number: '0001'))
            .to eq('ANZZENVM000115')
        end
      end

      context 'and it has 8 lowercase alphanumeric characters' do
        context 'and the formatted option is not informed' do
          it 'keeps the letters in lowercase' do
            expect(described_class.generate(company_number: 'anzzenvm', matrix_subsidiary_number: '0001'))
              .to eq('anzzenvm000115')
          end
        end

        context 'and the formatted option is true' do
          it 'upcases the letters' do
            expect(
              described_class.generate(company_number: 'anzzenvm', matrix_subsidiary_number: '0001', formatted: true)
            ).to eq('AN.ZZE.NVM/0001-15')
          end
        end
      end

      context 'and it has 8 alphanumeric characters' do
        context 'and the matrix or subsidiary number is not informed' do
          context 'and the formatted option is not informed' do
            it 'generates a raw CNPJ with a random matrix or subsidiary number', :aggregate_failures do
              cnpj = described_class.generate(company_number: 'ANZZENVM')

              expect(cnpj).to match(/\AANZZENVM[A-Z0-9]{4}\d{2}\z/)
              expect(described_class).to be_valid_verification_digit(document: cnpj)
            end
          end

          context 'and the formatted option is false' do
            it 'generates a raw CNPJ with a random matrix or subsidiary number', :aggregate_failures do
              cnpj = described_class.generate(company_number: 'ANZZENVM', formatted: false)

              expect(cnpj).to match(/\AANZZENVM[A-Z0-9]{4}\d{2}\z/)
              expect(described_class).to be_valid_verification_digit(document: cnpj)
            end
          end

          context 'and the formatted option is true' do
            it 'generates a formatted CNPJ with a random matrix or subsidiary number', :aggregate_failures do
              cnpj = described_class.generate(company_number: 'ANZZENVM', formatted: true)

              expect(cnpj).to match(%r{\AAN\.ZZE\.NVM/[A-Z0-9]{4}-\d{2}\z})
              expect(described_class).to be_valid_verification_digit(document: cnpj)
            end
          end
        end

        context 'and the matrix or subsidiary number is informed' do
          context 'but it does not have 4 alphanumeric characters' do
            it 'raises ArgumentError' do
              expect { described_class.generate(company_number: 'ANZZENVM', matrix_subsidiary_number: '!OO1') }
                .to raise_error(ArgumentError, 'Matrix or subsidiary number must be a number with 4 digits.')
            end
          end

          context 'and it has 4 alphanumeric characters' do
            context 'and the formatted option is not informed' do
              context 'and the first check-digit sum leaves a remainder of 0' do
                it 'uses 0 as the first check digit' do
                  expect(described_class.generate(company_number: '10000008', matrix_subsidiary_number: '0001'))
                    .to eq('10000008000101')
                end
              end

              context 'and the first check-digit sum leaves a remainder of 1' do
                it 'uses 0 as the first check digit' do
                  expect(described_class.generate(company_number: '10000017', matrix_subsidiary_number: '0001'))
                    .to eq('10000017000100')
                end
              end

              context 'and the first check-digit sum leaves a remainder of 2' do
                it 'uses 9 as the first check digit' do
                  expect(described_class.generate(company_number: '10000001', matrix_subsidiary_number: '0001'))
                    .to eq('10000001000190')
                end
              end

              context 'and the first check-digit sum leaves a remainder above 2' do
                it 'appends the check digits to the company and matrix or subsidiary numbers' do
                  expect(described_class.generate(company_number: 'ANZZENVM', matrix_subsidiary_number: '0001'))
                    .to eq('ANZZENVM000115')
                end
              end
            end

            context 'and the formatted option is false' do
              it 'appends the check digits to the company and matrix or subsidiary numbers' do
                expect(
                  described_class.generate(
                    company_number: 'ANZZENVM',
                    matrix_subsidiary_number: '0001',
                    formatted: false
                  )
                ).to eq('ANZZENVM000115')
              end
            end

            context 'and the formatted option is true' do
              it 'returns the CNPJ with its mask' do
                expect(
                  described_class.generate(
                    company_number: 'ANZZENVM',
                    matrix_subsidiary_number: '0001',
                    formatted: true
                  )
                ).to eq('AN.ZZE.NVM/0001-15')
              end
            end
          end
        end
      end
    end
  end

  describe '.valid_verification_digit?' do
    context 'when the document is not a string' do
      it 'raises ArgumentError' do
        expect { described_class.valid_verification_digit?(document: nil) }
          .to raise_error(ArgumentError, '"nil" must be a String.')
      end
    end

    context 'when the document is raw' do
      context 'but it is empty' do
        it { expect(described_class).not_to be_valid_verification_digit(document: '') }
      end

      context 'but it does not have 14 characters' do
        it { expect(described_class).not_to be_valid_verification_digit(document: '7577740700012') }
      end

      context 'but all its characters are the same' do
        it { expect(described_class).not_to be_valid_verification_digit(document: '11111111111111') }
      end

      context 'and its characters are not all the same' do
        context 'but the check digits do not match' do
          it { expect(described_class).not_to be_valid_verification_digit(document: '75777407000128') }
        end

        context 'and the check digits match' do
          it { expect(described_class).to be_valid_verification_digit(document: 'ANZZENVM000115') }
        end
      end
    end

    context 'when the document is formatted' do
      context 'but it does not have 14 characters' do
        it { expect(described_class).not_to be_valid_verification_digit(document: '57.153.713/00001-02') }
      end

      context 'but all its characters are the same' do
        it { expect(described_class).not_to be_valid_verification_digit(document: '11.111.111/1111-11') }
      end

      context 'and its characters are not all the same' do
        context 'but the check digits do not match' do
          it { expect(described_class).not_to be_valid_verification_digit(document: '57.153.713/0001-01') }
        end

        context 'and the check digits match' do
          it { expect(described_class).to be_valid_verification_digit(document: 'AN.ZZE.NVM/0001-15') }
        end
      end
    end
  end
end
