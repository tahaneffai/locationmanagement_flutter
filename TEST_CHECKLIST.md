# Drive – manual test checklist

Use this after the UI polish refactor to verify the client flow.

1. **Login**
   - Open app, sign in with valid credentials.
   - Confirm redirect to Cars (catalog).

2. **Browse cars**
   - Open Cars from drawer or Home "Browse Cars".
   - Confirm filters card (Filter / Clear / Refresh, All | Rent | Sale).
   - Confirm skeleton loading then car cards (gradient hero, price, chips).
   - Confirm empty state if no cars (with Clear filters if filters active).

3. **Car details**
   - Tap a car.
   - Confirm hero, title, year, Rent/Sale chips, rent/day price.
   - Confirm sticky CTA "Book now" (or "Not available for rent" if not availableRent).

4. **Book**
   - Tap "Book now".
   - Confirm ReservationFormDialog: account (email or "Signed in"), car dropdown, start/end dates (default today/tomorrow), summary with duration and estimated total.
   - Create reservation, confirm redirect to Trip Details with autopay.

5. **Trip details – payment flow**
   - On Trip Details confirm stepper: Booked, Paid, Confirmed, Completed.
   - If no payment: confirm "Payment required" card and "Generate payment" button.
   - Tap "Generate payment" (or let autopay do it); confirm navigate to Payment page.
   - If payment already PENDING: confirm "Pay now" or auto-navigate when autopay.
   - Confirm "Payment received" + "Your reservation will be confirmed shortly." when payment SUCCESS.

6. **Payment details (checkout)**
   - On Payment page confirm card with amount, currency, status chip.
   - Tap "Complete payment" for PENDING; confirm success then pop back to Trip Details.
   - Confirm Trip Details refreshes (payment received, stepper updated).

7. **Trip actions**
   - PENDING: only "Cancel trip".
   - CONFIRMED: "Mark as completed" + "Cancel trip".
   - COMPLETED/CANCELLED: no actions.

8. **Profile & Settings**
   - Profile: account card, Copy user id, Logout.
   - Settings: theme mode (System/Light/Dark), About (Drive, version).

9. **Home**
   - Hero with logo (or icon fallback), "Drive", "Find your next ride".
   - Two action cards (Browse Cars, My Trips) with subtle animation.
   - "Recommended for you" with horizontal car cards (or empty/error state).

10. **Theme**
    - Default theme is dark (purple).
    - Change in Settings and confirm light/dark apply.
