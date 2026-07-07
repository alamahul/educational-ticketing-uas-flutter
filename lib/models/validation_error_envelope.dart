class ValidationErrorEnvelope {
  final String message;
  final Map<String, List<String>>? errors;

  ValidationErrorEnvelope({required this.message, this.errors});

  factory ValidationErrorEnvelope.fromJson(Map<String, dynamic> json) {
    return ValidationErrorEnvelope(
      message: json['message'] as String,
      errors: (json['errors'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(k, (v as List).cast<String>()),
      ),
    );
  }
}
