import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:dr_ai/core/utils/constant/api_url.dart';
import 'package:latlong2/latlong.dart' as latlng;

import '../../model/find_hospital_place_info.dart';

class PlacesWebservices {
  static Dio dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        'User-Agent': 'DrAI/3.0 (Flutter)',
        'Accept': 'application/json',
      },
    ),
  );

  static Future<List<dynamic>> fetchPlaceSuggestions(String place, String sessionToken,
      {double? latitude, double? longitude}) async {
    try {
      final Response response = await dio.get(
        EnvManager.placeSuggetion,
        queryParameters: {
          'q': place,
          'format': 'jsonv2',
          'limit': 8,
          'addressdetails': 1,
          'dedupe': 1,
          if (latitude != null && longitude != null)
            'viewbox': '${longitude - 0.25},${latitude + 0.25},${longitude + 0.25},${latitude - 0.25}',
          if (latitude != null && longitude != null) 'bounded': 0,
        },
      );
      return (response.data as List<dynamic>?) ?? <dynamic>[];
    } on DioException catch (err) {
      log('Place suggestions error: $err');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> fetchPlaceLocation(String placeId, String sessionToken) async {
    final parts = placeId.split(',');
    if (parts.length != 2) {
      throw Exception('Invalid location identifier');
    }
    return {
      'lat': double.tryParse(parts[0].trim()) ?? 0.0,
      'lng': double.tryParse(parts[1].trim()) ?? 0.0,
    };
  }

  static Future<Map<String, dynamic>> getPlaceDirections(
    latlng.LatLng origin,
    latlng.LatLng destination,
  ) async {
    try {
      final url =
          '${EnvManager.directions}/${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}';
      final Response response = await dio.get(
        url,
        queryParameters: {
          'overview': 'full',
          'geometries': 'polyline',
          'steps': false,
        },
      );
      return Map<String, dynamic>.from(response.data as Map);
    } on DioException catch (err) {
      log('Place destination error: $err');
      rethrow;
    }
  }
}

class FindHospitalWebService {
  static final Dio dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {
        'User-Agent': 'DrAI/3.0 (Flutter)',
        'Accept': 'application/json',
      },
    ),
  );

  static Future<List<FindHospitalsPlaceInfo>> getNearestHospital(
      double latitude, double longitude, double? radius) async {
    final List<FindHospitalsPlaceInfo> hospitals = [];
    final int searchRadius = (radius ?? 5000).round();

    final query = '''[out:json][timeout:25];
(
  node["amenity"="hospital"](around:$searchRadius,$latitude,$longitude);
  way["amenity"="hospital"](around:$searchRadius,$latitude,$longitude);
  relation["amenity"="hospital"](around:$searchRadius,$latitude,$longitude);
  node["healthcare"="hospital"](around:$searchRadius,$latitude,$longitude);
  way["healthcare"="hospital"](around:$searchRadius,$latitude,$longitude);
  relation["healthcare"="hospital"](around:$searchRadius,$latitude,$longitude);
);
out center tags;''';

    try {
      final response = await dio.get(
        EnvManager.nearestHospital,
        queryParameters: {'data': query},
      );

      final elements = (response.data['elements'] as List<dynamic>? ?? []);
      for (final item in elements) {
        final tags = Map<String, dynamic>.from(item['tags'] ?? {});
        final lat = item['lat'] ?? item['center']?['lat'];
        final lon = item['lon'] ?? item['center']?['lon'];
        if (lat == null || lon == null) continue;

        hospitals.add(
          FindHospitalsPlaceInfo.fromJson({
            'name': tags['name'] ?? 'Hospital',
            'place_id': 'osm_${item['type']}_${item['id']}',
            'geometry': {
              'location': {
                'lat': lat,
                'lng': lon,
              }
            },
            'business_status': 'OPERATIONAL',
            'opening_hours': {'open_now': true},
            'formatted_phone_number': tags['phone'] ?? tags['contact:phone'] ?? '',
            'international_phone_number': tags['phone'] ?? tags['contact:phone'] ?? '',
            'formatted_address': tags['addr:full'] ?? tags['addr:street'] ?? tags['addr:city'] ?? '',
            'vicinity': tags['addr:street'] ?? tags['addr:city'] ?? '',
            'website': tags['website'] ?? tags['contact:website'] ?? '',
            'rating': 0.0,
            'user_ratings_total': 0,
          }),
        );
      }
      return hospitals;
    } catch (err) {
      log('Error: $err');
      return hospitals;
    }
  }
}
