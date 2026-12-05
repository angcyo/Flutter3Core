// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lib_geo_ip_bean.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LibGeoIpBean _$LibGeoIpBeanFromJson(Map<String, dynamic> json) => LibGeoIpBean()
  ..region = json['region'] as String?
  ..country = json['country'] as String?
  ..organization = json['organization'] as String?
  ..regionCode = json['region_code'] as String?
  ..countryCode = json['country_code'] as String?
  ..isp = json['isp'] as String?
  ..city = json['city'] as String?
  ..asnOrganization = json['asn_organization'] as String?
  ..postalCode = json['postal_code'] as String?
  ..asn = (json['asn'] as num?)?.toInt()
  ..offset = (json['offset'] as num?)?.toInt()
  ..timezone = json['timezone'] as String?
  ..ip = json['ip'] as String?
  ..continentCode = json['continent_code'] as String?
  ..latitude = (json['latitude'] as num?)?.toDouble()
  ..longitude = (json['longitude'] as num?)?.toDouble()
  ..countryName = json['country_name'] as String?;

Map<String, dynamic> _$LibGeoIpBeanToJson(LibGeoIpBean instance) =>
    <String, dynamic>{
      'region': ?instance.region,
      'country': ?instance.country,
      'organization': ?instance.organization,
      'region_code': ?instance.regionCode,
      'country_code': ?instance.countryCode,
      'isp': ?instance.isp,
      'city': ?instance.city,
      'asn_organization': ?instance.asnOrganization,
      'postal_code': ?instance.postalCode,
      'asn': ?instance.asn,
      'offset': ?instance.offset,
      'timezone': ?instance.timezone,
      'ip': ?instance.ip,
      'continent_code': ?instance.continentCode,
      'latitude': ?instance.latitude,
      'longitude': ?instance.longitude,
      'country_name': ?instance.countryName,
    };
