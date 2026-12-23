///|
fn main {
  let id = "11010519491231002X" // fictional GB 11643 example
  println("resident_id_valid: \{@cn_id_check.resident_id_valid(id)}")
  println("province: \{@cn_id_check.resident_id_province(id)}")
  println("birth_date: \{@cn_id_check.resident_id_birth_date(id)}")
  println("masked id: \{@cn_id_check.mask(id, 6, 4)}")
  println(
    "upgrade 15->18: \{@cn_id_check.resident_id_upgrade_15_to_18("110105491231002")}",
  )
  let credit = "91110108MA01ABCD1E"
  println("credit_code_valid: \{@cn_id_check.credit_code_valid(credit)}")
  println("authority: \{@cn_id_check.credit_code_authority_name(credit)}")
  println("mobile_mask: \{@cn_id_check.mobile_mask("+86 138-1234-5678")}")
  println("email_valid: \{@cn_id_check.email_valid("user@example.com")}")
  println("card scheme: \{@cn_id_check.bank_card_scheme("6222021234567894")}")
  println("classify id: \{@cn_id_check.classify(id)}")
}
