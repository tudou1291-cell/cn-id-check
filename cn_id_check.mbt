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
fn is_digit_code(c : Int32) -> Bool {
  c >= 48 && c <= 57
}

///|
fn code_at(s : String, i : Int32) -> Int32 {
  s[i].to_int()
}

///|
fn digit_at(s : String, i : Int32) -> Int32 {
  code_at(s, i) - 48
}

///|
fn days_in_month(year : Int32, month : Int32) -> Int32 {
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
fn valid_date(year : Int32, month : Int32, day : Int32) -> Bool {
  year >= 1900 &&
  year <= 2099 &&
  month >= 1 &&
  month <= 12 &&
  day >= 1 &&
  day <= days_in_month(year, month)
}

///|
/// Expected check character for the first 17 digits of a resident ID.
/// Returns -1 when the input is not exactly 17 digits.
pub fn resident_id_check_code(body : String) -> Int32 {
  if body.length() != 17 {
    return -1
  }
  let weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
  let mut sum = 0
  for i = 0; i < 17; i = i + 1 {
    if !is_digit_code(code_at(body, i)) {
      return -1
    }
    sum = sum + digit_at(body, i) * weights[i]
  }
  code_at("10X98765432", sum % 11)
}

///|
/// Validate an 18-character resident identity card number:
/// 6-digit region + 8-digit birth date + 3-digit sequence + check char.
pub fn resident_id_valid(s : String) -> Bool {
  if s.length() != 18 {
    return false
  }
  for i = 0; i < 17; i = i + 1 {
    if !is_digit_code(code_at(s, i)) {
      return false
    }
  }
  let year = digit_at(s, 6) * 1000 +
    digit_at(s, 7) * 100 +
    digit_at(s, 8) * 10 +
    digit_at(s, 9)
  let month = digit_at(s, 10) * 10 + digit_at(s, 11)
  let day = digit_at(s, 12) * 10 + digit_at(s, 13)
  if !valid_date(year, month, day) {
    return false
  }
  let expected = resident_id_check_code(s[0:17].to_owned())
  let actual = if code_at(s, 17) == 120 { 88 } else { code_at(s, 17) } // accept lowercase x
  expected >= 0 && actual == expected
}

///|
/// Birth year encoded in a resident ID, or -1 when malformed.
pub fn resident_id_birth_year(s : String) -> Int32 {
  if s.length() != 18 {
    return -1
  }
  for i = 6; i < 14; i = i + 1 {
    if !is_digit_code(code_at(s, i)) {
      return -1
    }
  }
  digit_at(s, 6) * 1000 +
  digit_at(s, 7) * 100 +
  digit_at(s, 8) * 10 +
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
    if !is_digit_code(code_at(s, i)) {
      return ""
    }
  }
  s[0:6].to_owned()
}

///|
/// Gender encoded in the sequence digits of a resident ID:
/// 1 = male (odd), 0 = female (even), -1 = malformed input.
pub fn resident_id_gender(s : String) -> Int32 {
  if s.length() != 18 || !is_digit_code(code_at(s, 16)) {
    return -1
  }
  digit_at(s, 16) % 2
}

///|
const CREDIT_CHARSET : String = "0123456789ABCDEFGHJKLMNPQRTUWXY"

///|
fn credit_value(c : Int32) -> Int32 {
  for i = 0; i < CREDIT_CHARSET.length(); i = i + 1 {
    if code_at(CREDIT_CHARSET, i) == c {
      return i
    }
  }
  -1
}

///|
/// Expected check character for the first 17 chars of a unified social
/// credit code. Returns -1 on malformed input.
pub fn credit_code_check_code(body : String) -> Int32 {
  if body.length() != 17 {
    return -1
  }
  let weights = [1, 3, 9, 27, 19, 26, 16, 17, 20, 29, 25, 13, 8, 24, 10, 30, 28]
  let mut sum = 0
  for i = 0; i < 17; i = i + 1 {
    let v = credit_value(code_at(body, i))
    if v < 0 {
      return -1
    }
    sum = sum + v * weights[i]
  }
  let check = 31 - sum % 31
  code_at(CREDIT_CHARSET, if check == 31 { 0 } else { check })
}

