# frozen_string_literal: true

RSpec.describe BraDocuments::Formatter do
  describe '.format' do
    context 'when the number is not a String' do
      it 'raises ArgumentError' do
        expect { described_class.format(nil, as: :cpf) }.to raise_error(ArgumentError, '"nil" must be a String.')
      end
    end

    context 'when the number is a String' do
      context 'but the format is unknown' do
        it 'raises ArgumentError' do
          expect { described_class.format('12345678909', as: :rg) }
            .to raise_error(ArgumentError, 'Format "rg" is not known. Known formats: cpf, cnpj.')
        end
      end

      context 'and the format is CPF' do
        context 'but the number is empty' do
          it 'raises ArgumentError' do
            expect { described_class.format('', as: :cpf) }.to raise_error(ArgumentError, '"" is not a raw CPF.')
          end
        end

        context 'and the number is not empty' do
          context 'but it has characters other than digits' do
            context 'and they are the CPF mask characters' do
              it 'raises ArgumentError' do
                expect { described_class.format('123.456.789-09', as: :cpf) }
                  .to raise_error(ArgumentError, '"123.456.789-09" is not a raw CPF.')
              end
            end

            context 'and one of them is a letter' do
              it 'raises ArgumentError' do
                expect { described_class.format('1234567890a', as: :cpf) }
                  .to raise_error(ArgumentError, '"1234567890a" is not a raw CPF.')
              end
            end

            context 'and it ends with a line break' do
              it 'raises ArgumentError' do
                expect { described_class.format("12345678909\n", as: :cpf) }
                  .to raise_error(ArgumentError, '"12345678909\n" is not a raw CPF.')
              end
            end
          end

          context 'and it has only digits' do
            context 'but they are fewer than 11' do
              it 'raises ArgumentError' do
                expect { described_class.format('1234567890', as: :cpf) }
                  .to raise_error(ArgumentError, '"1234567890" is not a raw CPF.')
              end
            end

            context 'but they are more than 11' do
              it 'raises ArgumentError' do
                expect { described_class.format('123456789012', as: :cpf) }
                  .to raise_error(ArgumentError, '"123456789012" is not a raw CPF.')
              end
            end

            context 'and they are exactly 11' do
              it 'applies the CPF mask' do
                expect(described_class.format('12345678909', as: :cpf)).to eq('123.456.789-09')
              end
            end
          end
        end
      end

      context 'and the format is CNPJ' do
        context 'but the number is empty' do
          it 'raises ArgumentError' do
            expect { described_class.format('', as: :cnpj) }.to raise_error(ArgumentError, '"" is not a raw CNPJ.')
          end
        end

        context 'and the number is not empty' do
          context 'but it has characters other than ASCII letters and digits' do
            context 'and they are the CNPJ mask characters' do
              it 'raises ArgumentError' do
                expect { described_class.format('53.855.973/8794-56', as: :cnpj) }
                  .to raise_error(ArgumentError, '"53.855.973/8794-56" is not a raw CNPJ.')
              end
            end

            context 'and one of them is an accented letter' do
              it 'raises ArgumentError' do
                expect { described_class.format('É2345678901234', as: :cnpj) }
                  .to raise_error(ArgumentError, '"É2345678901234" is not a raw CNPJ.')
              end
            end

            context 'and it ends with a line break' do
              it 'raises ArgumentError' do
                expect { described_class.format("53855973879456\n", as: :cnpj) }
                  .to raise_error(ArgumentError, '"53855973879456\n" is not a raw CNPJ.')
              end
            end

            # Today the case-insensitive CNPJ pattern accepts the Kelvin sign (U+212A) and the long s (U+017F),
            # upcasing them to an ASCII K and S. Kept pending until the pattern is made ASCII-only.
            context 'and one of them is a Unicode letter that case-folds to ASCII' do
              it 'raises ArgumentError'
            end
          end

          context 'and it has only ASCII letters and digits' do
            context 'but they are fewer than 14' do
              it 'raises ArgumentError' do
                expect { described_class.format('1234567800019', as: :cnpj) }
                  .to raise_error(ArgumentError, '"1234567800019" is not a raw CNPJ.')
              end
            end

            context 'but they are more than 14' do
              it 'raises ArgumentError' do
                expect { described_class.format('538559738794567', as: :cnpj) }
                  .to raise_error(ArgumentError, '"538559738794567" is not a raw CNPJ.')
              end
            end

            context 'and they are exactly 14' do
              context 'but the last two have a letter' do
                it 'raises ArgumentError' do
                  expect { described_class.format('538559738794A6', as: :cnpj) }
                    .to raise_error(ArgumentError, '"538559738794A6" is not a raw CNPJ.')
                end
              end

              context 'and the last two are digits' do
                context 'and the first 12 are all digits' do
                  it 'applies the CNPJ mask' do
                    expect(described_class.format('53855973879456', as: :cnpj)).to eq('53.855.973/8794-56')
                  end
                end

                context 'and the first 12 have uppercase letters' do
                  it 'applies the CNPJ mask' do
                    expect(described_class.format('AB12CD3400A179', as: :cnpj)).to eq('AB.12C.D34/00A1-79')
                  end
                end

                context 'and the first 12 have lowercase letters' do
                  it 'applies the CNPJ mask upcasing the letters' do
                    expect(described_class.format('ab12cd3400a179', as: :cnpj)).to eq('AB.12C.D34/00A1-79')
                  end
                end
              end
            end
          end
        end
      end
    end
  end

  describe '.raw' do
    context 'when the number is not a String' do
      it 'raises ArgumentError' do
        expect { described_class.raw(nil) }.to raise_error(ArgumentError, '"nil" must be a String.')
      end
    end

    context 'when the number is a String' do
      context 'but the kind is unknown' do
        it 'raises ArgumentError' do
          expect { described_class.raw('123.456.789-09', kind: :rg) }
            .to raise_error(ArgumentError, 'Kind "rg" is not known. Known kinds: cpf, cnpj.')
        end
      end

      context 'and the kind is not informed' do
        context 'but the number is empty' do
          it 'returns an empty string' do
            expect(described_class.raw('')).to eq('')
          end
        end

        context 'and the number is not empty' do
          context 'and it has only digits' do
            it 'returns the number unchanged' do
              expect(described_class.raw('12345678909')).to eq('12345678909')
            end
          end

          context 'and it has the mask characters' do
            it 'removes the mask characters' do
              expect(described_class.raw('123.456.789-09')).to eq('12345678909')
            end
          end

          context 'and it has letters' do
            it 'removes the letters' do
              expect(described_class.raw('123A456b78909')).to eq('12345678909')
            end
          end

          # Today [[:digit:]] also keeps non-ASCII digits such as the Arabic-Indic three (U+0663).
          # Kept pending until the pattern is made ASCII-only.
          context 'and it has a non-ASCII digit' do
            it 'removes the non-ASCII digit'
          end
        end
      end

      context 'and the kind is CPF' do
        context 'but the number is empty' do
          it 'returns an empty string' do
            expect(described_class.raw('', kind: :cpf)).to eq('')
          end
        end

        context 'and the number is not empty' do
          context 'and it has only digits' do
            it 'returns the number unchanged' do
              expect(described_class.raw('12345678909', kind: :cpf)).to eq('12345678909')
            end
          end

          context 'and it has the mask characters' do
            it 'removes the mask characters' do
              expect(described_class.raw('123.456.789-09', kind: :cpf)).to eq('12345678909')
            end
          end

          context 'and it has letters' do
            it 'removes the letters' do
              expect(described_class.raw('123A456b78909', kind: :cpf)).to eq('12345678909')
            end
          end

          # Today [[:digit:]] also keeps non-ASCII digits such as the Arabic-Indic three (U+0663).
          # Kept pending until the pattern is made ASCII-only.
          context 'and it has a non-ASCII digit' do
            it 'removes the non-ASCII digit'
          end
        end
      end

      context 'and the kind is CNPJ' do
        context 'but the number is empty' do
          it 'returns an empty string' do
            expect(described_class.raw('', kind: :cnpj)).to eq('')
          end
        end

        context 'and the number is not empty' do
          context 'and it has only digits' do
            it 'returns the number unchanged' do
              expect(described_class.raw('53855973879456', kind: :cnpj)).to eq('53855973879456')
            end
          end

          context 'and it has the mask characters' do
            it 'removes the mask characters' do
              expect(described_class.raw('53.855.973/8794-56', kind: :cnpj)).to eq('53855973879456')
            end
          end

          context 'and it has uppercase letters' do
            it 'keeps the letters' do
              expect(described_class.raw('AB12CD3400A179', kind: :cnpj)).to eq('AB12CD3400A179')
            end
          end

          context 'and it has lowercase letters' do
            it 'keeps the letters lowercase' do
              expect(described_class.raw('ab12cd3400a179', kind: :cnpj)).to eq('ab12cd3400a179')
            end
          end

          # Today [[:alnum:]] also keeps non-ASCII letters such as É and the Kelvin sign (U+212A).
          # Kept pending until the pattern is made ASCII-only.
          context 'and it has a non-ASCII letter' do
            it 'removes the non-ASCII letter'
          end
        end
      end
    end
  end
end
