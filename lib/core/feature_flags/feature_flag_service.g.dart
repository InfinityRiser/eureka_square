// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feature_flag_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for FeatureFlagService

@ProviderFor(featureFlagService)
final featureFlagServiceProvider = FeatureFlagServiceProvider._();

/// Provider for FeatureFlagService

final class FeatureFlagServiceProvider
    extends
        $FunctionalProvider<
          FeatureFlagService,
          FeatureFlagService,
          FeatureFlagService
        >
    with $Provider<FeatureFlagService> {
  /// Provider for FeatureFlagService
  FeatureFlagServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'featureFlagServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$featureFlagServiceHash();

  @$internal
  @override
  $ProviderElement<FeatureFlagService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FeatureFlagService create(Ref ref) {
    return featureFlagService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeatureFlagService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeatureFlagService>(value),
    );
  }
}

String _$featureFlagServiceHash() =>
    r'6efdd1a2021b91c47b0200299eff1007f038f543';

/// Provider to check if a specific feature is enabled

@ProviderFor(featureEnabled)
final featureEnabledProvider = FeatureEnabledFamily._();

/// Provider to check if a specific feature is enabled

final class FeatureEnabledProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Provider to check if a specific feature is enabled
  FeatureEnabledProvider._({
    required FeatureEnabledFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'featureEnabledProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$featureEnabledHash();

  @override
  String toString() {
    return r'featureEnabledProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as String;
    return featureEnabled(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FeatureEnabledProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$featureEnabledHash() => r'c4855d0049e56c26a6b8d518fc5520b65fc17a89';

/// Provider to check if a specific feature is enabled

final class FeatureEnabledFamily extends $Family
    with $FunctionalFamilyOverride<bool, String> {
  FeatureEnabledFamily._()
    : super(
        retry: null,
        name: r'featureEnabledProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Provider to check if a specific feature is enabled

  FeatureEnabledProvider call(String featureKey) =>
      FeatureEnabledProvider._(argument: featureKey, from: this);

  @override
  String toString() => r'featureEnabledProvider';
}
