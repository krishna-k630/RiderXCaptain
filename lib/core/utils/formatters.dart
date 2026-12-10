import '../config/app_config.dart';

class Formatters {
  const Formatters._();

  static String mobileWithCountryCode(String mobile) {
    final digits = mobile.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('91') && digits.length == 12) {
      return '+$digits';
    }
    return '${AppConfig.countryCode}$digits';
  }

  static String maskedMobile(String mobile) {
    final digits = mobile.replaceAll(RegExp(r'\D'), '');
    final local = digits.length > 10 ? digits.substring(digits.length - 10) : digits;
    if (local.length < 4) return mobile;
    return '${AppConfig.countryCode} ${local.substring(0, 2)}******${local.substring(local.length - 2)}';
  }

  static String currency(num amount) {
    final value = amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2);
    return '${AppConfig.currencySymbol}$value';
  }
}
