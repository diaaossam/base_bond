# Phase 6 — QuoteCubit & server-side pricing integration

## A. Summary

Implemented an independent, memory-only QuoteCubit and an internal cart pricing preview using the existing POST /orders/quote data layer. CartCubit remains the owner of local product and bundle selections. Backend quote amounts are displayed directly; no promotional discount, bundle savings, coupon subtraction, or final-total calculation was added.

The preview is disabled by default and forcibly disabled in release builds. Internal debug/profile use: `flutter run --dart-define=BOND_QUOTE_PREVIEW=true`. The environment still uses the project's configured API environment; this flag does not select a backend. Preview checkout is disabled in the UI and blocked in CartCubit, including after asynchronous bundle restoration. No real orders were created during validation.

## B. Created files

Paths below are relative to the repository root.

| File | Responsibility |
| --- | --- |
| `lib/features/orders/presentation/cubit/quote/quote_cubit.dart` | Quote requests, freshness, debounce, concurrency, sessions, lifecycle, errors and cooldowns |
| `lib/features/orders/presentation/cubit/quote/quote_state_data.dart` | Quote phases, immutable purchasing identity, current/stale flags and line association |
| `lib/features/orders/presentation/widgets/cart/quote/quote_cart_scope.dart` | Opt-in provider, preview checkout lease, session observation and cart/app visibility |
| `lib/features/orders/presentation/widgets/cart/quote/quote_price_cart_design.dart` | Backend pricing breakdown, stale/loading/error states, promotions and hints |
| `lib/features/orders/presentation/widgets/cart/quote/quote_coupon_design.dart` | Coupon intent input/removal and backend validation message |
| `lib/features/orders/presentation/widgets/cart/quote/quote_line_prices.dart` | Backend line totals with separate loose-product/bundle identity |
| `lib/features/orders/presentation/widgets/cart/quote/promotion_hints.dart` | Reusable Arabic/English hints from backend fields |
| `test/features/orders/quote_cubit_test.dart` | 35 deterministic lifecycle, concurrency, session, request and pricing tests |
| `test/features/orders/quote_ui_test.dart` | 12 widget/API pipeline tests, including checkout protection and default-flow compatibility |
| `PHASE6_REPORT.md` | Implementation, validation and handoff report |

## C. Modified files

- `lib/config/environment/environment_helper.dart`: narrow compile-time internal preview gate; no feature-flag package.
- `lib/core/utils/api_config.dart`: configuration-change notifier after the existing configuration reload; authentication storage and login/logout flows are retained.
- `lib/features/orders/presentation/cubit/cart/cart_cubit.dart`: preview lease/checkout guard, quote coupon intent, restoration readiness and selection-revision accessors. Coupon intent survives selection changes only while the preview is active. Existing price calculations remain intact.
- `lib/features/orders/presentation/pages/cart_screen.dart`: wraps the cart in the gated QuoteCartScope.
- `lib/features/orders/presentation/widgets/cart/common/cart_body.dart`: preview pricing, context updates, coupon widget, refresh and disabled preview checkout. The existing production order/payment path is preserved.
- `lib/features/orders/presentation/widgets/cart/common/cart_item_design.dart`: optional quote line-price presentation; default behavior retained.
- `lib/features/orders/presentation/widgets/cart/common/bundle_cart_item_design.dart`: optional server line presentation and cached-reference visibility; no bundle selection changes.
- `lib/features/orders/presentation/widgets/cart/payment/price_cart_design.dart`: optional delegation to quote pricing; legacy default retained.
- `lib/features/orders/presentation/widgets/cart/payment/discount_design.dart`: optional delegation to quote coupon validation; legacy default retained.
- `lib/l10n/intl_ar.arb`, `lib/l10n/intl_en.arb`: static preview, loading, failure and hint strings. Backend labels/messages are not translated locally.
- `lib/generated/l10n.dart`, `lib/generated/intl/messages_ar.dart`, `lib/generated/intl/messages_en.dart`: regenerated localization outputs.
- `lib/config/dependencies/injectable_dependencies.config.dart`: regenerated QuoteCubit registration.

No dependencies were added. Generated files were regenerated with the installed tools, not edited manually. Other existing workspace changes belong to earlier phases.

## D–F. Architecture, lifecycle, debounce and concurrency

QuoteCubit follows Cubit<BaseState<QuoteStateData>> and calls the existing OrderRepositoryImpl. It subscribes to local cart changes; it does not own cart mutations or persist quote results.

Phases: initial, guest, empty, debouncing, loading, ready, refreshing, stale, failure, rateLimited and unsupported. A previous same-session quote can remain dimmed and explicitly stale while refreshing or after failure. Product line/coupon results are shown as authoritative only when current.

Requests contain immutable lists of product IDs/quantities and separate promotion IDs/quantities, with optional trimmed coupon/address. Bundle-only requests omit items. IDs are sorted to stabilize identity; cached prices and snapshots never enter the request. Identity includes a session revision, normalized API language, address and supported delivery context. Raw credentials are not placed in identity/state.

Changes debounce for 500ms. Only one quote request runs at a time; subsequent changes coalesce to the latest snapshot. Input identity, request revision, cart purchasing revision, session and visibility protect completion. Stale successes and failures cannot replace current pricing. Identical restoration does not trigger requests. Starts are spaced at least one second apart. Timers and subscriptions are cleaned up on disposal. Returning to the cart/app refreshes pricing.

