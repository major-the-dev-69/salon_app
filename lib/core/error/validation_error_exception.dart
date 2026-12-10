import 'app_exception.dart';

class ValidationErrorException extends AppException {
  final Map<String, dynamic> validationErrors;

  ValidationErrorException({
    required this.validationErrors,
    String? message,
  }) : super(
          message ??
              (validationErrors.values.isNotEmpty
                  ? validationErrors.values.first.toString()
                  : 'Validation failed'),
          statusCode: 422,
        );
}
