# Cotton Trader App

A comprehensive Flutter application designed for Cotton Trading GST & Business Management.

## Phase 1 Implementation

This phase of the Cotton Trader app focuses on establishing a robust, offline-first architecture for managing business operations, generating invoices, and handling GST-related activities tailored for cotton trading.

### 🛠️ Tech Stack & Libraries Used

The application is built using modern Flutter development practices and libraries:

* **Framework:** [Flutter](https://flutter.dev/) (SDK >=3.2.0 <4.0.0)
* **State Management:** `flutter_riverpod` & `riverpod_annotation`
* **Local Database (Offline-first):** `drift` & `sqlite3_flutter_libs`
* **Navigation:** `go_router` for robust routing and deep linking
* **PDF & Printing:** `pdf` & `printing` for generating invoices and reports
* **Export:** `excel` for exporting tabular data
* **Charts & Analytics:** `fl_chart` for data visualization
* **UI & Styling:** `google_fonts`, `material_design_icons_flutter`
* **Utilities:** `url_launcher`, `share_plus`, `intl` (for date/number formatting), `uuid`

### ✨ Key Features (Phase 1)
- **Offline-First Data Storage:** Uses `drift` to securely store all trading logs, invoices, and business data locally.
- **State Management:** Powered by `Riverpod` for predictable and scalable state across the app.
- **Reporting & Export:** Generate precise PDF invoices and export data to Excel files directly from the app.
- **Visual Analytics:** Interactive charts for business insights using `fl_chart`.

## Getting Started

To run this project on your local machine:

1. Ensure you have the Flutter SDK installed.
2. Clone the repository and navigate to the project directory.
3. Run `flutter pub get` to fetch the dependencies.
4. If modifying the database or providers, run the build runner:
   ```bash
   dart run build_runner build -d
   ```
5. Run the app:
   ```bash
   flutter run
   ```
