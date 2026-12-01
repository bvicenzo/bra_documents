# frozen_string_literal: true

RSpec.describe BraDocuments do
  describe '::VERSION' do
    it 'is a semantic version' do
      expect(BraDocuments::VERSION).to match(/\A\d+\.\d+\.\d+\z/)
    end
  end
end
