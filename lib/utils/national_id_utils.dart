/// Saudi national ID / Iqama: classify by first digit of the numeric id.
/// Digits starting with [1] are treated as Saudi citizens; all others as residents.
class NationalIdUtils {
  NationalIdUtils._();

  static final RegExp _nonDigit = RegExp(r'\D');

  static String digitsOnly(String raw) => raw.replaceAll(_nonDigit, '');

  static bool isValidTenDigits(String raw) => digitsOnly(raw).length == 10;

  /// Returns true when the first digit of [digits] is `1`.
  static bool isSaudiCitizenDigits(String digits) {
    if (digits.isEmpty) return false;
    return digits[0] == '1';
  }

  static String? validateTenDigitId(String raw) {
    final d = digitsOnly(raw);
    if (d.length != 10) {
      return 'National ID / Iqama must be exactly 10 digits';
    }
    return null;
  }

  static String pseudoEmailForAuth(String tenDigits) =>
      '$tenDigits@citizen.amaar.app';
}
