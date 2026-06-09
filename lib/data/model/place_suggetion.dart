class PlaceSuggestionModel {
  String description;
  String placeId;
  String mainText;
  String secondaryText;
  double lat;
  double lng;

  PlaceSuggestionModel({
    required this.description,
    required this.placeId,
    required this.mainText,
    required this.secondaryText,
    required this.lat,
    required this.lng,
  });

  factory PlaceSuggestionModel.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('structured_formatting')) {
      final structuredFormatting = json['structured_formatting'];
      return PlaceSuggestionModel(
        description: json['description'] ?? '',
        placeId: json['place_id'] ?? '',
        mainText: structuredFormatting['main_text'] ?? '',
        secondaryText: structuredFormatting['secondary_text'] ?? '',
        lat: (json['lat'] is String)
            ? double.tryParse(json['lat']) ?? 0.0
            : (json['lat'] ?? 0.0).toDouble(),
        lng: (json['lng'] is String)
            ? double.tryParse(json['lng']) ?? 0.0
            : (json['lng'] ?? 0.0).toDouble(),
      );
    }

    final displayName = (json['display_name'] ?? '').toString();
    final parts = displayName
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return PlaceSuggestionModel(
      description: displayName,
      placeId: '${json['lat'] ?? ''},${json['lon'] ?? ''}',
      mainText: parts.isNotEmpty ? parts.first : displayName,
      secondaryText: parts.length > 1 ? parts.sublist(1).join(', ') : 'OpenStreetMap result',
      lat: double.tryParse('${json['lat'] ?? 0}') ?? 0.0,
      lng: double.tryParse('${json['lon'] ?? 0}') ?? 0.0,
    );
  }
}
