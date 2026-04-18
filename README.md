# Foodie Flutter

Foodie is a Flutter-based food ordering and delivery app with three role-based experiences:

- Customer
- Restaurant Owner
- Delivery Rider

The project is designed as a polished demo app for showcasing a complete ordering workflow, from browsing food to managing orders and updating delivery status.

## Features

- Guest access to the customer home page
- Login and signup flow with role selection
- Customer food browsing, search, cart, checkout, wallet, and order tracking
- Restaurant owner dashboard with food management and order monitoring
- Rider dashboard with available deliveries, assigned trips, and delivery history
- Responsive UI for mobile and larger screens
- Local demo persistence using `SharedPreferences`

## Demo Accounts

Use these demo credentials to explore each role:

| Role | Email | Password |
| --- | --- | --- |
| Customer | `faisal@gmail.com` | `1234` |
| Restaurant Owner | `owner@gmail.com` | `1234` |
| Delivery Rider | `rider@gmail.com` | `1234` |

## Tech Stack

- Flutter
- Dart
- SharedPreferences for local data persistence
- flutter_map + OpenStreetMap for map and location selection

## Project Structure

```text
lib/
  core/        Models, seeded data, and local database helper
  pages/       Screens for customer, owner, and rider flows
  widget/      Shared UI widgets
images/        App images and demo assets
fonts/         Custom font assets
```

## Getting Started

### Prerequisites

- Flutter SDK installed
- Dart SDK installed
- Android Studio or VS Code
- A connected emulator or physical device

### Run Locally

```bash
flutter pub get
flutter run
```

## Current Backend Setup

This project currently uses local demo storage, not Firebase. Authentication, profile data, cart, orders, wallet, and food items are managed locally for demo purposes.

## Future Improvements

- Firebase Authentication
- Cloud Firestore integration
- Real image upload support
- Online sync across devices
- Push notifications for order status updates

## Repository Setup

If you want to publish this project to GitHub, initialize git inside the Flutter project folder:

```bash
cd foodie
git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin https://github.com/faisal1279/foodie_flutter.git
git push -u origin main
```

## Notes

- Run git commands from the `foodie` folder, because that is where the Flutter app files and `README.md` are located.
- If GitHub asks for authentication, use your GitHub username and Personal Access Token instead of your password.
