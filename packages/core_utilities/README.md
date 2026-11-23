# `core_utilities` (Pure Dart)

Single-responsibility pure-Dart utilities package with zero Flutter SDK dependency.

## Key Components
- **Runtime Config**: `EnvironmentType`, `ConfigurationManager`, `ConfigurationKey`
- **Localization**: `LocaleManager`, `Language`
- **Global Errors**: `GlobalErrorBus`, `GlobalErrorSender`, `GlobalErrorReceiver`, `GlobalErrorEvent`
- **Providers**: `TimeUtilsProvider`, `RandomizationProvider`, `NumberFormattingProvider`
- **Extensions**: `CoreStringX`, `CoreNullableStringX`, `CoreNumX`, `CoreIterableX`, `CoreListX`, `CoreDateTimeX`, `CoreDurationX`, `CoreUint8ListX`, `CoreHexStringX`, `CoreEnumLookupX`

## DI Registration
Include `ExternalModule(CoreUtilitiesPackageModule)` in your app's `@InjectableInit`.
