import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'lib_geo_ip_bean.g.dart';

/// ip地址对应的信息
///
/// ```
/// {
///     "region": "Vienna",
///     "organization": "Datacamp",
///     "region_code": "9",
///     "isp": "Datacamp",
///     "city": "Vienna",
///     "asn_organization": "Datacamp Limited",
///     "postal_code": "1010",
///     "asn": 212238,
///     "latitude": 48.2049,
///     "ip": "187.15.156.99",
///     "continent_code": "EU",
///     "offset": 3600,
///     "country": "Austria",
///     "timezone": "Europe/Vienna",
///     "country_code": "AT",
///     "longitude": 16.3662
/// }
/// ```
/// https://ip.sb/api/
/// https://api.ip.sb/geoip/45.145.154.229
@JsonSerializable(includeIfNull: false, explicitToJson: true)
class LibGeoIpBean with Equatable {
  /// 地区名称
  String? region;

  /// 国家/地区名称
  String? country;

  /// 组织名称
  String? organization;

  /// 州/地区代码（美国与加拿大用 ISO 3166-2，其他地区用 FIPS 10-4）
  @JsonKey(name: 'region_code')
  String? regionCode;

  /// 两位 ISO 3166-1 alpha-2 国家/地区代码
  @JsonKey(name: 'country_code')
  String? countryCode;

  /// ISP 名称
  String? isp;

  /// 城市名称
  String? city;

  /// 持有该 ASN 的组织
  @JsonKey(name: 'asn_organization')
  String? asnOrganization;

  /// 邮政编码
  @JsonKey(name: 'postal_code')
  String? postalCode;

  /// 自治系统号（ASN）
  int? asn;

  /// 相对 UTC 的偏移（秒）
  int? offset;

  /// 时区
  String? timezone;

  /// 访问者 IP，或你查询的 IP
  String? ip;

  /// 两位大洲代码
  @JsonKey(name: 'continent_code')
  String? continentCode;

  /// 纬度
  double? latitude;

  /// 经度
  double? longitude;

  //--非标准

  /// 国家名称
  @JsonKey(name: 'country_name')
  String? countryName;

  //--

  /// 国家旗帜svg
  /// https://flagpedia.asia/download/api
  String? get countryFlagSvg => countryCode == null
      ? null
      : "https://flagcdn.com/${countryCode!.toLowerCase()}.svg";

  /// 国家旗帜png
  /// - 4:3 的比例 20x15 32x24 40x30 80x60
  /// https://flagpedia.asia/download/api
  String? get countryFlagPng => countryCode == null
      ? null
      : "https://flagcdn.com/40x30/${countryCode!.toLowerCase()}.png";

  LibGeoIpBean();

  factory LibGeoIpBean.fromJson(Map<String, dynamic> json) =>
      _$LibGeoIpBeanFromJson(json);

  Map<String, dynamic> toJson() => _$LibGeoIpBeanToJson(this);

  @override
  String toString() => toJson().toString();

  @override
  List<Object?> get props => [ip];
}
