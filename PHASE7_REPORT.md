# Phase 7 — Checkout, order creation and payment integration

## A. Summary

Implemented the documented Promotions order request and guarded cash/zero-total checkout inside the existing internal preview. Added submission-only CheckoutCubit state, structured recovery, explicit price reconfirmation, duplicate-order protection, server order metadata and conditional cart cleanup.

**Blocked integrations:** positive-total card checkout, Paymob launch/result verification, pickup submission and automatic order reconciliation. Their required backend contracts are missing. These paths were deliberately not invented. Phase 7's confirmed functionality is implemented; payment/pickup/reconciliation completion remains blocked pending backend clarification. The feature is not production-ready and Phase 8 has not started.

## B. Modified files

Paths below are relative to the repository root. Existing uncommitted work from earlier phases was preserved.

| File | Reason |
| --- | --- |
| `lib/features/orders/data/datasources/order_remote_data_source.dart` | Separate placePromotionOrder method using the documented body, existing Dio infrastructure and ar/en headers; legacy placeOrder unchanged |
| `lib/features/orders/data/repositories/order_repository_impl.dart` | New method returns existing Either/Failure with structured fields |
| `lib/features/orders/data/models/response/orders.dart` | Additive discounts/promotions/currency/payment status/paid_at/item bundle metadata, safe nullable dates/status |
| `lib/features/orders/presentation/cubit/cart/cart_cubit.dart` | Own submission-state lifetime, conditional cleanup, close lifecycle, prevent legacy bypass of unresolved preview attempts |
| `lib/features/orders/presentation/cubit/quote/quote_cubit.dart` | Explicit invalidation, live snapshot/binding/closed-state checks, reject pending/in-flight pricing, synchronize input before retry |
| `lib/features/orders/presentation/widgets/cart/common/cart_body.dart` | Gated payment selection, guarded checkout section, preserve recovery/receipt when cart is empty, absorb interactions during placement |
| `lib/features/orders/presentation/widgets/cart/quote/quote_cart_scope.dart` | Provide CartCubit's retained CheckoutCubit within the enabled preview |
| `lib/features/orders/presentation/widgets/cart/quote/quote_price_cart_design.dart` | Updated internal-preview explanation |
| `lib/l10n/intl_ar.arb`, `lib/l10n/intl_en.arb` | Checkout, reconfirmation and recovery text |
| `lib/generated/l10n.dart`, `lib/generated/intl/messages_ar.dart`, `lib/generated/intl/messages_en.dart` | Regenerated localization outputs using the installed global intl_utils generator |

CartItem, CartParams, local product/bundle JSON, PaymentType mappings, PaymentScreen, cancellation/rating implementations, routes and the environment gate were not changed. No dependencies were added. Existing repository injection remains in use; CheckoutCubit is owned lazily by CartCubit to survive cart-screen disposal without adding global providers or a second pricing owner.

## C. New files

- `lib/features/orders/data/models/request/promotion_order_params.dart`: immutable server order DTO; separate from local persistence.
- `lib/features/orders/presentation/cubit/checkout/checkout_cubit.dart`: guarded submission, recovery, cooldown, receipt and cleanup orchestration.
- `lib/features/orders/presentation/cubit/checkout/checkout_state_data.dart`: idle/submitting/reviewRequired/failure/uncertain/paymentRecovery/success; contains no independent quote pricing state.
- `lib/features/orders/presentation/widgets/cart/quote/preview_checkout_section.dart`: localized checkout action, explicit price review, backend order receipt and local recovery states.
- `test/features/orders/promotion_checkout_test.dart`: 38 request/state/financial-safety tests.
- `test/features/orders/promotion_checkout_ui_test.dart`: 4 preview/UI/gate tests, including Arabic/English reconfirmation and disabled positive-card submission.
- `test/features/orders/promotion_order_api_test.dart`: 3 mocked Dio/repository tests for body, headers, response authority and failures.
- `PHASE7_REPORT.md`: this report.

## D. Order request integration

The new method posts to `/api/v1/orders` through the existing DioConsumer. The body contains only documented fields:

- Minimal `items`: product_id, quantity.
- Independent `bundles`: promotion_id, quantity. Bundle-only requests omit items.
- Optional coupon_code and notes; required address_id.
- Existing PaymentType mapping: cash -> cash, visa -> card. No wallet.
- **expected_items_total is the matching Quote's exact numeric items_total**, without rounding, recalculation or string formatting.

The DTO retains immutable Phase 3 request lines and never calls CartItem.toJson(). Coupon/address/selection snapshots cannot be modified by later cart edits.

**Compatibility uncertainty:** the documented field is `notes`, whereas the legacy request sends `note` and additional pickup fields. Only the new gated request uses notes. The active production payload remains unchanged; confirm legacy-field migration before production activation.

## E. Quote freshness validation

