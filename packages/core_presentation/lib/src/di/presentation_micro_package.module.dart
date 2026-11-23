//@GeneratedMicroModule;CorePresentationPackageModule;package:core_presentation/src/di/presentation_micro_package.module.dart
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'dart:async' as _i687;

import 'package:core_presentation/src/navigation/deep_link_manager.dart'
    as _i791;
import 'package:core_presentation/src/navigation/deep_link_manager_impl.dart'
    as _i56;
import 'package:core_presentation/src/navigation/screen_name_provider.dart'
    as _i706;
import 'package:core_presentation/src/navigation/screen_name_provider_impl.dart'
    as _i137;
import 'package:core_presentation/src/session/active_session_manager.dart'
    as _i779;
import 'package:core_presentation/src/session/active_session_manager_impl.dart'
    as _i807;
import 'package:core_utilities/core_utilities.dart' as _i873;
import 'package:injectable/injectable.dart' as _i526;

class CorePresentationPackageModule extends _i526.MicroPackageModule {
// initializes the registration of main-scope dependencies inside of GetIt
  @override
  _i687.FutureOr<void> init(_i526.GetItHelper gh) {
    gh.lazySingleton<_i791.DeepLinkManager>(() => _i56.DeepLinkManagerImpl());
    gh.lazySingleton<_i706.ScreenNameProvider>(
      () => _i137.ScreenNameProviderImpl(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i779.ActiveSessionManager>(
      () => _i807.ActiveSessionManagerImpl(gh<_i873.TimeUtilsProvider>()),
      dispose: (i) => i.dispose(),
    );
  }
}
