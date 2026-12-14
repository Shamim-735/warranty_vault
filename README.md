<div align="center">
  <img src="assets/icon/app_icon.png" alt="WarrantyVault app icon" width="180" />

# WarrantyVault
</div>

**Your Purchases. Your Documents. Your Protection.**

Cross-platform Flutter app (Android, iOS, Web, Windows, macOS, Linux) with local persistence — runs directly in **Android Studio** with zero Docker or database server setup.

## App Preview

<p align="center">
  <img src="assets/showcase/warranty_vault_showcase_1.png" alt="WarrantyVault dashboard, OCR, and calendar preview" width="900" />
</p>

<p align="center">
  <img src="assets/showcase/warranty_vault_showcase_3.png" alt="WarrantyVault timeline, themes, and security preview" width="900" />
</p>

## Quick Start in Android Studio

1. Open the `warranty_vault_flutter` folder in **Android Studio**.
2. Open the Android Studio **Terminal** and run once:
   ```powershell
   flutter create . --project-name warranty_vault --org com.warrantyvault
   flutter pub get
   ```
3. *(Windows cross-drive fix)* Add `kotlin.incremental=false` to `android/gradle.properties` if your Flutter SDK and project are on different drives.
4. Select your Android emulator/device (or Chrome/Windows) and press **Run (▶)**.

## Features Included

- **Dashboard**: Live KPIs (products, active/expiring/expired warranties, total asset value in BDT, repair spend), upcoming expirations, category breakdown, recent products & repairs.
- **Product Locker**: Search, category filter, warranty status filter, sort by date/price, archive, and add products manually without receipts.
- **Multi-Warranty Tracking**: Multiple warranties per product (Manufacturer, Battery, Display, Extended, Service), automatic date-based status calculation, leap-year safety, and claim status tracking.
- **Private Document Vault**: Attach PDFs or images from device storage and open them anytime.
- **Repair History**: Chronological service records, replaced parts, service centres, and costs.
- **Reminders & Calendar**: Automatic 30/7/1/0-day expiration alerts and annual warranty calendar.
- **Bangladesh Ready**: BDT (`৳`) currency, `Asia/Dhaka` date formatting, English & বাংলা (Bangla) labels, Dark (deep navy) & Light themes, plus 1-tap Demo Data loader and JSON export.
