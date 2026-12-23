///|
test "resident id valid and invalid" {
  // Classic GB 11643 example number (fictional test vector).
  assert_true(@cn_id_check.resident_id_valid("11010519491231002X"))
  assert_true(@cn_id_check.resident_id_valid("11010519491231002x"))
  assert_false(@cn_id_check.resident_id_valid("110105194912310021"))
  assert_false(@cn_id_check.resident_id_valid("11010519491331002X")) // month 13
  assert_false(@cn_id_check.resident_id_valid("11010519491231002")) // too short
  assert_false(@cn_id_check.resident_id_valid(""))
  assert_eq(@cn_id_check.resident_id_birth_year("11010519491231002X"), 1949)
  assert_eq(@cn_id_check.resident_id_birth_year("bad"), -1)
}

///|
test "resident id region and gender" {
  assert_eq(
    @cn_id_check.resident_id_region_code("11010519491231002X"),
    "110105",
  )
  assert_eq(@cn_id_check.resident_id_region_code("bad"), "")
  // Sequence 002 is even -> female; 001 would be male.
  assert_eq(@cn_id_check.resident_id_gender("11010519491231002X"), 0)
  assert_eq(@cn_id_check.resident_id_gender("bad"), -1)
}

///|
test "credit code valid and invalid" {
  assert_true(@cn_id_check.credit_code_valid("91110108MA01ABCD1E"))
  assert_true(@cn_id_check.credit_code_valid("91350100M000100Y43"))
  assert_false(@cn_id_check.credit_code_valid("91110108MA01ABCD1F"))
  assert_false(@cn_id_check.credit_code_valid("91110108MA01ABCDIO")) // I/O not allowed
  assert_false(@cn_id_check.credit_code_valid("91110108MA01ABCD1")) // too short
}

///|
test "credit code region segment" {
  assert_eq(@cn_id_check.credit_code_region("91110108MA01ABCD1E"), "110108")
  assert_eq(@cn_id_check.credit_code_region("91110108MA01ABCD1F"), "")
}

///|
test "bank card luhn" {
  assert_true(@cn_id_check.bank_card_valid("4242424242424242"))
  assert_true(@cn_id_check.bank_card_valid("4242 4242 4242 4242"))
  assert_true(@cn_id_check.bank_card_valid("378282246310005"))
  assert_false(@cn_id_check.bank_card_valid("4242424242424241"))
  assert_false(@cn_id_check.bank_card_valid("12345"))
  assert_false(@cn_id_check.bank_card_valid("4242-4242-4242-424a"))
}

///|
test "bank card digit normalization" {
  assert_eq(
    @cn_id_check.bank_card_digits("4242 4242-4242 4242"),
    "4242424242424242",
  )
  assert_eq(@cn_id_check.bank_card_digits("4242a"), "")
}

///|
test "mask" {
  assert_eq(@cn_id_check.mask("11010519491231002X", 6, 4), "110105********002X")
  assert_eq(@cn_id_check.mask("123", 2, 2), "***")
  assert_eq(@cn_id_check.mask("", 0, 0), "")
}

///|
test "province lookup" {
  assert_eq(@cn_id_check.province_name("11"), "北京市")
  assert_eq(@cn_id_check.province_name("44"), "广东省")
  assert_eq(@cn_id_check.province_name("99"), "")
  assert_eq(
    @cn_id_check.resident_id_province("11010519491231002X"),
    "北京市",
  )
  assert_eq(
    @cn_id_check.credit_code_province("91110108MA01ABCD1E"),
    "北京市",
  )
  assert_eq(@cn_id_check.credit_code_province("91110108MA01ABCD1F"), "")
}

///|
test "legacy 15-digit id upgrade" {
  assert_true(@cn_id_check.resident_id_15_valid("110105491231002"))
  assert_false(@cn_id_check.resident_id_15_valid("110105491331002"))
  assert_eq(
    @cn_id_check.resident_id_upgrade_15_to_18("110105491231002"),
    "11010519491231002X",
  )
  assert_eq(@cn_id_check.resident_id_upgrade_15_to_18("bad"), "")
}

///|
test "birth date, age and error reason" {
  assert_eq(
    @cn_id_check.resident_id_birth_date("11010519491231002X"),
    "1949-12-31",
  )
  assert_eq(
    @cn_id_check.resident_id_age_on("11010519491231002X", 2026, 12, 30),
    76,
  )
  assert_eq(
    @cn_id_check.resident_id_age_on("11010519491231002X", 2026, 12, 31),
    77,
  )
  assert_eq(@cn_id_check.resident_id_error("11010519491231002X"), "")
  assert_eq(@cn_id_check.resident_id_error("123"), "length")
  assert_eq(@cn_id_check.resident_id_error("110105194912310021"), "check_code")
}

///|
test "credit code segments" {
  let code = "91110108MA01ABCD1E"
  assert_eq(@cn_id_check.credit_code_authority(code), "9")
  assert_eq(
    @cn_id_check.credit_code_authority_name(code),
    "工商/市场监管",
  )
  assert_eq(@cn_id_check.credit_code_entity_type(code), "1")
  assert_eq(@cn_id_check.credit_code_org_code(code), "MA01ABCD1")
  assert_eq(@cn_id_check.credit_code_error(code), "")
  assert_eq(@cn_id_check.credit_code_error("91110108MA01ABCDIO"), "charset")
  assert_eq(@cn_id_check.credit_code_error("91110108MA01ABCD1F"), "check_code")
}

///|
test "mobile, postal code and email" {
  assert_true(@cn_id_check.mobile_valid("13812345678"))
  assert_true(@cn_id_check.mobile_valid("+86 138-1234-5678"))
  assert_true(@cn_id_check.mobile_valid("008613812345678"))
  assert_false(@cn_id_check.mobile_valid("12812345678"))
  assert_false(@cn_id_check.mobile_valid("1381234567"))
  assert_eq(@cn_id_check.mobile_mask("13812345678"), "138****5678")
  assert_true(@cn_id_check.postal_code_valid("100000"))
  assert_false(@cn_id_check.postal_code_valid("10000a"))
  assert_true(@cn_id_check.email_valid("user.name+tag@example.com"))
  assert_false(@cn_id_check.email_valid("user@@example.com"))
  assert_false(@cn_id_check.email_valid("user@example"))
  assert_false(@cn_id_check.email_valid("@example.com"))
}

///|
test "bank card scheme and classify" {
  assert_eq(@cn_id_check.bank_card_scheme("4242424242424242"), "Visa")
  assert_eq(@cn_id_check.bank_card_scheme("378282246310005"), "Amex")
  assert_eq(@cn_id_check.bank_card_scheme("6222021234567894"), "UnionPay")
  assert_eq(@cn_id_check.bank_card_scheme("5555555555554444"), "Mastercard")
  assert_eq(@cn_id_check.bank_card_scheme("4242424242424241"), "")
  assert_eq(@cn_id_check.classify("11010519491231002X"), "resident_id")
  assert_eq(@cn_id_check.classify("91110108MA01ABCD1E"), "credit_code")
  assert_eq(@cn_id_check.classify("13812345678"), "mobile")
  assert_eq(@cn_id_check.classify("4242424242424242"), "bank_card")
  assert_eq(@cn_id_check.classify("hello"), "unknown")
}
