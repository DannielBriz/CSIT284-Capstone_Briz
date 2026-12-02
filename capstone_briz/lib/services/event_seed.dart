
import 'package:cloud_firestore/cloud_firestore.dart';

class EventSeed {
  static Future<void> seedEvents() async {
    final firestore = FirebaseFirestore.instance;
    final eventsCollection = firestore.collection('events');

    print('SEEDER: Starting Firestore seed...');

    try {
      // Get existing events from Firestore
      final existingSnapshot = await eventsCollection.get();

      final existingTitles = existingSnapshot.docs
          .map((doc) => doc.data()['title'] as String?)
          .whereType<String>()
          .toSet();

      print(
        'SEEDER: Existing documents: ${existingSnapshot.docs.length}',
      );

      final now = DateTime.now();

      // Our 10 sample events
      final events = [
        {
          'title': 'Flutter Development Workshop',
          'description':
              'Learn Flutter mobile development fundamentals.',
          'venue': 'Computer Laboratory 1',
          'category': 'Technology',
          'attendeeCount': 24,
          'dateTime': Timestamp.fromDate(
            now.add(const Duration(days: 5)),
          ),
        },
        {
          'title': 'AI and Machine Learning Seminar',
          'description':
              'Explore artificial intelligence and machine learning applications.',
          'venue': 'IT Auditorium',
          'category': 'Technology',
          'attendeeCount': 35,
          'dateTime': Timestamp.fromDate(
            now.add(const Duration(days: 7)),
          ),
        },
        {
          'title': 'Campus Sports Fest',
          'description':
              'Join our exciting campus-wide sports activities.',
          'venue': 'University Sports Complex',
          'category': 'Sports',
          'attendeeCount': 50,
          'dateTime': Timestamp.fromDate(
            now.add(const Duration(days: 10)),
          ),
        },
        {
          'title': 'Leadership Training',
          'description':
              'Develop leadership, communication, and teamwork skills.',
          'venue': 'Conference Room A',
          'category': 'Leadership',
          'attendeeCount': 18,
          'dateTime': Timestamp.fromDate(
            now.add(const Duration(days: 12)),
          ),
        },
        {
          'title': 'Cybersecurity Awareness',
          'description':
              'Learn about online security, privacy, and cyber threats.',
          'venue': 'Computer Laboratory 2',
          'category': 'Technology',
          'attendeeCount': 30,
          'dateTime': Timestamp.fromDate(
            now.add(const Duration(days: 14)),
          ),
        },
        {
          'title': 'Career and Job Fair',
          'description':
              'Meet recruiters and discover internship and career opportunities.',
          'venue': 'University Gymnasium',
          'category': 'Career',
          'attendeeCount': 60,
          'dateTime': Timestamp.fromDate(
            now.add(const Duration(days: 16)),
          ),
        },
        {
          'title': 'Research Presentation',
          'description':
              'Present and explore innovative student research projects.',
          'venue': 'Research Center',
          'category': 'Academic',
          'attendeeCount': 22,
          'dateTime': Timestamp.fromDate(
            now.add(const Duration(days: 18)),
          ),
        },
        {
          'title': 'Community Outreach Program',
          'description':
              'Participate in activities that support our local community.',
          'venue': 'Community Center',
          'category': 'Community',
          'attendeeCount': 40,
          'dateTime': Timestamp.fromDate(
            now.add(const Duration(days: 20)),
          ),
        },
        {
          'title': 'Web Development Competition',
          'description':
              'Showcase your web development skills in a friendly competition.',
          'venue': 'Computer Laboratory 3',
          'category': 'Competition',
          'attendeeCount': 16,
          'dateTime': Timestamp.fromDate(
            now.add(const Duration(days: 22)),
          ),
        },
        {
          'title': 'Student Wellness Day',
          'description':
              'Enjoy activities promoting student wellness and relaxation.',
          'venue': 'Campus Activity Center',
          'category': 'Wellness',
          'attendeeCount': 45,
          'dateTime': Timestamp.fromDate(
            now.add(const Duration(days: 25)),
          ),
        },
      ];

      // Find events that are not yet in Firestore
      final missingEvents = events.where((event) {
        return !existingTitles.contains(event['title']);
      }).toList();

      print('SEEDER: Missing events: ${missingEvents.length}');

      if (missingEvents.isEmpty) {
        print('SEEDER: All 10 events already exist. Nothing to add.');
        return;
      }

      // Add missing events using a batch
      final batch = firestore.batch();

      for (final event in missingEvents) {
        final document = eventsCollection.doc();
        batch.set(document, event);
      }

      await batch.commit();

      print(
        'SEEDER: SUCCESS! Added ${missingEvents.length} missing events.',
      );
    } catch (error, stackTrace) {
      print('SEEDER ERROR: $error');
      print(stackTrace);
    }
  }
}
