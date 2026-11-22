import 'package:core_screen_name_provider/core_screen_name_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ScreenNameProviderImpl', () {
    test('tracks, streams, and clears screen names', () async {
      final provider = ScreenNameProviderImpl();
      final emitted = <String?>[];
      final sub = provider.screenNameStream.listen(emitted.add);

      expect(provider.getCurrentScreenName(), isNull);
      provider.setScreenName('HomeScreen');
      expect(provider.getCurrentScreenName(), 'HomeScreen');

      provider.setScreenName('HomeScreen'); // duplicate ignored
      provider.setScreenName('SettingsScreen');
      provider.clearCurrentScreenName();
      expect(provider.getCurrentScreenName(), isNull);

      await Future<void>.delayed(Duration.zero);
      expect(emitted, ['HomeScreen', 'SettingsScreen', null]);

      await sub.cancel();
      await provider.dispose();
    });

    test('RouteScreenNameObserver updates provider on push and pop', () {
      final provider = ScreenNameProviderImpl();
      final observer = RouteScreenNameObserver(provider);

      final homeRoute = MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/home'),
        builder: (_) => const SizedBox.shrink(),
      );
      final detailsRoute = MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/details'),
        builder: (_) => const SizedBox.shrink(),
      );

      observer.didPush(homeRoute, null);
      expect(provider.getCurrentScreenName(), '/home');

      observer.didPush(detailsRoute, homeRoute);
      expect(provider.getCurrentScreenName(), '/details');

      observer.didPop(detailsRoute, homeRoute);
      expect(provider.getCurrentScreenName(), '/home');
    });
  });
}
