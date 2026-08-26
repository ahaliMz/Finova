<div align="center">

  <img src="finova.png" alt="Finova Logo" width="120" height="120" style="border-radius: 28px;" />

  # 💎 Finova
  ### *Smart, Minimalist & Real-Time Personal Finance Tracker*

  <p align="center">
    <b>Track smart, save more, and master your financial future.</b>
  </p>

  <!-- Badges -->
  <p align="center">
    <a href="https://flutter.dev/"><img src="https://img.shields.io/badge/Flutter-3.9+-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" /></a>
    <a href="https://dart.dev/"><img src="https://img.shields.io/badge/Dart-3.9+-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" /></a>
    <a href="https://firebase.google.com/"><img src="https://img.shields.io/badge/Firebase-Realtime%20DB-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase" /></a>
    <a href="https://github.com/ahaliMz/Finova/blob/main/LICENSE"><img src="https://img.shields.io/badge/License-MIT-0C5B48?style=for-the-badge" alt="License" /></a>
  </p>

  <p align="center">
    <a href="#-features">Features</a> •
    <a href="#-screenshots">Screenshots</a> •
    <a href="#-architecture--tech-stack">Tech Stack</a> •
    <a href="#-getting-started">Getting Started</a> •
    <a href="#-database-structure">Database Schema</a> •
    <a href="#-author">Author</a>
  </p>
</div>

---

## 📖 Overview

**Finova** is a personal finance management application built with **Flutter** and **Firebase**. Designed with luxury emerald aesthetics and intuitive Material 3 design, Finova empowers users to effortlessly track daily income and expenses, set category budget limits, achieve savings goals, analyze spending behavior with visual donut charts, and export monthly PDF statements with a single tap.

---

## 📱 Screenshots

<div align="center">
  <table>
    <tr>
      <td align="center" width="33%">
        <b>🏠 Home Dashboard</b><br/><br/>
        <img src="assets/screenshots/dashboard.png" alt="Dashboard" width="260" />
      </td>
      <td align="center" width="33%">
        <b>📊 Spending Analytics</b><br/><br/>
        <img src="assets/screenshots/analytics.png" alt="Analytics" width="260" />
      </td>
      <td align="center" width="33%">
        <b>🎯 Category Budgets</b><br/><br/>
        <img src="assets/screenshots/budgets.png" alt="Budgets" width="260" />
      </td>
    </tr>
    <tr>
      <td align="center" width="33%">
        <b>💎 Savings Goals</b><br/><br/>
        <img src="assets/screenshots/savings_goals.png" alt="Savings Goals" width="260" />
      </td>
      <td align="center" width="33%">
        <b>📄 Monthly PDF Reports</b><br/><br/>
        <img src="assets/screenshots/reports.png" alt="PDF Reports" width="260" />
      </td>
      <td align="center" width="33%">
        <b>🔐 Auth & Splash</b><br/><br/>
        <img src="assets/screenshots/auth.png" alt="Authentication" width="260" />
      </td>
    </tr>
  </table>
</div>

---

## ✨ Features

### 💰 1. Real-Time Transaction Tracker
- **Income & Expense Logging:** Record transactions with title, custom category, amount, date picker, and notes.
- **Swipe-to-Delete:** Dismiss and remove transactions instantly with smooth swipe gestures.
- **Transaction Details & Editing:** Edit any existing transaction or mark it as a recurring source.
- **Real-Time Cloud Sync:** Instant synchronization across devices via Firebase Realtime Database.

### 📊 2. Visual Spending Analytics
- **Dynamic Category Donut Chart:** Interactive visual breakdown of where your money goes.
- **Top Expenses Ranking:** Automatically identifies and sorts your highest expense items.
- **Net Savings Rate:** Clear visual comparison of total income vs. total expenses.

### 🎯 3. Monthly Category Budgets
- **Per-Category Limits:** Set monthly expense limits for Food, Transport, Bills, Shopping, Medicine, etc.
- **Budget Health Indicator:** Progress bars indicating percentage of budget used.
- **Over-Budget Warnings:** Visual alerts when you exceed your defined spending threshold.

### 💎 4. Savings Goals
- **Target Tracking:** Create customized savings goals (e.g., *Emergency Fund*, *New Laptop*, *Travel*).
- **Custom Goal Icons:** Personalized icons for each savings target.
- **Add Funds on the Go:** Deposit money towards any goal and track your milestone progress in real-time.

### 📄 5. Monthly PDF Statements & Sharing
- **1-Click PDF Generation:** Generate professional financial statements for any selected month.
- **Complete Statement Breakdown:** Includes income list, expense list, and category breakdown tables.
- **Export & Share:** Instantly share PDF statements via WhatsApp, Email, or cloud storage.

