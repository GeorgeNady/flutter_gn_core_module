import 'package:core_persistence/core_persistence.dart';

import 'fake_time_utils_provider.dart';

/// Controllable in-memory [CachingManager] fake.
class FakeCachingManager extends InMemoryCachingManagerImpl {
  FakeCachingManager({FakeTimeUtilsProvider? clock})
      : super(clock ?? FakeTimeUtilsProvider());
}
