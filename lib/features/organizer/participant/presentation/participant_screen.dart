import 'dart:async';
import 'package:aarongonzales01/assets_helper/app_colors.dart';
import 'package:aarongonzales01/assets_helper/app_fonts.dart';
import 'package:aarongonzales01/features/organizer/home/model/event_list_model.dart';
import 'package:aarongonzales01/features/organizer/participant/model/event_participants_model.dart';
import 'package:aarongonzales01/features/organizer/participant/widgets/participant_event_selector.dart';
import 'package:aarongonzales01/features/organizer/participant/widgets/participant_search_filter.dart';
import 'package:aarongonzales01/features/organizer/participant/widgets/participants_table.dart';
import 'package:aarongonzales01/features/organizer/profile/widgets/profile_app_bar.dart';
import 'package:aarongonzales01/networks/api_acess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ParticipantScreen extends StatefulWidget {
  const ParticipantScreen({super.key});

  @override
  State<ParticipantScreen> createState() => _ParticipantScreenState();
}

class _ParticipantScreenState extends State<ParticipantScreen> {
  String selectedEvent = "SK City Run";
  String selectedEventSlug = "";
  StreamSubscription<EventListModel>? _eventSubscription;
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Fetch event list from the API
    eventListRxObj.fetchEventList();

    _searchController.addListener(_onSearchChanged);

    // Listen to the event list stream to select the first event title by default once loaded
    _eventSubscription = eventListRxObj.getEventListData.listen((
      eventListModel,
    ) {
      if (mounted) {
        final events = eventListModel.data?.events ?? [];
        if (events.isNotEmpty) {
          final hasSelectedEvent = events.any((e) => e.title == selectedEvent);
          if (!hasSelectedEvent || selectedEvent == "SK City Run") {
            final firstEvent = events.first;
            setState(() {
              selectedEvent = firstEvent.title ?? "";
              selectedEventSlug = firstEvent.slug ?? "";
            });
            eventParticipantsRxObj.fetchEventParticipants(
              eventSlug: selectedEventSlug,
              query: _searchController.text,
            );
          } else {
            final match = events.firstWhere((e) => e.title == selectedEvent);
            setState(() {
              selectedEventSlug = match.slug ?? "";
            });
            eventParticipantsRxObj.fetchEventParticipants(
              eventSlug: selectedEventSlug,
              query: _searchController.text,
            );
          }
        }
      }
    });
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (selectedEventSlug.isNotEmpty) {
        eventParticipantsRxObj.fetchEventParticipants(
          eventSlug: selectedEventSlug,
          query: _searchController.text,
        );
      }
    });
  }

  @override
  void dispose() {
    _eventSubscription?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _showEventSelectionBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF101B20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: StreamBuilder<EventListModel>(
            stream: eventListRxObj.getEventListData,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return SizedBox(
                  height: 200.h,
                  child: const Center(
                    child: CircularProgressIndicator(color: AppColor.c2196F3),
                  ),
                );
              }

              final events = snapshot.data?.data?.events ?? [];
              if (events.isEmpty) {
                return SizedBox(
                  height: 150.h,
                  child: Center(
                    child: Text(
                      "No events found",
                      style: TextFontStyle.textStyle14InterW500.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ),
                );
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    child: Text(
                      "Select Event",
                      style: TextFontStyle.textStyle16InterW600.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Divider(color: Colors.white12, height: 1),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: events.length,
                      itemBuilder: (context, index) {
                        final event = events[index];
                        final eventTitle = event.title ?? "";
                        final isSelected = selectedEvent == eventTitle;

                        return ListTile(
                          title: Text(
                            eventTitle,
                            style: TextFontStyle.textStyle14InterW400.copyWith(
                              color: isSelected
                                  ? AppColor.c2196F3
                                  : Colors.white,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check, color: AppColor.c2196F3)
                              : null,
                          onTap: () {
                            final eventSlug = event.slug ?? "";
                            setState(() {
                              selectedEvent = eventTitle;
                              selectedEventSlug = eventSlug;
                            });
                            eventParticipantsRxObj.fetchEventParticipants(
                              eventSlug: eventSlug,
                              query: _searchController.text,
                            );
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060D14),
      appBar: ProfileAppBar(title: "Participants Overview"),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ParticipantSearchFilter(controller: _searchController),
            ParticipantEventSelector(
              selectedEvent: selectedEvent,
              onTap: () {
                _showEventSelectionBottomSheet(context);
              },
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: ValueListenableBuilder<bool>(
                  valueListenable: eventParticipantsRxObj.isLoading,
                  builder: (context, isLoading, child) {
                    if (isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColor.c2196F3,
                        ),
                      );
                    }

                    return StreamBuilder<EventParticipantsModel>(
                      stream: eventParticipantsRxObj.getEventParticipantsData,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColor.c2196F3,
                            ),
                          );
                        }

                        final eventParticipantsModel = snapshot.data;
                        final data = eventParticipantsModel?.data;
                        final participantsList = data?.participants ?? [];
                        final eventTitle = data?.event?.title ?? selectedEvent;
                        final eventDistance =
                            data?.event?.distanceMeters ?? "0 KM";

                        return ParticipantsTable(
                          participants: participantsList,
                          eventTitle: eventTitle,
                          eventDistance: eventDistance,
                          eventSlug: selectedEventSlug,
                        );
                      },
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}
