# `core_utilities` (Pure Dart)

Single-responsibility pure-Dart utilities package with zero Flutter SDK dependency.

## Key Components

| Component | Responsibility |
| --- | --- |
| `EnvironmentType`, `ConfigurationManager`, `ConfigurationKey` | Typed runtime flags & environment tiers |
| `LocaleManager`, `Language` | Active language & RTL observation |
| `GlobalErrorBus`, `GlobalErrorSender`, `GlobalErrorReceiver` | Cross-cutting app error broadcast bus (ISP-segregated) |
| `TimeUtilsProvider` | Injectable clock & `DateFormat` parsing/formatting |
| `RandomizationProvider` | Secure random bytes, UUID v4, alphanumeric tokens |
| `NumberFormattingProvider` | Locale-aware decimal, currency, compact formatting & parsing |
| Extensions | `CoreStringX`, `CoreNumX`, `CoreIterableX`, `CoreListX`, `CoreDateTimeX`, `CoreDurationX`, `CoreUint8ListX`, `CoreEnumLookupX` |

## DI Registration

Include `ExternalModule(CoreUtilitiesPackageModule)` in your app's `@InjectableInit`.

## Usage Examples

### 1. Runtime Configuration (`ConfigurationManager`)
```dart
import 'package:core_utilities/core_utilities.dart';

// Define domain-specific keys in your app (never inside core)
abstract final class AppConfigKeys {
  static const environment = ConfigurationKey('environment');
  static const maxRetries = ConfigurationKey('max_retries');
  static const enableBeta = ConfigurationKey('enable_beta');
}

void setupConfig(ConfigurationManager config) {
  config.setAll({
    AppConfigKeys.environment: EnvironmentType.staging,
    AppConfigKeys.maxRetries: 3,
    AppConfigKeys.enableBeta: true,
  });

  final retries = config.getOrDefault<int>(AppConfigKeys.maxRetries, 1);
  final env = config.get<EnvironmentType>(AppConfigKeys.environment);
  if (env?.isDebugFriendly ?? false) {
    // Enable verbose diagnostics
  }
}
```

### 2. Locale & RTL Observation (`LocaleManager`)
```dart
final localeManager = sl<LocaleManager>();

localeManager.languageStream.listen((language) {
  // Trigger app Locale rebuild
});

localeManager.setLanguage(Language.arabic);
final isRtl = localeManager.isRtl; // true
final header = localeManager.languageCode; // 'ar'
```

### 3. Global Error Bus (`GlobalErrorSender` / `GlobalErrorReceiver`)
```dart
// Producer (e.g., interceptor or service) only depends on GlobalErrorSender
void notifyMaintenance(GlobalErrorSender sender) {
  sender.emitError(
    const GlobalErrorEvent(
      code: 'MAINTENANCE_MODE',
      message: 'Service is temporarily unavailable.',
    ),
  );
}

// Root UI widget only depends on GlobalErrorReceiver
StreamSubscription<GlobalErrorEvent> listenGlobalErrors(
  GlobalErrorReceiver receiver,
) {
  return receiver.errors.listen((event) {
    if (event.code == 'NETWORK_SESSION_EXPIRED') {
      // Redirect user to login
    }
  });
}
```

### 4. Injectable Providers & Extensions
```dart
final time = sl<TimeUtilsProvider>();
final formattedDate = time.format(
  time.now(),
  pattern: DateTimeFormatPattern.displayDate.pattern,
);

final random = sl<RandomizationProvider>();
final correlationId = random.generateUuidV4();

final numbers = sl<NumberFormattingProvider>();
final price = numbers.formatCurrency(1250.5, symbol: r'$', locale: 'en_US');

// Extensions
final masked = '4111111111111234'.mask(visibleStart: 4, visibleEnd: 4); // '4111********1234'
final timerLabel = const Duration(minutes: 1, seconds: 5).toMmSs(); // '01:05'
final chunks = [1, 2, 3, 4, 5].chunked(2); // [[1, 2], [3, 4], [5]]
```
