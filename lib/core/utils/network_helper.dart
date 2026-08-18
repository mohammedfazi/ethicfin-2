import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkHelper {
  static bool isOnline(dynamic result) {
    if (result is List<ConnectivityResult>) {
      return result.any((item) => item != ConnectivityResult.none);
    }
    if (result is ConnectivityResult) {
      return result != ConnectivityResult.none;
    }
    return false;
  }

  static Future<bool> hasNetwork() async {
    try {
      final result = await Connectivity().checkConnectivity();
      return isOnline(result);
    } catch (_) {
      return false;
    }
  }
}
