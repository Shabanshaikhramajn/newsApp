class Validators {
  static bool isValidEmail(String v) =>
      RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$').hasMatch(v);
  static bool isValidPassword(String v) => v.length >= 6;
}
