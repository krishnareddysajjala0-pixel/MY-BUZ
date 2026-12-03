# My Buz — IGV Book Stall Edition

Cross-platform **GST Billing, Inventory & Business Accounting Suite** built with Flutter for **Windows, Android, Web, iOS, macOS, and Linux**, pre-loaded exclusively with the **IGV Book Stall (ఇందూ జ్ఞానవేదిక)** 223-book catalog across 5 languages.

## Key Features (All Pro Capabilities Included)

- **Executive Fintech UI**: Responsive Desktop sidebar, Tablet navigation rail, and Mobile bottom navigation with Light & Dark modes, global `Ctrl+K` search, and tabular numeric typography.
- **Complete 223-Book IGV Catalog**: Telugu (103), Kannada (94), Odia (13), Urdu (9), and Hindi (4) titles with HSN `4901`, `0%` GST handling, barcodes, retail/wholesale/VIP pricing tiers, and godown rack allocations.
- **Full Billing & POS Terminal**: Tax Invoices, POS Receipts (`F2`), Quotations, Proforma Invoices, Sale/Purchase Orders, Delivery Challans, Credit/Debit Notes, Expenses, 1-click document conversion, recurring auto-bills, E-Invoice IRN & E-Way Bill JSON generators, and UPI QR codes.
- **10+ Multi-Theme PDF & Thermal Print Engine**: A4 templates and 80mm / 58mm POS thermal roll receipts with `NotoSans` + `NotoSansTelugu` font rendering.
- **Parties & Khata Ledger**: Customer/Supplier balances, running `Dr/Cr` statements, credit limits, loyalty points, and WhatsApp/UPI payment reminders.
- **Cash, Bank, Cheques & Loans**: Live cash counter, bank accounts & contra transfers, cheque clearing register, EMI/loan tracker, and bank reconciliation.
- **Reports, GST & Online Store**: 27 reports (P&L, Balance Sheet, GSTR-1 JSON, GSTR-2/3B, HSN summary, Language-wise book stock), interactive Online Book Storefront, digital visiting card with QR, staff roles, and JSON backup/restore.

## Build & Run

```bash
flutter pub get
flutter test
flutter run -d windows   # Windows Desktop
flutter run -d chrome    # Web App
```

### Release Builds

```powershell
# Windows executable -> build\windows\x64\runner\Release\my_buz.exe
flutter build windows --release

# Android APK -> build\app\outputs\flutter-apk\app-release.apk
flutter build apk --release

# Web release -> build\web
flutter build web --release
```
