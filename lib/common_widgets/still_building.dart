import 'package:flutter/material.dart';

/// Shows a screen whose numbers are still samples, with a line saying so.
/// Remove the wrapper once the screen uses real data.
class StillBuilding extends StatelessWidget {
  final Widget child;

  const StillBuilding({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: child),
        Material(
          color: const Color(0xFF4A3400),
          child: SafeArea(
            top: false,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.construction, color: Color(0xFFFFC857), size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Still being built. What you see here is sample data.',
                      style: TextStyle(color: Color(0xFFFFE3A3), fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
