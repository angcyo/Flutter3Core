part of '../flutter3_http.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/07/16
///
/// 一些公开的Api
class PubApis {
  PubApis._();

  /// 不同语言对应的国家语言映射
  static final Map<String, Map<String, String>> countryCodeFlagMap = {};

  /// 获取国家代码对应的国家名称
  /// - [countryCode]国家代码 https://countrycode.org/
  ///   - "ca": "加拿大",
  ///   - "us": "美国",
  ///   - "cn": "中国",
  ///   - "jp": "日本",
  ///   - "kr": "韩国",
  ///   - "tw": "台灣", // "tw": "中華民國",
  ///   - "hk": "中国香港",
  /// - [languageCode]语言代码 https://i18ns.com/languagecode.html
  ///   - "zh": "中文",
  ///   - "en": "English",
  ///   - "ja": "日本",
  ///   - "ko": "한국어",
  ///   - "fr": "Français",
  ///   - "de": "Deutsch",
  ///
  /// https://flagicons.lipis.dev/
  /// https://flagpedia.asia/
  static Future<String?> countryCodeToCountryName(
    String? countryCode, {
    String? languageCode,
    bool? showErrorToast = true,
    bool? throwError = false,
  }) async {
    languageCode ??= "zh";
    final cache = countryCodeFlagMap[languageCode];
    if (cache != null) {
      return cache[countryCode];
    }
    final url = "https://flagcdn.com/$languageCode/codes.json";
    Map<String, dynamic>? map;
    await url.dioGetString().http(
      (data, error) {
        if (data is String) {
          map = jsonDecode(data);
          countryCodeFlagMap[languageCode!] = map!.map(
            (key, value) => MapEntry(key, value.toString()),
          );
        }
      },
      showErrorToast: showErrorToast,
      throwError: throwError,
    );
    return map?[countryCode];
  }

  /// 获取ip对应的信息
  ///
  /// 速率限制
  /// 免费 API 对每个 IP 地址的限制是每分钟 100 次请求（每秒最多 5 次），个人项目和轻量集成完全够用。
  /// 如果需要更高的额度、API 密钥，或者要用在商业产品里，可以看看我们的 套餐，或联系我们做定制。
  ///
  /// ```
  /// {
  ///     "country": "Singapore",
  ///     "organization": "Wap.ac",
  ///     "country_code": "SG",
  ///     "isp": "Wap.ac",
  ///     "asn_organization": "WAP.AC LLC",
  ///     "asn": 401443,
  ///     "offset": 28800,
  ///     "timezone": "Asia/Singapore",
  ///     "latitude": 1.3667,
  ///     "ip": "45.145.154.229",
  ///     "continent_code": "AS",
  ///     "longitude": 103.8
  /// }
  ///
  /// {
  ///   "country" : "China",
  ///   "organization" : "China Telecom",
  ///   "country_code" : "CN",
  ///   "isp" : "China Telecom",
  ///   "region" : "Guangdong",
  ///   "asn_organization" : "Chinanet",
  ///   "region_code" : "GD",
  ///   "asn" : 4134,
  ///   "city" : "Shenzhen",
  ///   "offset" : 28800,
  ///   "timezone" : "Asia/Shanghai",
  ///   "latitude" : 22.5455,
  ///   "ip" : "113.110.215.124",
  ///   "continent_code" : "AS",
  ///   "longitude" : 114.0683
  /// }
  /// ```
  static Future<LibGeoIpBean?> getGeoIpInfo(
    String? ip, {
    bool? showErrorToast = true,
    bool? throwError = false,
  }) async {
    final url = "https://api.ip.sb/geoip/$ip";
    LibGeoIpBean? result;
    await url
        .dioGetString(
          headers: {
            // 伪装成标准的 Chrome 浏览器 User-Agent
            'User-Agent':
                'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            'Accept': 'application/json',
          },
        )
        .http(
          (data, error) {
            if (data is String) {
              result = LibGeoIpBean.fromJson(jsonDecode(data));
              final countryCode = result?.countryCode;
              if (countryCode != null) {
                countryCodeToCountryName(countryCode.toLowerCase()).get((
                  value,
                  error,
                ) {
                  if (value is String) {
                    result?.countryName = value;
                  }
                });
              }
            }
          },
          showErrorToast: showErrorToast,
          throwError: throwError,
        );
    return result;
  }
}

extension PubApisStringEx on String {
  /// 极短的代码把任意的 country_code 动态转换为 Emoji 国旗
  String get countryCodeToEmoji {
    final countryCode = this;
    // 转换为大写并确保长度为 2
    final String code = countryCode.toUpperCase();
    if (code.length != 2) return "";

    // 0x1F1E6 - 0x41 = 0x1F1A5
    final int base = 0x1F1A5;

    final int firstChar = code.codeUnitAt(0) + base;
    final int secondChar = code.codeUnitAt(1) + base;

    return String.fromCharCode(firstChar) + String.fromCharCode(secondChar);
  }

  /// 获取ip对应信息
  @httpMask
  Future<LibGeoIpBean?> get geoIpInfo async => PubApis.getGeoIpInfo(this);
  @httpMask
  Future<LibGeoIpBean?> get geoIpInfoOrError async =>
      PubApis.getGeoIpInfo(this, showErrorToast: false, throwError: true);
}
