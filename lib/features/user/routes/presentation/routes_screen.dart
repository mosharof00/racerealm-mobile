// ignore_for_file: deprecated_member_use

import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'route_creation_screens.dart';
import 'route_creation_provider.dart';

class RoutesScreen extends StatefulWidget {
  const RoutesScreen({super.key});

  @override
  State<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends State<RoutesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedActivity = 'Walk';

  final List<String> _activities = ['Walk', 'Run', 'Hike', 'Ride'];

  CameraPosition initialCameraPosition = const CameraPosition(
    target: LatLng(
      23.8103,
      90.4125,
    ), // Replace with your initial location coordinates
    zoom: 14.0,
  );

  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Set<Marker> _buildMarkers(RouteCreationProvider provider) {
    final points = provider.currentRoutePoints;
    Set<Marker> markers = {};
    if (points.isNotEmpty) {
      markers.add(
        Marker(
          markerId: const MarkerId('start'),
          position: points.first,
          infoWindow: const InfoWindow(title: 'Start (A)'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        ),
      );
      if (points.length > 1) {
        markers.add(
          Marker(
            markerId: const MarkerId('end'),
            position: points.last,
            infoWindow: const InfoWindow(title: 'End (B)'),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
          ),
        );
      }
    }
    return markers;
  }

  Set<Polyline> _buildPolylines(RouteCreationProvider provider) {
    final points = provider.currentRoutePoints;
    Set<Polyline> polylines = {};
    if (points.length > 1) {
      polylines.add(
        Polyline(
          polylineId: const PolylineId('creation_route'),
          points: points,
          color: provider.mode == RouteMode.recording
              ? Colors.red
              : Colors.blue,
          width: 5,
        ),
      );
    }
    return polylines;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RouteCreationProvider>();

    // If recording, optionally follow the user's latest point
    if (provider.isRecording &&
        provider.currentRoutePoints.isNotEmpty &&
        _mapController != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapController?.animateCamera(
          CameraUpdate.newLatLng(provider.currentRoutePoints.last),
        );
      });
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.expand(
        child: Stack(
          children: [
            // 1. Map Background
            Positioned.fill(
              child: GoogleMap(
                initialCameraPosition: initialCameraPosition,
                onMapCreated: (controller) => _mapController = controller,
                onTap: (point) {
                  if (provider.mode == RouteMode.drawing) {
                    provider.addPoint(point);
                  }
                },
                markers: _buildMarkers(provider),
                polylines: _buildPolylines(provider),
                myLocationEnabled: true,
                myLocationButtonEnabled:
                    false, // We have a custom near_me button
              ),
            ),

            if (provider.mode == RouteMode.none) ...[
              // 2. Floating Top Row (Search + Filter) & Horizontal Chips
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 30.h,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Search & Filter Row
                      Row(
                        children: [
                          // Search Bar
                          Expanded(
                            child: Container(
                              height: 52.h,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D1216).withOpacity(0.6),
                                borderRadius: BorderRadius.circular(30.r),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.1),
                                  width: 1.w,
                                ),
                              ),
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.search,
                                    color: const Color(0xFF8993A4),
                                    size: 24.sp,
                                  ),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: TextField(
                                      controller: _searchController,
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Search routes',
                                        hintStyle: GoogleFonts.inter(
                                          color: const Color(0xFF8993A4),
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                    ),
                                  ),
                                  if (_searchController.text.isNotEmpty)
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _searchController.clear();
                                        });
                                      },
                                      child: Icon(
                                        Icons.close,
                                        color: const Color(0xFF8993A4),
                                        size: 20.sp,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          // Filter Button
                          GestureDetector(
                            onTap: () {
                              // Handle Filter Action
                            },
                            child: Container(
                              height: 52.h,
                              width: 52.w,
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D1216).withOpacity(0.6),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.1),
                                  width: 1.w,
                                ),
                              ),
                              child: Icon(
                                Icons.tune,
                                color: Colors.white,
                                size: 22.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),

                      // Horizontal Category Chips
                      SizedBox(
                        height: 40.h,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _activities.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(width: 8.w),
                          itemBuilder: (context, index) {
                            final activity = _activities[index];
                            final isSelected = _selectedActivity == activity;
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedActivity = activity;
                                });
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 24.w),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColor.c266FEF
                                      : const Color(
                                          0xFF0D1216,
                                        ).withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(20.r),
                                  border: Border.all(
                                    color: isSelected
                                        ? Colors.transparent
                                        : Colors.white.withOpacity(0.1),
                                    width: 1.w,
                                  ),
                                ),
                                child: Text(
                                  activity,
                                  style: GoogleFonts.inter(
                                    color: Colors.white,
                                    fontSize: 15.sp,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3. Floating Right Buttons (Zoom, Locate, Bookmark)
              Positioned(
                right: 16.w,
                bottom: 120.h, // Positioned above the Bottom Nav Bar
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildFloatingActionButton(
                      icon: Icons.add,
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          builder: (context) => const RouteModeSelectorSheet(),
                        );
                      },
                    ),
                    SizedBox(height: 12.h),
                    _buildFloatingActionButton(
                      icon: Icons.near_me,
                      onTap: () {
                        // Locate user Action
                      },
                    ),
                    SizedBox(height: 12.h),
                    _buildFloatingActionButton(
                      icon: Icons.bookmark_border,
                      onTap: () {
                        // Bookmarked routes Action
                      },
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Route Creation Overlay
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 30.h,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D1216).withOpacity(0.8),
                        borderRadius: BorderRadius.circular(30.r),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                          width: 1.w,
                        ),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => provider.setMode(RouteMode.none),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 120.h,
                left: 16.w,
                right: 16.w,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (provider.mode == RouteMode.drawing) ...[
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(
                                  0xFF0D1216,
                                ).withOpacity(0.8),
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                              ),
                              onPressed: () => provider.clearRoute(),
                              child: const Text(
                                'Reset',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    provider.currentRoutePoints.length >= 2
                                    ? Colors.blueAccent
                                    : Colors.grey,
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                              ),
                              onPressed: provider.currentRoutePoints.length >= 2
                                  ? () {
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        backgroundColor: Colors.transparent,
                                        builder: (context) =>
                                            const RouteSavePrompt(),
                                      );
                                    }
                                  : null,
                              child: const Text(
                                'Confirm',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else if (provider.mode == RouteMode.recording) ...[
                      if (!provider.isRecording &&
                          provider.currentRoutePoints.length >= 2)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => const RouteSavePrompt(),
                            );
                          },
                          child: const Text(
                            'Confirm Route',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      SizedBox(height: 12.h),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: provider.isRecording
                              ? Colors.orange
                              : Colors.blueAccent,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        onPressed: () async {
                          if (provider.isRecording) {
                            provider.stopRecording();
                          } else {
                            try {
                              await provider.startRecording();
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(e.toString())),
                                );
                              }
                            }
                          }
                        },
                        child: Text(
                          provider.isRecording
                              ? 'Stop Recording'
                              : 'Start Recording',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52.h,
        width: 52.w,
        decoration: BoxDecoration(
          color: const Color(0xFF0D1216).withOpacity(0.6),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 24.sp),
      ),
    );
  }
}
