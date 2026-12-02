
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/event.dart';
import '../services/event_service.dart';
import 'edit_event_screen.dart';

class EventDetailsScreen extends StatefulWidget {
  final Event event;
  final bool isRegistered;
  final Future<void> Function(bool isRegistered) onRsvpChanged;

  const EventDetailsScreen({
    super.key,
    required this.event,
    required this.isRegistered,
    required this.onRsvpChanged,
  });

  @override
  State<EventDetailsScreen> createState() =>
      _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  late Event _event;
  late bool _isRegistered;

  bool _isUpdatingRsvp = false;
  bool _isDeleting = false;

  static const Color purple = Color(0xFF5B4BDB);

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get pageBackground =>
      Theme.of(context).scaffoldBackgroundColor;

  Color get cardBackground =>
      Theme.of(context).cardTheme.color ??
      Theme.of(context).colorScheme.surface;

  Color get primaryText =>
      Theme.of(context).colorScheme.onSurface;

  Color get secondaryText =>
      Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7);

  Color get cardBorder =>
      Theme.of(context).dividerColor.withValues(
        alpha: isDark ? 0.6 : 0.35,
      );

  @override
  void initState() {
    super.initState();
    _event = widget.event;
    _isRegistered = widget.isRegistered;
  }

  Color get categoryColor {
    switch (_event.category.toLowerCase()) {
      case 'technology':
        return const Color(0xFF6685F5);
      case 'sports':
        return const Color(0xFF16A783);
      case 'leadership':
        return const Color(0xFF9867DB);
      case 'career':
        return const Color(0xFFE99A42);
      case 'academic':
        return const Color(0xFF159BB0);
      case 'community':
        return const Color(0xFFE36B91);
      case 'competition':
        return const Color(0xFFD65353);
      case 'wellness':
        return const Color(0xFF43A99A);
      default:
        return purple;
    }
  }

  IconData get categoryIcon {
    switch (_event.category.toLowerCase()) {
      case 'technology':
        return Icons.computer_rounded;
      case 'sports':
        return Icons.sports_basketball_rounded;
      case 'leadership':
        return Icons.groups_rounded;
      case 'career':
        return Icons.work_rounded;
      case 'academic':
        return Icons.school_rounded;
      case 'community':
        return Icons.volunteer_activism_rounded;
      case 'competition':
        return Icons.emoji_events_rounded;
      case 'wellness':
        return Icons.favorite_rounded;
      default:
        return Icons.event_rounded;
    }
  }

  String get formattedDate {
    final date = _event.dateTime;

    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String get formattedTime {
    final date = _event.dateTime;
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  // =========================================================
  // REAL-TIME ATTENDEE COUNT
  // =========================================================

  Widget _attendeeCountCard() {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('events')
          .doc(_event.id)
          .snapshots(),
      builder: (context, snapshot) {
        int attendeeCount = _event.attendeeCount;

        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data();
          final count = data?['attendeeCount'];

          if (count is num) {
            attendeeCount = count.toInt();
          }
        }

        return _informationCard(
          Icons.people_alt_rounded,
          'ATTENDEES',
          '$attendeeCount students',
        );
      },
    );
  }

  // =========================================================
  // EDIT EVENT
  // =========================================================

  Future<void> _editEvent() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditEventScreen(event: _event),
      ),
    );

    if (result != true || !mounted) return;

    try {
      final document = await FirebaseFirestore.instance
          .collection('events')
          .doc(_event.id)
          .get();

      if (!document.exists || document.data() == null) return;

      final data = document.data()!;

      setState(() {
        _event = Event(
          id: document.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          dateTime: (data['dateTime'] as Timestamp).toDate(),
          venue: data['venue'] ?? '',
          category: data['category'] ?? '',
          attendeeCount: data['attendeeCount'] is num
              ? (data['attendeeCount'] as num).toInt()
              : 0,
        );
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event updated successfully!'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not refresh event: $error'),
        ),
      );
    }
  }

  // =========================================================
  // DELETE EVENT
  // =========================================================

  Future<void> _deleteEvent() async {
    if (_isDeleting) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardBackground,
        title: Text(
          'Delete Event?',
          style: TextStyle(color: primaryText),
        ),
        content: Text(
          'Are you sure you want to delete "${_event.title}"? '
          'This action cannot be undone.',
          style: TextStyle(color: secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isDeleting = true);

    try {
      await EventService().deleteEvent(_event.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event deleted successfully!'),
        ),
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isDeleting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete event: $error'),
        ),
      );
    }
  }

  // =========================================================
  // RSVP
  // =========================================================

  Future<void> _toggleRsvp() async {
    if (_isUpdatingRsvp) return;

    final newState = !_isRegistered;

    setState(() => _isUpdatingRsvp = true);

    try {
      await widget.onRsvpChanged(newState);

      if (!mounted) return;

      setState(() => _isRegistered = newState);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newState
                ? 'You are successfully registered!'
                : 'Your RSVP has been cancelled.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('RSVP update failed: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdatingRsvp = false);
      }
    }
  }

  // =========================================================
  // INFORMATION CARD
  // =========================================================

  Widget _informationCard(
    IconData icon,
    String label,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBackground,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: categoryColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: categoryColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: primaryText,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: primaryText,
        ),
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: pageBackground,
        foregroundColor: primaryText,
        elevation: 0,
        title: Text(
          'Event Details',
          style: TextStyle(
            color: primaryText,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 35),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Event header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF30265F),
                        Color(0xFF5143A0),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              _event.category.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          Icon(
                            categoryIcon,
                            color: Colors.white.withValues(alpha: 0.8),
                            size: 38,
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'CAMPUS EVENT',
                        style: TextStyle(
                          color: Color(0xFFC9C2FF),
                          fontSize: 11,
                          letterSpacing: 2.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        _event.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            color: Color(0xFFD8D2FF),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              formattedDate,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                Center(
                  child: SizedBox(
                    width: double.infinity,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 700),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle('Event Information'),
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            mainAxisExtent: 85,
                            children: [
                              _informationCard(
                                Icons.access_time_rounded,
                                'TIME',
                                formattedTime,
                              ),
                              _informationCard(
                                Icons.location_on_rounded,
                                'VENUE',
                                _event.venue,
                              ),
                              _attendeeCountCard(),
                              _informationCard(
                                Icons.category_rounded,
                                'CATEGORY',
                                _event.category,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                _sectionTitle('About This Event'),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardBackground,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cardBorder),
                  ),
                  child: Text(
                    _event.description,
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 14,
                      height: 1.8,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardBackground,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isRegistered
                            ? 'You have a reserved spot!'
                            : 'Interested in this event?',
                        style: TextStyle(
                          color: primaryText,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        _isRegistered
                            ? 'Your registration is recorded.'
                            : 'Register now to reserve your place.',
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 57,
                        child: ElevatedButton.icon(
                          onPressed:
                              _isUpdatingRsvp ? null : _toggleRsvp,
                          icon: _isUpdatingRsvp
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  _isRegistered
                                      ? Icons.event_busy_rounded
                                      : Icons.check_circle_rounded,
                                ),
                          label: Text(
                            _isUpdatingRsvp
                                ? 'PLEASE WAIT...'
                                : _isRegistered
                                    ? 'CANCEL RSVP'
                                    : 'REGISTER FOR EVENT',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.7,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isRegistered
                                ? Colors.red.shade600
                                : purple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                _sectionTitle('Manage Event'),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: cardBackground,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: cardBorder),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton.icon(
                          onPressed: _editEvent,
                          icon: const Icon(Icons.edit_rounded),
                          label: const Text(
                            'EDIT EVENT',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark
                                ? const Color(0xFFB9AEFF)
                                : purple,
                            side: BorderSide(
                              color: isDark
                                  ? const Color(0xFF8D7FFF)
                                  : purple,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed:
                              _isDeleting ? null : _deleteEvent,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                          ),
                          label: Text(
                            _isDeleting
                                ? 'DELETING...'
                                : 'DELETE EVENT',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDark
                                ? const Color(0xFF542D3A)
                                : const Color(0xFFFFEEEE),
                            foregroundColor: isDark
                                ? const Color(0xFFFFB4B4)
                                : Colors.red,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
