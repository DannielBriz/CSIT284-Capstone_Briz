
import 'package:flutter/material.dart';

import '../models/event.dart';
import '../services/event_service.dart';

class AddEventScreen extends StatefulWidget {
  const AddEventScreen({super.key});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final EventService _eventService = EventService();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _venueController = TextEditingController();

  static const Color purple = Color(0xFF5B4BDB);

  String _selectedCategory = 'Technology';
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  bool _isSaving = false;

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get cardColor =>
      isDark ? const Color(0xFF1E1B2E) : Colors.white;

  Color get borderColor =>
      isDark ? const Color(0xFF373249) : const Color(0xFFEAE8F1);

  Color get primaryText =>
      isDark ? Colors.white : const Color(0xFF211B48);

  final List<String> _categories = [
    'Technology',
    'Sports',
    'Leadership',
    'Career',
    'Academic',
    'Community',
    'Competition',
    'Wellness',
    'Other',
  ];

  Future<void> _pickDate() async {
    final today = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 5),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Future<void> _pickTime() async {
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );

    if (pickedTime != null) {
      setState(() {
        _selectedTime = pickedTime;
      });
    }
  }

  Future<void> _saveEvent() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select the event date and time.'),
        ),
      );
      return;
    }

    final eventDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    setState(() {
      _isSaving = true;
    });

    try {
      final newEvent = Event(
        id: '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        dateTime: eventDateTime,
        venue: _venueController.text.trim(),
        category: _selectedCategory,
        attendeeCount: 0,
      );

      await _eventService.addEvent(newEvent);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event added successfully!'),
        ),
      );

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add event: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: primaryText,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.white60 : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildDateTimeButton({
    required String title,
    required String value,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: purple.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isDark ? const Color(0xFFB9AEFF) : purple,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? Colors.white60
                          : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: primaryText,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? Colors.white60 : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _venueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inputDecoration = InputDecoration(
      filled: true,
      fillColor: cardColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: purple,
          width: 1.7,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add New Event',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 750),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(
                    'Event Information',
                    'Fill in the details of your campus event.',
                  ),

                  const SizedBox(height: 24),

                  // EVENT TITLE
                  TextFormField(
                    controller: _titleController,
                    decoration: inputDecoration.copyWith(
                      labelText: 'Event Title',
                      hintText: 'Enter event title',
                      prefixIcon: const Icon(Icons.event),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter an event title.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // DESCRIPTION
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: inputDecoration.copyWith(
                      labelText: 'Description',
                      hintText: 'Describe your event',
                      prefixIcon: const Icon(Icons.description),
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter an event description.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // VENUE
                  TextFormField(
                    controller: _venueController,
                    decoration: inputDecoration.copyWith(
                      labelText: 'Venue',
                      hintText: 'Enter event location',
                      prefixIcon: const Icon(Icons.location_on),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter the event venue.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // CATEGORY
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: inputDecoration.copyWith(
                      labelText: 'Category',
                      prefixIcon: const Icon(Icons.category),
                    ),
                    dropdownColor: cardColor,
                    items: _categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      }
                    },
                  ),

                  const SizedBox(height: 30),

                  _buildSectionTitle(
                    'Date and Time',
                    'Choose when your event will take place.',
                  ),

                  const SizedBox(height: 18),

                  // DATE
                  _buildDateTimeButton(
                    title: 'Event Date',
                    value: _selectedDate == null
                        ? 'Select Date'
                        : '${_selectedDate!.month}/${_selectedDate!.day}/${_selectedDate!.year}',
                    icon: Icons.calendar_month_rounded,
                    onPressed: _pickDate,
                  ),

                  const SizedBox(height: 14),

                  // TIME
                  _buildDateTimeButton(
                    title: 'Event Time',
                    value: _selectedTime == null
                        ? 'Select Time'
                        : _selectedTime!.format(context),
                    icon: Icons.access_time_rounded,
                    onPressed: _pickTime,
                  ),

                  const SizedBox(height: 30),

                  // SAVE BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveEvent,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.add_rounded),
                      label: Text(
                        _isSaving ? 'Saving Event...' : 'Save Event',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: purple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
