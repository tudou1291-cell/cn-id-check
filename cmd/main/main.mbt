///|
fn main {
  let id = "11010519491231002X"
  println("resident_id_valid: \{@cn_id_check.resident_id_valid(id)}")
  println("masked id: \{@cn_id_check.mask(id, 6, 4)}")
  println("credit_code_valid: \{@cn_id_check.credit_code_valid("91110108MA01ABCD1E")}")
  println("bank_card_valid: \{@cn_id_check.bank_card_valid("4242 4242 4242 4242")}")
}
