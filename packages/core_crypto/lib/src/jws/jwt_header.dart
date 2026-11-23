import 'package:equatable/equatable.dart';

/// Standard JWT/JWS header fields.
class JwtHeader extends Equatable {
  const JwtHeader({
    this.alg = 'HS256',
    this.typ = 'JWT',
    this.kid,
    this.extra = const <String, dynamic>{},
  });

  final String alg;
  final String typ;
  final String? kid;
  final Map<String, dynamic> extra;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'alg': alg,
        'typ': typ,
        if (kid != null) 'kid': kid,
        ...extra,
      };

  @override
  List<Object?> get props => [alg, typ, kid, extra];
}
