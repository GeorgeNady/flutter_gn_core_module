import 'package:equatable/equatable.dart';

import 'flexible_message.dart';

/// Standard API error payload returned by backend services.
class ErrorResponse extends Equatable {
  const ErrorResponse({
    this.code,
    this.errorCode,
    this.message,
    this.errors = const <String, String>{},
    this.rawBody,
  });

  final int? code;
  final String? errorCode;
  final FlexibleMessage? message;
  final Map<String, String> errors;
  final Map<String, dynamic>? rawBody;

  String? get displayMessage => message?.text;

  factory ErrorResponse.fromJson(Map<String, dynamic> json) {
    final rawErrors = json['errors'];
    final parsedErrors = <String, String>{};
    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        if (value is List) {
          parsedErrors[key.toString()] =
              value.map((e) => e.toString()).join(', ');
        } else if (value != null) {
          parsedErrors[key.toString()] = value.toString();
        }
      });
    }

    final rawCode = json['code'] ?? json['businessCode'] ?? json['statusCode'];
    return ErrorResponse(
      code: rawCode is int ? rawCode : int.tryParse(rawCode?.toString() ?? ''),
      errorCode: (json['errorCode'] ?? json['error_code'])?.toString(),
      message: json.containsKey('message')
          ? FlexibleMessage.fromJson(json['message'])
          : null,
      errors: Map<String, String>.unmodifiable(parsedErrors),
      rawBody: Map<String, dynamic>.unmodifiable(json),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        if (code != null) 'code': code,
        if (errorCode != null) 'errorCode': errorCode,
        if (message != null) 'message': message!.toJson(),
        if (errors.isNotEmpty) 'errors': errors,
      };

  @override
  List<Object?> get props => [code, errorCode, message, errors];
}
