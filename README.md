# School Event RSVP App

A Flutter-based application that allows students to browse school events, register their attendance, and manage their event registrations.

---

## 1. Project Overview

The School Event RSVP App is a mobile and web application developed to simplify the process of discovering and registering for school events.

Traditional event registration may involve manual sign-up processes, making it difficult for students to keep track of upcoming activities and their registrations.

This application provides a centralized platform where students can browse available campus events, view event information, register or cancel their attendance, and monitor attendee counts.

The system is intended primarily for students who want an easier way to participate in school activities.

## 2. Project Objectives

The main objectives of the School Event RSVP App are:

- To provide a centralized platform for browsing upcoming school events.
- To allow students to register for and cancel their event attendance.
- To display event information, including descriptions, schedules, venues, and categories.
- To provide updated attendee counts for each event.
- To allow users to manage and view their registered events.
- To provide event management functionality for creating, editing, and deleting events.
- To apply object-oriented programming principles in developing a maintainable software application.

## 3. Student Information

| Information | Details |
|---|---|
| Full Name | Danniel Roque T. Briz |
| Course | Object-Oriented Software Design (OOSD) |
| Year and Section | [Enter your Year and Section] |
| Project Type | Individual Capstone Project |

## 4. Features

### Event Browsing
- View available school events.
- View event titles, descriptions, dates, venues, and categories.
- Display attendee counts.

### Event Details
- View detailed information about individual events.
- View event registration status.
- Access event management options.

### RSVP Management
- Register for available events.
- Cancel existing registrations.
- Prevent duplicate registrations.
- Automatically update attendee counts when registrations are created or cancelled.

### My Events
- View events registered by the current user.
- Display registration information.
- Manage event registrations.

### Event Management
- Add new school events.
- Edit existing event information.
- Delete events.

### Search, Filtering, and Sorting
- Search events by title, description, venue, or category.
- Filter events by category.
- Sort events by earliest or latest date.

### User Authentication
- Automatically authenticate users through Firebase Anonymous Authentication.
- Maintain a Firebase user identifier for associating registrations with users.

### Theme Customization
- Switch between light mode and dark mode.

## 5. Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Application framework |
| Dart | Programming language |
| Firebase Core | Firebase initialization |
| Firebase Authentication | Anonymous user authentication |
| Cloud Firestore | Cloud database and real-time data synchronization |
| Git | Version control |
| GitHub | Source code hosting |
| Visual Studio Code | Development environment |

### Main Dependencies

- `firebase_core`
- `firebase_auth`
- `cloud_firestore`
- `cupertino_icons`

## 6. Software Design

The application uses a layered organization to separate the user interface, application services, and data model.

### System Architecture

**Presentation Layer**

Responsible for displaying the application's interface and handling user interactions.

Main components:
- HomeScreen
- EventsScreen
- EventDetailsScreen
- MyEventsScreen
- AddEventScreen
- EditEventScreen
- EventCard
- BottomNavigation

**Service Layer**

Responsible for handling application operations and communicating with Firebase.

Main components:
- EventService
- AuthService
- ThemeController
- EventSeed

**Model Layer**

Contains the data structure used to represent school events.

Main component:
- Event

**Backend Layer**

Firebase provides the application's backend services.

- Firebase Authentication handles anonymous user authentication.
- Cloud Firestore stores event information and registration records.

### Class Design

The application uses separate classes to organize its responsibilities.

**Event**

Represents a school event and contains its ID, title, description, date and time, venue, category, and attendee count.

**EventService**

Handles event operations, including creating, retrieving, updating, and deleting events. It also manages RSVP registration and cancellation.

**AuthService**

Handles Firebase authentication and provides access to the current authenticated user's information.

**ThemeController**

Manages the application's theme settings and notifies the interface when the theme changes.

### Object-Oriented Programming Principles

The application applies object-oriented programming concepts through its class structure.

