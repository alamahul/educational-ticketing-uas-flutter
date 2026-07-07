class VenueDetail {
  final int id;
  final String name;
  final String address;
  final String city;

  VenueDetail({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
  });

  factory VenueDetail.fromJson(Map<String, dynamic> json) {
    return VenueDetail(
      id: json['id'] as int,
      name: json['name'] as String,
      address: json['address'] as String,
      city: json['city'] as String,
    );
  }
}
