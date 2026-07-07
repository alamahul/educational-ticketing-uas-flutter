# Educational Ticketing — Flutter App

Mobile frontend for the Educational Ticketing Platform. Built with Flutter, this app demonstrates REST API integration, JWT authentication, state management, and multi-screen navigation — designed as a teaching tool for mobile app development students.

## Features

- **Event Discovery**: Browse and search published events with filtering by category and city
- **Ticket Purchase Flow**: View ticket types with pricing and availability, create orders, and simulate payments
- **Order Management**: View order history, cancel pending orders, and track payment status
- **Ticket Wallet**: View purchased tickets with QR code values for entry validation
- **User Profile**: Manage account information with editable display name

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter (Dart) |
| State Management | Provider |
| HTTP Client | Dio |
| Routing | go_router |
| Local Storage | SharedPreferences |
| Date/Number Formatting | intl |

## Project Structure

```
tiketing_app/
├── lib/
│   ├── main.dart                 # App entry point, splash screen, auth gate
│   ├── core/
│   │   ├── api_client.dart       # Dio HTTP client with JWT interceptor
│   │   ├── app_navigator.dart    # Global navigator key
│   │   └── constants.dart        # App-wide constants (base URL, storage keys)
│   ├── models/                   # Data classes matching API schemas
│   │   ├── auth_result.dart
│   │   ├── category_detail.dart
│   │   ├── category_ref.dart
│   │   ├── create_order_request.dart
│   │   ├── error_envelope.dart
│   │   ├── event_detail.dart
│   │   ├── event_list_item.dart
│   │   ├── health_response.dart
│   │   ├── login_request.dart
│   │   ├── null_envelope.dart
│   │   ├── order.dart
│   │   ├── order_item.dart
│   │   ├── pagination_meta.dart
│   │   ├── pay_order_request.dart
│   │   ├── pay_order_result.dart
│   │   ├── register_request.dart
│   │   ├── ticket_detail.dart
│   │   ├── ticket_list_item.dart
│   │   ├── ticket_type_detail.dart
│   │   ├── update_profile_request.dart
│   │   ├── user.dart
│   │   ├── validation_error_envelope.dart
│   │   └── venue_detail.dart
│   ├── services/                 # API service classes
│   │   ├── auth_service.dart
│   │   ├── catalogue_service.dart
│   │   ├── health_service.dart
│   │   ├── order_service.dart
│   │   ├── payment_service.dart
│   │   ├── profile_service.dart
│   │   └── ticket_service.dart
│   ├── providers/                # State management
│   │   └── auth_provider.dart
│   ├── screens/                  # UI screens
│   │   ├── home_screen.dart
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── event_list_screen.dart
│   │   ├── event_detail_screen.dart
│   │   ├── order_list_screen.dart
│   │   ├── order_detail_screen.dart
│   │   ├── ticket_list_screen.dart
│   │   ├── ticket_detail_screen.dart
│   │   ├── profile_screen.dart
│   │   └── edit_profile_screen.dart
│   └── widgets/                  # Reusable UI components
│       ├── app_text_field.dart   # Shared text input field
│       ├── empty_state.dart      # Empty state placeholder
│       ├── error_state.dart      # Error state placeholder
│       ├── event_card.dart       # Event list card
│       ├── loading_widget.dart   # Shared loading indicator
│       ├── order_card.dart       # Order list card
│       ├── skeleton_loader.dart  # Shimmer loading effect
│       ├── ticket_card.dart      # Ticket list card
│       └── keep_alive_wrapper.dart  # Preserve tab state
├── test/
│   ├── unit/
│   │   └── models_user_test.dart
│   ├── widget/
│   │   ├── event_list_screen_test.dart
│   │   ├── login_screen_test.dart
│   │   ├── order_list_screen_test.dart
│   │   ├── placeholders_test.dart
│   │   ├── profile_screen_test.dart
│   │   ├── register_screen_test.dart
│   │   └── ticket_list_screen_test.dart
│   ├── utils/
│   │   ├── fakes.dart
│   │   └── mock_services.dart
│   └── widget_test.dart
├── pubspec.yaml
└── README.md                     # This file
```

## Getting Started

### Prerequisites

