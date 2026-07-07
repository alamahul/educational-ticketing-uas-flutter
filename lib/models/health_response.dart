class HealthResponse {
  final HealthData? data;
  final String message;

  HealthResponse({this.data, required this.message});

  factory HealthResponse.fromJson(Map<String, dynamic> json) {
    return HealthResponse(
      data: json['data'] != null
          ? HealthData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
      message: json['message'] as String,
    );
  }
}

class HealthData {
  final String status;

  HealthData({required this.status});

  factory HealthData.fromJson(Map<String, dynamic> json) {
    return HealthData(status: json['status'] as String);
  }
}
