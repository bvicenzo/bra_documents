# frozen_string_literal: true

RSpec.describe BraDocuments::Formatter do
  describe '.format' do
    context 'when the number is not a string' do
      it 'raises ArgumentError' do
        expect { described_class.format(nil, as: :rg) }.to raise_error(ArgumentError, '"nil" must be a String.')
      end
    end

    context 'when the number is a string' do
      context 'but the format is unknown' do
        it 'raises ArgumentError' do
          expect { described_class.format('123456789011', as: :rg) }
            .to raise_error(ArgumentError, 'Format "rg" is not know. Known formats: cpf, cnpj.')
        end
      end

      context 'and the format is CPF' do
        context 'but the number does not have 11 digits' do
          it 'raises NoMethodError' do
            expect { described_class.format('12345678901a', as: :cpf) }.to raise_error(NoMethodError)
          end
        end

        context 'and the number has 11 digits' do
          it 'applies the CPF mask' do
            expect(described_class.format('12345678911', as: :cpf)).to eq('123.456.789-11')
          end
        end
      end

      context 'and the format is CNPJ' do
        context 'but the number does not have 12 alphanumeric characters followed by 2 digits' do
          it 'raises NoMethodError' do
            expect { described_class.format('1234567890123a', as: :cnpj) }.to raise_error(NoMethodError)
          end
        end

        context 'and the number has 12 alphanumeric characters followed by 2 digits' do
          context 'and they are all digits' do
            it 'applies the CNPJ mask' do
              expect(described_class.format('53855973879456', as: :cnpj)).to eq('53.855.973/8794-56')
            end
          end

          context 'and they have lowercase letters' do
            it 'applies the CNPJ mask upcasing the letters' do
              expect(described_class.format('b2345A78901234', as: :cnpj)).to eq('B2.345.A78/9012-34')
            end
          end
        end
      end
    end
  end

  describe '.raw' do
    context 'when the number is not a string' do
      it 'raises ArgumentError' do
        expect { described_class.raw(nil) }.to raise_error(ArgumentError, '"nil" must be a String.')
      end
    end

    context 'when the number is a string' do
      context 'but the kind is unknown' do
        it 'raises TypeError' do
          expect { described_class.raw('123.456.077-88', kind: :rg) }.to raise_error(TypeError)
        end
      end

      context 'and the kind is not informed' do
        context 'and the number has only digits and mask characters' do
          it 'keeps only the digits' do
            expect(described_class.raw('123.456.077-88')).to eq('12345607788')
          end
        end

        context 'and the number has letters' do
          it 'keeps only the digits' do
            expect(described_class.raw('AN.ZZE.NVM/0001-15')).to eq('000115')
          end
        end
      end

      context 'and the kind is CPF' do
        context 'and the number has only digits and mask characters' do
          it 'keeps only the digits' do
            expect(described_class.raw('123.456.077-88', kind: :cpf)).to eq('12345607788')
          end
        end

        context 'and the number has letters' do
          it 'keeps only the digits' do
            expect(described_class.raw('AN.ZZE.NVM/0001-15', kind: :cpf)).to eq('000115')
          end
        end
      end

      context 'and the kind is CNPJ' do
        context 'and the number has only digits and mask characters' do
          it 'keeps only the alphanumeric characters' do
            expect(described_class.raw('123.456.077-88', kind: :cnpj)).to eq('12345607788')
          end
        end

        context 'and the number has letters' do
          it 'keeps only the alphanumeric characters' do
            expect(described_class.raw('AN.ZZE.NVM/0001-15', kind: :cnpj)).to eq('ANZZENVM000115')
          end
        end
      end
    end
  end
end