`QuoteCubit.isCurrent` additionally checks live selection revision, authentication, language and visibility. Phase 7 must recheck freshness at submission; this phase implements no submission contract.

## G. Authentication

Guests never dispatch Quote and retain local selections. Configuration notifications invalidate previous session data immediately, reload local selections and request new authenticated pricing when eligible. Old-session responses are ignored. Switching away from an authenticated account clears its coupon intent. A 401 clears quoted pricing and prevents automatic retries with the same rejected credentials; existing authentication presentation remains in place.

## H–J. Pricing, coupons and hints

The preview shows backend subtotal, applicable promotion/coupon discount rows, shipping and final total without recomputation or conversion to double. Numeric precision is preserved through num display. Quote promotions and all four documented hint types are exposed. Hints use backend count/amount/title, skip unknown/incomplete types, and never add items automatically.

Loose-product lines require product_id plus null bundle_id. Bundle components use bundle_id and are shown separately; no invented bundle total is calculated by summing lines.

Coupon input persists intent only in the existing compatible cache format. Restored codes are revalidated; cached discount values are ignored in preview. Quantity changes invalidate coupon validation while retaining intent. Removal clears cache/input. HTTP 200 with coupon.valid=false remains a successful quote and displays the backend message without a success label or local subtraction. The preview never calls /coupons/validate.

Future navigation points: PromotionHints receives promotion_id; add_buy_items/add_get_items can connect to promotion details with buy/get product roles. Applied quote summaries carry promotion IDs/types for future offer or bundle detail actions. No routes, screens or placeholder actions were added.

## K–L. Address, shipping and rate limits

Address changes update the request; editing the currently selected address can explicitly retry. Addressless zero shipping displays an address-selection notice, not confirmed free delivery. Local shipping is never added to quote totals.

Pharmacy pickup is explicitly unsupported for quoting because the documented quote request does not define delivery_way/pharmacy_branch_id. No pickup pricing rule was invented. Switching to pickup clears quote pricing and stops new requests.

429 reuses structured Failure.retryAfter. Missing/nonpositive durations conservatively wait 60 seconds. Cart changes remain possible and coalesce during cooldown; manual retry cannot bypass it. One automatic retry is allowed after cooldown; repeated 429 then requires manual retry. Network, HTTP, validation and parsing failures remain local to the pricing section, with structured failure fields retained. There is no automatic order retry or global networking retry change.

## M–N. Checkout protection and compatibility

- Preview UI disables order submission and hides payment selection.
- CartCubit rejects preview legacy submission before and after bundle hydration.
- Default product-only production behavior remains outside the gate; default bundle checkout protection from Phase 5 remains intact.
- CartItem, CartParams, cart item JSON, product quantity calculations, order payload, Orders data layer and payment implementation were not changed in Phase 6.
- Local cart/bundle persistence remains in use; quote responses are memory-only.
- CartCubit changed only for the explicitly scoped integration described above; it remains the selection owner.
- No Offers/Bundles screens or payment integration were added.

## O–P. Validation

- `flutter test`: **210 passed, 1 failed**. All **47 new Phase 6 tests** passed; the Phase 2–5 regression tests passed.
- The sole failure is the pre-existing `test/widget_test.dart` counter smoke test: the actual app requires registered GlobalCubit and no longer matches the template counter assertions. This unrelated test was left unchanged.
- `dart analyze --format machine`: **0 errors, 36 warnings, 80 informational diagnostics**. Baseline: 0 errors, 37 warnings, 81 informational diagnostics. No new diagnostic signatures.
- `git diff --check`: clean.
- Full `dart run build_runner build`: succeeded; existing SDK/analyzer-version warning remains. No dependency upgrade performed.
- Installed global `dart pub global run intl_utils:generate`: succeeded.
- Tests use controlled timing, mocked repositories/Dio and mock preferences. No live quote/order requests were needed.

Coverage includes empty/guest/product/bundle/mixed carts, debounce/coalescing, immutable requests, stale success/failure, account switching/logout/login, language, restoration, product/bundle changes, coupon states, address/pickup, cooldown/default duration/retry bounds, one-second spacing, HTTP errors, timeout, malformed successful data, zero/fractional amounts, hints, line identity, lifecycle, disposal, default legacy compatibility and preview submission guards. Arabic/English preview rendering is tested at 360px width.

## Q. Remaining backend questions

1. Confirm pickup Quote fields and semantics: delivery_way, pharmacy_branch_id and address_id requirements.
2. Confirm the complete Phase 7 order-creation contract, including bundles, expected_items_total, shipping/pickup validation and structured stale-price handling. This phase intentionally leaves the active payload unchanged.
3. Quote has no documented validity duration or reservation token. Current freshness tracks purchasing inputs and cart/app return; Phase 7 must define final revalidation before submission rather than assume a price guarantee.

## R. Phase 7 readiness

Ready for explicit approval to begin Checkout & Orders Integration. Current Quote state, backend pricing, failure metadata, freshness and independent bundle identity are available for that work. This remains an internal preview and **must not be independently released**. Phase 7 has not been implemented.

Confirmed: backend quote amounts only; no client-side promotional discount calculations; stale responses cannot overwrite current pricing; guests never call Quote; bundles remain independent; payment logic is unchanged; the new preview cannot submit an incompatible legacy order.
