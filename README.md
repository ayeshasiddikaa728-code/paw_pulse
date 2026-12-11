# PawPulse 💕🐾

**PawPulse** is a Flutter-based pet care, health tracking, budgeting, and emergency companion application. It features a soft baby pink and rose-themed design built with Material 3, providing pet owners with an organized and user-friendly way to manage their pets' daily care and well-being.

## ✨ Key Features

### 🏠 Home Dashboard & Care Insights
- Personalized greeting banner.
- Summary cards displaying total pets and upcoming care tasks.
- Urgent care alert banner for **Overdue** and **Due Soon** tasks.
- Smart care insights for better pet management.
- Quick shortcuts to Expenses, Foster Stay, and full-screen SOS mode.

### 🐾 Pet Profiles & Health Tracking
- Create, edit, and delete pet profiles.
- Undo delete actions using SnackBar support.
- Favorite-pin functionality for important pet profiles.
- Search and filter pet profiles.
- View detailed pet information.
- Track weight history with visual trends.
- Maintain individual pet care logs.
- Daily feeding and food portion calculator.
- Care summary export view.

### ⏰ Care Reminders
- Schedule and manage pet care reminders.
- Category-based reminder styling.
- Sort and filter reminders.
- Toggle reminder completion status.
- Automatic **Overdue** and **Due Soon** status badges.

### 🥗 Daily Feeding & Food Portion Calculator
- Estimate daily food portions based on pet profile details.
- Calculate feeding portions according to individual pet care needs.

### 💰 Monthly Pet Expense & Budget Tracker
- Record pet-related expenses.
- Track monthly spending.
- Monitor expenses against a monthly budget.

### 🏪 Pet Shops, Foster Homes & Foster Stay Checklist
- Browse pet shops and foster homes.
- Manage foster stay information.
- Maintain a packing checklist for foster stays.

### 👤 Owner Profile, Vet Directory & Emergency SOS
- Store owner profile information.
- Save owner emergency contact numbers.
- Maintain a veterinary directory.
- Access a high-visibility, full-screen emergency SOS card.
- Display important pet details, owner emergency contacts, and vet phone numbers.
- Copy emergency phone numbers to the clipboard with one tap.

## 🏗️ Architecture & Tech Stack

| Technology | Purpose |
|---|---|
| **Flutter** | Cross-platform application framework |
| **Dart** | Programming language |
| **Provider** | State management using MultiProvider and ChangeNotifier |
| **SharedPreferences** | Local data persistence |
| **Material 3** | Modern UI design system |
| **Baby Pink & Rose Theme** | Application color palette |

### State Management
- Provider
- MultiProvider
- ChangeNotifier

### Local Data Persistence
- SharedPreferences for storing application data locally on the device.

## 📁 Project Structure

```text
lib/
├── main.dart
│
├── models/
│   ├── care_log.dart
│   ├── foster_stay.dart
│   ├── pet.dart
│   ├── pet_expense.dart
│   ├── pet_place.dart
│   ├── profile_vet_models.dart
│   └── reminder.dart
│
├── providers/
│   ├── care_log_provider.dart
│   ├── expense_provider.dart
│   ├── foster_stay_provider.dart
│   ├── pet_place_provider.dart
│   ├── pet_provider.dart
│   ├── profile_vet_provider.dart
│   └── reminder_provider.dart
│
└── screens/
    ├── emergency_sos_screen.dart
    ├── expenses_screen.dart
    ├── foster_stay_screen.dart
    ├── home_dashboard_screen.dart
    ├── owner_vets_screen.dart
    ├── pet_detail_screen.dart
    └── pet_places_screen.dart
```

## 🚀 Getting Started

Follow these steps to set up and run PawPulse on your local machine.

### Prerequisites

Make sure you have the following installed:

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android Emulator or a physical Android device

### 1. Clone the Repository

```bash
git clone <(https://github.com/ayeshasiddikaa728-code/paw_pulse.git)>
```

### 2. Navigate to the Project Directory

```bash
cd paw_pulse
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the Application

```bash
flutter run
```

## ⚠️ Known Limitations

- **Local Storage Only:** Application data is stored locally on the device using SharedPreferences.
- **No Cloud Backup:** There is currently no cloud-based backup or data synchronization.
- **No Multi-Device Sync:** Data cannot be synchronized across multiple devices.
- **No Push Notifications:** The application does not currently support push notifications.
- **SOS Phone Actions:** Tapping phone numbers in the full-screen SOS view copies them to the clipboard instead of directly launching native phone calls.

## 💗 Project Overview

PawPulse aims to make everyday pet care easier by bringing pet profiles, health tracking, feeding calculations, care reminders, expense management, foster stay planning, and emergency information together in one application.

With its soft baby pink and rose Material 3 interface, PawPulse provides a simple, organized, and user-friendly pet care management experience.

---

**Built with 💕 using Flutter & Dart.**
