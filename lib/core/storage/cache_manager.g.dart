// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cache_manager.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for CacheManager

@ProviderFor(cacheManager)
final cacheManagerProvider = CacheManagerProvider._();

/// Provider for CacheManager

final class CacheManagerProvider
    extends
        $FunctionalProvider<
          AsyncValue<CacheManager>,
          CacheManager,
          FutureOr<CacheManager>
        >
    with $FutureModifier<CacheManager>, $FutureProvider<CacheManager> {
  /// Provider for CacheManager
  CacheManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cacheManagerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cacheManagerHash();

  @$internal
  @override
  $FutureProviderElement<CacheManager> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CacheManager> create(Ref ref) {
    return cacheManager(ref);
  }
}

String _$cacheManagerHash() => r'e6839b47843771953a06a08ec7aa56f77898e51b';
