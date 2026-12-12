import 'package:flutter_test/flutter_test.dart';
import 'package:smart_campus/services/campus_service.dart';

void main() {
  test('formate les distances', () {
    expect(formatDistance(120.4), '120 m');
    expect(formatDistance(1500), '1,5 km');
  });

  test('lit la température Open-Meteo', () {
    expect(parseTemperature('{"current":{"temperature_2m":17.6}}'), '18 °C');
  });
}
