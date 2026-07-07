class VenueListRef {
  final int id;
  final String name;
  final String city;

  VenueListRef({required this.id, required this.name, required this.city});

  factory VenueListRef.fromJson(Map<String, dynamic> json) {
    return VenueListRef(
      id: json['id'] as int,
      name: json['name'] as String,
      city: json['city'] as String,
    );
  }
}
