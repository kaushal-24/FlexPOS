<div align="center">
  <img src="assets/branding/flexpos_logo.png" alt="FlexPOS Logo" width="260" />
  <h1>FlexPOS</h1>
  A production-oriented, multi-tenant Point-of-Sale and business management platform<br />
  for Web, Android, and Desktop built with Flutter, Riverpod, GoRouter, and Supabase.
  <br />
  <br />

  <img src="https://img.shields.io/badge/Flutter-Material%203-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter Material 3" />
  <img src="https://img.shields.io/badge/Dart-%5E3.13.5-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart ^3.13.5" />
  <img src="https://img.shields.io/badge/Supabase-Postgres%20%2B%20RLS-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase Postgres + RLS" />
  <img src="https://img.shields.io/badge/Riverpod-%5E3.4.3-00B4D8?style=for-the-badge" alt="Riverpod" />
  <img src="https://img.shields.io/badge/Platforms-Web%20%7C%20Android%20%7C%20Windows-1E293B?style=for-the-badge" alt="Platforms" />
  <br />
  <br />

  <h4>Quick Links & Documentation</h4>
  <a href="docs/manual-deployment.md"><img src="https://img.shields.io/badge/Deploy-Manual%20Runbook-2563EB?style=for-the-badge" alt="Manual Deployment" /></a>
  <a href="docs/TESTING_AND_PRODUCTION_VERIFICATION.md"><img src="https://img.shields.io/badge/Verify-Release%20Gate-16A34A?style=for-the-badge" alt="Testing & Verification" /></a>
  <a href="docs/SUPABASE_BACKEND_ARCHITECTURE.md"><img src="https://img.shields.io/badge/Backend-Supabase%20Architecture-0F766E?style=for-the-badge" alt="Supabase Backend" /></a>
  <a href="docs/feature-inventory-and-dependencies.md"><img src="https://img.shields.io/badge/Docs-Feature%20Inventory-7C3AED?style=for-the-badge" alt="Feature Inventory" /></a>
  <br />
  <br />

  <img src="docs/screenshots/pos.png" alt="FlexPOS Point of Sale" width="800" />
</div>

> [docs/manual-deployment.md](docs/manual-deployment.md) — step-by-step Vercel web hosting, Android APK/AAB signing, Windows desktop packaging, and `flexpos-2` Supabase verification runbook.

---

## Features ✨️

- **Fast Split-Pane POS Register**: Persistent desktop cart alongside category & Favorites product grids, warehouse-aware stock badges, and instant SKU/name/barcode lookup
- **Keyboard-Wedge & Camera Barcode Scanning**: Persistent scanner focus with `F2` refocus shortcut, Enter-suffix handling, and `mobile_scanner` camera scanning on mobile and HTTPS web
- **Held Sales, Drafts, Quotations & Sales Orders**: Park carts without touching stock, save editable drafts, issue non-posting quotes, or reserve stock on sales orders with atomic fulfillment
- **Split, Partial & Multi-Channel Checkout**: Cash change calculation, manual bill-specific UPI QR, Razorpay Standard Checkout verification, bearer gift cards, credit notes, and customer credit
- **Scannable Receipt Previews & Thermal PDFs**: Real `QrImageView` payment/promo QR codes, private business logos, 58 mm / 80 mm / A4 PDF export, system printing, and order-history reprinting **(NEW)**
- **Multi-Business & Business-Scoped Branches**: Switch workspaces in the header or filter and create branches per business directly from the Branches view **(NEW)**
- **Scrollable Analytics & Business Reports**: Database-aggregated sales, tax, profit, expense, promotion, supplier, inventory ageing/ABC/turnover, and credit-ageing panels with bounded scrollable cards and CSV / Excel / PDF export **(NEW)**
- **Deep Inventory Control**: Multi-warehouse balances, direct & staged warehouse transfers, physical stocktakes, loss/wastage tracking, serialized/IMEI unit lifecycles, and FEFO batch depletion
- **Purchasing Lifecycle**: Suppliers, purchase requisitions, approvals, purchase orders, partial/final goods receipts, landed-cost allocation, supplier invoices, and returns
- **Accounting, Tax & Financial Statements**: Tenant-scoped chart of accounts, balanced manual & operational journal entries, cash/bank reconciliation, recurring expenses, GST CGST/SGST/IGST summaries, and P&L / balance sheet / cash-flow reports
- **Customers, Credit (Khata) & Promotions**: Customer groups, group & customer-specific price overrides, FIFO credit repayments, loyalty ledger, and coupon validation
- **Registers, Shifts & Cashier Security**: Shift open/close, blind cash counts, over/short variance, cash in/out, X/Z reports, salted rate-limited cashier PIN re-entry, and device registration
- **13 Granular RBAC Roles & Audit Trail**: Server-enforced permissions (`Owner`, `Administrator`, `Branch Manager`, `Cashier`, `Inventory Manager`, `Purchase Manager`, `Accountant`, `Salesperson`, `Warehouse Staff`, `Restaurant Waiter`, `Kitchen Staff`, `Service Technician`, `Read-only Auditor`) with immutable tenant audit logs
- **Responsive Material 3 UI**: Light, dark, and system themes, WCAG AA palettes, 48px touch targets, 200% text-scale support, and path-based web routing for SPA/Auth recovery

