class PublicConfigModel {
  PublicConfigModel({
    required this.androidMaintenanceMode,
    required this.androidForceUpdateEnable,
    required this.androidAppVersion,
    required this.androidPlayStoreUrl,

    required this.privacyPolicy,
  });

  factory PublicConfigModel.fromJson(Map<String, dynamic> json) => PublicConfigModel(
    androidMaintenanceMode: json['android_maintenance_mode'] as bool? ?? false,
    androidForceUpdateEnable: json['android_force_update_enable'] as bool? ?? false,
    androidAppVersion: json['android_app_version'] as String? ?? '',
    androidPlayStoreUrl: json['android_play_store_url'] as String? ?? '',

    privacyPolicy: json['privacy_policy'] as String? ?? '',
  );
  bool androidMaintenanceMode;
  bool androidForceUpdateEnable;
  String androidAppVersion;
  String androidPlayStoreUrl;

  String privacyPolicy;

  PublicConfigModel copyWith({
    bool? androidMaintenanceMode,
    bool? androidForceUpdateEnable,
    String? androidAppVersion,
    String? androidPlayStoreUrl,
    bool? iosMaintenanceMode,
    bool? iosForceUpdateEnable,
    String? iosAppVersion,
    String? iosAppStoreUrl,
    String? privacyPolicy,
  }) => PublicConfigModel(
    androidMaintenanceMode: androidMaintenanceMode ?? this.androidMaintenanceMode,
    androidForceUpdateEnable: androidForceUpdateEnable ?? this.androidForceUpdateEnable,
    androidAppVersion: androidAppVersion ?? this.androidAppVersion,
    androidPlayStoreUrl: androidPlayStoreUrl ?? this.androidPlayStoreUrl,

    privacyPolicy: privacyPolicy ?? this.privacyPolicy,
  );

  Map<String, dynamic> toJson() => {
    'android_maintenance_mode': androidMaintenanceMode,
    'android_force_update_enable': androidForceUpdateEnable,
    'android_app_version': androidAppVersion,
    'android_play_store_url': androidPlayStoreUrl,

    'privacy_policy': privacyPolicy,
  };
}
