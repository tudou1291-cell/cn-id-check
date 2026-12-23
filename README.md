# cn_id_check

MoonBit library for validating common Chinese identifiers, with zero
third-party dependencies.

> Validation checks format and check digits only. It does not prove a
> number was issued, belongs to someone, or is currently valid.

## Features

- **Resident identity card** (GB 11643): 18 characters, birth-date sanity
  check (including leap years), mod-11 check character (`X`/`x` accepted).
- **Unified social credit code** (GB 32100-2015): 18 characters from the
  31-symbol charset (no `I O S V Z`), mod-31 check character.
- **Bank card**: Luhn check, 13–19 digits, spaces/hyphens tolerated.
- **Masking**: keep front/back characters, replace the middle with `*`,
  for safe display and logging.
- Check-code helpers (`resident_id_check_code`, `credit_code_check_code`)
  for generating test data and explaining failures.
- Parsing helpers: resident ID birth year / region code / gender,
  credit-code region segment, bank-card digit normalization.

## Usage

```moonbit
fn main {
  let id = "11010519491231002X" // fictional GB 11643 example
  println(@cn_id_check.resident_id_valid(id)) // true
  println(@cn_id_check.mask(id, 6, 4)) // 110105********002X
  println(@cn_id_check.credit_code_valid("91110108MA01ABCD1E")) // true
  println(@cn_id_check.bank_card_valid("4242 4242 4242 4242")) // true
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

## Roadmap

- [ ] Region-code (first 6 digits) province lookup for resident IDs
- [ ] 15-digit legacy resident ID upgrade to 18 digits
- [ ] Credit-code authority / entity-type decoding
- [ ] Publish to mooncakes.io

## License

MIT
