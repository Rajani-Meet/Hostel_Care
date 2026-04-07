# Code Architecture – Flutter + Backend

## Flutter Structure

/lib
 ├── main.dart
 ├── app.dart
 ├── config/
 ├── routes/
 ├── screens/
 ├── widgets/
 ├── models/
 ├── services/
 ├── providers/
 ├── repositories/
 ├── constants/
 └── utils/

---

## Backend Structure

/src
 ├── controllers/
 ├── routes/
 ├── services/
 ├── models/
 ├── middleware/
 ├── config/
 ├── utils/
 └── database/

---

## Architecture Pattern
- Clean Architecture
- MVC (Backend)
- MVVM (Flutter)

---

## Rules
- UI layer contains no business logic
- Services handle logic
- Repositories handle data
- Models define structure
- Controllers manage flow

