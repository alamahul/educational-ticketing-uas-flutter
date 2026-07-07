class ErrorEnvelope {
  final String message;

  ErrorEnvelope({required this.message});

  factory ErrorEnvelope.fromJson(Map<String, dynamic> json) {
    return ErrorEnvelope(message: json['message'] as String);
  }
}
