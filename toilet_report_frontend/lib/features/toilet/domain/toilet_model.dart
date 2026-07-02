class Toilet {
  final int id;
  final String name;
  final String building;
  final String floor;
  final String? toiletNumber;
  final String type; // pria | wanita | umum
  final String condition; // baik | rusak_ringan | rusak_berat
  final String status; // aktif | nonaktif | dalam_perbaikan
  final String? description;
  final String? photo;
  final double? latitude;
  final double? longitude;

  Toilet({
    required this.id,
    required this.name,
    required this.building,
    required this.floor,
    this.toiletNumber,
    required this.type,
    required this.condition,
    required this.status,
    this.description,
    this.photo,
    this.latitude,
    this.longitude,
  });

  factory Toilet.fromJson(Map<String, dynamic> json) {
    return Toilet(
      id: json['id'] as int,
      name: json['name'] as String,
      building: json['building'] as String,
      floor: json['floor']?.toString() ?? '',
      toiletNumber: json['toilet_number'] as String?,
      type: json['type'] as String,
      condition: json['condition'] as String,
      status: json['status'] as String,
      description: json['description'] as String?,
      photo: json['photo'] as String?,
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'building': building,
      'floor': floor,
      'toilet_number': toiletNumber,
      'type': type,
      'condition': condition,
      'status': status,
      'description': description,
      'photo': photo,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
