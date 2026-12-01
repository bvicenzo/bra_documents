# frozen_string_literal: true

require_relative 'lib/bra_documents/version'

Gem::Specification.new do |spec|
  spec.name = 'bra_documents'
  spec.version = BraDocuments::VERSION
  spec.authors = ['Bruno Vicenzo']
  spec.email = ['bruno@alumni.usp.br']

  spec.summary = 'A implementation for generating Brazilian CPF and CNPJ document numbers.'
  spec.description = 'Here we are able to generate CPNJ and CPF documents, only numbers or formatted.'
  spec.homepage = 'https://github.com/bvicenzo/bra_documents'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.3.0'

  spec.metadata['allowed_push_host'] = 'https://rubygems.org'

  spec.metadata['homepage_uri'] = spec.homepage
  spec.metadata['source_code_uri'] = spec.homepage
  spec.metadata['changelog_uri'] = 'https://github.com/bvicenzo/bra_documents/blob/master/CHANGELOG.md'
  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir['lib/**/*.rb', 'CHANGELOG.md', 'LICENSE.txt', 'README.md']
  spec.require_paths = ['lib']
end