- Flutter SDK 3.11+
- Dart 3.11+
- A running instance of the backend API (see `backend/README.md`)

### Installation

```bash
cd tiketing_app
flutter pub get
```

### Configuration

Update the API base URL in `lib/core/constants.dart`:

```dart
class AppConstants {
  static const String baseUrl = 'http://YOUR_SERVER_IP:8080';
  // ...
}
```

- For **Android emulator**: use `http://10.0.2.2:8080`
- For **iOS simulator**: use `http://localhost:8080`
- For **physical device**: use your machine's LAN IP address (e.g. `http://192.168.1.100:8080`)

> **Note**: Android apps targeting API 28+ must use `http://` URLs only if `android:usesCleartextTraffic="true"` is set in `AndroidManifest.xml` (already configured in this project). iOS requires adding `NSAppTransportSecurity` to `Info.plist` for HTTP connections.

### Running

```bash
flutter run
```

Choose a device when prompted (emulator, simulator, or connected physical device).

## Features

### Screens

| Screen | Description | Auth Required |
|--------|-------------|:---:|
| Login | Email/password sign-in | No |
| Register | Create new account | No |
| Event List | Browse published events with search & filters | No |
| Event Detail | View event info, ticket types, create order | No (order requires auth) |
| Order List | View user's order history | Yes |
| Order Detail | Order summary, pay or cancel | Yes |
| Ticket List | View purchased tickets | Yes |
| Ticket Detail | Full ticket info with QR code value | Yes |
| Profile | View and edit profile | Yes |
| Edit Profile | Update display name | Yes |

### Navigation

The app uses a bottom navigation bar with four tabs:
- **Events** — Browse and search the catalogue
- **Orders** — View order history
- **Tickets** — View purchased tickets
- **Profile** — Account management

If unauthenticated, users are redirected to the Login screen. Login/Register screens are presented outside the tab navigator.

## Architecture

The app follows a simple layered architecture:

```
Screens (UI)
    ↓  reads/writes
Providers (State — ChangeNotifier)
    ↓  calls
Services (API abstraction)
    ↓  sends requests
ApiClient (Dio HTTP + JWT interceptor)
    ↓  HTTP
Backend API
```

- **State management**: Provider with `ChangeNotifier` — currently `AuthProvider` manages auth state. Additional providers can be added per domain.
- **API client**: `ApiClient` wraps Dio with automatic JWT token injection from `SharedPreferences` and JSON content-type headers.
- **Services**: Each domain (auth, catalogue, orders, tickets, profile, payment) has a dedicated service class that calls `ApiClient` and deserialises responses into model objects.

## Models

All models are hand-written Dart classes with `fromJson` factory constructors and `toJson` methods. They mirror the backend API schemas defined in `backend/openapi.yaml`.

Key models:
- `User` — Profile data
- `AuthResult` — JWT token + user info
- `EventListItem` / `EventDetail` — Event catalogue entries
- `TicketTypeDetail` — Pricing and availability
- `Order` / `OrderItem` — Purchase records
- `TicketDetail` / `TicketListItem` — Ticket info with QR value
- `PaginationMeta` — Pagination metadata

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| dio | ^5.7.0 | HTTP client |
| provider | ^6.1.2 | State management |
| go_router | ^14.8.1 | Declarative routing |
| shared_preferences | ^2.3.4 | Local token storage |
| intl | ^0.19.0 | Date/currency formatting |
| cupertino_icons | ^1.0.8 | iOS-style icons |
| mocktail | ^0.3.0 | Testing utility (dev) |

## Testing

```bash
flutter test
```

## Educational Highlights

### API Integration Patterns

- **JWT Authentication**: Automatic token injection via interceptor, token stored in `SharedPreferences`
- **Pagination**: Infinite scroll with cached results for better performance
- **Debounced Search**: 400ms delay to reduce API calls during typing
- **Pull-to-Refresh**: Refresh indicator on list screens

### UI/UX Features

- **SliverAppBar**: Collapsing app bar with parallax effect in event detail
- **Sticky Bottom Bar**: Persistent action bar for ticket purchase
- **Shimmer Loading**: Skeleton loaders during data fetch
- **Empty/Error States**: User-friendly placeholders with retry actions

## License

ISC
