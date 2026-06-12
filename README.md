# Rinz Foods POS App 🍔🍕

A modern, high-performance, real-time Point of Sale (POS) and Kitchen Dispatch system built with Flutter and Cloud Firestore. The app features a premium dark theme ("Roasted Coffee" and "Smoked Wood" aesthetic) and a seamless, animated user experience.

---

## 🚀 Key Features

### 1. Point of Sale (POS) / New Order
* **Compact Catalog Grid:** Beautiful card display with dynamic aspect ratios and category-focused visual placeholders.
* **Smart Filter & Search:** Real-time search and filter chips (Mains, Snacks, Beverages, Desserts) for speedy ordering.
* **Customer Reference Binding:** Fast binding of orders to customer references using phone numbers (strictly limited to 10 digits to prevent typos) and names.
* **Cart Management & Totals:** Live cart calculations supporting custom discount values (LKR), subtotal calculations, and order placement.

### 2. Kitchen Dispatch Queue
* **Live Status Tabs:** Categorized views for **Received**, **Getting Ready**, and **Served** orders.
* **Real-time Synchronization:** List streams directly from Firestore for zero-latency communication between the cash register and the kitchen.
* **Safe Queue Actions:** Prompt confirmation dialogs before starting prepping or marking orders as delivered.
* **Protected Audits:** The cancel order button is disabled for already-delivered orders to keep transaction histories secure.

### 3. Menu & Catalog Management
* **Dish Form Editor:** Add and edit food names, prices (LKR), portions (e.g., Regular, 3 Pcs), and categories.
* **Food Item Archiving:** Inactive food items can be soft-archived rather than deleted. Archived items are hidden from the POS catalog but preserved in order reports.
* **Instant Reactivation:** Easily restore archived food items back to the active menu catalog with a single tap.

### 4. Customer Directory
* **Active vs. Archived Directory:** View active customer lists or archived records in separate toggles.
* **Data Editing:** Edit customer names and phone numbers with duplicate checks.
* **Soft Deletion & Unarchiving:** Archive customers or reactivate them back into the active directory anytime.

### 5. Premium Visual Experience
* **Branded Splash Screen:** Features a circular masked logo with an outer golden border, an ambient orange drop shadow, and a smooth bounce-in scale and fade transition.
* **Left-Aligned Typography:** All app bar headers are styled with crisp left-alignment across Web, Android, and Windows.

---

## 🛠️ Technology Stack

* **Frontend:** [Flutter](https://flutter.dev/) (Dart)
* **Backend Database:** [Cloud Firestore](https://firebase.google.com/products/firestore) (Implicit collection/document generation)
* **Launcher Assets:** Automated mipmap launcher icon generation via `flutter_launcher_icons`.

---

## ⚙️ Project Configuration & Build

### 1. Firebase Environment Setup & Secrets
Firebase configuration parameters are loaded dynamically at compile time from a `secrets.json` file. This prevents sensitive credentials and API keys from being committed to the public Git repository.

1. Copy the template secrets file to create your own local `secrets.json`:
   ```bash
   copy secrets.json.example secrets.json
   ```
2. Open `secrets.json` and fill in your Firebase project parameters (API Key, App ID, Project ID, etc.).
3. When running or building the app, pass the `secrets.json` file to Flutter using the `--dart-define-from-file` flag:
   * **Run local development server/app:**
     ```bash
     flutter run --dart-define-from-file=secrets.json
     ```
   * **Compile Android APK:**
     ```bash
     flutter build apk --dart-define-from-file=secrets.json
     ```

### 2. Android App Settings & Credentials
* The app label is set to **"Rinz Foods"** in the `android:label` attribute of [AndroidManifest.xml](file:///j:/Lap%20Hard%20Backup/Project%20Files/Nodejs%20Projects/Flutter/rinzfoodsapp/android/app/src/main/AndroidManifest.xml).
* To satisfy Gradle build criteria, ensure a valid [google-services.json](file:///j:/Lap%20Hard%20Backup/Project%20Files/Nodejs%20Projects/Flutter/rinzfoodsapp/android/app/google-services.json) file exists in the `android/app` directory.

### 3. Generate Launcher Icons
To regenerate launcher icons from `assets/images/logo.png`, run:
```bash
dart run flutter_launcher_icons
```

### 4. Build Release APK
To compile the release APK with the secrets loaded, execute:
```bash
flutter build apk --dart-define-from-file=secrets.json
```
The compiled release package will be located at:
`build/app/outputs/flutter-apk/app-release.apk`
