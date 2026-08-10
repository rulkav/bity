// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credentials_loader.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Credentials _$CredentialsFromJson(Map<String, dynamic> json) => _Credentials(
  appName: json['appName'] as String,
  apiBaseUrl: json['apiBaseUrl'] as String,
  refreshTokenPath: json['refreshTokenPath'] as String?,
  refreshTokenRequestField:
      json['refreshTokenRequestField'] as String? ?? 'refreshToken',
  accessTokenResponseField:
      json['accessTokenResponseField'] as String? ?? 'accessToken',
  refreshTokenResponseField:
      json['refreshTokenResponseField'] as String? ?? 'refreshToken',
);

Map<String, dynamic> _$CredentialsToJson(_Credentials instance) =>
    <String, dynamic>{
      'appName': instance.appName,
      'apiBaseUrl': instance.apiBaseUrl,
      'refreshTokenPath': instance.refreshTokenPath,
      'refreshTokenRequestField': instance.refreshTokenRequestField,
      'accessTokenResponseField': instance.accessTokenResponseField,
      'refreshTokenResponseField': instance.refreshTokenResponseField,
    };
