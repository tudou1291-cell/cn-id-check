///|
/// cn_id_check: validation helpers for common Chinese identifiers.
///
/// - Resident identity card numbers (GB 11643, 18 digits, mod-11 check)
/// - Unified social credit codes (GB 32100-2015, 18 chars, mod-31 check)
/// - Bank card numbers (Luhn check, spaces/hyphens tolerated)
/// - Masking helper for safe display/logging
///
/// Validation only checks format and check digits. It does NOT prove that
/// a number was issued, belongs to a person, or is currently valid.

///|
fn is_digit_code(c : Int) -> Bool {
  c >= 48 && c <= 57
}

///|
fn digit_at(s : String, i : Int) -> Int {
  s[i] - 48
}

///|
fn days_in_month(year : Int, month : Int) -> Int {
  match month {
    1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
    4 | 6 | 9 | 11 => 30
    2 =>
      if (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 {
        29
      } else {
        28
      }
    _ => 0
  }
}

///|
fn valid_date(year : Int, month : Int, day : Int) -> Bool {
  year >= 1900 && year <= 2099 && month >= 1 && month <= 12 && day >= 1 &&
  day <= days_in_month(year, month)
}

///|
/// Expected check character for the first 17 digits of a resident ID.
/// Returns -1 when the input is not exactly 17 digits.
pub fn resident_id_check_code(body : String) -> Int {
  if body.length() != 17 {
    return -1
  }
  let weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
  let mut sum = 0
  for i = 0; i < 17; i = i + 1 {
    if !is_digit_code(body[i]) {
      return -1
    }
    sum = sum + digit_at(body, i) * weights[i]
  }
  "10X98765432"[sum % 11]
}

///|
/// Validate an 18-character resident identity card number:
/// 6-digit region + 8-digit birth date + 3-digit sequence + check char.
pub fn resident_id_valid(s : String) -> Bool {
  if s.length() != 18 {
    return false
  }
  for i = 0; i < 17; i = i + 1 {
    if !is_digit_code(s[i]) {
      return false
    }
  }
  let year = digit_at(s, 6) * 1000 + digit_at(s, 7) * 100 +
    digit_at(s, 8) * 10 + digit_at(s, 9)
  let month = digit_at(s, 10) * 10 + digit_at(s, 11)
  let day = digit_at(s, 12) * 10 + digit_at(s, 13)
  if !valid_date(year, month, day) {
    return false
  }
  let expected = resident_id_check_code(s[0:17].to_owned())
  let actual = if s[17] == 120 { 88 } else { s[17] } // accept lowercase x
  expected >= 0 && actual == expected
}

///|
/// Birth year encoded in a resident ID, or -1 when malformed.
pub fn resident_id_birth_year(s : String) -> Int {
  if s.length() != 18 {
    return -1
  }
  for i = 6; i < 14; i = i + 1 {
    if !is_digit_code(s[i]) {
      return -1
    }
  }
  digit_at(s, 6) * 1000 + digit_at(s, 7) * 100 + digit_at(s, 8) * 10 +
  digit_at(s, 9)
}


///|
/// Six-digit region (address) code encoded in a resident ID,
/// or "" when the input is malformed.
pub fn resident_id_region_code(s : String) -> String {
  if s.length() != 18 {
    return ""
  }
  for i = 0; i < 6; i = i + 1 {
    if !is_digit_code(s[i]) {
      return ""
    }
  }
  s[0:6].to_owned()
}

///|
/// Gender encoded in the sequence digits of a resident ID:
/// 1 = male (odd), 0 = female (even), -1 = malformed input.
pub fn resident_id_gender(s : String) -> Int {
  if s.length() != 18 || !is_digit_code(s[16]) {
    return -1
  }
  digit_at(s, 16) % 2
}
///|
const CREDIT_CHARSET : String = "0123456789ABCDEFGHJKLMNPQRTUWXY"

///|
fn credit_value(c : Int) -> Int {
  for i = 0; i < CREDIT_CHARSET.length(); i = i + 1 {
    if CREDIT_CHARSET[i] == c {
      return i
    }
  }
  -1
}

///|
/// Expected check character for the first 17 chars of a unified social
/// credit code. Returns -1 on malformed input.
pub fn credit_code_check_code(body : String) -> Int {
  if body.length() != 17 {
    return -1
  }
  let weights = [1, 3, 9, 27, 19, 26, 16, 17, 20, 29, 25, 13, 8, 24, 10, 30, 28]
  let mut sum = 0
  for i = 0; i < 17; i = i + 1 {
    let v = credit_value(body[i])
    if v < 0 {
      return -1
    }
    sum = sum + v * weights[i]
  }
  let check = 31 - sum % 31
  CREDIT_CHARSET[if check == 31 { 0 } else { check }]
}

///|
/// Validate an 18-character unified social credit code (GB 32100-2015).
/// Letters I, O, S, V, Z are not part of the charset.
pub fn credit_code_valid(s : String) -> Bool {
  if s.length() != 18 {
    return false
  }
  let expected = credit_code_check_code(s[0:17].to_owned())
  expected >= 0 && s[17] == expected
}


///|
/// Six-digit administrative region segment (characters 3-8) of a valid
/// unified social credit code, or "" when the code is not valid.
pub fn credit_code_region(s : String) -> String {
  if !credit_code_valid(s) {
    return ""
  }
  s[2:8].to_owned()
}
///|
/// Validate a bank card number with the Luhn algorithm.
/// Spaces and hyphens are ignored; 13-19 digits required.
pub fn bank_card_valid(s : String) -> Bool {
  let digits : Array[Int] = []
  for i = 0; i < s.length(); i = i + 1 {
    let c = s[i]
    if is_digit_code(c) {
      digits.push(c - 48)
    } else if c != 32 && c != 45 {
      return false
    }
  }
  let n = digits.length()
  if n < 13 || n > 19 {
    return false
  }
  let mut sum = 0
  let mut double = false
  let mut i = n - 1
  while i >= 0 {
    let mut d = digits[i]
    if double {
      d = d * 2
      if d > 9 {
        d = d - 9
      }
    }
    sum = sum + d
    double = !double
    i = i - 1
  }
  sum % 10 == 0
}


///|
/// Digits of a bank card number with spaces/hyphens removed,
/// or "" when the input contains other characters.
pub fn bank_card_digits(s : String) -> String {
  let buf = StringBuilder()
  for i = 0; i < s.length(); i = i + 1 {
    let c = s[i]
    if is_digit_code(c) {
      buf.write_char(c.unsafe_to_char())
    } else if c != 32 && c != 45 {
      return ""
    }
  }
  buf.to_string()
}
///|
/// Mask the middle of a string for display: keep `keep_front` chars at the
/// start and `keep_back` at the end, replace the rest with `*`.
/// Short inputs are fully masked.
pub fn mask(s : String, keep_front : Int, keep_back : Int) -> String {
  let n = s.length()
  let buf = StringBuilder()
  if keep_front < 0 || keep_back < 0 || keep_front + keep_back >= n {
    for _i = 0; _i < n; _i = _i + 1 {
      buf.write_char('*')
    }
    return buf.to_string()
  }
  for i = 0; i < n; i = i + 1 {
    if i < keep_front || i >= n - keep_back {
      buf.write_char(s[i].unsafe_to_char())
    } else {
      buf.write_char('*')
    }
  }
  buf.to_string()
}
