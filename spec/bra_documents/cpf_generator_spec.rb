# frozen_string_literal: true

RSpec.describe BraDocuments::CPFGenerator do
  describe '.generate' do
    context 'when the person number is not informed' do
      context 'and the formatted option is not informed' do
        it 'generates a random raw CPF with valid check digits', :aggregate_failures do
          cpf = described_class.generate

          expect(cpf).to be_a_raw_cpf
          expect(described_class).to be_valid_verification_digit(document: cpf)
        end
      end

      context 'and the formatted option is false' do
        it 'generates a random raw CPF with valid check digits', :aggregate_failures do
          cpf = described_class.generate(formatted: false)

          expect(cpf).to be_a_raw_cpf
          expect(described_class).to be_valid_verification_digit(document: cpf)
        end
      end

      context 'and the formatted option is true' do
        it 'generates a random formatted CPF with valid check digits', :aggregate_failures do
          cpf = described_class.generate(formatted: true)

          expect(cpf).to be_a_formatted_cpf
          expect(described_class).to be_valid_verification_digit(document: cpf)
        end
      end
    end

    context 'when the person number is informed' do
      context 'but it is empty' do
        it 'generates a random raw CPF with valid check digits', :aggregate_failures do
          cpf = described_class.generate(person_number: '')

          expect(cpf).to be_a_raw_cpf
          expect(described_class).to be_valid_verification_digit(document: cpf)
        end
      end

      context 'but it has no digits' do
        it 'generates a random raw CPF with valid check digits', :aggregate_failures do
          cpf = described_class.generate(person_number: 'abc')

          expect(cpf).to be_a_raw_cpf
          expect(described_class).to be_valid_verification_digit(document: cpf)
        end
      end

      context 'but it does not have 9 digits' do
        it 'raises ArgumentError' do
          expect { described_class.generate(person_number: 'O12345678') }
            .to raise_error(ArgumentError, 'Person number must be a number with 9 digits.')
        end
      end

      context 'and it has 9 digits among mask characters' do
        it 'appends the check digits to the digits' do
          expect(described_class.generate(person_number: '111.444.777')).to eq('11144477735')
        end
      end

      context 'and it has 9 digits' do
        context 'and the formatted option is not informed' do
          context 'and the first check-digit sum leaves a remainder of 0' do
            it 'uses 0 as the first check digit' do
              expect(described_class.generate(person_number: '100000006')).to eq('10000000604')
            end
          end

          context 'and the first check-digit sum leaves a remainder of 1' do
            it 'uses 0 as the first check digit' do
              expect(described_class.generate(person_number: '100000001')).to eq('10000000108')
            end
          end

          context 'and the first check-digit sum leaves a remainder of 2' do
            it 'uses 9 as the first check digit' do
              expect(described_class.generate(person_number: '100000007')).to eq('10000000795')
            end
          end

          context 'and the first check-digit sum leaves a remainder above 2' do
            it 'appends the check digits to the person number' do
              expect(described_class.generate(person_number: '111444777')).to eq('11144477735')
            end
          end
        end

        context 'and the formatted option is false' do
          it 'appends the check digits to the person number' do
            expect(described_class.generate(person_number: '111444777', formatted: false)).to eq('11144477735')
          end
        end

        context 'and the formatted option is true' do
          it 'returns the CPF with its mask' do
            expect(described_class.generate(person_number: '111444777', formatted: true)).to eq('111.444.777-35')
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

      context 'but it does not have 11 digits' do
        it { expect(described_class).not_to be_valid_verification_digit(document: '1234567008') }
      end

      context 'but all its digits are the same' do
        it { expect(described_class).not_to be_valid_verification_digit(document: '11111111111') }
      end

      context 'and its digits are not all the same' do
        context 'but the check digits do not match' do
          it { expect(described_class).not_to be_valid_verification_digit(document: '12345670089') }
        end

        context 'and the check digits match' do
          it { expect(described_class).to be_valid_verification_digit(document: '12345670088') }
        end
      end
    end

    context 'when the document is formatted' do
      context 'but it does not have 11 digits' do
        it { expect(described_class).not_to be_valid_verification_digit(document: '123.456.700-980') }
      end

      context 'but all its digits are the same' do
        it { expect(described_class).not_to be_valid_verification_digit(document: '111.111.111-11') }
      end

      context 'and its digits are not all the same' do
        context 'but the check digits do not match' do
          it { expect(described_class).not_to be_valid_verification_digit(document: '123.456.700-89') }
        end

        context 'and the check digits match' do
          it { expect(described_class).to be_valid_verification_digit(document: '123.456.700-88') }
        end
      end
    end
  end
end
