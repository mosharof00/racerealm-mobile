/// Values on the organizer's create and edit event forms that the server
/// stores as numbers: the map pin, the race distance and the access code.
library;

/// Where the event takes place on the map.
final class EventPin {
  const EventPin(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// A pin from the server's strings; null when either is missing or out of
  /// range.
  static EventPin? tryParse(Object? latitude, Object? longitude) {
    final lat = double.tryParse('${latitude ?? ''}'.trim());
    final lng = double.tryParse('${longitude ?? ''}'.trim());
    if (lat == null || lng == null) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    return EventPin(lat, lng);
  }

  /// "36.33020, -119.29210"
  String get label =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  @override
  bool operator ==(Object other) =>
      other is EventPin &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

/// Google Maps directions to [pin]; opens the Maps app when installed.
Uri directionsUrl(EventPin pin) => Uri.https('www.google.com', '/maps/dir/', {
  'api': '1',
  'destination': '${pin.latitude},${pin.longitude}',
});

/// Common race distances, in kilometres as the form shows them.
const raceDistancePresets = <String, String>{
  '5K': '5',
  '10K': '10',
  'Half': '21.0975',
  'Marathon': '42.195',
};

/// "10", "21,1" or "42.195" km as whole meters; null when blank or not a
/// positive number.
int? kmToMeters(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  if (value == null || value <= 0 || value.isInfinite) return null;
  return (value * 1000).round();
}

/// 10000 → "10", 21097 → "21.097"; empty when unknown.
String metersToKm(Object? meters) {
  final value = double.tryParse('${meters ?? ''}'.trim());
  if (value == null || value <= 0) return '';
  final km = value / 1000;
  return km == km.roundToDouble()
      ? km.toInt().toString()
      : km
            .toStringAsFixed(3)
            .replaceFirst(RegExp(r'0+$'), '')
            .replaceFirst(RegExp(r'\.$'), '');
}

/// The first thing the organizer must fix before saving, or null.
String? eventFormProblem({
  required String title,
  required String distanceKm,
  required bool accessCodeOn,
  required String accessCode,
}) {
  if (title.trim().isEmpty) return 'Give the event a title.';
  if (distanceKm.trim().isNotEmpty && kmToMeters(distanceKm) == null) {
    return 'Enter the distance in kilometres, for example 10 or 21.1.';
  }
  if (accessCodeOn && accessCode.trim().length < 4) {
    return 'Enter an access code of at least 4 characters, '
        'or switch the access code off.';
  }
  return null;
}

/// Adds the location, distance and access code fields to an event request.
/// Nothing is sent for a value the organizer did not give, so the server
/// never stores a made-up place or distance.
void addEventPlaceFields(
  Map<String, dynamic> form, {
  required String location,
  required EventPin? pin,
  required String distanceKm,
  required bool accessCodeOn,
  required String accessCode,
}) {
  form['location'] = location.trim();
  if (pin != null) {
    form['latitude'] = pin.latitude.toStringAsFixed(7);
    form['longitude'] = pin.longitude.toStringAsFixed(7);
  }
  final meters = kmToMeters(distanceKm);
  if (meters != null) form['distance_meters'] = '$meters';
  form['has_access_code'] = accessCodeOn ? 'true' : 'false';
  if (accessCodeOn) form['access_code'] = accessCode.trim();
}
