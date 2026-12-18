# SIGAC Mobile — Medical Appointment Management System

#### Video Demo: [Video URL to be added]

#### Description:

## Overview

SIGAC Mobile is a healthcare appointment management application developed using Flutter and Dart. It allows patients and healthcare professionals to interact with a centralized scheduling system through a mobile interface.

Patients can register, authenticate, manage their profiles, explore available healthcare services, schedule appointments, review upcoming appointments, reschedule or cancel eligible bookings, and receive notifications.

Healthcare professionals can access their dashboards, view their schedules, inspect assigned appointments, and register completed consultations.

The application communicates with a REST API developed in PHP using Laravel. The backend manages authentication, authorization, appointment availability, business rules, database transactions, notifications, and scheduled background operations.

The project demonstrates the integration of mobile development, web services, relational databases, authentication, asynchronous processing, and software architecture.

## Project Background and CS50 Scope

SIGAC originally began as an academic web development project at Colombia's Servicio Nacional de Aprendizaje (SENA). Its initial implementation included a Laravel web application, an Oracle relational database, administrative workflows, and healthcare appointment scheduling rules.

For the CS50x final project, the system was extended to support a dedicated mobile client.

This extension required designing and implementing a versioned REST API, refactoring backend logic into shared application services, developing the Flutter application, implementing mobile authentication and appointment workflows, and integrating Firebase Cloud Messaging.

The CS50 project therefore focuses on SIGAC Mobile and the backend extensions necessary for its operation, rather than claiming the original web application as entirely new work.

## Features

### Authentication and Account Management

Users can register a patient account, verify their email using a one-time password, sign in, recover their password, and update their profile.

The mobile application authenticates through Laravel Sanctum. Access tokens are used in HTTP Authorization headers and stored using Flutter Secure Storage.

The application supports session restoration and role-based navigation. Patient and professional accounts are supported, while unsupported roles cannot access the mobile interfaces.

Biometric authentication provides an optional local convenience mechanism and does not replace server-side authorization.

### Patient Appointment Management

Patients can browse service categories, select healthcare services, search available appointment times, and confirm reservations.

They can also review appointment details and manage existing bookings.

The backend enforces appointment restrictions, including availability checks, ownership verification, a maximum of three rescheduling operations, and a minimum 24-hour notice for eligible modifications or cancellations.

These rules are validated by the backend rather than trusting information provided by the mobile application.

### Healthcare Professional Features

Healthcare professionals have access to dashboards displaying information about their appointments.

They can navigate their schedules through calendar views, inspect assigned appointments, and mark eligible consultations as completed.

The backend verifies that each professional is authorized to access and update the corresponding appointment.

### Notifications

SIGAC Mobile integrates Firebase Cloud Messaging to receive appointment-related push notifications.

The application registers its FCM token with the authenticated backend and maintains notification information through the REST API.

Users can consult their notification history, identify unread messages, and mark individual or all notifications as read.

The Laravel backend processes notification jobs asynchronously and uses scheduled commands to generate appointment reminders.

Firebase administrative credentials remain exclusively on the backend.

### User Interface

The mobile application includes onboarding, login and registration screens, role-specific dashboards, appointment views, calendar components, and profile management.

Its interface supports light and dark themes, configurable appearance preferences, reusable widgets, and adaptive visual resources.

## System Architecture

SIGAC consists of two independently maintained applications:

- **SIGAC Web and REST API:** Laravel backend, business logic, administrative web interfaces, Oracle Database, Docker infrastructure, and background processes.
- **SIGAC Mobile:** Flutter application for patients and healthcare professionals.

The mobile application uses HTTP requests and JSON responses to communicate with the versioned `/api/v1` interface.

The backend currently provides 37 API routes covering authentication, account management, profiles, healthcare services, appointment operations, professional schedules, notifications, and mobile devices.

Laravel handles data validation, authorization, transactions, and persistence.

Oracle Database XE 21c stores the relational data. Docker Compose coordinates Laravel PHP-FPM, Nginx, a queue worker, and a scheduler in the development infrastructure.

This design allows the web and mobile clients to reuse the same application services and business rules.

## Project Files

### Application Entry Point

`lib/main.dart` initializes Firebase, configures application controllers and services, manages application lifecycle events, and creates the main Flutter widget.

### Configuration and Routing

The `lib/config/` directory contains application routes, themes, colors, appearance configuration, and access policies.

`app_router.dart` uses GoRouter to control navigation, handle authentication states, and restrict access according to the user's role.

### Controllers

The `lib/controllers/` directory contains the application's presentation and state-management logic.

Examples include:

