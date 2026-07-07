class NullEnvelope {
  final dynamic data;
  final String message;

  NullEnvelope({this.data, required this.message});

  factory NullEnvelope.fromJson(Map<String, dynamic> json) {
    return NullEnvelope(
      data: json['data'],
      message: json['message'] as String,
    );
  }
}
