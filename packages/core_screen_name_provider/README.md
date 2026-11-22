# `core_screen_name_provider`

Centralized tracking of the currently visible screen name for analytics, crash context, logging, and `Screen-Name` HTTP headers.

## Key Components

| Component | Purpose |
| --- | --- |
| `ScreenNameProvider` | Interface with `setScreenName`, `getCurrentScreenName`, `clearCurrentScreenName`, and `screenNameStream` |
| `ScreenNameProviderImpl` | Singleton broadcast implementation |
| `RouteScreenNameObserver` | Flutter `NavigatorObserver` that keeps `ScreenNameProvider` in sync with route transitions |

## DI Registration

Include `ExternalModule(CoreScreenNameProviderPackageModule)` in your app's `@InjectableInit`.

## Usage Example

```dart
MaterialApp(
  navigatorObservers: [
    RouteScreenNameObserver(sl<ScreenNameProvider>()),
  ],
);
```
