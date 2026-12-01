# frozen_string_literal: true

RSpec.describe RSpec::Matchers do
  describe '#a_formatted_cnpj' do
    context 'when the value is not a formatted CNPJ' do
      subject(:value) { 'B4.710.049\4091-45' }

      it 'does not match' do
        expect(value).not_to a_formatted_cnpj
      end

      it 'explains the expected format' do
        matcher = a_formatted_cnpj
        matcher.matches?(value)

        expect(matcher.failure_message).to eq(
          "Was expected `#{value.inspect}` to be a Brazilian CNPJ document number but it isn't.\n" \
          "A CNPJ has the following format AA.AAA.AAA/AAAA-99 where X are numbers from 0 to 9.\n"
        )
      end
    end

    context 'when the value is a formatted CNPJ' do
      subject(:value) { 'B4.710.049/4091-45' }

      it 'matches' do
        expect(value).to a_formatted_cnpj
      end
    end
  end

  describe '#be_a_formatted_cnpj' do
    context 'when the value is not a formatted CNPJ' do
      subject(:value) { 'Á4.710.049\4091-45' }

      it 'does not match' do
        expect(value).not_to be_a_formatted_cnpj
      end

      it 'explains the expected format' do
        matcher = be_a_formatted_cnpj
        matcher.matches?(value)

        expect(matcher.failure_message).to eq(
          "Was expected `#{value.inspect}` to be a Brazilian CNPJ document number but it isn't.\n" \
          "A CNPJ has the following format AA.AAA.AAA/AAAA-99 where X are numbers from 0 to 9.\n"
        )
      end
    end

    context 'when the value is a formatted CNPJ' do
      subject(:value) { 'B4.710.049/4091-45' }

      it 'matches' do
        expect(value).to be_a_formatted_cnpj
      end
    end
  end

  describe '#a_raw_cnpj' do
    context 'when the value is not a raw CNPJ' do
      subject(:value) { 'A16596251168889' }

      it 'does not match' do
        expect(value).not_to a_raw_cnpj
      end

      it 'explains the expected format' do
        matcher = a_raw_cnpj
        matcher.matches?(value)

        expect(matcher.failure_message).to eq(
          "Was expected `#{value.inspect}` to be a raw Brazilian cnpj document number but it isn't.\n" \
          "A raw CNPJ has the following format AAAAAAAAAAAAAA where X are numbers from 0 to 9.\n"
        )
      end
    end

    context 'when the value is a raw CNPJ' do
      subject(:value) { 'B1659625116888' }

      it 'matches' do
        expect(value).to a_raw_cnpj
      end
    end
  end

  describe '#be_a_raw_cnpj' do
    context 'when the value is not a raw CNPJ' do
      subject(:value) { 'A16596251168889' }

      it 'does not match' do
        expect(value).not_to be_a_raw_cnpj
      end

      it 'explains the expected format' do
        matcher = be_a_raw_cnpj
        matcher.matches?(value)

        expect(matcher.failure_message).to eq(
          "Was expected `#{value.inspect}` to be a raw Brazilian cnpj document number but it isn't.\n" \
          "A raw CNPJ has the following format AAAAAAAAAAAAAA where X are numbers from 0 to 9.\n"
        )
      end
    end

    context 'when the value is a raw CNPJ' do
      subject(:value) { 'B1659625116888' }

      it 'matches' do
        expect(value).to be_a_raw_cnpj
      end
    end
  end
end
