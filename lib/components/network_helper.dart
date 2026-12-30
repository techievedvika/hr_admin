import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkHelper {
  /// Check if device is online (connectivity + real lookup)
  static Future<bool> isOnline() async {
    try {
      var connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult != ConnectivityResult.none) {
        // Extra verification with DNS lookup
        final result = await InternetAddress.lookup("google.com")
            .timeout(const Duration(seconds: 3));
        if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  /// Listen to connectivity changes
  static Stream<List<ConnectivityResult>> connectivityStream() {
    return Connectivity().onConnectivityChanged;
  }
}
