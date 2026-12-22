/// Input validators (Phase 9/11). Pure functions, no side effects.
class Validators {
  const Validators._();

  static bool isAdultConfirmed(bool ticked) => ticked;

  static bool isValidEmail(String v) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());

  // Mirrors the server DTO: @MinLength(12) @MaxLength(200).
  static bool isValidPassword(String v) => v.length >= 12 && v.length <= 200;

  static bool isNonEmpty(String v) => v.trim().isNotEmpty;

  static bool isLicenceValid(String v) => v.trim().length >= 4;
}
