# Changelog

All notable changes to this project will be documented in this file.

This project adheres to [Semantic Versioning](http://semver.org/spec/v2.0.0.html).

## [1.1.2](https://github.com/bvicenzo/bra_documents/compare/v1.1.1...v1.1.2) (2026-12-21)


### Bug Fixes

* accept only ASCII letters and digits in CNPJ patterns ([#45](https://github.com/bvicenzo/bra_documents/issues/45)) ([8e9f5a3](https://github.com/bvicenzo/bra_documents/commit/8e9f5a3a7ff9557243bdca72bf2a961c8cbaeede))
* raise ArgumentError for invalid Formatter input ([#44](https://github.com/bvicenzo/bra_documents/issues/44)) ([791b444](https://github.com/bvicenzo/bra_documents/commit/791b4441c5cd62d3ada96858c61a688846f24e2b)), refs [#41](https://github.com/bvicenzo/bra_documents/issues/41)
* reject a generator number with no valid character ([#47](https://github.com/bvicenzo/bra_documents/issues/47)) ([65ca26a](https://github.com/bvicenzo/bra_documents/commit/65ca26a17ee8923f0700a11f350cfa54bb498159)), refs [#40](https://github.com/bvicenzo/bra_documents/issues/40)

## [1.1.1](https://github.com/bvicenzo/bra_documents/compare/v1.1.0...v1.1.1) (2026-12-01)


### Bug Fixes

* reject formatted CPFs with all digits equal ([#38](https://github.com/bvicenzo/bra_documents/pull/38)) ([400c1c7](https://github.com/bvicenzo/bra_documents/commit/400c1c77d0a40d300e6e8d8eb0bbd08fe9127036)), closes [#36](https://github.com/bvicenzo/bra_documents/issues/36)

## [1.1.0] - 2026-01-14

### Added

- Alphanumeric CNPJ support: company number and branch/subsidiary number now accept letters (A-Z) and numbers (0-9);
- Enhanced CNPJ generation with alphanumeric character support;
- Updated CNPJ formatter to handle alphanumeric characters (outputs uppercase);
- Enhanced CNPJ matcher with alphanumeric pattern validation;
- RSpec matchers (`be_a_formatted_cnpj`, `be_a_raw_cnpj`, `a_formatted_cnpj`, `a_raw_cnpj`) now support alphanumeric CNPJ validation;

### Changed

- CNPJ verification digit calculation now supports alphanumeric characters in company and branch numbers;
- `Formatter.raw` method now accepts `kind:` parameter to properly handle CNPJ alphanumeric characters;
- Matcher patterns now reject documents where all characters are identical (e.g., '11111111111' for CPF, 'AAAAAAAAAAAAAA' for CNPJ);

### Fixed

- Ruby 4.0 compatibility: removed `__FILE__` argument from `IRB.start` in bin/console;
- Added `irb` gem as development dependency for Ruby 4.0+;

## [1.0.2] - 2020-22-10

### Fixed

- CPFGenerator.valid_verification_digit? returning false if document does not have CPF format;
- CNPJGenerator.valid_verification_digit? returning false if document does not have CNPJ format;

## [1.0.1] - 2020-22-10

### Added

- Add Formatter.raw method to make a document number to have only numbers;
- Add Matcher.match? to check if a CPF or CNPJ has a valid format;
- Add CPFGenerator.valid_verification_digit? to check if a CPF has a valid verification digit
- Add CNPJGenerator.valid_verification_digit? to check if a CNPJ has a valid verification digit

## [1.0.0] - 2020-22-10

### Added

- CPF and CNPJ number formatter;
- CPF number generator;
- CNPJ number generator;
- RSpec CPF matcher helpers;
- RSpec CNPJ matcher helpers;
