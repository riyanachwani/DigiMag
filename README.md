# DigiMag

A Flutter news magazine app that shows the latest articles from **The Guardian Open Platform API**, personalised by the categories you follow, with Firebase authentication and cloud-synced bookmarks.

## Overview

DigiMag lets readers sign up (email/password or Google), pick their favourite news sections, and get a home feed built from those sections. Articles can be searched, bookmarked to Firestore, and opened in the browser for the full story. The app supports light and dark themes and includes contact and feedback forms.

## Features

- **Authentication** with Firebase Auth: email/password sign-up and sign-in, Google Sign-In, and password reset by email.
- **Onboarding**: splash screen and landing page; login state is remembered with `shared_preferences`.
- **Personalised home feed**: articles fetched from the Guardian sections you have liked.
- **Categories**: browse all Guardian sections and like/unlike them; favourites are stored per user in Cloud Firestore.
- **Search**: full-text article search via the Guardian API.
- **Article details**: headline, thumbnail, summary and publish date, with a **Read Full Article** button that opens the original story (`url_launcher`).
- **Bookmarks**: save and remove articles; bookmarks are stored in a per-user Firestore sub-collection.
- **Light / dark theme toggle**, persisted across launches.
- **Navigation drawer** with Bookmarks, Feedback (star rating), About Us, Privacy Policy, Contact Us and Logout.
- **Contact and feedback forms** that send email through the EmailJS REST API.
- Curved bottom navigation bar for Home, Search and Categories.

## Tech stack

| Area | Details |
| --- | --- |
| Framework | Flutter, Dart SDK `>=3.3.0 <4.0.0` |
| State management | `provider` (theme, liked categories, bookmarks) |
| Backend | Firebase Core, Firebase Auth, Cloud Firestore, Firebase Analytics, Google Sign-In |
| News data | [The Guardian Open Platform](https://open-platform.theguardian.com/) (`content.guardianapis.com`) via `http` |
| Email | EmailJS REST API |
| Other packages | `shared_preferences`, `google_fonts`, `flutter_svg`, `url_launcher`, `curved_navigation_bar` |
| Fonts | Rosebay, Arbutus Slab, Aller (bundled in `assets/fonts`) |

## Project structure

```
lib/
├── main.dart                       # App entry, Firebase init, providers, routes, theme model
├── pages/
│   ├── onboarding/                 # Splash screen, landing page
│   ├── auth/                       # Sign in, register, forgot password
│   └── dashboard/
│       ├── dashboard/              # Dashboard shell, home feed, search, categories, news detail
│       └── drawer/                 # Drawer, bookmarks, feedback, contact us, about us, privacy policy
├── utils/
│   ├── providers/                  # BookmarkProvider, CategoryProvider
│   ├── services/                   # ApiService (Guardian API), UserService (Firestore)
│   ├── routes/routes.dart          # Named routes
│   └── responsive.dart
└── widgets/themes.dart             # Light and dark themes
assets/
├── fonts/
└── images/
```

## Getting started

### Prerequisites

- Flutter SDK (Dart 3.3 or newer)
- Android Studio or VS Code with the Flutter extension
- A Firebase project with **Authentication** (Email/Password and Google providers) and **Cloud Firestore** enabled
- A Guardian Open Platform API key

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/riyanachwani/DigiMag.git
   cd DigiMag
   ```
2. Connect Firebase. The Firebase config files are not committed, so generate them with the FlutterFire CLI:
   ```bash
   flutterfire configure
   ```
   The app imports the options from `lib/utils/firebase_options.dart`, so place the generated file there. For Android, make sure `android/app/google-services.json` is present.
3. Set your Guardian API key in `lib/utils/services/api_services.dart`.
4. (Optional) Set your EmailJS service, template and public key IDs in `lib/pages/dashboard/drawer/feedback.dart` and `contact_us.dart`.
5. Install dependencies and run:
   ```bash
   flutter pub get
   flutter run
   ```

## Author

**Riya Nachwani** - [github.com/riyanachwani](https://github.com/riyanachwani)
