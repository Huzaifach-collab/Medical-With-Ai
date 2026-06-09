import 'dart:developer' as log;
import 'dart:math';

import 'package:dr_ai/controller/maps/maps_cubit.dart';
import 'package:dr_ai/controller/permissions/permissions_cubit.dart';
import 'package:dr_ai/controller/validation/formvalidation_cubit.dart';
import 'package:dr_ai/core/utils/constant/image.dart';
import 'package:dr_ai/core/utils/helper/extention.dart';
import 'package:dr_ai/core/utils/helper/location.dart';
import 'package:dr_ai/core/utils/helper/scaffold_snakbar.dart';
import 'package:dr_ai/core/utils/theme/color.dart';
import 'package:dr_ai/data/model/find_hospital_place_info.dart';
import 'package:dr_ai/data/model/place_directions.dart';
import 'package:dr_ai/data/model/place_location.dart';
import 'package:dr_ai/view/widget/button_loading_indicator.dart';
import 'package:dr_ai/view/widget/custom_button.dart';
import 'package:dr_ai/view/widget/custom_tooltip.dart';
import 'package:dr_ai/view/widget/directions_details_card.dart';
import 'package:dr_ai/view/widget/floating_search_bar.dart';
import 'package:dr_ai/view/widget/locker_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:location/location.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GlobalKey<ScaffoldState> _scaffoldKey;
  static LocationData? _locationData;
  final MapController _mapController = MapController();

  bool _isScreenLocked = false;
  String? _message;
  bool _isLoading = false;
  bool _isSearchedPlaceMarkerClicked = false;
  bool _isTimeAndDistanceVisible = false;

  final List<Marker> _markers = [];
  final List<latlng.LatLng> _polylinePoints = [];
  List<FindHospitalsPlaceInfo?> _hospitalList = [];

  String? _placeSuggestion;
  PlaceLocationModel? _selectedPlace;
  PlaceDirectionsModel? _placeDirections;
  FindHospitalsPlaceInfo? _nearestHospital;

  @override
  void initState() {
    super.initState();
    _scaffoldKey = GlobalKey<ScaffoldState>();
    _getCurrentLocation();
    // _checkMapLockStatus();
  }

  void _checkMapLockStatus() =>
      context.read<PermissionsCubit>().checkMapLockStatus();

  Future<void> _getCurrentLocation() async {
    final locationData = await LocationHelper.determineCurrentPosition(context);
    if (locationData != null && mounted) {
      _locationData = locationData;
      setState(() {});
    }
  }

  latlng.LatLng get _currentLatLng => latlng.LatLng(
        _locationData!.latitude!,
        _locationData!.longitude!,
      );

  Future<void> _goToSearchedPlaceLocation() async {
    if (_selectedPlace == null) return;
    _mapController.move(
      latlng.LatLng(_selectedPlace!.lat, _selectedPlace!.lng),
      17,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PermissionsCubit, PermissionsState>(
      listener: (context, state) {
        if (state is MapLockSuccessState) {
          _isScreenLocked = !state.isMapEnabled;
          _message = state.message;
          setState(() {});
        }
        if (state is MapLockUpdateSuccessState) {
          _isScreenLocked = !state.isMapEnabled;
          setState(() {});
        }
        if (state is MapLockErrorState) {
          customSnackBar(
              context, 'Failed to check map lock status: ${state.error}');
          _message = state.error;
          _isScreenLocked = true;
          setState(() {});
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        drawerScrimColor: ColorManager.black.withOpacity(0.4),
        drawer: _buildDrawer(),
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            _locationData != null ? _buildMap() : _buildLoadingIndicator(),
            _buildSelectedPlaceLocation(),
            _isSearchedPlaceMarkerClicked && _placeDirections != null
                ? DistanceAndTime(
                    isTimeAndDistanceVisible: _isTimeAndDistanceVisible,
                    placeDirections: _placeDirections,
                  )
                : Container(),
            _buildPlaceDirections(),
            const MyFloatingSearchBar(),
          ],
        ),
        floatingActionButton: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_isTimeAndDistanceVisible)
              CustomToolTip(
                bottomMargin: 20,
                message: _placeSuggestion ?? 'Searched Location',
                child: FloatingActionButton.small(
                  splashColor: ColorManager.white.withOpacity(0.3),
                  backgroundColor: ColorManager.green,
                  heroTag: 2,
                  onPressed: _goToSearchedPlaceLocation,
                  child: const Icon(
                    Icons.location_searching_outlined,
                    color: ColorManager.white,
                  ),
                ),
              ),
            Gap(10.h),
            CustomToolTip(
              bottomMargin: 20,
              message: 'Current Location',
              child: FloatingActionButton(
                splashColor: ColorManager.white.withOpacity(0.3),
                backgroundColor: ColorManager.green,
                heroTag: 3,
                onPressed: _goToMyCurrentLocation,
                child: const Icon(
                  Icons.zoom_in_map_rounded,
                  color: ColorManager.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMap() {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _currentLatLng,
        initialZoom: 15,
        interactionOptions:
            const InteractionOptions(flags: InteractiveFlag.all),
        onTap: (_, __) => FocusScope.of(context).unfocus(),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.dr_ai',
          maxZoom: 19,
        ),
        CircleLayer(
          circles: [
            CircleMarker(
              point: _currentLatLng,
              radius: 35.r,
              color: ColorManager.green.withOpacity(0.25),
              borderStrokeWidth: 1,
              borderColor: ColorManager.green.withOpacity(0.7),
            ),
          ],
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: _currentLatLng,
              width: 44,
              height: 44,
              child: const Icon(
                Icons.my_location,
                color: ColorManager.green,
                size: 32,
              ),
            ),
            ..._markers,
          ],
        ),
        if (_polylinePoints.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: _polylinePoints,
                strokeWidth: 5,
                color: ColorManager.green,
              ),
            ],
          ),
        RichAttributionWidget(
          attributions: const [
            TextSourceAttribution('© OpenStreetMap contributors'),
          ],
        ),
      ],
    );
  }

  Future<void> _goToMyCurrentLocation() async {
    final locationData = await LocationHelper.determineCurrentPosition(context);
    if (locationData != null) {
      _locationData = locationData;
      _mapController.move(_currentLatLng, 17);
      setState(() {});
    }
  }

  Widget _buildSelectedPlaceLocation() {
    return BlocListener<MapsCubit, MapsState>(
      listener: (context, state) {
        if (state is MapsLoadedLocationSuccess) {
          _selectedPlace = state.placeLocation[0] as PlaceLocationModel;
          _placeDirections = null;
          _polylinePoints.clear();
          _placeSuggestion = state.placeLocation[1]?.toString();
          log.log(_selectedPlace.toString());
          _goToMySearchedForLocation();
        }
      },
      child: Container(),
    );
  }

  Future<void> _goToMySearchedForLocation() async {
    if (_selectedPlace == null) return;
    _isSearchedPlaceMarkerClicked = false;
    _mapController.move(
      latlng.LatLng(_selectedPlace!.lat, _selectedPlace!.lng),
      17,
    );
    _buildSearchedPlaceMarker();
  }

  void _buildSearchedPlaceMarker() {
    if (_selectedPlace == null) return;
    _markers
      ..clear()
      ..add(
        Marker(
          point: latlng.LatLng(_selectedPlace!.lat, _selectedPlace!.lng),
          width: 50,
          height: 50,
          child: GestureDetector(
            onTap: () {
              _isSearchedPlaceMarkerClicked = true;
              _isTimeAndDistanceVisible = true;
              _getDirections();
              setState(() {});
            },
            child: const Icon(
              Icons.location_on,
              color: ColorManager.green,
              size: 42,
            ),
          ),
        ),
      );
    setState(() {});
  }

  void _addMarkersFromHospitalList() {
    _markers.clear();
    for (final hospital in _hospitalList) {
      if (hospital == null) continue;
      _markers.add(
        Marker(
          point: latlng.LatLng(hospital.lat, hospital.lng),
          width: 50,
          height: 50,
          child: GestureDetector(
            onTap: () {
              _selectedPlace =
                  PlaceLocationModel(lat: hospital.lat, lng: hospital.lng);
              _placeSuggestion = hospital.name;
              _isSearchedPlaceMarkerClicked = true;
              _isTimeAndDistanceVisible = true;
              _getDirections();
              _mapController.move(
                  latlng.LatLng(hospital.lat, hospital.lng), 17);
              setState(() {});
            },
            child: Icon(
              Icons.local_hospital,
              color: hospital.placeId == _nearestHospital?.placeId
                  ? Colors.red
                  : ColorManager.green,
              size: 38,
            ),
          ),
        ),
      );
    }
    setState(() {});
  }

  Widget _buildPlaceDirections() {
    return BlocListener<MapsCubit, MapsState>(
      listener: (context, state) {
        if (state is MapsLoadedDirectionsSuccess) {
          _placeDirections = state.placeDirections as PlaceDirectionsModel;
          _polylinePoints
            ..clear()
            ..addAll(
              _placeDirections!.polylinePoints.map((polyline) =>
                  latlng.LatLng(polyline.latitude, polyline.longitude)),
            );
          setState(() {});
        }
      },
      child: Container(),
    );
  }

  Future<void> _getDirections() async {
    if (_selectedPlace == null || _locationData == null) return;
    await context.read<MapsCubit>().getPlaceDirections(
          origin: _currentLatLng,
          destination: latlng.LatLng(_selectedPlace!.lat, _selectedPlace!.lng),
        );
    setState(() {});
  }

  Widget _buildLoadingIndicator() {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ButtonLoadingIndicator(),
            SizedBox(height: 20),
            Text(
              'Loading Map...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _markNearestHospital() {
    if (_hospitalList.isEmpty || _locationData == null) return;

    double nearestDistance = double.infinity;
    _nearestHospital = null;

    for (final hospital in _hospitalList) {
      if (hospital == null) continue;
      final distance = _calculateDistance(
        _locationData!.latitude!,
        _locationData!.longitude!,
        hospital.lat,
        hospital.lng,
      );

      if (distance < nearestDistance) {
        nearestDistance = distance;
        _nearestHospital = hospital;
      }
    }

    _addMarkersFromHospitalList();
  }

  double _calculateDistance(double startLatitude, double startLongitude,
      double endLatitude, double endLongitude) {
    const double earthRadius = 6371000;
    final double dLat = _degreesToRadians(endLatitude - startLatitude);
    final double dLon = _degreesToRadians(endLongitude - startLongitude);

    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(startLatitude)) *
            cos(_degreesToRadians(endLatitude)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) => degrees * (pi / 180);

  Widget _buildDrawer() {
    return BlocConsumer<MapsCubit, MapsState>(
      listener: (context, state) {
        if (state is FindHospitalLoading) {
          _isLoading = true;
        } else if (state is FindHospitalSuccess) {
          context.read<PermissionsCubit>().checkMapLockStatus();
          _isLoading = false;
          _hospitalList = state.hospitalsList;
          _markNearestHospital();
        } else if (state is FindHospitalFailure) {
          _isLoading = false;
          customSnackBar(
              context, 'There was an error! Please try again later.');
        }
        if (mounted) setState(() {});
      },
      builder: (context, state) {
        return SafeArea(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 1400),
            height: _hospitalList.isEmpty || _hospitalList.length <= 3
                ? context.height / 2
                : context.height,
            child: Drawer(
              backgroundColor: ColorManager.trasnsparent.withOpacity(0.2),
              width: context.width / 1.3,
              child: Column(
                children: [
                  _buildTotalHospital(
                      _hospitalList.isNotEmpty ? _hospitalList.length : 0),
                  Gap(2.h),
                  (_hospitalList.isNotEmpty)
                      ? Expanded(
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            itemCount: _hospitalList.length,
                            itemBuilder: (context, index) {
                              final hospital = _hospitalList[index];
                              return Card(
                                elevation: 2,
                                color: ColorManager.white,
                                child: ListTile(
                                  onTap: () {
                                    if (hospital == null) return;
                                    _selectedPlace = PlaceLocationModel(
                                      lat: hospital.lat,
                                      lng: hospital.lng,
                                    );
                                    _placeSuggestion = hospital.name;
                                    _goToSearchedPlaceLocation();
                                    _markNearestHospital();
                                    _getDirections();
                                    _isTimeAndDistanceVisible = true;
                                    _isSearchedPlaceMarkerClicked = true;
                                    setState(() {});
                                    _scaffoldKey.currentState?.closeDrawer();
                                  },
                                  title: Text(
                                    hospital?.name ?? '',
                                    textAlign: TextAlign.center,
                                    style:
                                        context.textTheme.bodySmall?.copyWith(
                                      color: ColorManager.black,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  subtitle: (hospital?.internationalPhoneNumber
                                              ?.isNotEmpty ??
                                          false)
                                      ? Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              '${hospital?.internationalPhoneNumber}',
                                              style: context.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: Colors.green,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () {
                                                context
                                                    .read<ValidationCubit>()
                                                    .copyText(
                                                      hospital
                                                          ?.internationalPhoneNumber,
                                                    );
                                                customSnackBar(
                                                  context,
                                                  'Text copied to clipboard',
                                                  null,
                                                  1,
                                                );
                                              },
                                              icon: Icon(Icons.content_copy,
                                                  size: 17.r),
                                            )
                                          ],
                                        )
                                      : (hospital?.formattedAddress
                                                  ?.isNotEmpty ??
                                              false)
                                          ? Text(
                                              hospital!.formattedAddress!,
                                              textAlign: TextAlign.center,
                                              style: context.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: ColorManager.black,
                                              ),
                                            )
                                          : null,
                                  trailing: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'distance',
                                        style: context.textTheme.bodyLarge
                                            ?.copyWith(
                                          fontSize: 12.spMin,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      Text(
                                        '${(_calculateDistance(_currentLatLng.latitude, _currentLatLng.longitude, hospital?.lat ?? 0, hospital?.lng ?? 0) / 1000).toStringAsFixed(1)} km',
                                        style: context.textTheme.bodySmall
                                            ?.copyWith(
                                          color: ColorManager.correct,
                                        ),
                                      )
                                    ],
                                  ),
                                  leading: hospital?.openNow == true
                                      ? const Icon(Icons.lock_open,
                                          color: ColorManager.correct)
                                      : const Icon(Icons.lock_outline,
                                          color: ColorManager.error),
                                ),
                              );
                            },
                          ),
                        )
                      : const Expanded(
                          child: Icon(
                            Icons.my_location_rounded,
                            color: ColorManager.green,
                            size: 60,
                          ),
                        ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    child: CustomButton(
                      isDisabled: _isLoading,
                      size: Size(context.width * 0.475, 38.w),
                      onPressed: () {
                        context.read<MapsCubit>().getNearestHospitals();
                      },
                      title: 'Find Hospitals',
                      widget:
                          _isLoading ? const ButtonLoadingIndicator() : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTotalHospital(int totalHospital) {
    return Card(
      margin: EdgeInsets.only(left: 15.w, right: 15.w, top: 5.h, bottom: 2.h),
      color: ColorManager.green,
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 12.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              flex: 5,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Total Hospitals Founded:  ',
                    style: context.textTheme.displayMedium?.copyWith(
                      fontSize: 14.spMin,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    totalHospital.toString(),
                    style: context.textTheme.displayMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
