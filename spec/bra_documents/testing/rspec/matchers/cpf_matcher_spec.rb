# frozen_string_literal: true

RSpec.describe RSpec::Matchers do
  describe '#a_formatted_cpf' do
    context 'when the value is not a formatted CPF' do
      subject(:value) { '123.4566.987-12' }

      it 'does not match' do
        expect(value).not_to a_formatted_cpf
      end

      it 'explains the expected format' do
        matcher = a_formatted_cpf
        matcher.matches?(value)

        expect(matcher.failure_message).to eq(
          "Was expected `#{value.inspect}` to be a Brazilian CPF document number but it isn't.\n" \
          "A CPF has the following format 999.999.999-99 where X are numbers from 0 to 9.\n"
        )
      end
    end

    context 'when the value is a formatted CPF' do
      subject(:value) { '123.456.987-12' }

      it 'matches' do
        expect(value).to a_formatted_cpf
      end
    end
  end

  describe '#be_a_formatted_cpf' do
    context 'when the value is not a formatted CPF' do
      subject(:value) { '123.4566.987-12' }

      it 'does not match' do
        expect(value).not_to be_a_formatted_cpf
      end

      it 'explains the expected format' do
        matcher = be_a_formatted_cpf
        matcher.matches?(value)

        expect(matcher.failure_message).to eq(
          "Was expected `#{value.inspect}` to be a Brazilian CPF document number but it isn't.\n" \
          "A CPF has the following format 999.999.999-99 where X are numbers from 0 to 9.\n"
        )
      end
    end

    context 'when the value is a formatted CPF' do
      subject(:value) { '123.456.987-12' }

      it 'matches' do
        expect(value).to be_a_formatted_cpf
      end
    end
  end

  describe '#a_raw_cpf' do
    context 'when the value is not a raw CPF' do
      subject(:value) { '123456698712' }

      it 'does not match' do
        expect(value).not_to a_raw_cpf
      end

      it 'explains the expected format' do
        matcher = a_raw_cpf
        matcher.matches?(value)

        expect(matcher.failure_message).to eq(
          "Was expected `#{value.inspect}` to be a raw Brazilian CPF document number but it isn't.\n" \
          "A raw CPF has the following format XXXXXXXXXXX where X are numbers from 0 to 9.\n"
        )
      end
    end

    context 'when the value is a raw CPF' do
      subject(:value) { '12345698712' }

      it 'matches' do
        expect(value).to a_raw_cpf
      end
    end
  end

  describe '#be_a_raw_cpf' do
    context 'when the value is not a raw CPF' do
      subject(:value) { '123456698712' }

      it 'does not match' do
        expect(value).not_to be_a_raw_cpf
      end

      it 'explains the expected format' do
        matcher = be_a_raw_cpf
        matcher.matches?(value)

        expect(matcher.failure_message).to eq(
          "Was expected `#{value.inspect}` to be a raw Brazilian CPF document number but it isn't.\n" \
          "A raw CPF has the following format XXXXXXXXXXX where X are numbers from 0 to 9.\n"
        )
      end
    end

    context 'when the value is a raw CPF' do
      subject(:value) { '12345698712' }

      it 'matches' do
        expect(value).to be_a_raw_cpf
      end
    end
  end
end
