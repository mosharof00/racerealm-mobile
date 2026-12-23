import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/common_widgets/custom_textfield_widget.dart';
import 'package:aarongonzales01/features/organizer/events/event_form_values.dart';
import 'package:aarongonzales01/helpers/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// The phone's current position as an event pin. Throws a message the
/// organizer can act on when location is off or not allowed.
Future<EventPin> currentEventPin() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw 'Turn on location services to use your current location.';
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    throw 'Allow location access in Settings to use your current location.';
  }
  final position = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      timeLimit: Duration(seconds: 20),
    ),
  );
  return EventPin(position.latitude, position.longitude);
}

/// The event's map pin: shows where it is, and sets it from the phone's
/// position or from a map.
class EventPinField extends StatefulWidget {
  const EventPinField({super.key, required this.pin});

  final ValueNotifier<EventPin?> pin;

  @override
  State<EventPinField> createState() => _EventPinFieldState();
}

class _EventPinFieldState extends State<EventPinField> {
  bool _locating = false;

  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    try {
      widget.pin.value = await currentEventPin();
    } on String catch (message) {
      ToastUtil.showShortToast(message);
    } catch (_) {
      ToastUtil.showShortToast("Couldn't find your location. Try again.");
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _pickOnMap() async {
    final picked = await Navigator.of(context).push<EventPin>(
      MaterialPageRoute(
        builder: (_) => EventMapPickerScreen(initial: widget.pin.value),
      ),
    );
    if (picked != null) widget.pin.value = picked;
  }

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: Colors.white60, fontSize: 13.sp);
    return ValueListenableBuilder<EventPin?>(
      valueListenable: widget.pin,
      builder: (context, pin, _) => Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: const Color(0xFF131E30),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: pin == null ? Colors.white38 : AppColor.c2196F3,
                  size: 20.sp,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    pin == null
                        ? 'No map pin yet. Runners use it for directions.'
                        : 'Pinned at ${pin.label}',
                    key: const ValueKey('event-pin-label'),
                    style: pin == null
                        ? muted
                        : TextStyle(color: Colors.white, fontSize: 13.sp),
                  ),
                ),
                if (pin != null)
                  IconButton(
                    tooltip: 'Remove pin',
                    onPressed: () => widget.pin.value = null,
                    icon: const Icon(Icons.close, color: Colors.white54),
                  ),
              ],
            ),
            SizedBox(height: 8.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                OutlinedButton.icon(
                  onPressed: _locating ? null : _useMyLocation,
                  icon: _locating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location, size: 18),
                  label: const Text('Use my location'),
                ),
                OutlinedButton.icon(
                  onPressed: _pickOnMap,
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('Pick on map'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The race distance in kilometres, with the usual distances one tap away.
class EventDistanceField extends StatelessWidget {
  const EventDistanceField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomTextfieldWidget(
          hintText: 'e.g. 10',
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          suffixIcon: Padding(
            padding: EdgeInsets.only(right: 14.w),
            child: const Align(
              widthFactor: 1,
              child: Text('km', style: TextStyle(color: Colors.white60)),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => Wrap(
            spacing: 8.w,
            children: [
              for (final preset in raceDistancePresets.entries)
                ChoiceChip(
                  label: Text(preset.key),
                  selected: kmToMeters(value.text) == kmToMeters(preset.value),
                  onSelected: (_) =>
                      controller.text = metersToKm(kmToMeters(preset.value)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A map with a fixed pin in the middle: the organizer moves the map under
/// it and confirms.
class EventMapPickerScreen extends StatefulWidget {
  const EventMapPickerScreen({super.key, this.initial});

  final EventPin? initial;

  @override
  State<EventMapPickerScreen> createState() => _EventMapPickerScreenState();
}

class _EventMapPickerScreenState extends State<EventMapPickerScreen> {
  GoogleMapController? _map;
  late EventPin? _center = widget.initial;

  @override
  void initState() {
    super.initState();
    if (widget.initial == null) _goToMe(quiet: true);
  }

  Future<void> _goToMe({bool quiet = false}) async {
    try {
      final me = await currentEventPin();
      if (!mounted) return;
      setState(() => _center = me);
      await _map?.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(me.latitude, me.longitude), 15),
      );
    } on String catch (message) {
      if (!quiet) ToastUtil.showShortToast(message);
    } catch (_) {
      if (!quiet) ToastUtil.showShortToast("Couldn't find your location.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.initial;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Pick the event location'),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: start == null
                    ? const LatLng(20, 0)
                    : LatLng(start.latitude, start.longitude),
                zoom: start == null ? 2 : 15,
              ),
              onMapCreated: (controller) => _map = controller,
              onCameraMove: (position) => _center = EventPin(
                position.target.latitude,
                position.target.longitude,
              ),
              onCameraIdle: () => setState(() {}),
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
            ),
          ),
          IgnorePointer(
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 36.h),
                child: Icon(
                  Icons.location_on,
                  color: AppColor.c2196F3,
                  size: 44.sp,
                ),
              ),
            ),
          ),
          Positioned(
            right: 16.w,
            bottom: 110.h,
            child: FloatingActionButton.small(
              heroTag: 'event-map-me',
              tooltip: 'My location',
              backgroundColor: Colors.white,
              onPressed: _goToMe,
              child: const Icon(Icons.my_location, color: Colors.black87),
            ),
          ),
          Positioned(
            left: 16.w,
            right: 16.w,
            bottom: 24.h,
            child: SafeArea(
              top: false,
              child: ElevatedButton(
                onPressed: _center == null
                    ? null
                    : () => Navigator.of(context).pop(_center),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.c2196F3,
                  minimumSize: Size(double.infinity, 50.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                ),
                child: Text(
                  _center == null
                      ? 'Move the map to the start'
                      : 'Use this spot',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