---

## Screenshots

### Mobile & Responsive Views
<p align="center">
  <img src="docs/screenshots/mobile-login.png" alt="Mobile Sign In" width="200" />
  <img src="docs/screenshots/mobile-dashboard.png" alt="Mobile Dashboard" width="200" />
  <img src="docs/screenshots/mobile-pos.png" alt="Mobile POS" width="200" />
  <img src="docs/screenshots/mobile-accounting.png" alt="Mobile Accounting" width="200" />
</p>

### Desktop Workspace
<p align="center">
  <img src="docs/screenshots/dashboard.png" alt="Dashboard" width="400" />
  <img src="docs/screenshots/products.png" alt="Products Catalog" width="400" />
</p>
<p align="center">
  <img src="docs/screenshots/inventory.png" alt="Inventory Management" width="400" />
  <img src="docs/screenshots/orders.png" alt="Sales & Orders History" width="400" />
</p>
<p align="center">
  <img src="docs/screenshots/customers.png" alt="Customers & Loyalty" width="400" />
  <img src="docs/screenshots/accounting.png" alt="Accounting & Tax" width="400" />
</p>
<p align="center">
  <img src="docs/screenshots/reports.png" alt="Business Reports" width="400" />
  <img src="docs/screenshots/branches.png" alt="Branch Management" width="400" />
</p>
<p align="center">
  <img src="docs/screenshots/login-desktop.png" alt="FlexPOS Desktop Sign In" width="800" />
</p>

---

## Architecture & Tech Stack

FlexPOS follows a feature-first clean architecture with Riverpod state management, GoRouter navigation, and PostgreSQL/Supabase as the authoritative transactional backend:

```text
lib/
  app/             App configuration, GoRouter routes, and Material 3 light/dark themes
  core/            Shared providers, integer minor-unit money math, security, and widgets
  features/
    accounting/    Expenses, customer credit, AR/AP GL bridge, GST, and reports
    auth/          Supabase PKCE authentication and password recovery
    catalog/       Products, variants, barcodes, bundles, unit conversions, and CSV tools
    crm/           Customer interactions and sales pipeline
    customers/     Customer master data, groups, credit limits, and loyalty
    dashboard/     Tenant-aware operational overview and alerts
    enterprise/    Enterprise workflow operations
    hardware/      Hardware device compatibility and operations
    industry/      Industry-specific modules
    inventory/     Multi-warehouse stock, transfers, serials/IMEIs, batches, and stocktakes
    orders/        Sales history, returns, exchanges, and reprinting
    pos/           Split-pane POS register, barcode scanning, held sales, and checkout
    promotions/    Coupons and promotions
    purchasing/    Suppliers, requisitions, POs, goods receipts, and landed costs
    receipts/      Receipt reconstruction, preview, QR, PDF, print, and share
    registers/     Registers, shifts, cash drawers, and X/Z reports
    splash/        Branded startup gate
    tenants/       Businesses, branches, roles, staff access, audit logs, and settings
    warehouses/    Warehouse management
  shared/layout/   Responsive shell for mobile, tablet, desktop, and web
```

### Supabase Backend (`flexpos-2`)

- **Project name:** `flexpos-2`
- **Project ref:** `gpbsblokhpydtpgxpwrg`
- **Region:** `ap-southeast-2` (Sydney)
- **URL:** `https://gpbsblokhpydtpgxpwrg.supabase.co`

> [!IMPORTANT]
> Only a browser-safe publishable key (`sb_publishable_...`) belongs in the Flutter client. Never commit a service-role key, database password, or signing secret.

---

## Security & Transactional Integrity