///|
/// Validate an 18-character unified social credit code (GB 32100-2015).
/// Letters I, O, S, V, Z are not part of the charset.
pub fn credit_code_valid(s : String) -> Bool {
  if s.length() != 18 {
    return false
  }
  let expected = credit_code_check_code(s[0:17].to_owned())
  expected >= 0 && code_at(s, 17) == expected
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
  let digits : Array[Int32] = []
  for i = 0; i < s.length(); i = i + 1 {
    let c = code_at(s, i)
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
    let c = code_at(s, i)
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
pub fn mask(s : String, keep_front : Int32, keep_back : Int32) -> String {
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
      buf.write_char(code_at(s, i).unsafe_to_char())
    } else {
      buf.write_char('*')
    }
  }
  buf.to_string()
}

///|
/// Province-level region name for a 2-digit GB/T 2260 prefix, "" if unknown.
pub fn province_name(prefix : String) -> String {
  match prefix {
    "11" => "北京市"
    "12" => "天津市"
    "13" => "河北省"
    "14" => "山西省"
    "15" => "内蒙古自治区"
    "21" => "辽宁省"
    "22" => "吉林省"
    "23" => "黑龙江省"
    "31" => "上海市"
    "32" => "江苏省"
    "33" => "浙江省"
    "34" => "安徽省"
    "35" => "福建省"
    "36" => "江西省"
    "37" => "山东省"
    "41" => "河南省"
    "42" => "湖北省"
    "43" => "湖南省"
    "44" => "广东省"
    "45" => "广西壮族自治区"
    "46" => "海南省"
    "50" => "重庆市"
    "51" => "四川省"
    "52" => "贵州省"
    "53" => "云南省"
    "54" => "西藏自治区"
    "61" => "陕西省"
    "62" => "甘肃省"
    "63" => "青海省"
    "64" => "宁夏回族自治区"
    "65" => "新疆维吾尔自治区"
    "71" => "台湾省"
    "81" => "香港特别行政区"
    "82" => "澳门特别行政区"
    _ => ""
  }
}

///|
/// Province-level region encoded in a resident ID, "" when malformed/unknown.
pub fn resident_id_province(s : String) -> String {
  if s.length() != 18 {
    return ""
  }
  province_name(s[0:2].to_owned())
}

///|
/// Province-level region encoded in a valid credit code, "" otherwise.
pub fn credit_code_province(s : String) -> String {
  if !credit_code_valid(s) {
    return ""
  }
  province_name(s[2:4].to_owned())
}

///|
/// Validate a legacy 15-digit resident ID (6 region + 6 birth YYMMDD +
/// 3 sequence; birth year is 19YY). No check digit exists in this format.
pub fn resident_id_15_valid(s : String) -> Bool {
  if s.length() != 15 {
    return false
  }
  for i = 0; i < 15; i = i + 1 {
    if !is_digit_code(code_at(s, i)) {
      return false
    }
  }
  let year = 1900 + digit_at(s, 6) * 10 + digit_at(s, 7)
  let month = digit_at(s, 8) * 10 + digit_at(s, 9)
  let day = digit_at(s, 10) * 10 + digit_at(s, 11)
  valid_date(year, month, day)
}

///|
/// Upgrade a legacy 15-digit resident ID to 18 digits by inserting the
/// century "19" and appending the GB 11643 check character.
/// Returns "" when the 15-digit input is invalid.
pub fn resident_id_upgrade_15_to_18(s : String) -> String {
  if !resident_id_15_valid(s) {
    return ""
  }
  let body = s[0:6].to_owned() + "19" + s[6:15].to_owned()
  let check = resident_id_check_code(body)
  if check < 0 {
    return ""
  }
  body + check.unsafe_to_char().to_string()
}

///|
/// Birth date encoded in an 18-digit resident ID as "YYYY-MM-DD",
/// or "" when the ID is not valid.
pub fn resident_id_birth_date(s : String) -> String {
  if !resident_id_valid(s) {
    return ""
  }
  s[6:10].to_owned() + "-" + s[10:12].to_owned() + "-" + s[12:14].to_owned()
}

