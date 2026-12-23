# YENKO Mobility and Logistics — Development Plan

**Inspection date:** 2026-12-15  
**Current phase:** Phase 1 — brand foundation

## Baseline

| Surface | Current source | Findings |
| --- | --- | --- |
| Passenger application | `yenko_app/` | Flutter/Dart app with authentication, OTP, trip search, seat reservation, payments, parcel delivery, and notifications. The approved brand foundation is being applied; several screens and service/model files are empty. |
| Driver application | Not found in the active YENKO app sources | The Laravel backend has a `Driver` model and staff ticket-validation endpoint, but no driver interface or driver-specific trip/manifest/incident API. |
| Transport Operator Portal | Not found as a separate interface | Laravel has a `TransportOperator` model, company-user pivot, admin operator records, and cargo operations. There is no operator login/portal or demonstrated company-scoped management workflow. |
| Central administration | `C:\laragon\www\yenko_api` | Laravel 13 Blade application with Tailwind 4/Vite, session authentication, admin routes, and role middleware. The shared YENKO identity and responsive admin shell are being applied to the dashboard and admin pages. |
| Corporate website | `C:\laragon\www\yenko_api` | The default Laravel welcome page was replaced in the preceding interrupted request with a partial YENKO landing page. It does not yet include the requested corporate pages, confirmed contact details, careers, partnership application, or app-download links. |

## Existing architecture and integrations

- The Laravel API exposes 59 routes, including registration/login/OTP, profile, regions/stations, trip search, seats/bookings, payments, ticket validation, pickup requests, deliveries, notifications, cargo shipments, tracking, and claims.
- The backend has passenger, fleet, route/trip, payment/ticket, pickup, delivery, notification/audit, operator, and cargo models and migrations. Cargo operations, manifests, custody scans, tracking, proof of delivery, claims, and pending compensation records are documented in `docs/cargo-stage-6-7.md`.
- Authentication uses Sanctum tokens for APIs and Laravel sessions for the admin site. Authorization is currently role-slug middleware; there is no general permission matrix or policy layer identified. User/operator relationships exist, but an operator-scoped portal is not implemented.
- Payments use a Hubtel service and webhook/verification flow. The API accepts `mtn`, `telecel`, and `at` as provider values and returns a checkout URL. No separate card-provider integration was found. The Flutter payment screen initiates and then immediately verifies rather than completing a demonstrated checkout redirect. Provider capabilities and merchant configuration need confirmation before the user-facing payment flow is finalized.
- OTP delivery uses a generic configured HTTP SMS endpoint. No concrete SMS vendor was identified. Provider credentials are environment configuration and must not be added to source control.
- The Flutter app uses Material widgets, Provider, GoRouter, Dio, secure storage, and a shared theme/components layer. The approved logo and Inter font are being bundled locally for offline use.
- The current MySQL database could not be inspected: `artisan migrate:status` was refused at `127.0.0.1:3306`. Migration files were reviewed, but the live schema/history remains unverified.

## Workspace and preservation notes

- The active Git root is `C:\projects`. It currently has no commits. Git reports staged additions deleted from the working tree under `bus_transport_app/`, while `yenko_app/` is untracked. Preserve both the Git index and the current working tree until the canonical app path is confirmed.
- `C:\projects\flutter\` is a Flutter SDK checkout; do not treat it as product source. `flutter workspace/flutter_application_1/` is a generic Flutter starter, not identified as a YENKO app.
- `C:\laragon\www\yenko_api` is outside the Git root. Confirm it is the intended Laravel source before further backend changes.
- The Laravel folder contains duplicate-named sidecar files (including `(2)` PHP, migration, route, CSS, and JS files). Some compared files are identical and some differ. They were not removed or altered; check their provenance and migration-discovery impact before any cleanup.
- The Flutter test baseline is blocked by nullability compile errors inside the checked-out Flutter SDK (`flutter_test` and framework sources). `flutter analyze` previously reported no app issues. Focused web-branding tests and browser validation are pending after the current shared-shell changes.
- The Laravel asset build completed. Vite emitted a non-fatal notice that optional `fontaine` is absent; no dependency was installed.

## Phased implementation

1. **Brand foundation — current.** Use the supplied YENKO mark and wordmark variants, bundle Inter locally, establish the approved tokens, and create reusable components in the Flutter and Laravel stacks. The dashboard references guide layout and information hierarchy; the approved orange/charcoal palette remains the only UI brand palette.
2. **Passenger experience.** Complete the passenger home screen, booking/seat flow, payments/tickets, luggage, and transfers using verified backend behavior.
3. **Driver experience.** Deliver the mobile driver dashboard, trip management, QR scanning, and manifests. Super-admins provision access and assignments; driver permissions remain limited.
4. **Operator experience.** Build the Laravel Blade operator portal for fleet/bus registration, routes/schedules, passenger and financial management, with company-scoped access.
5. **Central administration.** Complete management, staff/permissions, network monitoring, analytics, and financial reporting with backend enforcement.
6. **Corporate website.** Complete corporate identity, services, partnership acquisition, and business enquiries with approved public information.
7. **Integration and testing.** Validate shared APIs, responsive behavior, payments, security/permissions, and production readiness.

## Confirmed implementation decisions

1. `C:\projects\yenko_app` is the canonical Passenger app source.
2. `C:\laragon\www\yenko_api` is the authoritative Laravel API/admin source, despite being outside Git.
3. The Driver interface will be a mobile app. The Central Administration super-administrator will provision driver access and control driver assignments; driver accounts must remain least-privileged.
4. The Operator Portal will be a Laravel Blade web portal.
5. The user supplied and approved the YENKO logo and dashboard reference images. Preserve the logo artwork as supplied; apply the official palette to interface components and do not adopt the mockup's blue UI accents.

## Decisions still required

1. Confirm Hubtel is the approved aggregator for MTN Mobile Money, Telecel Cash, and AT Money, and whether the active merchant account supports card checkout. Do not send credentials; set them in the local environment.
2. Before Phase 6, provide approved public contact details, partnership-registration process, and app-download URLs. Until then, those destinations must remain absent rather than fabricated.
