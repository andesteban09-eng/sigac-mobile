# SIGAC Mobile — Project Scope and Attribution

## Project Background

SIGAC (Sistema Integral de Gestión, Automatización y Agendamiento de Citas) originated as an academic software development project during the Software Analysis and Development program at Colombia's Servicio Nacional de Aprendizaje (SENA).

The original project consisted of a Laravel-based web application for managing medical appointments, healthcare professionals, patients, administrative personnel, services, and schedules.

Its existing relational data model, business rules, and administrative workflows provided the foundation for further development.

## CS50x Final Project Scope

For the CS50x final project, SIGAC was extended into a system capable of supporting a dedicated mobile application.

The work included:

- Designing and implementing a versioned REST API using Laravel and Sanctum.
- Refactoring backend business logic into reusable application services.
- Implementing mobile authentication and account management endpoints.
- Exposing patient appointment scheduling, cancellation, and rescheduling operations.
- Implementing professional dashboards, schedules, and appointment management endpoints.
- Developing SIGAC Mobile using Flutter and Dart.
- Integrating the mobile application with the Laravel REST API.
- Implementing Firebase Cloud Messaging, device registration, and notification management.
- Developing automated appointment reminders.
- Extending the database schema and automated tests to support these features.

The final project focuses on the mobile application and the backend extensions required to support it.

## Technical Decisions

The backend remains responsible for authentication, authorization, scheduling constraints, and data integrity.

Both the web and mobile clients reuse backend application services rather than implementing independent business rules.

Flutter was selected to develop the mobile client, while Laravel and Oracle Database remain responsible for backend operations and persistence.

Firebase Cloud Messaging was integrated to support mobile notifications without exposing administrative credentials to the client application.

## AI Assistance Disclosure

<<<<<<< Updated upstream
ChatGPT, an AI tool developed by OpenAI, was used during the development process to assist with code generation, implementation suggestions, debugging, refactoring, automated testing, technical analysis, and documentation.
=======
ChatGPT, an AI tool developed by OpenAI, was used during the development process to assist with code generation, automated testing, technical analysis, and documentation.
>>>>>>> Stashed changes

The developer directed the project requirements, business rules, architectural decisions, code refactoring, technology selection, implementation priorities, testing activities, and integration process.

AI assistance is disclosed here for transparency. Relevant source files must also contain appropriate attribution comments describing AI contributions, as required by CS50.

This disclosure does not claim that every line of code was written without AI assistance.

## External Technologies

The project uses established open-source frameworks, software libraries, and external services, including Flutter, Dart, Laravel, Laravel Sanctum, Oracle Database, Docker, and Firebase Cloud Messaging.

These technologies are dependencies and development tools, not original implementations created for this project.

## Academic Integrity

This document distinguishes the pre-existing SENA project from the extensions developed for CS50x.

The project's eligibility under CS50's rules concerning work submitted to another course must be confirmed where necessary before final submission.