- **Encapsulation:** Related application data and operations are organized within their respective classes.
- **Abstraction:** Database operations are handled through service methods, allowing screens to use application functionality without directly implementing Firestore operations.
- **Inheritance:** Flutter screen and widget classes inherit from framework classes such as StatefulWidget and StatelessWidget. ThemeController extends ChangeNotifier.
- **Polymorphism:** Flutter widget classes provide their own implementations of framework methods, such as build().

### Design Pattern

**Singleton Pattern**

ThemeController uses a Singleton implementation through its private constructor and static instance. This provides one shared theme controller throughout the application.

## 7. Installation and Setup Instructions

Follow these instructions to run the application locally.

### Prerequisites

Install the following:

- Flutter SDK
- Dart SDK (included with Flutter)
- Visual Studio Code or another Flutter-compatible IDE
- Git
- A Firebase project

### Step 1: Clone the Repository

Open a terminal and execute:

```bash
git clone https://github.com/DannielBriz/CSIT284-Capstone_Briz.git
```

Navigate to the Flutter project directory:

```bash
cd CSIT284-Capstone_Briz/capstone_briz
```

### Step 2: Configure Firebase

1. Create or access a Firebase project.
2. Configure the application using FlutterFire CLI.
3. Generate the Firebase configuration for your target platforms.
4. Enable Anonymous Authentication in Firebase Authentication.
5. Create a Cloud Firestore database.

The application uses the following Firestore collections:

- `events` - Stores school event information.
- `registrations` - Stores user event registrations.

The Firebase configuration files are generated through FlutterFire configuration.

### Step 3: Install Dependencies

Run:

```bash
flutter pub get
```

### Step 4: Run the Application

To run the application in Google Chrome:

```bash
flutter run -d chrome
```

To run on a connected device:

```bash
flutter run
```

**Note:** A properly configured Firebase project and appropriate Firestore security rules are required for the application to access its backend services.

## 8. Screenshots

Screenshots of the application can be added to the repository under a `screenshots/` directory.

Recommended screenshots:

## Screenshots

### Events Screen
![Events Screen](capstone_briz/screenshots/events_screen.png)

### Event Details
![Event Details](capstone_briz/screenshots/event_details.png)

### My Events
![My Events](capstone_briz/screenshots/my_events.png)

### Add Event
![Add Event](capstone_briz/screenshots/add_event.png)

### Edit Event
![Edit Event](capstone_briz/screenshots/edit_event.png)

### Dark Mode
![Dark Mode](capstone_briz/screenshots/dark_mode.png)

### Successful RSVP
![Successful RSVP](capstone_briz/screenshots/successful_rsvp.png)

Example repository structure:

```text
screenshots/
├── home_screen.png
├── events_screen.png
├── event_details.png
├── add_event.png
├── edit_event.png
├── my_events.png
└── dark_mode.png
```

## 9. Known Limitations

The current version of the application has the following limitations:

- QR code-based attendance checking is not implemented.
- Calendar export functionality is not implemented.
- User authentication currently uses Firebase Anonymous Authentication rather than a full account registration and login system.
- The application depends on an active internet connection for Firebase-backed operations.
- The application is still subject to further testing and improvements.

## 10. Future Improvements

Possible enhancements for future versions include:

- Implementing student accounts with email and password authentication.
- Adding administrator and student roles with appropriate permissions.
- Implementing QR code-based event attendance verification.
- Adding calendar integration and event reminders.
- Implementing push notifications for upcoming events.
- Improving event management and reporting functionality.
- Adding additional validation and error-handling mechanisms.
- Improving the overall user interface and accessibility.

## 11. Project Status

The School Event RSVP App is an individual capstone project developed for Object-Oriented Software Design.

The current version implements event browsing, event management, RSVP registration and cancellation, attendee counting, and user event tracking through Firebase.

Further testing, documentation, and enhancements may be performed as part of the project's continued development.

---

## 12. Repository

**GitHub Repository:**  
https://github.com/DannielBriz/CSIT284-Capstone_Briz

**Developer:** Danniel Roque T. Briz
 
 
