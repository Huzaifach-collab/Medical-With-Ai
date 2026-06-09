class PlaceLocationModel {
  final double lat;
  final double lng;

  PlaceLocationModel({required this.lat, required this.lng});

  factory PlaceLocationModel.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('lat') && json.containsKey('lng')) {
      return PlaceLocationModel(
        lat: (json['lat'] is String)
            ? double.tryParse(json['lat']) ?? 0.0
            : (json['lat'] ?? 0.0).toDouble(),
        lng: (json['lng'] is String)
            ? double.tryParse(json['lng']) ?? 0.0
            : (json['lng'] ?? 0.0).toDouble(),
      );
    }

    final result = json['result'] ?? {};
    final geometry = result['geometry'] ?? {};
    final location = geometry['location'] ?? {};

    return PlaceLocationModel(
      lat: (location['lat'] ?? 0.0).toDouble(),
      lng: (location['lng'] ?? 0.0).toDouble(),
    );
  }
}
