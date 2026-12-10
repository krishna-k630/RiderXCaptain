import 'package:flutter_test/flutter_test.dart';
import 'package:ridex_captain/core/config/app_config.dart';

void main() {
  test('AppConfig exposes RideX Captain branding and demo auth guard', () {
    expect(AppConfig.appName, 'RideX Captain');
    expect(AppConfig.packageName, 'com.innoitlabs.ridex.captain');
    expect(AppConfig.currencySymbol, '₹');
    expect(AppConfig.isProduction, isFalse);
    expect(AppConfig.isDemoAuthEnabled, isTrue);
    expect(AppConfig.demoOtp, '123456');
    expect(AppConfig.hasSocketUrl, isTrue);
    expect(AppConfig.deliveryLocationEmitIntervalSeconds, 4);
    expect(AppConfig.socketTestOrderId, '846287r2tugjw32u4527425462424');
    expect(AppConfig.socketTestDeliveryPartnerId, 'DP_101');
  });
}