///|
/// Age in whole years on a given date, or -1 for invalid ID/date.
/// The caller supplies "today" so the function stays pure and testable.
pub fn resident_id_age_on(
  s : String,
  year : Int32,
  month : Int32,
  day : Int32,
) -> Int32 {
  if !resident_id_valid(s) || !valid_date(year, month, day) {
    return -1
  }
  let birth_year = digit_at(s, 6) * 1000 +
    digit_at(s, 7) * 100 +
    digit_at(s, 8) * 10 +
    digit_at(s, 9)
  let birth_month = digit_at(s, 10) * 10 + digit_at(s, 11)
  let birth_day = digit_at(s, 12) * 10 + digit_at(s, 13)
  let mut age = year - birth_year
  if month < birth_month || (month == birth_month && day < birth_day) {
    age = age - 1
  }
  if age < 0 {
    -1
  } else {
    age
  }
}

///|
/// Machine-readable reason a resident ID is invalid:
/// "" (valid), "length", "digits", "birth_date" or "check_code".
pub fn resident_id_error(s : String) -> String {
  if s.length() != 18 {
    return "length"
  }
  for i = 0; i < 17; i = i + 1 {
    if !is_digit_code(code_at(s, i)) {
      return "digits"
    }
  }
  let year = digit_at(s, 6) * 1000 +
    digit_at(s, 7) * 100 +
    digit_at(s, 8) * 10 +
    digit_at(s, 9)
  let month = digit_at(s, 10) * 10 + digit_at(s, 11)
  let day = digit_at(s, 12) * 10 + digit_at(s, 13)
  if !valid_date(year, month, day) {
    return "birth_date"
  }
  if resident_id_valid(s) {
    ""
  } else {
    "check_code"
  }
}

///|
/// Registration-authority segment (1st char) of a valid credit code
/// per GB 32100-2015, or "" when invalid. Common values: 1=机构编制,
/// 5=民政, 9=工商/市场监管.
pub fn credit_code_authority(s : String) -> String {
  if !credit_code_valid(s) {
    return ""
  }
  s[0:1].to_owned()
}

///|
/// Entity-category segment (2nd char) of a valid credit code, "" if invalid.
pub fn credit_code_entity_type(s : String) -> String {
  if !credit_code_valid(s) {
    return ""
  }
  s[1:2].to_owned()
}

///|
/// Organization-code segment (chars 9-17) of a valid credit code.
pub fn credit_code_org_code(s : String) -> String {
  if !credit_code_valid(s) {
    return ""
  }
  s[8:17].to_owned()
}

///|
/// Human-readable registration authority for common GB 32100 codes,
/// "" for invalid codes or unlisted authorities.
pub fn credit_code_authority_name(s : String) -> String {
  match credit_code_authority(s) {
    "1" => "机构编制"
    "2" => "外交"
    "3" => "司法行政"
    "4" => "文化"
    "5" => "民政"
    "6" => "旅游"
    "7" => "宗教"
    "8" => "工会"
    "9" => "工商/市场监管"
    "A" => "中央军委改革和编制办公室"
    "N" => "农业"
    "Y" => "其他"
    _ => ""
  }
}

///|
/// Machine-readable reason a credit code is invalid:
/// "" (valid), "length", "charset" or "check_code".
pub fn credit_code_error(s : String) -> String {
  if s.length() != 18 {
    return "length"
  }
  for i = 0; i < 18; i = i + 1 {
    if credit_value(code_at(s, i)) < 0 {
      return "charset"
    }
  }
  if credit_code_valid(s) {
    ""
  } else {
    "check_code"
  }
}

///|
/// Strip a mainland China country-code prefix (+86 / 0086 / 86) and
/// spaces/hyphens from a phone number. Returns the remaining digits,
/// or "" when other characters are present.
pub fn mobile_normalize(s : String) -> String {
  let buf = StringBuilder()
  for i = 0; i < s.length(); i = i + 1 {
    let c = code_at(s, i)
    if is_digit_code(c) {
      buf.write_char(c.unsafe_to_char())
    } else if c == 43 && i == 0 {
      // leading '+' of +86
    } else if c != 32 && c != 45 {
      return ""
    }
  }
  let digits = buf.to_string()
  if digits.length() == 13 && digits[0:2].to_owned() == "86" {
    digits[2:13].to_owned()
  } else if digits.length() == 15 && digits[0:4].to_owned() == "0086" {
    digits[4:15].to_owned()
  } else {
    digits
  }
}

