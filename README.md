# Hostel Care

![Flutter](https://img.shields.io/badge/Flutter-3.19-blue?logo=flutter)
![License](https://img.shields.io/badge/License-MIT-green)

**Hostel Care** is a modern, beautiful Flutter application that helps students and hostel staff manage complaints, track issues, and communicate efficiently. The app features a sleek dark‑mode UI, dynamic design tokens, and a powerful custom alert system.

---

## 📸 Screenshots

*(Add screenshots of the app here – you can replace the placeholders with actual images later.)*

| Home | Create Complaint | Profile |
|------|------------------|---------|
| ![Home](https://via.placeholder.com/300x600?text=Home) | ![Create Complaint](https://via.placeholder.com/300x600?text=Create+Complaint) | ![Profile](https://via.placeholder.com/300x600?text=Profile) |

---

## ✨ Features

- **Complaint Management** – Create, edit, and view complaints with image attachments.
- **Custom Alert Dialogs** – Beautiful, reusable alerts for success, error, warning, and info messages.
- **Role‑Based Access** – Admin, Warden, and Student roles with appropriate permissions.
- **Dark / Light Theme** – Dynamic theming using `ThemeProvider`.
- **Push & Email Notifications** – Toggleable notification settings.
- **Responsive UI** – Designed with glass‑morphism, gradients, and smooth micro‑animations.
- **State Management** – Provider pattern for authentication, complaints, and theming.

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** (>= 3.10)
- **Dart** (>= 3.0)
- **Android Studio / VS Code** with Flutter plugins
- **Git**

### Installation

```bash
# Clone the repository
git clone https://github.com/Rajani-Meet/Hostel_Care.git
cd Hostel_Care

# Install dependencies
flutter pub get

# Run the app (Android example)
flutter run
```

### Building for Release

```bash
# Android APK
flutter build apk --release

# iOS (requires macOS)
flutter build ios --release
```

---

## 📚 Architecture Overview

- **`lib/app.dart`** – Central theme and routing configuration.
- **`lib/screens/`** – UI screens (Home, Profile, Admin Dashboard, etc.).
- **`lib/widgets/custom_alert.dart`** – Reusable alert dialog component.
- **`lib/providers/`** – State management using Provider (Auth, Theme, Complaint).
- **`lib/models/`** – Data models (e.g., `Complaint`).

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository.
2. Create a feature branch (`git checkout -b feature/awesome-feature`).
3. Commit your changes (`git commit -m "Add awesome feature"`).
4. Push to your fork (`git push origin feature/awesome-feature`).
5. Open a Pull Request.

Make sure to run `flutter format .` and `flutter analyze` before submitting.

---

## 📄 License

This project is licensed under the MIT License – see the [LICENSE](LICENSE) file for details.

---

## 🙋‍♀️ Contact

**Rajani Meet** – [GitHub](https://github.com/Rajani-Meet) – [LinkedIn](https://linkedin.com/in/rajani-meet)

Feel free to open an issue for bugs or feature requests.
