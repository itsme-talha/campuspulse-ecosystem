import 'package:flutter_test/flutter_test.dart';
import 'package:campuspulse_mobile/core/api_config.dart';

void main() {
  test('ApiConfig points to CampusPulse port 5500', () {
    expect(ApiConfig.baseUrl, contains(':5500/api'));
  });
}
