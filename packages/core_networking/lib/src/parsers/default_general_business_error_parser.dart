import 'package:injectable/injectable.dart';

import '../models/error_response.dart';
import '../models/network_error.dart';
import 'general_business_error_parser.dart';

@LazySingleton(as: GeneralBusinessErrorParser)
class DefaultGeneralBusinessErrorParser implements GeneralBusinessErrorParser {
  const DefaultGeneralBusinessErrorParser();

  @override
  GeneralNetworkError? parse(ErrorResponse errorResponse) => null;
}
