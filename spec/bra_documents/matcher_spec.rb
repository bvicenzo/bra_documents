# frozen_string_literal: true

RSpec.describe BraDocuments::Matcher do
  describe '.match?' do
    context 'when the number is not a string' do
      it 'raises ArgumentError' do
        expect { described_class.match?(nil, kind: :rg, mode: :raw) }
          .to raise_error(ArgumentError, '"nil" must be a String.')
      end
    end

    context 'when the number is a string' do
      context 'but the kind is unknown' do
        it 'raises ArgumentError' do
          expect { described_class.match?('123456789011', kind: :rg, mode: :raw) }
            .to raise_error(ArgumentError, 'Unknown document kind ":rg". Known documents: cpf, cnpj.')
        end
      end

      context 'and the kind is known' do
        context 'but the mode is unknown' do
          it 'raises ArgumentError' do
            expect { described_class.match?('123456789011', kind: :cpf, mode: :classic) }
              .to raise_error(
                ArgumentError,
                'Unknown document format mode ":classic". Known modes: raw, formatted, any.'
              )
          end
        end

        context 'and the mode is known' do
          context 'and the kind is CPF' do
            context 'and the mode is raw' do
              context 'but the number is formatted' do
                it 'does not match' do
                  expect(described_class.match?('123.456.700-88', kind: :cpf, mode: :raw)).to be(false)
                end
              end

              context 'but all its digits are the same' do
                it 'does not match' do
                  expect(described_class.match?('11111111111', kind: :cpf, mode: :raw)).to be(false)
                end
              end

              context 'and the number is a raw CPF' do
                it 'matches' do
                  expect(described_class.match?('12345670088', kind: :cpf, mode: :raw)).to be(true)
                end
              end
            end

            context 'and the mode is formatted' do
              context 'but the number is raw' do
                it 'does not match' do
                  expect(described_class.match?('12345670088', kind: :cpf, mode: :formatted)).to be(false)
                end
              end

              context 'but all its digits are the same' do
                it 'does not match' do
                  expect(described_class.match?('111.111.111-11', kind: :cpf, mode: :formatted)).to be(false)
                end
              end

              context 'and the number is a formatted CPF' do
                it 'matches' do
                  expect(described_class.match?('123.456.700-88', kind: :cpf, mode: :formatted)).to be(true)
                end
              end
            end

            context 'and the mode is any' do
              context 'but the number is a malformed raw CPF' do
                it 'does not match' do
                  expect(described_class.match?('123456700889', kind: :cpf, mode: :any)).to be(false)
                end
              end

              context 'but the number is a malformed formatted CPF' do
                it 'does not match' do
                  expect(described_class.match?('123.456.700-889', kind: :cpf, mode: :any)).to be(false)
                end
              end

              context 'but the number is a raw CPF with all its digits the same' do
                it 'does not match' do
                  expect(described_class.match?('11111111111', kind: :cpf, mode: :any)).to be(false)
                end
              end

              context 'but the number is a formatted CPF with all its digits the same' do
                it 'does not match' do
                  expect(described_class.match?('111.111.111-11', kind: :cpf, mode: :any)).to be(false)
                end
              end

              context 'and the number is a raw CPF' do
                it 'matches' do
                  expect(described_class.match?('12345670088', kind: :cpf, mode: :any)).to be(true)
                end
              end

              context 'and the number is a formatted CPF' do
                it 'matches' do
                  expect(described_class.match?('123.456.700-88', kind: :cpf, mode: :any)).to be(true)
                end
              end
            end
          end

          context 'and the kind is CNPJ' do
            context 'and the mode is raw' do
              context 'but the number is formatted' do
                it 'does not match' do
                  expect(described_class.match?('38.917.454/0001-02', kind: :cnpj, mode: :raw)).to be(false)
                end
              end

              context 'but all its characters are the same' do
                it 'does not match' do
                  expect(described_class.match?('11111111111111', kind: :cnpj, mode: :raw)).to be(false)
                end
              end

              context 'but all its characters are the same letter in mixed case' do
                it 'does not match' do
                  expect(described_class.match?('aAAAAAAAAAAA00', kind: :cnpj, mode: :raw)).to be(false)
                end
              end

              context 'but its check digits have a letter' do
                it 'does not match' do
                  expect(described_class.match?('2808240500013B', kind: :cnpj, mode: :raw)).to be(false)
                end
              end

              context 'but it has an accented letter' do
                it 'does not match' do
                  expect(described_class.match?('Á8082405000135', kind: :cnpj, mode: :raw)).to be(false)
                end
              end

              context 'but it has a Unicode letter that case-folds to ASCII' do
                it 'does not match' do
                  expect(described_class.match?("\u212A808c405000135", kind: :cnpj, mode: :raw)).to be(false)
                end
              end

              context 'and the number is a raw CNPJ' do
                context 'and it has only digits' do
                  it 'matches' do
                    expect(described_class.match?('28082405000135', kind: :cnpj, mode: :raw)).to be(true)
                  end
                end

                context 'and it has letters' do
                  it 'matches' do
                    expect(described_class.match?('B808c405000135', kind: :cnpj, mode: :raw)).to be(true)
                  end
                end
              end
            end

            context 'and the mode is formatted' do
              context 'but the number is raw' do
                it 'does not match' do
                  expect(described_class.match?('69749148000120', kind: :cnpj, mode: :formatted)).to be(false)
                end
              end

              context 'but all its characters are the same' do
                it 'does not match' do
                  expect(described_class.match?('11.111.111/1111-11', kind: :cnpj, mode: :formatted)).to be(false)
                end
              end

              context 'but all its characters are the same letter in mixed case' do
                it 'does not match' do
                  expect(described_class.match?('aA.AAA.AAA/AAAA-00', kind: :cnpj, mode: :formatted)).to be(false)
                end
              end

              context 'but its check digits have a letter' do
                it 'does not match' do
                  expect(described_class.match?('60.823.604/0001-6B', kind: :cnpj, mode: :formatted)).to be(false)
                end
              end

              context 'but it has an accented letter' do
                it 'does not match' do
                  expect(described_class.match?('Á0.823.604/0001-60', kind: :cnpj, mode: :formatted)).to be(false)
                end
              end

              context 'but it has a Unicode letter that case-folds to ASCII' do
                it 'does not match' do
                  expect(described_class.match?("\u212A0.823.c04/0001-60", kind: :cnpj, mode: :formatted)).to be(false)
                end
              end

              context 'and the number is a formatted CNPJ' do
                context 'and it has only digits' do
                  it 'matches' do
                    expect(described_class.match?('60.823.604/0001-60', kind: :cnpj, mode: :formatted)).to be(true)
                  end
                end

                context 'and it has letters' do
                  it 'matches' do
                    expect(described_class.match?('B0.823.c04/0001-60', kind: :cnpj, mode: :formatted)).to be(true)
                  end
                end
              end
            end

            context 'and the mode is any' do
              context 'but the number is a malformed raw CNPJ' do
                it 'does not match' do
                  expect(described_class.match?('268648940001512', kind: :cnpj, mode: :any)).to be(false)
                end
              end

              context 'but the number is a malformed formatted CNPJ' do
                it 'does not match' do
                  expect(described_class.match?('98.940.209/0001-301', kind: :cnpj, mode: :any)).to be(false)
                end
              end

              context 'but the number is a raw CNPJ with all its characters the same' do
                it 'does not match' do
                  expect(described_class.match?('11111111111111', kind: :cnpj, mode: :any)).to be(false)
                end
              end

              context 'but the number is a formatted CNPJ with all its characters the same' do
                it 'does not match' do
                  expect(described_class.match?('11.111.111/1111-11', kind: :cnpj, mode: :any)).to be(false)
                end
              end

              context 'but the number is a raw CNPJ with all its characters the same letter in mixed case' do
                it 'does not match' do
                  expect(described_class.match?('aAAAAAAAAAAA00', kind: :cnpj, mode: :any)).to be(false)
                end
              end

              context 'but the number is a formatted CNPJ with all its characters the same letter in mixed case' do
                it 'does not match' do
                  expect(described_class.match?('aA.AAA.AAA/AAAA-00', kind: :cnpj, mode: :any)).to be(false)
                end
              end

              context 'but the number is a raw CNPJ with a Unicode letter that case-folds to ASCII' do
                it 'does not match' do
                  expect(described_class.match?("\u212A6864894000151", kind: :cnpj, mode: :any)).to be(false)
                end
              end

              context 'but the number is a formatted CNPJ with a Unicode letter that case-folds to ASCII' do
                it 'does not match' do
                  expect(described_class.match?("\u212A8.940.209/0001-30", kind: :cnpj, mode: :any)).to be(false)
                end
              end

              context 'and the number is a raw CNPJ' do
                it 'matches' do
                  expect(described_class.match?('26864894000151', kind: :cnpj, mode: :any)).to be(true)
                end
              end

              context 'and the number is a formatted CNPJ' do
                it 'matches' do
                  expect(described_class.match?('98.940.209/0001-30', kind: :cnpj, mode: :any)).to be(true)
                end
              end
            end
          end
        end
      end
    end
  end
end
