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
  assert_eq(@cn_id_check.resident_id_region_code("11010519491231002X"), "110105")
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
