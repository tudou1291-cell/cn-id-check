# cn_id_check

MoonBit library for validating common Chinese identifiers, with zero
third-party dependencies.

> Validation checks format and check digits only. It does not prove a
> number was issued, belongs to someone, or is currently valid.

## Features

- **Resident identity card** (GB 11643): 18 characters, birth-date sanity
  check (including leap years), mod-11 check character (`X`/`x` accepted);
  province lookup, birth date / age / gender / region parsing,
  machine-readable error reasons, and legacy 15-digit validation with
  15-to-18-digit upgrade.
- **Unified social credit code** (GB 32100-2015): 18 characters from the
  31-symbol charset (no `I O S V Z`), mod-31 check character; segment
  decoding (registration authority + name, entity type, region + province,
  organization code) and error reasons.
- **Bank card**: Luhn check, 13-19 digits, spaces/hyphens tolerated;
  digit normalization and scheme guess (UnionPay / Visa / Mastercard /
  Amex / JCB / Discover).
- **Contact formats**: mainland mobile numbers (with `+86` / `0086`
  prefixes, masking), 6-digit postal codes, pragmatic email format check.
- **Masking** for safe display/logging, check-code helpers for test data,
  and `classify` to auto-detect which identifier a string is.

## Usage

```moonbit
fn main {
  let id = "11010519491231002X" // fictional GB 11643 example
  println(@cn_id_check.resident_id_valid(id)) // true
  println(@cn_id_check.resident_id_province(id)) // 北京市
  println(@cn_id_check.resident_id_birth_date(id)) // 1949-12-31
  println(@cn_id_check.mask(id, 6, 4)) // 110105********002X
  println(@cn_id_check.resident_id_upgrade_15_to_18("110105491231002"))
  println(@cn_id_check.credit_code_valid("91110108MA01ABCD1E")) // true
  println(@cn_id_check.credit_code_authority_name("91110108MA01ABCD1E"))
  println(@cn_id_check.mobile_mask("+86 138-1234-5678")) // 138****5678
  println(@cn_id_check.bank_card_scheme("6222021234567894")) // UnionPay
  println(@cn_id_check.classify(id)) // resident_id
}
```

## Run the example

```bash
moon run cmd/main
```

## Test

```bash
moon check
moon test
```

13 test cases cover valid/invalid vectors for every validator, segment
decoding, masking, classification and error reasons. Verified with
moon 0.1.20261218: `moon check` clean, `moon test` 13/13 passed.

## Roadmap

- [x] Region-code province lookup for resident IDs
- [x] 15-digit legacy resident ID upgrade to 18 digits
- [x] Credit-code authority / entity-type decoding
- [ ] Publish to mooncakes.io

## License

MIT