Submission checks authentication, nonempty combined cart, bundle restoration readiness, preview/release guard, valid selected home-delivery address, matching address/coupon/session/cart identity, Quote readiness, absence of in-flight/pending/error pricing, valid coupon, no unresolved order/review state, and no active submission/cooldown/recovery marker.

QuoteCubit remains the sole pricing/freshness authority. Its live guard also compares a newly built purchasing identity to the priced snapshot, protecting even direct mutations of the existing mutable CartItem model. Closed or unrelated QuoteCubits cannot authorize submission.

The immutable request is frozen synchronously. A submission lock is set before the first await; inputs/session/quote revision are checked again after saving the recovery marker and before POST. Preview cart interactions are absorbed while placing. Programmatic changes preserve the frozen submitted request and prevent cleanup of newer selections.

## F. Error recovery

- **pricing_changed:** retain cart, invalidate/refresh Quote, display backend message and updated pricing, require an explicit review action and then a separate new Place Order tap. No automatic resubmission.
- **coupon_not_combinable:** clear coupon intent/cache, requote, retain products/bundles, require the same explicit review/new-tap sequence.
- **bundle_unavailable / bundle_not_combinable:** show backend message, invalidate pricing and preserve all selections. The response does not identify an affected bundle. The customer explicitly removes the unavailable/conflicting selection; that change requotes. No arbitrary bundle is deleted.
- **400/401/422 and other recognized client rejections:** retain cart and expose backend message/structured validation fields. 401 invalidates pricing. Retry is always an explicit customer action after guards pass.
- **429:** enforce structured retryAfter (positive duration; otherwise 60 seconds). The timer only unlocks an explicit attempt and never calls POST.
- **Timeout, connection loss, HTTP 408/5xx, unknown result, malformed successful response:** retain a blocking uncertain state and cart. No order retry is offered or scheduled.

Failures remain local to the checkout section; structured HTTP status, domain code, validation and rate-limit data remain available through Failure.

## G. Coupon and bundle handling

Invalid Quote coupons cannot be submitted. The backend message remains visible in the existing quote coupon widget, and removal triggers a matching quote. Order requests use the same immutable coupon input that was validated by Quote.

Products and bundles stay independent throughout request creation and cleanup. A bundle-only or mixed request cannot silently fall back to a legacy product-only payload. Bundle conflicts require backend information or customer selection, never invented compatibility rules.

## H. Payment integration and blocker

Created-order id/order_number/status/payment_method/payment_status/total/checkout_url are read from the backend response. The original selected method does not establish the outcome.

**Positive-total card order creation is blocked before POST in the preview.** Existing enum mappings and request serialization support card, but launching/completing the new card-payment flow is stopped because there is no trusted backend payment verification or confirmed callback contract.

Unexpected created card orders, unknown payment methods/statuses, or nonempty checkout URLs enter paymentRecovery, preserve identity/cart, and block another order. Missing/malformed URLs have a specific localized recovery message. HTTPS URL validation is only syntax checking; it is never payment evidence. No URL is fabricated and no browser result is treated as paid.

The legacy PaymentScreen uses `url.toLowerCase().contains('success')`, which can match `success=false`. It remains untouched outside the preview to preserve production behavior. **The new flow never routes through that unverified path.** Enabling Paymob requires an authenticated backend status endpoint or a verified callback contract, with order identity, verification rules and payment cancellation/resumption semantics. A well-formed checkout URL alone is insufficient.

## I. Zero-total behavior

A current zero-total Quote permits a card selection to be sent. If the successfully created order returns total 0, payment_method cash and no checkout URL, it follows successful order creation and conditional cleanup. It does not launch Paymob or report a missing-payment error. No second order is created. Backend cash status is honored even when card was selected.

## J. Duplicate-order protection and lifecycle

CheckoutCubit is retained by CartCubit instead of being recreated with the cart screen. Duplicate taps and returning during an in-progress submission share one attempt.

Before POST, a `promotion_checkout_pending` boolean is saved in existing preferences. It is a recovery marker, **not** a persisted Quote, order retry job, idempotency key or pricing cache. A restored marker blocks new preview checkout and legacy bypass until reconciliation is available. It stores no credentials or quoted prices. It survives normal screen/app recreation while preferences remain intact; clearing app data/preferences can erase it and cannot substitute for backend idempotency.

An uncertain or awaiting-payment response retains the marker. Session changes hide previous-account order/error details and prevent cleanup into another session. There is intentionally no generic “try again anyway” action for uncertain orders. Known created order identity is retained in memory during recovery; a restored marker presents a generic reconciliation message rather than leaking a prior session's order.

**Backend blocker:** no documented idempotency key or client attempt correlation lookup exists. Order history cannot reliably identify whether a timed-out POST created a particular order. Reliable reconciliation requires an idempotency/reconciliation contract, plus documented single-order retrieval. No heuristic matching by amount/date was added.

