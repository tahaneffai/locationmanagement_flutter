# Admin handoff: Flutter client vs Angular admin

This document describes the split between the **Flutter client app** (this repo) and the **Angular admin dashboard** (separate app).

## Flutter app (client-only)

The Flutter app is a **client-facing** car rental app. It does **not** expose any admin or back-office features.

- **Branding:** Drive
- **Users:** End customers who browse cars, book trips, and pay.

### Backend endpoints used by Flutter

| Service   | Port | Endpoints used by Flutter |
|----------|------|----------------------------|
| Auth     | 8081 | `POST /login`, `POST /register`, `GET /me` (optional; booking works via JWT `sub` if `/me` returns 403) |
| Catalog  | 8082 | `GET /api/catalog/cars` (paged: page, size, sort, brand, year, availableSale), `GET /api/catalog/cars/{id}`. **No** create/update/delete. |
| Rentals  | 8083 | `GET /api/rentals` (paged, filtered by current user), `POST /api/rentals`, `PATCH /api/rentals/{id}/status?status=...` |
| Payments | 8085 | `GET /api/payments` (paged, by referenceId for trip payment), `GET /api/payments/{id}`, `PATCH /api/payments/{id}/complete`. **No** `POST /api/payments` from client. |

### Realistic payment flow (client)

- **Booking:** Client creates a **reservation only** (`POST /api/rentals`). Flutter does **not** create a payment. After success, user is sent to My Trips with SnackBar: “Trip created. Complete payment to confirm.”
- **Payment creation:** The **backend** is responsible for creating a payment for a reservation (e.g. when the reservation is created or when the trip is ready to be paid). The client never calls `POST /api/payments`.
- **Trip details (PENDING reservation):** Flutter loads payment via `GET /api/payments?referenceId={reservationId}` (using `paymentForReservationProvider`).  
  - If **no payment yet:** Shows “Payment pending” with note that a link will appear when available and that the backend must create the payment; user can tap **Refresh**.  
  - If **payment PENDING:** Shows amount and **Pay Now** → navigates to Payment Details (`/payments/{id}`).  
  - If **payment SUCCESS:** Shows “Paid”.  
  - If **payment FAILED:** Shows “Payment failed” with **Retry Pay Now**.
- **Payment details page:** Opened only from Trip Details (Pay Now). Shows status, amount, reference; if PENDING, **Complete payment** calls `PATCH /api/payments/{id}/complete`, then pops back to trip details and refreshes. No standalone payments list or “Back to payments list” in the client.
- **Trip status:** PENDING → only **Cancel trip**. Confirmation is driven by payment success (backend). CONFIRMED → **Complete** and **Cancel**.

### What Flutter does **not** do

- Cars CRUD (create / edit / delete cars)
- Manual creation of payments
- Dashboard or analytics
- User/role management
- Any other admin-only operations

---

## Angular admin dashboard (separate app)

The **admin dashboard** should be implemented as a separate Angular application. It is responsible for:

- **Cars:** Full CRUD (create, edit, delete cars) using Catalog API endpoints not used by the Flutter client.
- **Analytics / dashboard:** Stats, reports, and any admin-only metrics (using the same or dedicated backend endpoints).
- **Payments:** If admins need to create or manage payments manually, that belongs in the Angular app and the Payments API endpoints used there only.
- **Rentals / users:** Any admin views (e.g. list all rentals, manage users) should live in the Angular app.

The Flutter app does **not** link to or embed the admin dashboard. Admin base URL is documented in `lib/core/config/app_config.dart` as `adminBaseUrl` (for reference only; not used in Flutter UI).

---

## Summary

| Concern              | Flutter (this app)     | Angular (admin)        |
|----------------------|------------------------|-------------------------|
| Cars                 | Browse, view, book     | CRUD                    |
| Rentals              | My trips, book, cancel | Optional admin views    |
| Payments             | Pay for my trip, complete | Manual create, manage  |
| Dashboard / stats    | No                     | Yes                     |
| Auth                 | Login, register, /me   | Admin login / roles     |

Flutter is client-only; all admin features live in the Angular app.
