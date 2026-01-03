// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_User _$UserFromJson(Map<String, dynamic> json) => _User(
  id: json['id'] as String,
  email: json['email'] as String,
  displayName: json['displayName'] as String?,
  photoUrl: json['photoUrl'] as String?,
  phoneNumber: json['phoneNumber'] as String?,
  isEmailVerified: json['isEmailVerified'] as bool? ?? false,
  isPhoneVerified: json['isPhoneVerified'] as bool? ?? false,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
  lastLoginAt: json['lastLoginAt'] == null
      ? null
      : DateTime.parse(json['lastLoginAt'] as String),
  primaryProvider:
      $enumDecodeNullable(_$AuthProviderEnumMap, json['primaryProvider']) ??
      AuthProvider.email,
  linkedProviders:
      (json['linkedProviders'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$AuthProviderEnumMap, e))
          .toList() ??
      const [],
  providerData: json['providerData'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$UserToJson(_User instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'displayName': instance.displayName,
  'photoUrl': instance.photoUrl,
  'phoneNumber': instance.phoneNumber,
  'isEmailVerified': instance.isEmailVerified,
  'isPhoneVerified': instance.isPhoneVerified,
  'createdAt': instance.createdAt?.toIso8601String(),
  'lastLoginAt': instance.lastLoginAt?.toIso8601String(),
  'primaryProvider': _$AuthProviderEnumMap[instance.primaryProvider]!,
  'linkedProviders': instance.linkedProviders
      .map((e) => _$AuthProviderEnumMap[e]!)
      .toList(),
  'providerData': instance.providerData,
};

const _$AuthProviderEnumMap = {
  AuthProvider.email: 'email',
  AuthProvider.phone: 'phone',
  AuthProvider.google: 'google',
  AuthProvider.apple: 'apple',
  AuthProvider.anonymous: 'anonymous',
};
