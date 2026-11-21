class OtpVerificationModel {
  final String phone;
  final String dialCode;
  final String formattedPhone;
  final int resendTimeoutSeconds;

  const OtpVerificationModel({
    required this.phone,
    required this.dialCode,
    required this.formattedPhone,
    this.resendTimeoutSeconds = 30,
  });
}
