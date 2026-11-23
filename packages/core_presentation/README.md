# `core_presentation`

Single-responsibility Flutter presentation package: BLoC architecture, screen tracking, Flutter lifecycle session timeouts, UI events, and deep link resolution.

## Key Components

| Component | Path | Responsibility |
| --- | --- | --- |
| `BaseBloc<E, SE, S>`, `BaseEvent`, `BaseSideEffect`, `BaseState` | `src/state_management/bloc/` | BLoC base with reactive state + one-shot `sideEffects` broadcast stream |
| `StatelessBlocWidget`, `StatefulBlocWidget`, `StatefulBlocWidgetState`, `BlocSideEffectListener` | `src/state_management/bloc_widgets/` | Ergonomic Flutter widget bindings |
| `ScreenNameProvider` & `RouteScreenNameObserver` | `src/navigation/` | Active route tracking for analytics, crash logs, and headers |
| `ActiveSessionManager` & `SessionTimeoutScope` | `src/session/` | Automatic Flutter `AppLifecycleListener` + pointer-activity session timeouts |
| `DeepLinkManager`, `DeepLinkMatcher`, `DeepLinkRoute` | `src/navigation/` | Router-agnostic deep link resolution & deferred post-login buffer |
| `GeneralUIEvent`, `GeneralUIEventHandler`, `UiMode` | `src/events/` | Cross-cutting UI event contracts & theme mode enum |

## DI Registration

Include `ExternalModule(CorePresentationPackageModule)` in your app's `@InjectableInit`.

## Usage Examples

### 1. `BaseBloc` + `BlocSideEffectListener` + `StatelessBlocWidget`
```dart
import 'package:core_domain/core_domain.dart';
import 'package:core_presentation/core_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Events
sealed class LoginEvent extends BaseEvent {
  const LoginEvent();
}

final class SubmitLogin extends LoginEvent {
  const SubmitLogin(this.email, this.password);
  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

// One-shot side effects (navigation, toast, snackbar)
sealed class LoginSideEffect extends BaseSideEffect {
  const LoginSideEffect();
}

final class NavigateHome extends LoginSideEffect {
  const NavigateHome();
}

final class ShowErrorSnackBar extends LoginSideEffect {
  const ShowErrorSnackBar(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

// Immutable state
final class LoginState extends BaseState {
  const LoginState({this.isLoading = false});
  final bool isLoading;

  @override
  List<Object?> get props => [isLoading];
}

// BLoC
class LoginBloc extends BaseBloc<LoginEvent, LoginSideEffect, LoginState> {
  LoginBloc(this._loginUseCase) : super(const LoginState()) {
    on<SubmitLogin>(_onSubmit);
  }

  final CoreResultUseCase<(String, String), void> _loginUseCase;

  Future<void> _onSubmit(SubmitLogin event, Emitter<LoginState> emit) async {
    emit(const LoginState(isLoading: true));
    final result = await _loginUseCase((event.email, event.password));
    emit(const LoginState(isLoading: false));

    result.fold(
      onSuccess: (_) => emitSideEffect(const NavigateHome()),
      onFailure: (failure) => emitSideEffect(
        ShowErrorSnackBar(failure.message ?? 'Login failed'),
      ),
    );
  }
}

// Widget
class LoginView extends StatelessBlocWidget<LoginBloc> {
  const LoginView({super.key});

  @override
  Widget buildWithBloc(BuildContext context, LoginBloc bloc) {
    return BlocSideEffectListener<LoginBloc, LoginSideEffect>(
      onSideEffect: (context, effect) => switch (effect) {
        NavigateHome() => Navigator.of(context).pushReplacementNamed('/home'),
        ShowErrorSnackBar(:final message) => ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message))),
      },
      child: BlocBuilder<LoginBloc, LoginState>(
        builder: (context, state) => ElevatedButton(
          onPressed: state.isLoading
              ? null
              : () => bloc.add(const SubmitLogin('a@b.com', 'pass')),
          child: const Text('Sign In'),
        ),
      ),
    );
  }
}
```

### 2. Automatic Session Timeout & Screen Tracking (`SessionTimeoutScope` + `RouteScreenNameObserver`)
```dart
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final sessionManager = sl<ActiveSessionManager>();
    final screenNameProvider = sl<ScreenNameProvider>();

    return SessionTimeoutScope(
      sessionManager: sessionManager,
      onStatusChanged: (status) {
        if (status == SessionStatus.expiringSoon) {
          // Prompt user to extend session
        } else if (status == SessionStatus.expired) {
          // Clear tokens & navigate to login
        }
      },
      child: MaterialApp(
        navigatorObservers: [
          RouteScreenNameObserver(screenNameProvider),
        ],
        home: const HomePage(),
      ),
    );
  }
}
```

### 3. Deferred Deep Linking (`DeepLinkManager`)
```dart
class OrderDeepLinkMatcher implements DeepLinkMatcher {
  @override
  DeepLinkRoute? match(Uri uri) {
    if (uri.pathSegments.length == 2 && uri.pathSegments.first == 'orders') {
      return DeepLinkRoute(
        path: '/orders/${uri.pathSegments[1]}',
        queryParameters: uri.queryParameters,
        requiresAuthentication: true,
      );
    }
    return null;
  }
}

void handleIncomingUri(Uri uri, DeepLinkManager deepLinks, bool isLoggedIn) {
  final route = deepLinks.resolve(uri);
  if (route == null) return;

  if (route.requiresAuthentication && !isLoggedIn) {
    deepLinks.storePendingLink(route); // Consume right after login succeeds
    return;
  }
  // Navigate directly to route.path
}
```
