// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_preferences.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for NotificationPreferences

@ProviderFor(notificationPreferences)
final notificationPreferencesProvider = NotificationPreferencesProvider._();

/// Provider for NotificationPreferences

final class NotificationPreferencesProvider
    extends
        $FunctionalProvider<
          AsyncValue<NotificationPreferences>,
          NotificationPreferences,
          FutureOr<NotificationPreferences>
        >
    with
        $FutureModifier<NotificationPreferences>,
        $FutureProvider<NotificationPreferences> {
  /// Provider for NotificationPreferences
  NotificationPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationPreferencesHash();

  @$internal
  @override
  $FutureProviderElement<NotificationPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<NotificationPreferences> create(Ref ref) {
    return notificationPreferences(ref);
  }
}

String _$notificationPreferencesHash() =>
    r'0b7af97782c69545a15f2b448276bd2ab112c44f';

/// Provider for push enabled state

@ProviderFor(PushNotificationsEnabled)
final pushNotificationsEnabledProvider = PushNotificationsEnabledProvider._();

/// Provider for push enabled state
final class PushNotificationsEnabledProvider
    extends $AsyncNotifierProvider<PushNotificationsEnabled, bool> {
  /// Provider for push enabled state
  PushNotificationsEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pushNotificationsEnabledProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pushNotificationsEnabledHash();

  @$internal
  @override
  PushNotificationsEnabled create() => PushNotificationsEnabled();
}

String _$pushNotificationsEnabledHash() =>
    r'050ab60c93c6e1474188740e15a5c45a1e846cbe';

/// Provider for push enabled state

abstract class _$PushNotificationsEnabled extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Provider for promotional notifications state

@ProviderFor(PromotionalNotificationsEnabled)
final promotionalNotificationsEnabledProvider =
    PromotionalNotificationsEnabledProvider._();

/// Provider for promotional notifications state
final class PromotionalNotificationsEnabledProvider
    extends $AsyncNotifierProvider<PromotionalNotificationsEnabled, bool> {
  /// Provider for promotional notifications state
  PromotionalNotificationsEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'promotionalNotificationsEnabledProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$promotionalNotificationsEnabledHash();

  @$internal
  @override
  PromotionalNotificationsEnabled create() => PromotionalNotificationsEnabled();
}

String _$promotionalNotificationsEnabledHash() =>
    r'f3c0eb61fa67ab74f00a0ab4db19e572eb3c3abf';

/// Provider for promotional notifications state

abstract class _$PromotionalNotificationsEnabled extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}

/// Provider for sound enabled state

@ProviderFor(NotificationSoundEnabled)
final notificationSoundEnabledProvider = NotificationSoundEnabledProvider._();

/// Provider for sound enabled state
final class NotificationSoundEnabledProvider
    extends $AsyncNotifierProvider<NotificationSoundEnabled, bool> {
  /// Provider for sound enabled state
  NotificationSoundEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationSoundEnabledProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationSoundEnabledHash();

  @$internal
  @override
  NotificationSoundEnabled create() => NotificationSoundEnabled();
}

String _$notificationSoundEnabledHash() =>
    r'7e39e12debc39881d764280cf61da888565bbdc7';

/// Provider for sound enabled state

abstract class _$NotificationSoundEnabled extends $AsyncNotifier<bool> {
  FutureOr<bool> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
