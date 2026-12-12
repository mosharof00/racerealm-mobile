import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'route_creation_provider.dart';

// --- Shared Save UI (Dialog or Bottom Sheet) ---
class RouteSavePrompt extends StatefulWidget {
  const RouteSavePrompt({super.key});

  @override
  State<RouteSavePrompt> createState() => _RouteSavePromptState();
}

class _RouteSavePromptState extends State<RouteSavePrompt> {
  final _nameController = TextEditingController();
  String _selectedActivity = 'Walk';
  final List<String> _activities = ['Walk', 'Run', 'Hike', 'Ride'];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveRoute() async {
    final provider = context.read<RouteCreationProvider>();
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a route name.')),
      );
      return;
    }

    try {
      const userId = 'current_user_id'; 
      await provider.saveRoute(userId, _nameController.text.trim(), _selectedActivity);
      
      provider.setMode(RouteMode.none); // Reset mode after save
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Route saved successfully!')),
        );
        Navigator.of(context).pop(); // close the save prompt
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save route: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<RouteCreationProvider>().isSaving;

    return Container(
      padding: EdgeInsets.only(
        top: 16,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Save Route', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Route Name',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent)),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _selectedActivity,
            dropdownColor: const Color(0xFF1E1E1E),
            decoration: const InputDecoration(
              labelText: 'Activity Type',
              labelStyle: TextStyle(color: Colors.white70),
              enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
              focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.blueAccent)),
            ),
            items: _activities.map((activity) {
              return DropdownMenuItem(
                value: activity,
                child: Text(activity, style: const TextStyle(color: Colors.white)),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _selectedActivity = value;
                });
              }
            },
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: isSaving ? null : _saveRoute,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Colors.blueAccent,
            ),
            child: isSaving 
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Text('Save Route', style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class RouteModeSelectorSheet extends StatelessWidget {
  const RouteModeSelectorSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: Text(
                'Create a Route', 
                style: TextStyle(
                  fontWeight: FontWeight.bold, 
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            ListTile(
              leading: const Icon(Icons.touch_app, color: Colors.blueAccent),
              title: const Text('Draw Route', style: TextStyle(color: Colors.white)),
              subtitle: const Text('Tap on the map to draw your path manually', style: TextStyle(color: Colors.white70)),
              onTap: () {
                context.read<RouteCreationProvider>().setMode(RouteMode.drawing);
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.gps_fixed, color: Colors.redAccent),
              title: const Text('Record GPS Route', style: TextStyle(color: Colors.white)),
              subtitle: const Text('Track your live location to record a path', style: TextStyle(color: Colors.white70)),
              onTap: () {
                context.read<RouteCreationProvider>().setMode(RouteMode.recording);
                Navigator.of(context).pop();
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
