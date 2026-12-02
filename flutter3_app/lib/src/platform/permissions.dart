part of '../../flutter3_app.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2024/11/05
///
/// 平台权限相关处理
abstract class Permissions {
  //region 蓝牙相关权限

  /// 蓝牙的基础权限
  static final bluetoothPermissions = isIos
      ? [Permission.bluetooth] // iOS 只需要申请通用蓝牙权限
      : [
          // 如果 Android 版本低于 12，或者需要精确定位，请加上这一行
          Permission.location,
          /*Permission.bluetooth,*/
          // API: 36+ 不需要这个权限
          Permission.bluetoothScan,
          Permission.bluetoothConnect,
          Permission.bluetoothAdvertise,
        ];

  /// 是否有蓝牙权限
  @PlatformFlag("Android iOS web Windows")
  static Future<bool> hasBluetoothPermissions() async {
    if (isDesktopOrWeb) {
      return true;
    }
    final list = await Future.wait(bluetoothPermissions.map((e) => e.status));
    assert(() {
      l.d('[Bluetooth]权限状态:$list');
      return true;
    }());
    return list.all((element) => element.isGranted);
  }

  /// 请求蓝牙权限
  /// ```
  /// // You can request multiple permissions at once.
  /// Map<Permission, PermissionStatus> statuses = await [
  ///   Permission.location,
  ///   Permission.bluetooth,
  /// ].request();
  /// print(statuses[Permission.location]);
  /// print(statuses[Permission.bluetooth]);
  /// ```
  /// [openAppSettings]打开应用设置页面
  static Future<Map<Permission, PermissionStatus>>
  requestBluetoothPermissions() async {
    //debugger();
    final result = await bluetoothPermissions.request();
    assert(() {
      l.d('[Bluetooth]请求权限返回:$result');
      return true;
    }());
    return result;
  }

  //endregion 蓝牙相关权限

  //region Wifi相关权限

  /// 获取wifi名称需要的权限
  static final wifiPermissions = [Permission.location];

  /// 是否有Wifi权限
  static Future<bool> hasWifiPermissions() async {
    if (isDesktopOrWeb) {
      return true;
    }
    final list = await Future.wait(wifiPermissions.map((e) => e.status));
    assert(() {
      l.d('[Wifi]权限状态:$list');
      return true;
    }());
    return list.all((element) => element.isGranted);
  }

  /// 请求Wifi权限
  static Future<Map<Permission, PermissionStatus>>
  requestWifiPermissions() async {
    final result = await wifiPermissions.request();
    assert(() {
      l.d('[Wifi]请求权限返回:$result');
      return true;
    }());
    return result;
  }

  //endregion Wifi相关权限

  //region 相机相关权限

  /// 获取相机需要的权限
  static final cameraPermissions = [Permission.camera];

  /// 是否有相机权限
  static Future<bool> hasCameraPermissions() async {
    if (isDesktopOrWeb) {
      return true;
    }
    final list = await Future.wait(cameraPermissions.map((e) => e.status));
    assert(() {
      l.d('[Camera]权限状态:$list');
      return true;
    }());
    return list.all((element) => element.isGranted);
  }

  /// 请求相机权限
  static Future<Map<Permission, PermissionStatus>>
  requestCameraPermissions() async {
    final result = await cameraPermissions.request();
    assert(() {
      l.d('[Camera]请求权限返回:$result');
      return true;
    }());
    return result;
  }

  //endregion 相机相关权限

  //region 平台权限

  /// Android平台 忽略电池优化
  ///
  /// https://developer.android.com/training/monitoring-device-state/doze-standby#exemption-cases
  ///
  /// ```
  /// <uses-permission  android:name="android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS"/>
  /// ```
  @PlatformFlag("Android")
  static Future<PermissionStatus> requestIgnoreBatteryOptimizations() async {
    if (!isAndroid) {
      return PermissionStatus.denied;
    }
    final result = await Permission.ignoreBatteryOptimizations.request();
    assert(() {
      l.d('[IgnoreBattery]请求权限返回:$result');
      return true;
    }());
    return result;
  }

  //endregion 平台权限

  //region ACCESS_LOCAL_NETWORK

  /// 是否有[Permission.accessLocalNetwork]权限
  static Future<bool> hasAccessLocalNetworkPermissions() async {
    if (!isAndroid) {
      return true;
    }
    return Permission.accessLocalNetwork.status.isGranted;
  }

  /// # Android 17 / API 37
  /// https://developer.android.google.cn/privacy-and-security/local-network-permission?hl=zh-cn#android-17-enforcement
  /// ```
  /// [NsdError] NsdError (message: "register: Missing local network permission", cause: internalError)
  /// ```
  ///
  /// ```
  /// <uses-permission android:name="android.permission.ACCESS_LOCAL_NETWORK" />
  /// ```
  @PlatformFlag("Android")
  static Future<PermissionStatus> requestAccessLocalNetwork() async {
    if (!isAndroid) {
      return PermissionStatus.granted;
    }
    final result = await Permission.accessLocalNetwork.request();
    assert(() {
      l.d('[AccessLocalNetwork]请求权限返回:$result');
      return true;
    }());
    return result;
  }

  //region ACCESS_LOCAL_NETWORK
}
