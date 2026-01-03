/// Global state holder for phone authentication
/// Used to preserve state across navigation during Firebase reCAPTCHA flow
class PhoneAuthState {
  static PhoneAuthState? _instance;

  String? phoneNumber;
  String? verificationId;
  bool otpSent = false;

  PhoneAuthState._();

  static PhoneAuthState get instance {
    _instance ??= PhoneAuthState._();
    return _instance!;
  }

  void setOtpSent(String phone, String verificationId) {
    phoneNumber = phone;
    this.verificationId = verificationId;
    otpSent = true;
  }

  void clear() {
    phoneNumber = null;
    verificationId = null;
    otpSent = false;
  }
}
