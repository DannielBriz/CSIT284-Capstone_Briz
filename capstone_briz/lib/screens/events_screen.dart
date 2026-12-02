
import 'package:flutter/material.dart';

import '../models/event.dart';
import '../services/event_service.dart';
import '../widgets/event_card.dart';

class EventsScreen extends StatefulWidget {
  final void Function(Event event) onOpenEvent;

  const EventsScreen({
    super.key,
    required this.onOpenEvent,
  });

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final EventService _eventService = EventService();
  final TextEditingController _searchController =
      TextEditingController();

  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _sortOption = 'Earliest First';

  final List<String> _categories = [
    'All',
    'Technology',
    'Sports',
    'Leadership',
    'Career',
    'Academic',
    'Community',
    'Competition',
    'Wellness',
  ];

  bool get _isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get _surfaceColor =>
      _isDark ? const Color(0xFF1E1B2E) : Colors.white;

  Color get _primaryText =>
      _isDark ? Colors.white : const Color(0xFF29243D);

  Color get _secondaryText =>
      _isDark ? Colors.white70 : Colors.grey.shade700;

  Color get _borderColor =>
      _isDark ? const Color(0xFF373249) : const Color(0xFFEAE8F1);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Event> _filterAndSortEvents(List<Event> events) {
    final query = _searchQuery.toLowerCase();

    final filteredEvents = events.where((event) {
      final matchesSearch =
          event.title.toLowerCase().contains(query) ||
          event.description.toLowerCase().contains(query) ||
          event.venue.toLowerCase().contains(query) ||
          event.category.toLowerCase().contains(query);

      final matchesCategory =
          _selectedCategory == 'All' ||
          event.category.toLowerCase() ==
              _selectedCategory.toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();

    if (_sortOption == 'Earliest First') {
      filteredEvents.sort(
        (a, b) => a.dateTime.compareTo(b.dateTime),
      );
    } else {
      filteredEvents.sort(
        (a, b) => b.dateTime.compareTo(a.dateTime),
      );
    }

    return filteredEvents;
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _searchQuery = '';
    });
  }

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _searchQuery = '';
      _selectedCategory = 'All';
      _sortOption = 'Earliest First';
    });
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String description,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 65,
              color: _isDark
                  ? Colors.white38
                  : Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: _primaryText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _secondaryText,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 12),
              action,
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Event>>(
      stream: _eventService.getEvents(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Error loading events:\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: TextStyle(color: _primaryText),
              ),
            ),
          );
        }

        final events = snapshot.data ?? [];

        if (events.isEmpty) {
          return _buildEmptyState(
            icon: Icons.event_busy,
            title: 'No events available yet.',
            description:
                'Events added to Firestore will appear here.',
          );
        }

        final displayedEvents = _filterAndSortEvents(events);

        return Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
              child: Container(
                decoration: BoxDecoration(
                  color: _surfaceColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: _isDark ? 0.15 : 0.05,
                      ),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(color: _primaryText),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.trim();
                    });
                  },
                  decoration: InputDecoration(
                    hintText:
                        'Search events, venues, categories...',
                    hintStyle: TextStyle(
                      color: _secondaryText.withValues(alpha: 0.7),
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF8B7CF6),
                      size: 25,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: Icon(
                              Icons.close_rounded,
                              color: _secondaryText,
                            ),
                            onPressed: _clearSearch,
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 19,
                    ),
                  ),
                ),
              ),
            ),

            // Category filters
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  final isSelected =
                      _selectedCategory == category;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      selectedColor: const Color(0xFF5B4BDB),
                      backgroundColor: _surfaceColor,
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFF5B4BDB)
                            : _borderColor,
                      ),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : _secondaryText,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                    ),
                  );
                },
              ),
            ),

            // Result count and sorting
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${displayedEvents.length} event(s) found',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF8B7CF6),
                      ),
                    ),
                  ),
                  Text(
                    'Sort:',
                    style: TextStyle(
                      fontSize: 12,
                      color: _secondaryText,
                    ),
                  ),
                  const SizedBox(width: 6),
                  DropdownButton<String>(
                    value: _sortOption,
                    dropdownColor: _surfaceColor,
                    underline: const SizedBox(),
                    style: TextStyle(
                      color: _primaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Earliest First',
                        child: Text('Earliest'),
                      ),
                      DropdownMenuItem(
                        value: 'Latest First',
                        child: Text('Latest'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _sortOption = value;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),

            // Event results
            Expanded(
              child: displayedEvents.isEmpty
                  ? _buildEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matching events found.',
                      description:
                          'Try another search or category.',
                      action: TextButton.icon(
                        onPressed: _clearFilters,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Clear Filters'),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        12,
                        16,
                        90,
                      ),
                      itemCount: displayedEvents.length,
                      itemBuilder: (context, index) {
                        final event = displayedEvents[index];

                        return EventCard(
                          event: event,
                          onTap: () =>
                              widget.onOpenEvent(event),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
