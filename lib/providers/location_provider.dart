import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationState {
  final String? city;
  final bool isLoading;
  final String? error;

  LocationState({this.city, this.isLoading = false, this.error});

  LocationState copyWith({String? city, bool? isLoading, String? error}) {
    return LocationState(
      city: city ?? this.city,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class LocationNotifier extends StateNotifier<LocationState> {
  LocationNotifier() : super(LocationState());
  final _dio = Dio();

  Future<void> getCurrentLocation() async {
    if (state.isLoading) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      // Step 1: Try GPS based location
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      LocationPermission permission = await Geolocator.checkPermission();

      if (serviceEnabled &&
          (permission == LocationPermission.whileInUse ||
              permission == LocationPermission.always)) {
        Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final placemark = placemarks.first;
          String? city =
              placemark.locality ??
              placemark.subAdministrativeArea ??
              placemark.administrativeArea;

          if (city != null) {
            state = state.copyWith(city: city, isLoading: false);
            return;
          }
        }
      }

      // Step 2: Fallback to IP-based location if GPS fails or is denied
      await _fetchIpBasedLocation();
    } catch (e) {
      // Step 3: Final fallback to IP-based location on any catch
      await _fetchIpBasedLocation();
    }
  }

  Future<void> _fetchIpBasedLocation() async {
    try {
      final response = await _dio.get('http://ip-api.com/json');
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        state = state.copyWith(city: response.data['city'], isLoading: false);
      } else {
        state = state.copyWith(city: 'Mumbai', isLoading: false);
      }
    } catch (_) {
      state = state.copyWith(city: 'Mumbai', isLoading: false);
    }
  }

  void setManualLocation(String city) {
    state = state.copyWith(city: city, isLoading: false, error: null);
  }
}

final locationProvider = StateNotifierProvider<LocationNotifier, LocationState>(
  (ref) => LocationNotifier(),
);
