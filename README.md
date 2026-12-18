# SIGAC Mobile

**Integrated Healthcare Appointment Management System — Mobile Client**

<p align="center">
  <a href="https://youtu.be/-bzRQTubeB8">
    <img src="https://img.youtube.com/vi/-bzRQTubeB8/maxresdefault.jpg"
         alt="SIGAC Mobile — CS50x Final Project Demonstration"
         width="720">
  </a>
</p>

<p align="center">
  <strong>
    <a href="https://youtu.be/-bzRQTubeB8">
      Watch the CS50x Final Project Demonstration
    </a>
  </strong>
</p>

**Integrated Healthcare Appointment Management System — Mobile Client**

SIGAC Mobile is a Flutter application designed to provide patients and healthcare professionals with secure mobile access to healthcare appointment management services.

The application is part of the SIGAC ecosystem and communicates with a centralized Laravel REST API, which manages authentication, authorization, business rules, appointment scheduling, notifications, and data persistence.

## SIGAC Ecosystem

SIGAC is composed of two complementary applications:

| Project | Description | Repository |
|---|---|---|
| SIGAC Web & REST API | Centralized backend, web application, business logic, and database management | [Backend repository](https://github.com/andesteban09-eng/sistemaAgendamiento) |
| SIGAC Mobile | Cross-platform mobile client developed with Flutter | [Mobile repository](https://github.com/andesteban09-eng/sigac-mobile) |

Both applications share the same backend infrastructure and business rules, ensuring consistency across web and mobile environments.

## Technology Stack

### Mobile Application

- Flutter
- Dart
- Material UI
- GoRouter
- Calendar View
- Firebase Core
- Firebase Cloud Messaging
- Flutter Secure Storage
- Local Authentication
- Shared Preferences
- HTTP

### Backend Infrastructure

- PHP
- Laravel
- Laravel Sanctum
- Laravel Livewire
- Laravel Volt
- Oracle Database XE 21c
- Oracle Instant Client
- OCI8
- Docker
- Nginx
- Laravel Queue
- Laravel Scheduler
- Firebase Cloud Messaging
- Email send provider

## System Architecture

```mermaid
flowchart TD
    M[SIGAC Mobile - Flutter]
    W[SIGAC Web - Livewire]
    N[Nginx]
    A[Laravel REST API v1]
    B[Laravel Business Logic]
    D[(Oracle Database)]
    Q[Database Queue]
    S[Laravel Scheduler]
    WK[Queue Worker]
    F[Firebase Cloud Messaging]
    E[Mailtrap Email Sending]

    M -->|HTTP / REST| N
    W --> N
    N --> A
    N --> B
    A --> B
    B --> D
    B --> Q
    S --> B
    Q --> WK
    WK --> F
    WK --> E
    F -->|Push Notifications| M
```

The mobile application does not connect directly to the database.

All business operations are processed by the Laravel backend, which acts as the authoritative source for application data, access control, and business rules.

## Supported User Roles

### Patients

Patients can:

- Create an account.
- Verify their email address using OTP codes.
- Sign in securely.
- Recover and change their password.
- Complete and update their personal profile.
- Access a personalized dashboard.
- Browse healthcare service categories.
- Explore available healthcare services.
- Consult appointment availability.
- Schedule healthcare appointments.
- View appointment details and history.
- Filter appointments by status and date.
- Reschedule eligible appointments.
- Cancel eligible appointments.
- Update appointment observations.
- Receive appointment notifications and reminders.
- Access their notification history.

### Healthcare Professionals

Healthcare professionals can:

- Sign in using their existing SIGAC account.
- Access a personalized professional dashboard.
- Consult daily appointment metrics.
- View their assigned appointments.
- Access their professional calendar.
- Navigate between monthly, weekly, and daily calendar views.
- Filter appointments by status and date.
- Consult appointment details.
- Mark eligible confirmed appointments as completed.
- Update their personal profile.
- Receive appointment notifications and reminders.

Administrative and healthcare assistant workflows are managed through the SIGAC Web application.

## Authentication and Security

SIGAC Mobile integrates with the Laravel Sanctum authentication system through a versioned REST API.

Security features include:

- Bearer token authentication.
- Secure local storage of access tokens.
- Access token expiration.
- Authenticated session restoration.
- Biometric authentication for local session access.
- Email verification through OTP codes.
- Password recovery through OTP verification.
- Authenticated password changes.
- Role-based authorization.
- Server-side account validation.
- Automatic handling of unauthorized sessions.
- Device-specific token revocation.
- Server-side request validation.
- API rate limiting.

Sensitive business operations and authorization decisions are enforced by the backend rather than relying exclusively on client-side validation.

Biometric authentication provides an additional local access mechanism and does not replace backend authentication.

## Appointment Management

Appointment operations follow the centralized business rules implemented in SIGAC Web.

These rules include:

- Prevention of duplicate appointment bookings.
- Validation of healthcare professional availability.
- Validation of healthcare service availability.
- Validation of healthcare location availability.
- Prevention of simultaneous conflicting appointments.
- Appointment ownership verification.
- Restrictions based on appointment status.
- A maximum of three appointment rescheduling operations.
- A minimum 24-hour notice for eligible appointment modifications and cancellations.
- Automatic processing of expired pending appointments.

Supported appointment states:

| Status | Description |
|---|---|
| Pending | Appointment scheduled and awaiting confirmation |
| Confirmed | Patient arrival has been confirmed |
| Completed | Healthcare service has been completed |
| Cancelled | Appointment has been cancelled |
| No-show | Patient did not attend the scheduled appointment |

The backend is responsible for validating all appointment state transitions.

## Notifications

SIGAC Mobile integrates Firebase Cloud Messaging with the centralized SIGAC notification system.

Notification capabilities include:

- Automatic device registration after authentication and notification authorization.
- Firebase Cloud Messaging token synchronization.
- FCM token refresh handling.
- Device association with authenticated user accounts.
- Device unlinking during supported session termination workflows.
- Push notification reception.
- Notification history.
- Unread notification counters.
- Individual notification read status.
- Marking all notifications as read.
- Appointment scheduling notifications.
- Appointment rescheduling notifications.
- Appointment cancellation notifications.
- Appointment confirmation notifications.
- Appointment completion notifications.
- Appointment reminders.

The backend processes notification delivery through asynchronous queue workers.

### Notification Architecture

```mermaid
sequenceDiagram
    participant M as SIGAC Mobile
    participant F as Firebase Messaging
    participant A as SIGAC REST API
    participant D as Oracle Database
    participant W as Queue Worker

    M->>F: Request notification permission
    F-->>M: FCM registration token
    M->>A: Register authenticated device
    A->>D: Persist device association
    A-->>M: Registration successful

    A->>D: Persist notification and delivery job
    W->>D: Retrieve queued job
    W->>F: Send push notification
    F-->>M: Deliver notification
    M->>A: Synchronize notification history
```

Firebase administrative credentials are managed exclusively by the backend infrastructure and must never be included in the mobile application.

## User Interface and Accessibility

SIGAC Mobile implements a consistent visual identity shared with the SIGAC ecosystem.

The application includes:

- Custom SIGAC branding.
- Native splash screens.
- Application onboarding.
- Responsive layouts.
- Reusable interface components.
- Appointment status indicators.
- Interactive calendars.
- Loading, empty, and error states.
- Light theme.
- Dark theme.
- System appearance synchronization.
- Configurable font sizes.
- Persistent appearance preferences.
- Theme-aware logos and interface elements.

Appearance preferences are stored locally and restored when the application starts.

## REST API Integration

The mobile application communicates with the versioned SIGAC REST API.

Base path:

```text
/api/v1
```

### API Endpoints

#### Authentication

| Method | Endpoint |
|---|---|
| GET | `/health` |
| POST | `/register` |
| POST | `/tokens` |
| DELETE | `/tokens/current` |
| GET | `/me` |
| POST | `/email/verification/request` |
| POST | `/email/verification/verify` |

#### Password Management

| Method | Endpoint |
|---|---|
| POST | `/password/reset/request` |
| POST | `/password/reset/verify` |
| POST | `/password/reset/confirm` |
| POST | `/password/change/request` |
| POST | `/password/change/verify` |
| POST | `/password/change/confirm` |

#### Profile

| Method | Endpoint |
|---|---|
| GET | `/profile` |
| PUT | `/profile` |
| GET | `/profile/document-types` |

#### Patient Services and Appointments

| Method | Endpoint |
|---|---|
| GET | `/paciente/dashboard` |
| GET | `/paciente/tipos-servicio` |
| GET | `/paciente/tipos-servicio/{id}/servicios` |
| GET | `/paciente/servicios/{id}/disponibilidad` |
| GET | `/paciente/citas` |
| POST | `/paciente/citas` |
| GET | `/paciente/citas/{id}` |
| PATCH | `/paciente/citas/{id}` |
| PATCH | `/paciente/citas/{id}/cancelar` |
| GET | `/paciente/citas/{id}/disponibilidad` |

#### Healthcare Professionals

| Method | Endpoint |
|---|---|
| GET | `/profesional/dashboard` |
| GET | `/profesional/agenda` |
| GET | `/profesional/citas` |
| GET | `/profesional/citas/{id}` |
| PATCH | `/profesional/citas/{id}/realizar` |

#### Notifications and Devices

| Method | Endpoint |
|---|---|
| PUT | `/dispositivos/actual` |
| DELETE | `/dispositivos/actual` |
| GET | `/notificaciones` |
| GET | `/notificaciones/no-leidas` |
| PATCH | `/notificaciones/{id}/leer` |
| PATCH | `/notificaciones/leer-todas` |

The complete mobile integration relies on 37 versioned API endpoints.

A compatible backend version is required to use all mobile application features.

## Application Architecture

The mobile application separates presentation, application state, API communication, and domain data.

Its main architectural responsibilities include:

- Views and reusable widgets.
- Application controllers.
- Authentication and session management.
- API services.
- Domain models.
- Navigation and routing.
- Application configuration.
- Theme and appearance management.
- Notification management.
- Secure local persistence.

This separation allows the mobile application to evolve independently while maintaining a consistent integration contract with the backend.

## Getting Started

### Prerequisites

- Flutter SDK compatible with the project.
- Dart SDK compatible with the project.
- Android Studio or Visual Studio Code.
- Android SDK.
- Android emulator or physical Android device.
- A running SIGAC backend instance.
- Firebase project configuration for push notifications.

Android is the primary development and validation platform for this project.

### Clone the Repository

```bash
git clone https://github.com/andesteban09-eng/sigac-mobile.git
cd sigac-mobile
```

### Install Dependencies

```bash
flutter pub get
```

### Configure the Backend

The backend must be installed and running before using the mobile application.

Backend repository:

https://github.com/andesteban09-eng/sistemaAgendamiento

Follow the backend repository documentation to configure Laravel, Oracle Database, Docker, Nginx, and background services.

### Configure the API URL

The API base URL can be supplied using a Dart compile-time environment variable.

For an Android emulator accessing the local Docker environment:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8082/api/v1
```

For an externally accessible HTTPS deployment:

```bash
flutter run --dart-define=API_BASE_URL=https://your-domain.example/api/v1
```

Physical devices require a backend address accessible from their network.

The default Docker configuration binds Nginx to the host loopback interface. Direct access from another physical device requires additional network configuration or an appropriate HTTPS tunnel.

HTTPS should be used for production environments.

### Firebase Configuration

Firebase Cloud Messaging requires a configured Firebase project.

To configure an independent Firebase environment, install the Firebase CLI and FlutterFire CLI, authenticate with Firebase, and run:

```bash
flutterfire configure
```

Ensure that the generated configuration corresponds to the intended application and Firebase project.

Firebase client configuration must not be confused with administrative service account credentials.

Never commit:

- Firebase administrative service account files.
- Private keys.
- Android signing credentials.
- Backend environment files.
- Database credentials.
- Private API credentials.

### Run the Application

```bash
flutter run
```

### Static Analysis

```bash
flutter analyze
```

### Code Formatting

```bash
dart format lib
```

### Build an Android APK

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://your-domain.example/api/v1
```

Production distribution requires appropriate application signing and deployment configuration.

## Quality Assurance

SIGAC Mobile has undergone static analysis and manual functional validation during development.

Validated development workflows include:

- Authentication and session management.
- Patient and professional interfaces.
- Appointment management.
- Calendar navigation.
- Appearance customization.
- Notification device registration.
- Account switching and device association.

The Laravel backend maintains an automated test suite covering authentication, authorization, appointment management, business rules, notifications, and transactional integrity.

A dedicated automated Flutter test suite remains a future improvement.

## Development Status

SIGAC Mobile is an academic software engineering project under active development.

Current development focuses on:

- Mobile and backend integration.
- Functional stability.
- Security validation.
- Notification delivery.
- Technical documentation.
- Deployment reproducibility.

### Future Improvements

- Automated Flutter unit and widget tests.
- Integration and end-to-end testing.
- Continuous integration pipelines.
- Internationalization and localization.
- Improved accessibility.
- Offline capabilities where appropriate.
- Production deployment infrastructure.
- Additional platform validation.


## Academic Context and Project Integrity

SIGAC originated as an academic software development project within the Analysis and Software Development program at SENA, Colombia.

SIGAC Mobile was developed as the final project for Harvard University's CS50x course. It extends the original SIGAC Web system through a dedicated Flutter mobile application and additional backend integration.

The original web application provided the initial domain model, administrative workflows, and appointment scheduling rules.

The work developed for CS50x includes the mobile application, versioned REST API integration, mobile authentication, Firebase Cloud Messaging, notification management, and automated appointment reminders.

SIGAC Mobile has not been submitted as a separate final project at SENA.

This project is independent and is not affiliated with or endorsed by Harvard University or any healthcare institution.

The application focuses on healthcare appointment management and does not provide medical diagnosis or electronic health record functionality.

For details about external resources, dependencies, and AI assistance, see [the attribution documentation](docs/cs50/ATTRIBUTION.md).


## Author

**Andersson Esteban Peña Romero**

Software Development Student

Analysis and Software Development — SENA

Colombia

GitHub: https://github.com/andesteban09-eng

## Related Repository

**SIGAC Web — Backend and REST API**

https://github.com/andesteban09-eng/sistemaAgendamiento

---

SIGAC — Integrated Healthcare Appointment Management System.
