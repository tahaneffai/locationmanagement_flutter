# Drive – Full Project Resume

Complete reference for the Flutter car rental client app.

---

## 1. Overview

| Item | Description |
|------|-------------|
| **App name** | Drive |
| **Role** | **Client-only** mobile app: users browse cars, book trips, and pay. No admin/CRUD in Flutter. |
| **Backend** | Spring Boot microservices (Auth, Catalog, Rentals, Payments). Unchanged by this app. |
| **Repo** | `locationmanagement_flutter` |
| **Flutter** | 3.x, Dart 3, Material 3 |
| **Version** | 1.0.0+1 |

---

## 2. Backend Integration

| Service | Port | Base URL (Android emulator: `10.0.2.2`) | Flutter usage |
|---------|------|----------------------------------------|----------------|
| Auth | 8081 | `http://10.0.2.2:8081` | Login, register, `GET /me` |
| Catalog | 8082 | `http://10.0.2.2:8082` | `GET /api/catalog/cars` (paged), `GET /api/catalog/cars/{id}`. **No** create/update/delete. |
| Rentals | 8083 | `http://10.0.2.2:8083` | `GET /api/rentals` (paged, by user), `POST /api/rentals`, `PATCH /api/rentals/{id}/status` |
| Payments | 8085 | `http://10.0.2.2:8085` | `GET /api/payments` (e.g. by referenceId), `GET /api/payments/{id}`, `PATCH /api/payments/{id}/complete`. **No** `POST /api/payments`. |

- **Config:** `lib/core/config/app_config.dart`; platform host via `app_config_platform_io.dart` (Android/iOS) / stub.
- **No gateway:** Each feature uses its own Dio client and base URL.

---

## 3. Tech Stack

| Layer | Choice |
|-------|--------|
| UI | Flutter, Material 3 |
| State | Riverpod (Notifier, FutureProvider, FutureProvider.family) |
| Navigation | GoRouter (ShellRoute, redirects, CustomTransitionPage) |
| HTTP | Dio + AuthInterceptor (Bearer token) |
| Auth storage | SharedPreferences (TokenStorage) |
| Theme storage | SharedPreferences (theme mode: System / Light / Dark) |
| Formatting | intl |

**Main dependencies:** `dio`, `go_router`, `flutter_riverpod`, `shared_preferences`, `intl`.

---

## 4. Architecture

- **Feature-first:** `lib/features/<feature>/` with `data/`, `providers/`, `ui/` (and `state/` where needed).
- **Shared core:** `lib/core/` for config, routing, theme, network, storage, providers, widgets, utils.
- **API pattern:** Per-feature `*Api` class using `createDioClient(tokenStorage)` and service `baseUrl`. Responses parsed from shared `ApiResponse`; paginated lists use `meta` (page, size, total).
- **Errors:** `DioException` handled via `ApiErrorParser`; user-facing messages from API or fallbacks.

---

## 5. Folder Structure

```
lib/
├── main.dart                    # SharedPreferences, TokenStorage, theme + router overrides, runApp
├── app.dart                     # MaterialApp.router, themeMode from Riverpod
├── core/
│   ├── config/                  # AppConfig (base URLs), platform host (IO/stub)
│   ├── models/                 # ApiResponse, ApiError
│   ├── network/                 # createDioClient, AuthInterceptor, ApiErrorParser, dio_client
│   ├── providers/               # tokenStorageProvider, refreshNotifierProvider, themeModeProvider
│   ├── routing/                 # createAppRouter (GoRouter), CustomTransitionPage
│   ├── storage/                 # TokenStorage
│   ├── theme/                   # app_colors (light/dark palette), app_theme, theme_mode_storage
│   ├── ui/                      # AppShell (AppBar, Drawer, bottom nav), shellNavItems
│   ├── utils/                   # jwt_helper (JWT sub for currentUserIdProvider)
│   └── widgets/                 # SurfaceCard, GradientButton, GradientScaffold, NeonBottomNav,
│                                 # CarImagePlaceholder, GlassCard, NeonActionButton
├── features/
│   ├── auth/                    # Login/Register, AuthApi, currentUserProvider, currentUserIdProvider
│   ├── catalog/                 # CatalogPage (filter sheet), CarDetailsPage, catalog_providers, Car
│   ├── home/                    # HomePage (Welcome, Find your next ride, Your Trips, Featured Cars)
│   ├── rentals/                 # RentalsPage (status tabs), ReservationDetailsPage (timeline, payment),
│   │                            # ReservationFormDialog, myRentalsPagedProvider, nextTripProvider
│   ├── payments/                # PaymentDetailsPage only; paymentForReservationProvider
│   ├── profile/                 # ProfilePage (account, logout, delete placeholder)
│   └── settings/                # SettingsPage (theme mode, language/version/support placeholders)
```

---

## 6. Routing & Navigation

- **Initial route:** `/login`. After login → `/catalog` (or `/cars` redirects to `/catalog`).
- **Redirects:** `/dashboard` → `/home`; `/payments` (list) → `/home`.
- **Shell:** AppBar (title from location, back on detail routes, logout), **Drawer** (Drive + Home, Cars, My Trips, Profile, Settings), **Bottom navigation** (Home, Cars, Trips, Profile) with animated indicator. No “Payments” in drawer or bottom nav.
- **Paths:** `/home`, `/cars`→`/catalog`, `/catalog/:id`, `/rentals`, `/rentals/:id`, `/payments/:id`, `/profile`, `/settings`.
- **Auth redirect:** Not logged in and not on login/register → `/login`. Logged in on `/login` → `/catalog`.
- **Detail routes:** Car details, Trip details, Payment details show back button; bottom nav hidden on detail routes.

