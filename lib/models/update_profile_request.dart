class UpdateProfileRequest {
  final String name;

  UpdateProfileRequest({required this.name});

  Map<String, dynamic> toJson() => {'name': name};
}
