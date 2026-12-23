# Changelog

## Unreleased

- Fix compatibility with current MoonBit toolchain (string indexing
  returns `UInt16`); `moon check` clean, all tests green.
- Resident ID: province lookup, birth date, age-on-date, error reasons,
  legacy 15-digit validation and 15-to-18 upgrade.
- Credit code: authority/entity/organization segment decoding,
  authority names, province lookup, error reasons.
- New validators: mainland mobile (normalize/mask), postal code, email.
- Bank card scheme detection and `classify` auto-detection.
- Richer runnable example in `cmd/main`.

## v0.1.0

Initial release: resident ID (GB 11643), unified social credit code
(GB 32100), bank card Luhn validation and masking.
