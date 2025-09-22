// app_opener_helper.dart
import 'package:device_apps/device_apps.dart';

class AppOpenerHelper {
  static final Map<String, String> _carModelApps = {
    'GTR': 'com.DefaultCompany.GTR2',
    'ESCALADE': 'com.DefaultCompany.Escalade2',
    'TRX': 'com.DefaultCompany.TRX',
    // Agrega más modelos según necesites
  };

  static Future<bool> openCarModelApp(String carName) async {
    final cleanCarName = carName.replaceAll(RegExp(r'[0-9]'), '').trim().toUpperCase();

    String? packageName;

    // Buscar coincidencia exacta primero
    if (_carModelApps.containsKey(cleanCarName)) {
      packageName = _carModelApps[cleanCarName];
    } else {
      // Buscar coincidencia parcial
      for (var key in _carModelApps.keys) {
        if (cleanCarName.contains(key)) {
          packageName = _carModelApps[key];
          break;
        }
      }
    }

    if (packageName == null) return false;

    final isInstalled = await DeviceApps.isAppInstalled(packageName);
    if (isInstalled) {
      return await DeviceApps.openApp(packageName);
    }
    return false;
  }

  static bool has3DModelApp(String carName) {
    final cleanCarName = carName.replaceAll(RegExp(r'[0-9]'), '').trim().toUpperCase();
    return _carModelApps.keys.any((key) => cleanCarName.contains(key));
  }
}