# DigiMag

A Flutter news magazine that builds a personal front page from **The Guardian Open Platform API**. Readers follow the sections they care about, search every story, and save articles to read later. Accounts, followed sections and bookmarks are kept in Firebase.

<p>
  <img src="docs/screenshots/1_landing.png" width="200" alt="Welcome screen">
  <img src="docs/screenshots/4_home.png" width="200" alt="Today feed">
  <img src="docs/screenshots/6_article.png" width="200" alt="Article page">
  <img src="docs/screenshots/4_home_dark.png" width="200" alt="Today feed in dark mode">
</p>

## Features

- **Accounts**: email and password sign-up and sign-in, Google Sign-In, and password reset by email, with clear error messages and form validation.
- **Today**: a front page built from the sections you follow, with a lead story, compact story tiles, pull to refresh, and friendly empty and error states.
- **Sections**: browse every Guardian section, follow or unfollow with one tap, and filter the list. Followed sections are saved to your account.
- **Search**: searches as you type (with a short pause so it doesn't send a request per key), offers popular topics, and never shows results from an older, slower request.
- **Article page**: large photo, section label, headline, summary, publish date, and a button that opens the full story on The Guardian's website.
- **Saved stories**: bookmark from any card or article, swipe to remove with undo. Bookmarks sync through Firestore.
- **Light and dark mode** that follows the phone by default and remembers your choice.
- **Menu** with your name and initials, saved count, feedback (star rating), contact form, About and Privacy pages, and sign-out with confirmation.
- **Contact and feedback forms** that send email through EmailJS, with validation and a timeout.

## Design: Newsprint and Vermilion

The look is modelled on a printed newspaper: warm paper, near-black ink, hairline rules, and one strong red accent.

| Role | Light | Dark |
| --- | --- | --- |
| Background | Paper `#F7F3EC` | Night `#111315` |
| Cards and fields | `#FFFDF8` | `#1A1D21` |
| Text | Ink `#17181C` | Chalk `#EFE9DE` |
| Secondary text | `#66625B` | `#A6A097` |
| Accent | Vermilion `#D62D20` | Ember `#FF5D4F` |
| Second accent | Slate `#1F4E5F` | Mist `#8CC3D4` |

Typefaces (bundled, SIL Open Font License, licences in `assets/fonts/licenses`):

- **Gloock** for the DigiMag masthead
- **Lora** for headlines, summaries and long-form text
- **Work Sans** for buttons, labels and other interface text

The theme lives in `lib/widgets/themes.dart`. Shared pieces such as the masthead, section labels, story cards, image placeholder and empty states are in `lib/widgets/`.

## Tech stack

| Area | Details |
| --- | --- |
| Framework | Flutter (Dart 3.3 or newer), Material 3 |
| State | `provider` (theme, followed sections, bookmarks) |
| Backend | Firebase Auth, Cloud Firestore, Firebase Analytics, Google Sign-In |
| News | [The Guardian Open Platform](https://open-platform.theguardian.com/) via `http` |
| Email | EmailJS REST API |
| Other | `shared_preferences`, `url_launcher` |

## Project structure

```
lib/
├── main.dart                 # Firebase init, providers, routes
├── models/                   # Article, NewsSection
├── pages/
│   ├── onboarding/           # Splash, welcome
│   ├── auth/                 # Sign in, register, reset password
│   └── dashboard/
│       ├── dashboard/        # Shell, Today, Search, Sections, article page
│       └── drawer/           # Menu, saved stories, feedback, contact, about, privacy
├── utils/
│   ├── providers/            # ThemeModel, CategoryProvider, BookmarkProvider
│   ├── services/             # ApiService, AuthService, UserService, EmailService
│   ├── routes/routes.dart
│   ├── validators.dart, auth_errors.dart, date_utils.dart, text_utils.dart
└── widgets/                  # Theme and shared widgets
test/                         # Unit and widget tests
firestore.rules               # Each reader can only reach their own data
```

## Getting started

### Prerequisites

- Flutter SDK with Dart 3.3 or newer
- A Firebase project with **Authentication** (Email/Password and Google) and **Cloud Firestore** enabled
- A Guardian Open Platform API key (free from the Guardian's developer site)

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/riyanachwani/DigiMag.git
   cd DigiMag
   ```
2. Connect Firebase. The Firebase config files are not committed, so generate them with the FlutterFire CLI:
   ```bash
   flutterfire configure --out=lib/utils/firebase_options.dart
   ```
   For Android, make sure `android/app/google-services.json` is present.
3. Deploy the Firestore rules:
   ```bash
   firebase deploy --only firestore:rules
   ```
4. Install packages and run, passing your Guardian key:
   ```bash
   flutter pub get
   flutter run --dart-define=GUARDIAN_API_KEY=your-key
   ```
   Without a key the app uses the Guardian's shared `test` key, which is fine for trying the app but heavily rate limited.
5. (Optional) The EmailJS service, template and public key IDs are in `lib/utils/services/email_service.dart`.

### Tests

```bash
flutter test
flutter analyze
```

The tests cover the article model, HTML and date helpers, form validators, the Guardian API service (with a mock HTTP client), the email service, the providers (including failed saves rolling back), and the main screens.

## Author

**Riya Nachwani** - [github.com/riyanachwani](https://github.com/riyanachwani)