///|
/// Validate a mainland China mobile number: 11 digits, starts with 1,
/// second digit 3-9. Country-code prefixes and separators are tolerated.
/// Format only; does not prove the number is allocated or in service.
pub fn mobile_valid(s : String) -> Bool {
  let d = mobile_normalize(s)
  if d.length() != 11 || code_at(d, 0) != 49 {
    return false
  }
  let second = digit_at(d, 1)
  second >= 3 && second <= 9
}

///|
/// Mask a mobile number as 138****5678, "" when invalid.
pub fn mobile_mask(s : String) -> String {
  if !mobile_valid(s) {
    return ""
  }
  mask(mobile_normalize(s), 3, 4)
}

///|
/// Validate a 6-digit mainland China postal code (format only).
pub fn postal_code_valid(s : String) -> Bool {
  if s.length() != 6 {
    return false
  }
  for i = 0; i < 6; i = i + 1 {
    if !is_digit_code(code_at(s, i)) {
      return false
    }
  }
  true
}

///|
/// Pragmatic email format check: one '@', non-empty local part,
/// dotted domain with a TLD of at least 2 letters, no spaces.
/// Not a full RFC 5322 parser and does not prove deliverability.
pub fn email_valid(s : String) -> Bool {
  let n = s.length()
  if n < 5 || n > 254 {
    return false
  }
  let mut at = -1
  for i = 0; i < n; i = i + 1 {
    let c = code_at(s, i)
    if c == 32 {
      return false
    }
    if c == 64 {
      if at >= 0 {
        return false
      }
      at = i
    }
  }
  if at <= 0 || at >= n - 4 {
    return false
  }
  // domain must contain a dot not at either end, TLD >= 2 letters
  let mut last_dot = -1
  for i = at + 1; i < n; i = i + 1 {
    if code_at(s, i) == 46 {
      last_dot = i
    }
  }
  if last_dot <= at + 1 || last_dot >= n - 2 {
    return false
  }
  for i = last_dot + 1; i < n; i = i + 1 {
    let c = code_at(s, i)
    let letter = (c >= 65 && c <= 90) || (c >= 97 && c <= 122)
    if !letter {
      return false
    }
  }
  true
}

///|
/// Card scheme guessed from the leading digits of a valid bank card:
/// "UnionPay", "Visa", "Mastercard", "Amex", "JCB", "Discover",
/// "unknown", or "" when the card number itself is invalid.
pub fn bank_card_scheme(s : String) -> String {
  if !bank_card_valid(s) {
    return ""
  }
  let d = bank_card_digits(s)
  let first2 = digit_at(d, 0) * 10 + digit_at(d, 1)
  if first2 == 62 {
    "UnionPay"
  } else if digit_at(d, 0) == 4 {
    "Visa"
  } else if first2 >= 51 && first2 <= 55 {
    "Mastercard"
  } else if first2 == 34 || first2 == 37 {
    "Amex"
  } else if first2 == 35 {
    "JCB"
  } else if first2 == 65 {
    "Discover"
  } else {
    "unknown"
  }
}

///|
/// Classify an identifier string by trying each validator:
/// "resident_id", "credit_code", "mobile", "bank_card", "email",
/// "postal_code" or "unknown". Order matters: 18-char codes are
/// tried before bank cards so IDs are not misread as cards.
pub fn classify(s : String) -> String {
  if resident_id_valid(s) {
    "resident_id"
  } else if credit_code_valid(s) {
    "credit_code"
  } else if mobile_valid(s) {
    "mobile"
  } else if email_valid(s) {
    "email"
  } else if bank_card_valid(s) {
    "bank_card"
  } else if postal_code_valid(s) {
    "postal_code"
  } else {
    "unknown"
  }
}