## K. Cart cleanup

Confirmed cash order creation is a successful order, not proof of payment. It clears local products, bundles and coupon only if session and purchasing revision still match the submitted snapshot. Existing serialized write queues preserve later writes.

If selections changed while the order was in flight, all current selections are conservatively retained and the receipt explains this; no newer item is erased. Cleanup is not repeated on rebuild or navigation. The receipt blocks resubmission until explicitly dismissed.

Order failures, pricing_changed, validation errors, uncertain results and card/payment recovery retain selections. Preview payment cancellation cannot cause cleanup because the unverified payment flow is not launched. Existing production cash/card cancellation behavior remains outside the preview.

## L. Production compatibility

The existing opt-in `BOND_QUOTE_PREVIEW` gate remains disabled by default and guarded by `!kReleaseMode`. Release builds cannot activate the new flow. Internal use remains `flutter run --dart-define=BOND_QUOTE_PREVIEW=true`; the flag does not choose a backend.

Default production request serialization and payment/navigation behavior are unchanged. The only additional legacy submission restriction affects a cart carrying an unresolved internal-preview attempt, preventing duplicate-order bypass after the preview screen closes. Cancellation/rating and unrelated ordering features were not refactored. No discovery screens, new routes, dependencies or pricing calculations were added.

## M. Test results

Final `flutter test`: **255 passed, 1 failed**. All **45 new Phase 7 tests** passed, as did Phase 2–6 regression coverage.

Baseline: 210 passed, 1 failed. The unchanged failure is `test/widget_test.dart`'s template Counter increments smoke test: missing GlobalCubit registration and obsolete counter expectations. This unrelated test was left unchanged.

Coverage includes products/bundles/mixed bodies, exact/fractional expected_items_total, notes, auth and ar/en headers, stale/cart/address/coupon/session/guest/closed-Quote rejection, invalid coupons, all promotion order error codes, 400/401/422/429, timeout/408/500 uncertainty, rapid taps/re-entry, restored recovery marker, legacy bypass, cash, blocked positive card, unexpected card responses, zero totals, missing/malformed checkout URLs, malformed success, cleanup/newer-selection preservation, old/new order parsing, Arabic/English review UI and default-disabled gate.

Tests used mock repositories, mock preferences and a mocked Dio adapter. **No real orders or live payments were performed.** Actual device/release builds and end-to-end Paymob transactions were not run; release exclusion was checked in the unchanged gate and the default gate test.

## N. Analyzer and formatting

Final `flutter analyze`: **0 errors, 36 warnings, 80 informational diagnostics (116 total)**, matching the Phase 6 baseline. No new diagnostics. `git diff --check` is clean. Localization was regenerated with the existing installed global intl_utils; no package installation was needed.

## O. Outstanding backend blockers

1. Trusted Paymob verification: authenticated status/verification endpoint or signed callback semantics, order association, cancellation and payment resumption. Positive-total card checkout remains blocked.
2. Pickup request/Quote contract: delivery_way, pharmacy_branch_id, address requirements and shipping rules. Preview pickup remains blocked; production pickup is untouched.
3. Idempotency or reliable attempt reconciliation for uncertain POST /orders results. The local recovery marker intentionally cannot authorize another order.
4. GET /orders/{id}: standalone success/error/envelope response contract is still absent; the existing unimplemented data method was not filled with fabricated assumptions. Order Details UI was not rewritten.
5. Structured affected promotion IDs for bundle errors, especially with multiple bundles.
6. Confirm notes vs legacy note and other legacy fields before any production migration. No active payload migration occurred.
7. Quote expiry/price guarantees and final checkout revalidation semantics beyond current input freshness/expected_items_total.

## P. Preview/release verification

- Same gate, default false, hard-disabled in release; no competing flag system.
- Preview cash path requires current Quote and selected address.
- Positive card and pickup paths blocked before order POST.
- Unexpected payment results never count as paid; no Paymob navigation from this flow.
- Pending/uncertain attempts cannot fall back to legacy submission.
- Production activation was not performed and requires separate approval/regression testing.

## Q. Readiness for Phase 8

The documented cash/zero-total preview, request/data models and safety/recovery states are ready for review. Card payment completion, pickup and reconciliation require the backend contracts above. This is **not production activation approval** and does not make the full purchasing system release-ready. Stop here pending explicit approval for further phases.

Confirmed: expected_items_total comes directly from the matching Quote; no client-side promotional discount calculations were added; pricing_changed requires reconfirmation; order POST is never automatically retried; bundle selections cannot be silently omitted; zero-total orders never open Paymob; no unverified payment result is treated as paid; production checkout remains unchanged outside the scoped preview/recovery guard; new Promotions checkout stays disabled in release builds.
