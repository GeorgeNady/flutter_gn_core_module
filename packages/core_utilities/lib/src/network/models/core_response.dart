import 'package:equatable/equatable.dart';

import 'flexible_message.dart';

/// Default domain-agnostic API response envelope.
///
/// Consuming apps with custom envelopes can plug a custom parser into
/// `core_networking` without modifying this class.
class CoreResponse<T> extends Equatable {
  const CoreResponse({
    this.code,
    this.data,
    this.message,
    this.errors = const <String, String>{},
  });

  final int? code;
  final T? data;
  final FlexibleMessage? message;
  final Map<String, String> errors;

  factory CoreResponse.fromJson(
    Map<String, dynamic> json,
    T? Function(Object? json) fromJsonT,
  ) {
    final rawCode = json['code'] ?? json['businessCode'] ?? json['statusCode'];
    final rawErrors = json['errors'];
    final parsedErrors = <String, String>{};
    if (rawErrors is Map) {
      rawErrors.forEach((k, v) {
        if (v != null) {
          parsedErrors[k.toString()] = v.toString();
        }
      });
    }

    return CoreResponse<T>(
      code: rawCode is int ? rawCode : int.tryParse(rawCode?.toString() ?? ''),
      data: json.containsKey('data') && json['data'] != null
          ? fromJsonT(json['data'])
          : null,
      message: json.containsKey('message')
          ? FlexibleMessage.fromJson(json['message'])
          : null,
      errors: Map<String, String>.unmodifiable(parsedErrors),
    );
  }

  Map<String, dynamic> toJson(Object? Function(T value) toJsonT) =>
      <String, dynamic>{
        if (code != null) 'code': code,
        if (data != null) 'data': toJsonT(data as T),
        if (message != null) 'message': message!.toJson(),
        if (errors.isNotEmpty) 'errors': errors,
      };

  @override
  List<Object?> get props => [code, data, message, errors];
}
