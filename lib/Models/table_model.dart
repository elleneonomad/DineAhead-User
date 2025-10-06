class TableModel {
  final int id;
  final String name;
  final String description;
  final List<String> images;
  final bool isActive;
  final String seatLevelName;
  final String locationTypeName;

  TableModel({
    required this.id,
    required this.name,
    required this.description,
    required this.images,
    required this.isActive,
    required this.seatLevelName,
    required this.locationTypeName,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) {
    return TableModel(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      isActive: json['is_active'] ?? false,
      seatLevelName: json['seat_level_name'] ?? '',
      locationTypeName: json['location_type_name'] ?? '',
    );
  }
}