- `auth_controller.dart`: authentication state and session handling.
- `registration_controller.dart`: patient registration.
- `agendamiento_controller.dart`: appointment booking workflow.
- `citas_paciente_controller.dart`: patient appointment management.
- `agenda_profesional_controller.dart`: professional calendar state.
- `citas_profesional_controller.dart`: professional appointment management.
- `notification_controller.dart`: device registration and notifications.
- `appearance_controller.dart`: visual preferences.

Controllers coordinate operations between the interface and application services.

### Services

The `lib/services/` directory implements communication with backend resources and other platform services.

`api_service.dart` provides a shared HTTP client with JSON encoding, Bearer authentication headers, timeouts, response decoding, and structured error handling.

Other services manage authentication, appointments, dashboards, professional schedules, notifications, profiles, secure storage, biometric authentication, and user preferences.

`notification_service.dart` integrates Firebase Messaging, including permission requests, FCM tokens, token updates, and incoming message streams.

### Models

The `lib/models/` directory contains data representations for API responses and domain entities, including appointments, healthcare services, availability, professional schedules, profiles, notifications, and authentication sessions.

These models help separate JSON communication from presentation logic.

### Views and Reusable Widgets

The `lib/views/` directory contains the screens displayed to users.

These are organized into authentication, patient, professional, onboarding, and shared views.

Patient appointment screens cover service selection, available schedules, confirmation, and booking results.

Professional screens provide dashboards, schedules, and assigned appointments.

The `lib/widgets/` directory contains reusable interface elements, including calendars, appointment cards, forms, status indicators, notification controls, and navigation components.

### Platform Configuration

`pubspec.yaml` defines Flutter dependencies and application assets.

`lib/firebase_options.dart` contains generated Firebase client configuration.

The `android/` directory contains Android-specific application configuration, generated resources, and Firebase integration settings.

The `assets/images/` directory contains application branding and theme-specific visual resources.

## Design Decisions

### Shared Backend Business Logic

One of the most important decisions was to avoid implementing separate appointment validation rules inside Flutter.

Instead, the original Laravel backend was refactored so that its business logic could be reused by web controllers and REST API controllers.

This reduces duplicated logic and inconsistent behavior between clients.

### Versioned REST API

The API uses the `/api/v1` prefix to establish a clear integration contract.

This supports independent client development and provides a foundation for future API evolution.

### Separating Controllers, Services, and Models

The Flutter application separates interface state, API communication, and domain data.

This makes components easier to understand, modify, and reuse.

### Secure Authentication

Laravel Sanctum was selected for API authentication, while Flutter Secure Storage is used for local token storage.

Server-side authorization remains mandatory, independently of mobile navigation restrictions.

### Asynchronous Notifications

Firebase Cloud Messaging was integrated with Laravel queues and scheduled background processing.

This approach avoids exposing administrative credentials to the mobile application and separates notification delivery from the main request-response workflow.

## Installation and Execution

The application requires a compatible Flutter SDK, an Android emulator or device, and a running SIGAC backend.

The backend source code and setup instructions are available at:

https://github.com/andesteban09-eng/sistemaAgendamiento

Clone the mobile repository and select the final project branch:

```bash
git clone https://github.com/andesteban09-eng/sigac-mobile.git
cd sigac-mobile
git switch cs50/final-project
flutter pub get
```

Configure Firebase for the intended application environment.

With the backend available through the local Docker configuration, run the application on an Android emulator:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8082/api/v1
```

Physical devices require an accessible backend network address.

For static analysis:

```bash
flutter analyze
```

An Android release build can be generated using `flutter build apk` with an appropriate API base URL and Android signing configuration.

The application's full functionality requires its backend services, database, email provider, and Firebase configuration to be available.

Private environment credentials and Firebase administrative service account keys are not included in the project source code.

## Testing

The mobile application has undergone static analysis and manual functional testing during development.

The Laravel backend maintains an automated test suite covering authentication, authorization, business rules, appointment scheduling, notifications, and transactional integrity.

The latest reported backend execution completed 1,116 tests with 4,489 assertions.

These results describe the backend test suite, not a separate automated Flutter test suite.

Automated Flutter widget and integration tests remain potential future improvements.

## Academic Attribution and AI Assistance

The pre-existing SIGAC web application originated as an academic project at SENA.

ChatGPT was used as a development assistant for code generation, debugging, refactoring suggestions, automated tests, technical analysis, and documentation.

The developer directed the functional requirements, business rules, architectural decisions, implementation priorities, integration, and validation.

AI contributions must also be attributed in the relevant source-code comments according to CS50's academic honesty requirements.

Additional details are documented in `docs/cs50/ATTRIBUTION.md`.

## Conclusion

SIGAC Mobile demonstrates how an existing software system can evolve to support multiple clients through a shared REST API.

The project combines mobile user interfaces, authentication, relational data, backend business logic, asynchronous notifications, and reusable software components.

Future improvements may include automated Flutter tests, additional accessibility features, internationalization, offline capabilities, and production deployment infrastructure.