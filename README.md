# Nawba

Nawba is a **French-only, phone-only** clinic queue app (MVP). Patients find a
clinic, take a ticket remotely and follow their place in line; the clinic
secretariat manages the queue. It is **front-end only**: dummy data, no
backend, no network, no database, no persistence.

## Run

```powershell
flutter pub get
flutter run          # on an Android emulator / device (phone layout)
flutter analyze
flutter test
```

## Demo path

Login → OTP (any 6 digits) → Clinics → Clinic details → Take ticket →
My Ticket (normal) → switch to **Alerte Urgente** → **Je viens** →
Arrival Confirmed → back → History.

Then: Login link **Accès Secrétariat** → Staff queue → Patient suivant /
Absent / Priorité / Sans RDV (walk-in) → Statistiques → avatar
**Quitter le mode secrétariat** → Login.

Also: top-bar avatar → Profile → **Se déconnecter** → Login.

The whole path is covered by `test/p1_demo_path_test.dart`.

## Screens and owners

| # | Screen | Owner |
|---|--------|-------|
| 1 | Login | P1 |
| 2 | OTP | P1 |
| 3 | Clinics (list, search, chips, filter sheet, QR card) | P1 |
| 4 | QR scan (simulated) | P1 |
| 5 | Clinic detail + take ticket | P1 |
| 6 | My Ticket | P2 |
| 7 | Arrival Confirmed | P2 |
| 8 | History | P2 |
| 9 | Profile | P2 |
| 10 | Staff queue + walk-in | P3 |
| 11 | Staff statistics | P3 |

## Folder tree

```
lib/
  main.dart, app.dart                        P1  (providers, routes)
  core/
    routes.dart                              P1
    theme/   app_colors, app_theme, app_tone P1
    state/app_state.dart                     P1  (tabIndex)
    widgets/ app_logo, app_top_bar, primary_button, soft_card,
             status_chip, info_banner, patient_bottom_nav        P1
  features/
    auth/      login_screen, otp_screen, widgets/               P1
    home/      patient_shell                                    P1
    clinics/   clinics_screen, clinic_detail_screen,
               qr_scan_screen, clinic, clinic_mock,
               clinic_query, widgets/                           P1
    ticket/    my_ticket_screen, arrival_confirmed_screen,
               ticket_service, ticket_models, widgets/          P2
    history/   history_screen, visit_record, visit_mock, widgets/  P2
    profile/   profile_screen                                   P2
    staff/     staff_shell, queue_dashboard_screen,
               statistics_screen, staff_queue_service,
               staff_models, staff_mock, widgets/               P3
test/          p1_*_test.dart (login, otp, shell, clinics, demo path)
```

## Architecture notes

- State management: **Provider**. `AppState`, `TicketService` and
  `StaffQueueService` are registered once in `app.dart`, above `MaterialApp`.
- Routing: named routes in `core/routes.dart`, resolved by
  `NawbaApp.onGenerateRoute` (always forwards `settings`).
- Shared widgets live in `core/widgets/` and use only `AppColors` tokens.
- Packages: `provider`, `fl_chart`, `intl`.
- Nawba stores no medical information (visits are just "Consultation").

## Team

| Person | Scope |
|--------|-------|
| P1 | App shell, core, auth, home, clinics, README / integration |
| P2 | Ticket, history, profile |
| P3 | Staff queue and statistics |

## Submission package

```powershell
# Screenshots go in screenshots/ (NN_screen_fr.png, Pixel 6 ~390x844):
#   flutter screenshot -o screenshots/01_login_fr.png
Compress-Archive -Path lib, pubspec.yaml -DestinationPath dart_files.zip -Force
```

P1 screenshots: `01_login_fr`, `02_otp_fr`, `03_clinics_fr`,
`03b_clinics_filter_fr`, `04_qr_scan_fr`, `05_clinic_detail_fr`,
`05b_take_ticket_sheet_fr`.
