import 'package:equatable/equatable.dart';

/// API message field that may arrive as a plain [String], map, or list.
class FlexibleMessage extends Equatable {
  const FlexibleMessage({
    this.text,
    this.details = const <String, dynamic>{},
  });

  final String? text;
  final Map<String, dynamic> details;

  factory FlexibleMessage.fromJson(Object? json) {
    if (json == null) return const FlexibleMessage();
    if (json is String) return FlexibleMessage(text: json);
    if (json is Map<String, dynamic>) {
      final rawText = json['message'] ?? json['text'] ?? json['description'];
      return FlexibleMessage(
        text: rawText?.toString(),
        details: Map<String, dynamic>.unmodifiable(json),
      );
    }
    if (json is List) {
      return FlexibleMessage(text: json.map((e) => e.toString()).join(', '));
    }
    return FlexibleMessage(text: json.toString());
  }

  Object? toJson() => details.isNotEmpty ? details : text;

  @override
  List<Object?> get props => [text, details];
}
