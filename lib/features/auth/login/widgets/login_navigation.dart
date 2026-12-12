import 'package:aarongonzales01/features/auth/choose_role/presentation/choose_role_screen.dart';
import 'package:aarongonzales01/features/organizer/navbar_organizer_menu.dart';
import 'package:aarongonzales01/features/user/user_navigation_menu.dart';
import 'package:aarongonzales01/helpers/all_routes.dart';
import 'package:aarongonzales01/helpers/navigation_service.dart';
import 'package:flutter/material.dart';

void handleLoginNavigation(BuildContext context, String role, bool isProfileSelected) {
  if (isProfileSelected && role.isNotEmpty) {
    final next = role == 'participant'
        ? const UserNavigationMenu()
        : role == 'organizer'
            ? const NavbarOrganizerMenu()
            : const ChooseRoleScreen();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => next),
      (route) => false,
    );
  } else {
    NavigationService.navigateToReplacement(Routes.chooseRoleScreen);
  }
}
