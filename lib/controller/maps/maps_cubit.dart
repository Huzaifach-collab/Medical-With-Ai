import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:dr_ai/data/model/place_directions.dart';
import 'package:dr_ai/data/model/place_location.dart';
import 'package:dr_ai/data/model/place_suggetion.dart';
import 'package:dr_ai/data/source/remote/maps_place.dart';
import 'package:location/location.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:meta/meta.dart';

import '../../data/model/find_hospital_place_info.dart';

part 'maps_state.dart';

class MapsCubit extends Cubit<MapsState> {
  MapsCubit() : super(MapsInitial());

  LocationData? _locationData;
  final Location _location = Location();

  Future<void> getPlaceSuggetions({
    required String place,
    required String sessionToken,
  }) async {
    emit(MapsLoading());
    try {
      _locationData = await _location.getLocation();
      final List<dynamic> response = await PlacesWebservices.fetchPlaceSuggestions(
        place.trim(),
        sessionToken,
        latitude: _locationData?.latitude,
        longitude: _locationData?.longitude,
      );

      final List<PlaceSuggestionModel> suggestionList = response
          .map((prediction) =>
              PlaceSuggestionModel.fromJson(Map<String, dynamic>.from(prediction)))
          .toList();

      emit(MapsLoadedSuggestionsSuccess(placeSuggestionList: suggestionList));
    } on DioException catch (err) {
      emit(MapsFailure(errMessage: err.toString()));
      log('Dio err:$err');
    } catch (err) {
      emit(MapsFailure(errMessage: err.toString()));
      log(err.toString());
    }
  }

  Future<void> getPlaceLocation({
    required String placeId,
    required String sessionToken,
    String? description,
  }) async {
    emit(MapsLoading());
    try {
      final response = await PlacesWebservices.fetchPlaceLocation(placeId.trim(), sessionToken);
      final PlaceLocationModel placeLocationModel = PlaceLocationModel.fromJson(response);
      emit(MapsLoadedLocationSuccess(placeLocation: [placeLocationModel, description]));
    } on DioException catch (err) {
      emit(MapsFailure(errMessage: err.toString()));
      log('Dio err: $err');
    } catch (err) {
      emit(MapsFailure(errMessage: err.toString()));
      log(err.toString());
    }
  }

  Future<void> getPlaceDirections({
    required latlng.LatLng origin,
    required latlng.LatLng destination,
  }) async {
    emit(MapsLoading());
    try {
      final response = await PlacesWebservices.getPlaceDirections(origin, destination);
      final directions = PlaceDirectionsModel.fromJson(response);
      emit(MapsLoadedDirectionsSuccess(placeDirections: directions));
    } on DioException catch (err) {
      emit(MapsFailure(errMessage: err.toString()));
      log('Dio err: $err');
    } catch (err) {
      emit(MapsFailure(errMessage: err.toString()));
      log(err.toString());
    }
  }

  Future<void> getNearestHospitals({double? radius}) async {
    try {
      emit(FindHospitalLoading());
      _locationData ??= await _location.getLocation();

      final List<FindHospitalsPlaceInfo> hospitalsData =
          await FindHospitalWebService.getNearestHospital(
        _locationData!.latitude!,
        _locationData!.longitude!,
        radius,
      );

      if (hospitalsData.isEmpty) {
        emit(FindHospitalFailure(message: 'No hospitals found.'));
      } else {
        emit(FindHospitalSuccess(hospitalsList: hospitalsData));
      }
    } catch (err) {
      log('Error: $err');
      emit(FindHospitalFailure(message: err.toString()));
    }
  }
}