### 🔐 6. Secure Multi-Platform Authentication
- **1-Tap Google Sign-In:** Seamless Google Authentication for both Web (Popup) and Mobile devices.
- **Email & Password:** Secure sign-up, sign-in, and password reset flows with Firebase Auth.
- **Email Verification:** Built-in email verification prompt and status indicators.

---

## 🛠️ Architecture & Tech Stack

```
lib/
├── firebase_options.dart     # Firebase configuration (Web & Android)
├── main.dart                 # Application entry point & AuthGate
├── models/
│   └── transaction_model.dart # Transaction data model & JSON mappers
├── pages/
│   ├── add_expense_page.dart  # Add expense form
│   ├── add_income_page.dart   # Add income form
│   ├── analytics_page.dart    # Category donut chart & top expenses
│   ├── auth_pages.dart        # Login, Register, Forgot Password & Google Sign-In
│   ├── budget_page.dart       # Budget limits & progress tracking
│   ├── dashboard_page.dart    # Home overview, balance card, recent transactions
│   ├── main_shell.dart        # Bottom navigation shell
│   ├── report_page.dart       # Monthly filter & PDF generation
│   ├── savings_goals_page.dart# Target goals & progress
│   ├── settings_page.dart     # User profile, display name update, sign out
│   ├── splash_page.dart       # Welcome splash screen
│   └── transaction_detail_page.dart # View & edit transaction details
├── providers/
│   └── transaction_provider.dart # State management (ChangeNotifier)
├── services/
│   ├── auth_service.dart      # Firebase Auth & Google Sign-In wrapper
│   └── db_service.dart        # Firebase Realtime Database CRUD operations
└── src/
    └── finova_shared.dart     # Shared UI components, theme colors, formatters
```

### 📦 Key Packages & Libraries:
| Package | Version | Purpose |
|---|---|---|
| [`provider`](https://pub.dev/packages/provider) | `^6.1.2` | Reactive state management & dependency injection |
| [`firebase_core`](https://pub.dev/packages/firebase_core) | `^3.6.0` | Firebase app initialization |
| [`firebase_auth`](https://pub.dev/packages/firebase_auth) | `^5.3.1` | User authentication & credential management |
| [`firebase_database`](https://pub.dev/packages/firebase_database) | `^11.1.4` | Real-time NoSQL cloud database |
| [`google_sign_in`](https://pub.dev/packages/google_sign_in) | `^6.2.1` | Google OAuth authentication |
| [`intl`](https://pub.dev/packages/intl) | `^0.19.0` | Currency & date formatting |
| [`pdf`](https://pub.dev/packages/pdf) | `^3.11.1` | Custom PDF generation & layout |
| [`share_plus`](https://pub.dev/packages/share_plus) | `^10.1.4` | Cross-platform file sharing |
| [`path_provider`](https://pub.dev/packages/path_provider) | `^2.1.4` | Local filesystem directory access |

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.19 or higher)
- [Dart SDK](https://dart.dev/get-dart) (v3.9 or higher)
- A configured [Firebase Project](https://console.firebase.google.com/)

### 1. Clone the Repository
```bash
git clone https://github.com/ahaliMz/Finova.git
cd Finova
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Firebase Configuration
1. Create a Firebase Project at [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication** (Email/Password & Google Sign-In).
3. Enable **Realtime Database** (set rules to allow authenticated users read/write access).
4. For Android, download `google-services.json` and place it in `android/app/`.
5. For Web, configure `lib/firebase_options.dart` with your web Firebase credentials.

### 4. Run the Application
```bash
# Run on Chrome
flutter run -d chrome

# Run on Android Device / Emulator
flutter run -d android
```

---

## 🗄️ Database Structure

Data is securely structured per user under the `users/{uid}` node in Firebase Realtime Database:

```json
{
  "users": {
    "<user_uid>": {
      "transactions": {
        "<tx_id>": {
          "title": "Grocery Shopping",
          "amount": 3250.0,
          "category": "Food",
          "date": 1724716800000,
          "isExpense": true,
          "note": "Superstore weekly grocery",
          "recurring": false
        }
      },
      "budgets": {
        "Food": 20000.0,
        "Shopping": 10000.0,
        "Transport": 6000.0
      },
      "goals": {
        "<goal_id>": {
          "name": "Emergency Fund",
          "target": 120000.0,
          "saved": 90000.0,
          "icon": "savings"
        }
      }
    }
  }
}
```

---

## 🔒 Firebase Security Rules

```json
{
  "rules": {
    "users": {
      "$uid": {
        ".read": "auth != null && auth.uid === $uid",
        ".write": "auth != null && auth.uid === $uid"
      }
    }
  }
}
```

---

## 👨‍💻 Author

Developed with ❤️ by **[Abdul Halim (ahaliMz)](https://github.com/ahaliMz)**.

- **GitHub:** [@ahaliMz](https://github.com/ahaliMz)
- **Project Repository:** [https://github.com/ahaliMz/Finova](https://github.com/ahaliMz/Finova)

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).
