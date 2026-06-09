import 'package:flutter_polyline_points/flutter_polyline_points.dart';

class PlaceDirectionsModel {
  late List<PointLatLng> polylinePoints;
  late String totalDistance;
  late String totalDuration;

  PlaceDirectionsModel({
    required this.polylinePoints,
    required this.totalDistance,
    required this.totalDuration,
  });

  factory PlaceDirectionsModel.fromJson(Map<String, dynamic> json) {
    if (json['routes'] is List && (json['routes'] as List).isNotEmpty) {
      final route = json['routes'][0] as Map<String, dynamic>;
      final geometry = route['geometry'];
      final distanceMeters = (route['distance'] ?? 0).toDouble();
      final durationSeconds = (route['duration'] ?? 0).toDouble();

      return PlaceDirectionsModel(
        polylinePoints: PolylinePoints().decodePolyline((geometry ?? '') as String),
        totalDistance: _formatDistance(distanceMeters),
        totalDuration: _formatDuration(durationSeconds),
      );
    }

    return PlaceDirectionsModel(
      polylinePoints: <PointLatLng>[],
      totalDistance: '0 km',
      totalDuration: '0 min',
    );
  }

  static String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  static String _formatDuration(double seconds) {
    final minutes = (seconds / 60).round();
    if (minutes < 60) {
      return '$minutes min';
    }
    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (remainingMinutes == 0) {
      return '$hours hr';
    }
    return '$hours hr $remainingMinutes min';
  }
}
