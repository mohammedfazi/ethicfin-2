import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ethinfin/core/utils/network_helper.dart';

void main() {
  test('wifi result is online', () {
    expect(NetworkHelper.isOnline(ConnectivityResult.wifi), isTrue);
  });

  test('none result is offline', () {
    expect(NetworkHelper.isOnline(ConnectivityResult.none), isFalse);
  });

  test('list with wifi is online', () {
    expect(
      NetworkHelper.isOnline(const [ConnectivityResult.wifi]),
      isTrue,
    );
  });

  test('list with only none is offline', () {
    expect(
      NetworkHelper.isOnline(const [ConnectivityResult.none]),
      isFalse,
    );
  });

  test('unknown value is offline', () {
    expect(NetworkHelper.isOnline('nope'), isFalse);
  });
}