---

## 7. UI & Theme

- **Light mode:** Background `#F8FAFC`, surface cards white with subtle shadow. Primary gradient `#7C3AED` → `#5B21B6`. Text primary `#111827`, secondary `#6B7280`.
- **Dark mode:** Background `#0F172A`, surface cards `#1E293B`. Same gradient; accent `#A78BFA`. Text primary `#F3F4F6`, secondary `#9CA3AF`.
- **Components:** Rounded corners 16–18px; primary button = gradient + scale-on-tap; cards = SurfaceCard (elevated in light, soft surface in dark). Bottom nav with smooth animated selection.
- **Theme mode:** Stored in SharedPreferences (System / Light / Dark) via `themeModeProvider`; Settings page toggles it.

---

## 8. Features (Summary)

### Auth
- Login / Register pages; tokens in TokenStorage; router refresh on login/logout.
- **currentUserProvider:** `GET /me` → map (id, email, etc.); may fail (e.g. 403).
- **currentUserIdProvider:** Id from `/me` or JWT `sub` so booking works when `/me` fails.
- JWT helper decodes access token for `sub` only (no verification).

### Catalog (Cars)
- **Read-only:** No create/edit/delete. CatalogPage: “Filter” opens bottom sheet (brand, year, available for sale, sort); chips All / Rent / Sale; paginated list. Car cards: image placeholder, title, year, chips, price. CarDetailsPage: hero, price, sticky “Book this car” (or “Not available”). Booking opens ReservationFormDialog with optional initialCar.

### Home
- “Welcome back” + user name/email (from currentUserProvider) or “Ready to drive?”.
- Main card: “Find your next ride” + subtitle + **Browse Cars** (gradient button).
- **Your Trips:** Next PENDING/CONFIRMED trip or empty state; compact card with status badge, dates, total, “View Trip”.
- **Featured Cars:** Horizontal list (first page of catalog, 5 items).

### Rentals (My Trips)
- RentalsPage: Status tabs (All / Pending / Confirmed / Completed / Cancelled); list from **myRentalsPagedProvider** (current user). Trip cards: status, dates, total, optional car preview; tap → Trip details.
- ReservationFormDialog: Car (with initialCar), start/end date; uses currentUserIdProvider. On success → navigate to /rentals + SnackBar “Trip created. Complete payment to confirm.”
- ReservationDetailsPage: Status chip; timeline (Booked → Paid → Confirmed → Completed); dates and total; car card (tap to catalog); **Payment card** (pending / Pay now / Paid / Failed + Retry); actions (Cancel, Complete) by status.

### Payments (client)
- No list in UI. PaymentDetailsPage only, from trip “Pay Now”. Shows status, amount, reference; if PENDING, “Complete payment” → `PATCH /api/payments/{id}/complete` → pop and refresh. **paymentForReservationProvider(reservationId)** loads payment for trip; backend creates payment, client does not call POST.

### Profile
- Account block from currentUserProvider (email, id) or fallback “Signed in” + id. Logout (clear token, refresh notifier, go to login). “Delete account” disabled/placeholder.

### Settings
- Theme mode: System / Light / Dark (persisted). Placeholders: Language, App version, Support/FAQ.

---

## 9. Payment Flow (Client)

1. User books → **POST /api/rentals** only; Flutter does **not** create a payment.
2. SnackBar: “Trip created. Complete payment to confirm.”; navigate to My Trips.
3. Trip details (PENDING): Load payment via **paymentForReservationProvider**. If no payment → “Payment pending” + note + Refresh. If PENDING → “Pay Now” → PaymentDetailsPage. If SUCCESS → “Paid”. If FAILED → “Retry Pay Now”.
4. PaymentDetailsPage: “Complete payment” → PATCH complete → pop to trip; invalidate reservation + payment providers.
5. Trip status: PENDING → Cancel only; CONFIRMED → Complete + Cancel. No “Confirm” button in client; backend confirms after payment.

---

## 10. Core Components

| Component | Purpose |
|-----------|---------|
| AppConfig | Per-service base URLs; platform host (e.g. 10.0.2.2); adminBaseUrl (doc only). |
| createDioClient(tokenStorage) | Dio with AuthInterceptor; each feature sets baseUrl. |
| TokenStorage | SharedPreferences for access/refresh token. |
| appTheme, app_colors | Light/dark ColorScheme; card/button/input/chip theme. |
| AppShell | AppBar, Drawer, GradientScaffold, NeonBottomNav. |
| SurfaceCard | Elevated card (light shadow / dark surface). |
| GradientButton | Purple gradient, scale-on-tap. |

---

## 11. User Flows

1. **Login** → redirect to **Cars** (/catalog).
2. **Browse Cars** → filter/pagination → car details → “Book this car” → reservation dialog (car, dates) → **My Trips**.
3. **My Trips** → tap trip → **Trip details** → if PENDING and payment exists, **Pay Now** → **Payment** → Complete payment → back to trip.
4. **Home** → “Browse Cars” or “View Trip” from next-trip card.

---

## 12. What This App Does Not Do

- No dashboard or admin analytics.
- No car create/edit/delete.
- No standalone “New Payment” or payments list in nav.
- No management/admin UX; driver/customer-facing only. Admin = separate Angular app (see ADMIN_HANDOFF.md).

---

## 13. Running the App

- **Prerequisites:** Flutter 3.x, Dart 3. Backend services (8081, 8082, 8083, 8085) must be reachable (e.g. Android emulator uses host `10.0.2.2`).
- **Run:** `flutter run` (or run from IDE). Default route is `/login`.
- **Analyze:** `flutter analyze lib` should pass.

---

*Full project resume – Drive Flutter client.*
