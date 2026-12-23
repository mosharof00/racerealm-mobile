import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:math' as math;

enum RouteMode { none, drawing, recording }

class RouteCreationProvider extends ChangeNotifier {
  RouteMode _mode = RouteMode.none;
  RouteMode get mode => _mode;

  void setMode(RouteMode newMode) {
    _mode = newMode;
    clearRoute();
    if (newMode == RouteMode.none && _isRecording) {
      stopRecording();
    }
    notifyListeners();
  }

  final List<LatLng> _currentRoutePoints = [];
  List<LatLng> get currentRoutePoints => _currentRoutePoints;

  bool _isRecording = false;
  bool get isRecording => _isRecording;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  StreamSubscription<Position>? _positionStream;

  void addPoint(LatLng point) {
    _currentRoutePoints.add(point);
    notifyListeners();
  }

  void clearRoute() {
    _currentRoutePoints.clear();
    notifyListeners();
  }

  Future<void> startRecording() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied.');
    }

    _isRecording = true;
    _currentRoutePoints.clear();
    notifyListeners();

    _positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
          ),
        ).listen((Position position) {
          _currentRoutePoints.add(
            LatLng(position.latitude, position.longitude),
          );
          notifyListeners();
        });
  }

  void stopRecording() {
    _isRecording = false;
    _positionStream?.cancel();
    _positionStream = null;
    notifyListeners();
  }

  double _calculateDistance(List<LatLng> points) {
    double totalDistance = 0.0;
    for (int i = 0; i < points.length - 1; i++) {
      totalDistance += _haversineDistance(points[i], points[i + 1]);
    }
    return totalDistance;
  }

  double _haversineDistance(LatLng p1, LatLng p2) {
    const R = 6371e3; // metres
    final phi1 = p1.latitude * math.pi / 180;
    final phi2 = p2.latitude * math.pi / 180;
    final deltaPhi = (p2.latitude - p1.latitude) * math.pi / 180;
    final deltaLambda = (p2.longitude - p1.longitude) * math.pi / 180;

    final a =
        math.sin(deltaPhi / 2) * math.sin(deltaPhi / 2) +
        math.cos(phi1) *
            math.cos(phi2) *
            math.sin(deltaLambda / 2) *
            math.sin(deltaLambda / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return R * c;
  }

  Future<void> saveRoute(
    String userId,
    String name,
    String activityType,
  ) async {
    if (_currentRoutePoints.length < 2) {
      throw Exception('Route must have at least 2 points.');
    }
    _isSaving = true;
    notifyListeners();

    try {
      final String encodedPolyline = _encodePolyline(_currentRoutePoints);
      final double distanceMeters = _calculateDistance(_currentRoutePoints);

      // Prepare route payload
      // Payload for the saved-routes API, which is not wired up yet.
      // ignore: unused_local_variable
      final routeData = {
        'userId': userId,
        'name': name,
        'activityType': activityType,
        'encodedPolyline': encodedPolyline,
        'startPoint': {
          'latitude': _currentRoutePoints.first.latitude,
          'longitude': _currentRoutePoints.first.longitude,
        },
        'endPoint': {
          'latitude': _currentRoutePoints.last.latitude,
          'longitude': _currentRoutePoints.last.longitude,
        },
        'distanceMeters': distanceMeters,
        'createdAt': DateTime.now().toIso8601String(),
      };

      // TODO: Replace with your backend API request (e.g. Dio postHttp to Endpoints)
      await Future.delayed(const Duration(milliseconds: 600));

      clearRoute();
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  String _encodePolyline(List<LatLng> path) {
    int lastLat = 0;
    int lastLng = 0;
    StringBuffer result = StringBuffer();

    for (LatLng point in path) {
      int lat = (point.latitude * 1e5).round();
      int lng = (point.longitude * 1e5).round();

      int dLat = lat - lastLat;
      int dLng = lng - lastLng;

      _encode(dLat, result);
      _encode(dLng, result);

      lastLat = lat;
      lastLng = lng;
    }
    return result.toString();
  }

  void _encode(int v, StringBuffer result) {
    v = v < 0 ? ~(v << 1) : v << 1;
    while (v >= 0x20) {
      result.write(String.fromCharCode((0x20 | (v & 0x1f)) + 63));
      v >>= 5;
    }
    result.write(String.fromCharCode(v + 63));
  }
}
