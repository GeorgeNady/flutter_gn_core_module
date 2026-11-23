import 'package:equatable/equatable.dart';

/// Parsed deep link destination independent of any specific router package.
class DeepLinkRoute extends Equatable {
  const DeepLinkRoute({
    required this.path,
    this.queryParameters = const <String, String>{},
    this.requiresAuthentication = true,
  });

  final String path;
  final Map<String, String> queryParameters;
  final bool requiresAuthentication;

  @override
  List<Object?> get props => [path, queryParameters, requiresAuthentication];
}