- **Strict Multi-Tenant RLS:** 112 public tables with row-level security enabled, no anonymous operational access, and permission-checked PostgreSQL RPCs.
- **Authoritative Server Math:** Integer minor-unit currency arithmetic in Flutter paired with server-side authoritative totals, stock locking, and idempotent checkout RPCs.
- **Immutable Ledgers:** Append-only inventory movements, batch movements, serial lifecycle events, refunds, repayments, gift-card ledgers, and tenant audit logs.
- **Backend Verification:** Transactional pgTAP suites under [supabase/tests](supabase/tests) covering tenant RLS, access admin, POS/catalog/inventory, accounting, returns, credit notes, discounts, held carts, drafts, quotations, sales orders, gift cards, and payment verification—rolling back all test fixtures on completion.

---

## Getting Started & Build

### 1. Configure environment

Copy the example config and supply your `flexpos-2` publishable key:

```powershell
Copy-Item config\dev.example.json config\dev.json
```

```json
{
  "APP_NAME": "FlexPOS",
  "SUPABASE_URL": "https://gpbsblokhpydtpgxpwrg.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_your_key"
}
```

### 2. Run & Verify Locally

```powershell
flutter pub get
flutter gen-l10n
flutter analyze --no-pub
flutter test --no-pub
flutter run --dart-define-from-file=config/dev.json
```

### 3. Production Builds

For production, create `config/prod.json` from [config/prod.example.json](config/prod.example.json):

```powershell
# Web (deploy build/web with vercel.json SPA rewrites)
flutter build web --release --no-pub --dart-define-from-file=config/prod.json

# Android (configure android/key.properties first)
flutter build appbundle --release --no-pub --dart-define-from-file=config/prod.json
flutter build apk --release --no-pub --dart-define-from-file=config/prod.json

# Windows Desktop (requires Windows Developer Mode)
flutter build windows --release --no-pub --dart-define-from-file=config/prod.json
```

Or run the automated release verification script:

```powershell
.\tool\release_gate.ps1
```

---

## Documentation Index

| Guide | Description |
| --- | --- |
| [Manual Deployment Runbook](docs/manual-deployment.md) | Web (HTTPS/SPA), Supabase Auth URLs, Android, and Windows production deployment |
| [Testing & Verification](docs/TESTING_AND_PRODUCTION_VERIFICATION.md) | Release gate, pgTAP backend suites, and live integration smoke tests |
| [Supabase Backend Architecture](docs/SUPABASE_BACKEND_ARCHITECTURE.md) | Schema design, RLS, Edge Functions, and RPC contracts |
| [Feature Inventory & Dependencies](docs/feature-inventory-and-dependencies.md) | Complete module matrix and external dependencies |
| [Android Release Signing](docs/android-release-signing.md) | Upload keystore setup and APK/AAB verification |
| [Windows & Android Studio Setup](docs/windows-android-studio-setup.md) | Windows Developer Mode and local IDE setup |
| [Hardware & Scanner Setup](docs/hardware-scanner-setup.md) | HID/keyboard-wedge and camera barcode/QR scanner setup |
| [Payment Gateway Adapters](docs/payment-gateway-adapters.md) | Manual UPI QR and Razorpay Standard Checkout verification |
| [Backup & Recovery](docs/BACKUP_RECOVERY.md) | Database backup and recovery procedures |
| [Review Demo Data](docs/review-demo-data.md) | Isolated demo and showcase tenant datasets |

---

## FAQ

#### 1. Why does the app show "Configuration required" on launch?
FlexPOS reads `APP_NAME`, `SUPABASE_URL`, and `SUPABASE_PUBLISHABLE_KEY` via `--dart-define` / `--dart-define-from-file` at compile time ([app_config.dart](lib/app/config/app_config.dart)). Pass `--dart-define-from-file=config/dev.json` (or `--dart-define=...` flags in CI/Vercel) when running or building.

#### 2. How do I deploy FlexPOS Web to Vercel?
Connect the repo with [vercel.json](vercel.json) (already included for SPA rewrites to `/index.html`), set `APP_NAME`, `SUPABASE_URL`, and `SUPABASE_PUBLISHABLE_KEY` in Vercel Environment Variables, install Flutter stable in the Install Command, and run `flutter build web --release` with `--dart-define` arguments outputting `build/web`. Add your Vercel origin and `https://YOUR_HOST/update-password` to Supabase **Authentication -> URL Configuration**.

#### 3. How are prices, taxes, and inventory kept accurate?
All monetary values are calculated in integer minor units, and every stock deduction, refund, credit adjustment, and shift reconciliation executes inside transaction-safe PostgreSQL RPCs protected by RLS.

---

<div align="center">
  Built with Flutter & Supabase · Private repository (`publish_to: 'none'`)
</div>
