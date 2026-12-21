# frozen_string_literal: true

RSpec.describe BraDocuments::NumberPart do
  describe '.new' do
    context 'when the kind is unknown' do
      it 'raises ArgumentError' do
        expect { described_class.new(description: 'Person', size: 9, kind: :rg) }
          .to raise_error(ArgumentError, 'Kind "rg" is not known. Known kinds: cpf, cnpj.')
      end
    end

    context 'when the kind is known' do
      it 'builds the number part' do
        expect(described_class.new(description: 'Person', size: 9, kind: :cpf)).to be_a(described_class)
      end
    end
  end

  describe '#resolve' do
    context 'when the kind is CPF' do
      subject(:person_number) { described_class.new(description: 'Person', size: 9, kind: :cpf) }

      context 'and the value is not informed' do
        it 'returns 9 random digits' do
          expect(person_number.resolve(nil).join).to match(/\A\d{9}\z/)
        end
      end

      context 'and the value is informed' do
        context 'but it is not a String' do
          it 'raises ArgumentError' do
            expect { person_number.resolve(111_444_777) }
              .to raise_error(ArgumentError, 'Person number must be a String.')
          end
        end

        context 'and it is a String' do
          context 'and it is empty' do
            it 'returns 9 random digits' do
              expect(person_number.resolve('').join).to match(/\A\d{9}\z/)
            end
          end

          context 'and it is not empty' do
            context 'but it has a character that is neither a digit nor a separator' do
              it 'raises ArgumentError' do
                expect { person_number.resolve('111a444b777') }
                  .to raise_error(ArgumentError, 'Person number must be a number with 9 digits.')
              end
            end

            context 'and it has only digits and separators' do
              context 'but it has no digit' do
                context 'and it has only spaces' do
                  it 'raises ArgumentError' do
                    expect { person_number.resolve('   ') }
                      .to raise_error(ArgumentError, 'Person number must be a number with 9 digits.')
                  end
                end

                context 'and it has only mask characters' do
                  it 'raises ArgumentError' do
                    expect { person_number.resolve('...') }
                      .to raise_error(ArgumentError, 'Person number must be a number with 9 digits.')
                  end
                end
              end

              context 'and it has digits' do
                context 'but they are fewer than 9' do
                  it 'raises ArgumentError' do
                    expect { person_number.resolve('11144477') }
                      .to raise_error(ArgumentError, 'Person number must be a number with 9 digits.')
                  end
                end

                context 'but they are more than 9' do
                  it 'raises ArgumentError' do
                    expect { person_number.resolve('1114447770') }
                      .to raise_error(ArgumentError, 'Person number must be a number with 9 digits.')
                  end
                end

                context 'and they are exactly 9' do
                  context 'and they are among mask characters' do
                    it 'returns the digits' do
                      expect(person_number.resolve('111.444.777')).to eq('111444777'.chars)
                    end
                  end

                  context 'and they are among spaces' do
                    it 'returns the digits' do
                      expect(person_number.resolve(' 111 444 777 ')).to eq('111444777'.chars)
                    end
                  end

                  context 'and they are the only characters' do
                    it 'returns the digits' do
                      expect(person_number.resolve('111444777')).to eq('111444777'.chars)
                    end
                  end
                end
              end
            end
          end
        end
      end
    end

    context 'when the kind is CNPJ' do
      subject(:company_number) { described_class.new(description: 'Company', size: 8, kind: :cnpj) }

      context 'and the value is not informed' do
        it 'returns 8 random uppercase letters or digits' do
          expect(company_number.resolve(nil).join).to match(/\A[A-Z0-9]{8}\z/)
        end
      end

      context 'and the value is informed' do
        context 'but it is not a String' do
          it 'raises ArgumentError' do
            expect { company_number.resolve(53_855_973) }
              .to raise_error(ArgumentError, 'Company number must be a String.')
          end
        end

        context 'and it is a String' do
          context 'and it is empty' do
            it 'returns 8 random uppercase letters or digits' do
              expect(company_number.resolve('').join).to match(/\A[A-Z0-9]{8}\z/)
            end
          end

          context 'and it is not empty' do
            context 'but it has a character that is neither a letter, a digit nor a separator' do
              context 'and it is a symbol' do
                it 'raises ArgumentError' do
                  expect { company_number.resolve('ANZZ!ENVM') }
                    .to raise_error(ArgumentError, 'Company number must have 8 letters or digits.')
                end
              end

              context 'and it is a non-ASCII letter' do
                it 'raises ArgumentError' do
                  expect { company_number.resolve('ANZZÉENVM') }
                    .to raise_error(ArgumentError, 'Company number must have 8 letters or digits.')
                end
              end
            end

            context 'and it has only letters, digits and separators' do
              context 'but it has no letter or digit' do
                context 'and it has only spaces' do
                  it 'raises ArgumentError' do
                    expect { company_number.resolve('   ') }
                      .to raise_error(ArgumentError, 'Company number must have 8 letters or digits.')
                  end
                end

                context 'and it has only mask characters' do
                  it 'raises ArgumentError' do
                    expect { company_number.resolve('../-') }
                      .to raise_error(ArgumentError, 'Company number must have 8 letters or digits.')
                  end
                end
              end

              context 'and it has letters or digits' do
                context 'but they are fewer than 8' do
                  it 'raises ArgumentError' do
                    expect { company_number.resolve('ANZZENV') }
                      .to raise_error(ArgumentError, 'Company number must have 8 letters or digits.')
                  end
                end

                context 'but they are more than 8' do
                  it 'raises ArgumentError' do
                    expect { company_number.resolve('ANZZENVM0') }
                      .to raise_error(ArgumentError, 'Company number must have 8 letters or digits.')
                  end
                end

                context 'and they are exactly 8' do
                  context 'and they are among mask characters' do
                    it 'returns the letters and digits' do
                      expect(company_number.resolve('AN.ZZE.NVM')).to eq('ANZZENVM'.chars)
                    end
                  end

                  context 'and they are among spaces' do
                    it 'returns the letters and digits' do
                      expect(company_number.resolve(' AN ZZE NVM ')).to eq('ANZZENVM'.chars)
                    end
                  end

                  context 'and they have only uppercase letters' do
                    it 'returns the letters and digits' do
                      expect(company_number.resolve('ANZZENVM')).to eq('ANZZENVM'.chars)
                    end
                  end

                  context 'and they have lowercase letters' do
                    it 'returns the letters upcased' do
                      expect(company_number.resolve('anzzenvm')).to eq('ANZZENVM'.chars)
                    end
                  end
                end
              end
            end
          end
        end
      end
    end
  end
end
