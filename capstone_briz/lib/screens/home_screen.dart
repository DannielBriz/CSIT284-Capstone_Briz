
import 'package:flutter/material.dart';

import '../models/event.dart';
import '../services/event_service.dart';
import '../services/theme_controller.dart';
import '../widgets/bottom_navigation.dart';

import 'events_screen.dart';
import 'event_details_screen.dart';
import 'my_events_screen.dart';
import 'add_event_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final EventService _eventService = EventService();

  int _selectedIndex = 0;

  Future<void> _openEvent(
    Event event,
    Set<String> registeredEventIds,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EventDetailsScreen(
          event: event,
          isRegistered: registeredEventIds.contains(event.id),
          onRsvpChanged: (isRegistered) async {
            if (isRegistered) {
              await _eventService.registerForEvent(event.id);
            } else {
              await _eventService.cancelRegistration(event.id);
            }
          },
        ),
      ),
    );
  }

  Future<void> _cancelRsvp(Event event) async {
    try {
      await _eventService.cancelRegistration(event.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Your RSVP for "${event.title}" has been cancelled.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not cancel RSVP: $error'),
        ),
      );
    }
  }

  Future<void> _addEvent() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AddEventScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Event>>(
      stream: _eventService.getEvents(),
      builder: (context, eventSnapshot) {
        if (eventSnapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Error loading events:\n${eventSnapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        if (eventSnapshot.connectionState ==
                ConnectionState.waiting &&
            !eventSnapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final events = eventSnapshot.data ?? [];

        return StreamBuilder<Set<String>>(
          stream: _eventService.getRegisteredEventIds(),
          builder: (context, registrationSnapshot) {
            if (registrationSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Text(
                    'Error loading registrations:\n'
                    '${registrationSnapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            if (registrationSnapshot.connectionState ==
                    ConnectionState.waiting &&
                !registrationSnapshot.hasData) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final registeredEventIds =
                registrationSnapshot.data ?? <String>{};

            final registeredEvents = events
                .where(
                  (event) =>
                      registeredEventIds.contains(event.id),
                )
                .toList();

            final isDark =
                ThemeController.instance.isDarkMode;

            return Scaffold(
              appBar: AppBar(
                title: const Text(
                  'School Event RSVP',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                actions: [
                  IconButton(
                    tooltip: isDark
                        ? 'Switch to Light Mode'
                        : 'Switch to Dark Mode',
                    onPressed: () {
                      ThemeController.instance.toggleTheme();
                    },
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              body: IndexedStack(
                index: _selectedIndex,
                children: [
                  EventsScreen(
                    onOpenEvent: (event) {
                      _openEvent(event, registeredEventIds);
                    },
                  ),
                  MyEventsScreen(
                    registeredEvents: registeredEvents,
                    onOpenEvent: (event) {
                      _openEvent(event, registeredEventIds);
                    },
                    onCancelRsvp: _cancelRsvp,
                  ),
                ],
              ),
              floatingActionButton: _selectedIndex == 0
                  ? FloatingActionButton.extended(
                      onPressed: _addEvent,
                      backgroundColor: const Color(0xFF5B4BDB),
                      foregroundColor: Colors.white,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Event'),
                    )
                  : null,
              bottomNavigationBar: BottomNavigation(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
              ),
            );
          },
        );
      },
    );
  }
}
