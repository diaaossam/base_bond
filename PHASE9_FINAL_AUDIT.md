# Phase 9 — Comprehensive final audit and production readiness

Audit date: 2026-11-13. Workspace: `/Users/applecare/diaa/Projects/ITI/bond`.

**Recommendation: NO-GO for production activation of the Promotions purchasing system.**

## A. Executive summary

The repository contains a substantial implementation: structured networking failures, promotion/bundle/quote models, public API adapters, catalog pricing, independent bundle selections, QuoteCubit, guarded preview checkout, four discovery screens and scoped navigation. The tested preview uses backend Quote totals and exact items_total submission. Positive-total card checkout and pickup remain blocked.

That does not establish release readiness. Confirmed current-source defects include permissive TLS, false-positive legacy payment success, legacy duplicate POST dispatch, an authenticated transport/session race, incomplete cleanup recovery and logout/session persistence gaps. Missing payment verification, reconciliation, order-details and pagination contracts remain unresolved. Catalog promotional prices are already visible outside the new purchasing gate, while default checkout still uses legacy amounts/payloads.

Evidence is **source inspection, documented fixtures, mocked tests, widget renders and a local asset-bundle check**. There were no live backend calls, real orders, payments, deployment or production configuration changes. No live exploit or incorrect real charge is claimed.

Read: the complete [API contract](/Users/applecare/diaa/Projects/ITI/bond/promotions-flutter-api.md), [Phase 6 report](/Users/applecare/diaa/Projects/ITI/bond/PHASE6_REPORT.md), [Phase 7 report](/Users/applecare/diaa/Projects/ITI/bond/PHASE7_REPORT.md), [Phase 8 report](/Users/applecare/diaa/Projects/ITI/bond/PHASE8_REPORT.md), actual implementation and tests. Separate Phase 1–5 written reports were not found in the workspace; their affected layers were inspected directly, but their written history cannot be independently certified. The implementation remains an uncommitted working-tree change set, not eight independently reviewed release commits.

Audit writes are limited to this report and necessary non-production test artifacts. SHA-256 comparison of **3,866 pre-existing source/configuration/test/report files found zero changes**. No remediation was applied.

## B. Implemented feature inventory

| Area | Observed implementation | Qualification |
| --- | --- | --- |
| Networking | Existing DioConsumer; structured status/domain code/validation/metadata/retryAfter/correlation fields | TLS and debug logging defects remain |
| Models | Four promotion types, unknown type strings, bundles/components, product summaries, minimal quote/order requests, quote/order responses | Manual JSON; fixture verification, not production payload census |
| Product UI | Grid/horizontal/list/details pricing, multiple labels, current details refresh | Catalog pricing is not gated with checkout |
| Cart | Separate products and promotionId bundles, local snapshots, serialized writes, quantity/badge state | Product writes lack session protection; cleanup recovery gap |
| Quote | 500ms debounce, immutable selection identity, revisions, one active request, coalescing, cooldown/session/error states | Input-current does not mean time-guaranteed; transport account race remains |
| Checkout | Exact expected_items_total, matching quote/address/coupon, duplicate tap lock, explicit review, uncertain state | Internal cash/zero-total flow only; marker is not backend idempotency |
| Payments | Cash/zero-total handling and blocked positive card in preview | Legacy payment path remains unsafe; no trusted Paymob completion |
| Discovery | All Offers, Promotion Details, All Bundles, Bundle Details; existing product cards and bundle operations | Initial page only until indexing confirmation |
| Navigation | Four guarded routes, Home entries, type-aware badges and hint roles | Default-disabled/preview-enabled behavior tested; no deployed deep-link audit |

## C. Architecture assessment

The implementation follows Data Source → Repository → Cubit → UI with existing Either/Failure, BaseState, manual serialization, GetIt/Injectable, AutoRoute and Flutter Intl. No client promotion engine, duplicate product-card family or extra pricing domain layer was found.

CartCubit owns selections; QuoteCubit owns transient pricing; CheckoutCubit holds submission/recovery/order state rather than another quote. Generic discovery list/details Cubits share pagination/request mechanics and are created per screen. Generated DI contains five distinct discovery factories and the existing repository/data-source registrations; no duplicate new registrations were found.

Lifecycle controls are largely present: QuoteCubit cancels timers/config listeners/cart subscriptions, QuoteCartScope removes tab/lifecycle/config listeners, CheckoutCubit cancels its cooldown listener/timer, and discovery product/wishlist Cubits close with their widget. See [Quote close](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/quote/quote_cubit.dart:396), [scope](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/widgets/cart/quote/quote_cart_scope.dart), and [discovery ownership](/Users/applecare/diaa/Projects/ITI/bond/lib/features/promotions/presentation/widgets/promotion_products_section.dart).

Residual debt: CartCubit manually owns CheckoutCubit, creating a Cart/Checkout/Quote dependency cycle; injectable QuoteCubit is also manually constructed in the scope. This does not presently prove duplicate instances or wrong totals, but ownership must remain explicit. CartCubit's discount TextEditingController is not disposed in close (F11).

Reports are directionally accurate but overstate some guarantees: session-safe **responses** do not imply session-bound **outgoing transport** (F03); a durable pending marker does not survive normal logout (F05); successful creation/cleanup handling does not safely cover failed persistent cleanup (F04). Phase 8 explicitly disclosed incomplete pagination; that disclosure matches code.

## D. API contract compliance matrix

No endpoint is classified as live-backend verified. Paths below are relative to configured `/api/v1/`; the actual configured production host/credentials are deliberately omitted.

| Endpoint | Method/path/query/body and parsing review | Headers/auth/localization/errors | Classification |
| --- | --- | --- | --- |
| GET /promotions | Correct endpoint; page/perPage/type; data list and pageNumber/totalPages/totalDataCount; null list becomes empty | Accept/API key; explicit ar/en; public; structured failures | Implemented with mocked verification only; multi-page UI blocked |
| GET /promotions/{id} | Correct path; nullable data; manual nullable fields/dates | Same public headers; 404 becomes local unavailable UI | Implemented with mocked verification only |
| GET /promotions/{id}/products | Correct role/page/perPage; ProductModel and envelope reused; role omitted when unspecified | Explicit ar/en; public; local failure/retry | Implemented with mocked verification only; page mapping blocked |
| GET /bundles | Correct path/page/perPage; backend prices/components/page metadata | Explicit ar/en; public; structured failure | Implemented with mocked verification only; page mapping blocked |
| GET /bundles/{id} | Correct path; nullable data; component snapshots not complete products | Explicit ar/en; public; missing/unavailable UI | Implemented with mocked verification only |
| GET /products | Existing ProductParams/query retained; product list parses promo_price/promotions without changing sale_price | Explicit ar/en is present; standard API-key/Accept infrastructure | Implemented with mocked verification only; full query contract not supplied in this document |
| GET /products/{id} | Documented envelope and legacy raw object supported; nullable envelope incorrectly becomes empty ProductModel (F09) | Explicit ar/en; existing repository failure handling | Partially implemented; success-null parsing gap |
| POST /orders/quote | Minimal items/bundles, optional coupon/address; bundle-only omits items; required finite num totals; optional coupon/lines/hints | Existing bearer infrastructure; explicit ar/en; structured HTTP/429/network/parsing failures | Implemented with mocked verification only; no live pricing guarantee verified |
| POST /orders — preview | Minimal independent arrays; notes, address, existing cash/card mapping, exact expected_items_total; server order metadata | Bearer/ar/en; no automatic POST retry; transport-session binding defect F03 | Partially implemented; cash/zero-total only; payment/pickup/reconciliation blocked |
| POST /orders — legacy | CartParams still sends note, delivery/pickup fields and CartItem persistence snapshots; no expected_items_total | Existing production path retained; no in-flight submission lock F10 | Partially implemented against new contract; legacy compatibility unverified |
| GET /orders/{id} | Abstract/repository entry exists; implementation throws UnimplementedError | No actual request/parser to verify | Not implemented; blocked by missing standalone response contract |

Primary implementation evidence: [Promotions data source](/Users/applecare/diaa/Projects/ITI/bond/lib/features/promotions/data/datasources/promotions_remote_data_source.dart), [product data source](/Users/applecare/diaa/Projects/ITI/bond/lib/features/product/data/datasources/product_remote_data_source.dart), [orders data source](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/data/datasources/order_remote_data_source.dart), [new order DTO](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/data/models/request/promotion_order_params.dart), [legacy DTO](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/data/models/request/cart_params.dart), [unimplemented order details](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/data/datasources/order_remote_data_source.dart:112).

Request-level Accept-Language preservation and ar/en normalization are implemented; unrelated endpoints retain their existing language behavior. See [interceptor](/Users/applecare/diaa/Projects/ITI/bond/lib/core/services/api/app_interceptors.dart:69) and [normalization helper](/Users/applecare/diaa/Projects/ITI/bond/lib/core/services/api/api_language_headers.dart). Error parsing supports errors.code, validation arrays, body/header Retry-After and malformed bodies; [exceptions](/Users/applecare/diaa/Projects/ITI/bond/lib/core/services/network/error/exceptions.dart). Dio treats HTTP 200 as success; acceptance of other successful status codes is not established by the supplied contract.

## E. Products and promotions assessment

All four types are supported as backend strings; unknown types do not crash model parsing. Product summary type bundle resolves separately from the four promotion filters. Multiple labels are displayed and navigation uses both ID and type. Buy/get selection honors get_same_as_buy; absent metadata does not invent rewards. Spend hints use backend fields and default eligible-product responses. Exclusivity, coupon compatibility and customer limits are displayed or server-validated, not locally computed.

Catalog promo_price null falls back to legacy behavior; zero remains a valid promotional amount. Reference sale_price is shown only when appropriate. The existing discountPercentage → oldPrice calculation remains for legacy display; it is not a new buy/get/spend/bundle engine. ProductCatalogPrice formats display values, while order expected_items_total is not rounded.

Product Details retains initial data, fetches a fresh display snapshot, deduplicates requests and rejects obsolete completions. Draft sale-price/stock fields intentionally remain separate from the refreshed display snapshot. Backend failure retains initial display with retry. Old cached JSON parsing and optional new serialization have fixture coverage; this is not proof for every historic production record.

**F07 — P1, confirmed rollout mismatch:** [ProductCatalogPrice](/Users/applecare/diaa/Projects/ITI/bond/lib/features/product/presentation/widgets/common/product_catalog_price.dart:35) displays promo_price without the preview gate. [Grid Add to Cart](/Users/applecare/diaa/Projects/ITI/bond/lib/features/product/presentation/widgets/product/product_item_widget.dart:64) and horizontal/details drafts retain sale_price. [Default cart pricing](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/widgets/cart/payment/price_cart_design.dart:30) is legacy. A documented sale=100/promo=75 product can therefore advertise 75 while default cart math uses 100. This does not prove an incorrect backend charge, but it blocks claiming a coherent production pricing rollout. The release gate disables the new purchasing flow, not all catalog promotion presentation.

**F09 — P2, confirmed parser gap:** [product detail fallback](/Users/applecare/diaa/Projects/ITI/bond/lib/features/product/data/datasources/product_remote_data_source.dart:76) parses a successful `{data:null}` envelope as a blank product rather than an unavailable resource/parsing failure. Reproduced in [audit test](/Users/applecare/diaa/Projects/ITI/bond/test/audit/phase9_findings_test.dart:130). No evidence that production currently returns this body is claimed.

## F. Bundles and cart assessment

Products and bundles have separate collections and prefixed UI identities; bundle promotionId and product_id cannot collide simply because numeric values match. Bundle components are displayed/stored as partial snapshots and never flattened into standalone cart requests. Bundle-only and mixed quote/order serialization are covered by tests. Repeated restoration replaces state rather than appending; product mutations are queued and bundle writes serialized. Known fresh availability/per-order bounds are reused, while restored stale snapshots defer final validity to Quote.

The broad statement “persistence cannot restore stale selections across sessions” is not supported:

- **F06 — P1, confirmed:** product [queue](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/cart/cart_cubit.dart:100)/[add](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/cart/cart_cubit.dart:148) checks clear generation, not session. [Product persistence](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/data/datasources/order_locale_data_source.dart:124) writes without the bundle queue's session stamp. A queued old-session add can rewrite cartList after preferences are cleared. [Characterization](/Users/applecare/diaa/Projects/ITI/bond/test/audit/phase9_findings_test.dart:88) reproduces an old product reappearing; no real account data was used.
- **F04 — P1, confirmed and release-blocking for new checkout:** [Checkout success](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/checkout/checkout_cubit.dart:260) removes the recovery marker regardless of clearQuotedPurchase returning false. [Optimistic clear](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/cart/cart_cubit.dart:565) can empty memory while a failed bundle clear leaves the purchased bundle cached. Restart restores that bundle without a pending marker. [Injected cleanup failure test](/Users/applecare/diaa/Projects/ITI/bond/test/audit/phase9_findings_test.dart:147) proves the state/storage mismatch. A duplicate real order is a risk, not a tested live outcome.

Old JSON shapes remain readable in fixture tests. However, product cache parsing does not isolate malformed entries as robustly as bundle parsing; corrupted local product JSON can fail the entire restoration. Treat this as a hardening gap, not evidence of existing corruption.

## G. Quote and pricing assessment

[QuoteCubit](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/quote/quote_cubit.dart) implements the documented 500ms debounce, one active request, latest pending input, immutable minimal request arrays, revision/session/input matching, guest/empty suppression, address/coupon/bundle updates, local failure states and bounded 429 retry. One-second spacing limits request starts; cooldown honors Retry-After and uses a conservative fallback. Old pricing remains explicitly stale where retained. Timers/subscriptions are closed.

The live [isCurrent guard](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/quote/quote_cubit.dart:40) also checks current selections, session, language, active visibility and pending work. The supplied stale success/failure/session tests pass. These checks protect response acceptance and checkout authorization; they do not bind the eventual HTTP Authorization header to the frozen request (F03).

[Quote parsing](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/data/models/response/order_quote_model.dart) requires finite numeric subtotal, promotion_discount_amount, items_total, coupon_discount_amount, shipping_price and total. Missing/malformed required totals fail rather than default to zero. Zero, integers and fractional values retain num values. Backend fixture totals are asserted directly, without a client-side promotion algorithm.

[Quote pricing UI](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/widgets/cart/quote/quote_price_cart_design.dart) displays backend amounts; it does not subtract discounts/coupons twice or add local shipping. items_total is the order comparison input rather than a separate displayed breakdown row. Addressless zero shipping is not presented as free delivery. [Line matching](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/quote/quote_state_data.dart) distinguishes standalone lines by null bundle_id and bundle components by bundle_id. Legacy local totals remain outside the preview and must not be described as Quote authority.

Outside preview, [DiscountDesign](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/widgets/cart/payment/discount_design.dart) still calls the legacy coupon-validation path and [CartCubit.applyCoupon](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/cart/cart_cubit.dart) retains a local coupon discount. The new preview delegates validity/amounts to Quote and does not double-subtract it. The default path has not been migrated to the documented promotion-aware coupon contract; include this in F07/B07 rollout acceptance rather than claiming global coupon compatibility.

Freshness is input-based, not time-based. Cart tab/app visibility is observed; there is no explicit route-return/quote-expiry contract for every overlay navigation. A stable open cart can retain a Quote indefinitely. Backend revalidation/validity semantics are therefore still required; no TTL should be invented.

## H. Checkout and orders assessment

The new guarded path correctly checks authentication, combined nonempty cart, bundle restoration, home-delivery address, matching current Quote/coupon/session, no unresolved pricing error/submission/cooldown and no recovery marker. It freezes minimal selections and sends [exact Quote itemsTotal](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/checkout/checkout_cubit.dart:128). Bundles cannot be silently omitted through a legacy fallback. Invalid coupons disable submission. pricing_changed and coupon_not_combinable require requote, explicit review and a new customer tap. Bundle errors preserve all selections until a reliable ID/customer correction exists. Order POST is not automatically retried in the new flow.

**F03 — P0, confirmed client-side transport race:** [pre-dispatch checks](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/checkout/checkout_cubit.dart:149) and [response isolation](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/checkout/checkout_cubit.dart:162) use a captured session. However, [AppInterceptors](/Users/applecare/diaa/Projects/ITI/bond/lib/core/services/api/app_interceptors.dart:67) reads the mutable global token later. A fault-injected delay before that interceptor followed by an account switch sends the frozen original order/address under the new account's token. [Mocked transport characterization](/Users/applecare/diaa/Projects/ITI/bond/test/audit/phase9_findings_test.dart:207) proves the outgoing header/body pairing. Response rejection preserves the cart but cannot unsend the request. Backend address ownership might reject it; no live wrong-account order/charge was attempted or proven. Session-bound transport/cancellation must be resolved before activation.

**F05 — P1, confirmed:** [logout](/Users/applecare/diaa/Projects/ITI/bond/lib/features/auth/data/datasources/auth_remote_data_source.dart:100) clears all preferences, including the pending marker. [Checkout session change](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/checkout/checkout_cubit.dart:41) then turns an unresolved, no-longer-busy attempt into idle. [Characterization](/Users/applecare/diaa/Projects/ITI/bond/test/audit/phase9_findings_test.dart:69) reproduces this without a logout network call. This is ordinary logout, not merely manual app-data deletion. Backend reconciliation remains essential even if the client marker is hardened.

**F10 — P0, confirmed duplicate dispatch in the default path:** [legacy placeOrder](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/cart/cart_cubit.dart:525) has no in-flight lock. Two concurrent calls generate two mocked order creations; [test](/Users/applecare/diaa/Projects/ITI/bond/test/audit/phase9_findings_test.dart:108). The full-screen loading rebuild is not a method-level duplicate guard. The preview lock does not fix the legacy path. Backend duplicate behavior remains unverified and no idempotency guarantee was supplied.

Conditional preview cleanup correctly retains newer cart revisions and different-session selections. The storage-failure case F04 is an exception to the report's broad cleanup guarantee. A created receipt/uncertain attempt is retained in memory; the persisted marker contains only a boolean, not a recoverable server order/attempt identity. There is no reliable reconciliation mechanism.

## I. Payment safety assessment

**F01 — P0, confirmed security defect:** [DioClient:29](/Users/applecare/diaa/Projects/ITI/bond/lib/core/services/api/dio_client.dart:29) sets badCertificateCallback to always true without a release guard. Invalid TLS certificates are accepted in the current source's production path. This undermines token, order and payment-response confidentiality/integrity. No network attack was performed and no deployed binary was inspected.

**F02 — P0, confirmed false-success logic:** [PaymentScreen:51](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/pages/payment_screen.dart:51) accepts any URL containing success. That includes success=false and unrelated paths/hosts. It [returns true](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/pages/payment_screen.dart:59); [CartBody](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/widgets/cart/common/cart_body.dart:342) then clears the cart and shows payment success. There is no trusted backend verification in this chain. The audit did not initiate a payment.

The new preview's positive-total card restriction remains intact, and unexpected card/missing/malformed URL responses retain the order/cart in paymentRecovery. A syntactically valid checkout URL is not proof of payment and the new flow does not launch the unverified legacy route. A zero-total response stored as cash/no URL correctly completes the new order flow without Paymob. Existing PaymentType cash/card mappings remain unchanged; no wallet was invented.

**F13 — P1, confirmed legacy response-authority mismatch:** [legacy success handling](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/widgets/cart/common/cart_body.dart:324) branches on the originally selected paymentType. A card selection followed by the documented zero-total cash/no-checkout_url response takes the error branch rather than valid cash success. Positive card responses without a URL also lack a durable, dedicated recovery state in that path. The preview fixes/restrictions do not automatically protect legacy checkout.

## J. UI/UX assessment

All four screens and their local loading, empty, error, retry, missing-image, long-label, RTL/LTR and light/dark states were exercised with mocks. Product badges/hints use the correct typed destination; an existing product-card test verifies gesture isolation from product/cart/wishlist actions. Bundle controls reuse existing selections and persistence. Home entries make no new API request until selected.

The 360×850 widget run passed 19 tests. A temporary 320×568 variant passed those scenarios plus an Offers → Details → Back → Home case (20 tests), including no list refetch on back. Offers and Arabic dark Bundle Details screenshots were regenerated and visually inspected. These are Flutter widget renders, not physical-device screenshots, accessibility certification or a full screen-size matrix.

**F12 — P2, confirmed count inconsistency:** [Product Details badge](/Users/applecare/diaa/Projects/ITI/bond/lib/features/product/presentation/pages/product_details_screen.dart:42) uses distinct loose rows plus bundle quantity. [Main navigation](/Users/applecare/diaa/Projects/ITI/bond/lib/features/main/presentation/pages/main_layout.dart:79) uses [badgeCount](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/cart/cart_state_data.dart:17), which includes loose quantities. A loose quantity of three with two bundles displays different counts across these screens.

**F14 — P2, confirmed display precision loss:** [legacy success dialog](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/widgets/order_success_dialog.dart:426) rounds order.total to whole currency units. New Quote/preview receipt values retain their backend numeric display, so presentation is inconsistent. This is a display defect, not evidence that expected_items_total is rounded on the wire.

Pagination truncation is visible in preview and remains a discovery release limitation. Full device navigation, text scaling, accessibility, keyboard/payment WebView behavior and production deep links are still unverified.

## K. Authentication and security assessment

Public API access and authenticated Quote/order calls reuse existing infrastructure. Request ar/en headers are preserved. Structured 401 failures are returned independently of the existing, duplicate-suppressed guest dialog. Quote/session response isolation is implemented; F03/F05/F06 show why broader session-safety claims are insufficient.

**F08 — P1, confirmed credential handling risks:** [Dio logger](/Users/applecare/diaa/Projects/ITI/bond/lib/core/services/api/dio_logger.dart:20) logs bearer Authorization and request/response bodies in debug mode. Internal preview normally runs in debug and [the environment filename](/Users/applecare/diaa/Projects/ITI/bond/lib/config/environment/environment_helper.dart:9) selects the production configuration. Do not use real accounts in this configuration until logging/TLS are reviewed. No real credential is included in this report.

[cacheToken](/Users/applecare/diaa/Projects/ITI/bond/lib/core/services/api/dio_request_builder.dart:132) writes the bearer token to SharedPreferences despite a secure-storage comment. [ApiConfig](/Users/applecare/diaa/Projects/ITI/bond/lib/core/utils/api_config.dart) reads it there. FlutterSecureStorage is registered but does not secure these active paths. At-rest credential handling needs security review and an approved migration. Mobile-bundled API keys must not be treated as a server-side secret or substitute for authorization; their values were not exposed or used for probing.

The pending marker is account-agnostic, preference-backed and can block unrelated sessions until removed; conversely logout erases it. It is not an idempotency boundary. TLS, transport identity, marker/session semantics and backend authorization need joint validation.

## L. Performance and concurrency assessment

Positive findings: scoped lazy lists/grids; selected-role-only product requests; stable IDs/deduplication; revision rejection on filter/refresh; no Home offers prefetch; no request triggered simply by a rebuild; Quote coalescing and one active request; cancellation of known timers/listeners. Confirmed pagination mappings are retained only after an explicit supplied base; default remains blocked. See [pagination controller](/Users/applecare/diaa/Projects/ITI/bond/lib/features/promotions/presentation/cubit/discovery_list_cubit.dart:58).

Known gaps: product queue session binding (F06), transport race (F03), cleanup recovery (F04) and legacy submission lock (F10). Network request rejection after a session switch does not cancel already-dispatched side effects. No device frame-time/memory/network profiling was performed, so smooth widget tests are not a performance certification.

**F11 — P3, confirmed lifecycle debt:** [CartCubit controller](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/cart/cart_cubit.dart:28) is not disposed by [close](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/cart/cart_cubit.dart:51). Other reviewed new Cubit timers/subscriptions have explicit cleanup. No heap leak measurement is claimed.

## M. Automated testing and build results

| Audit execution | Result | Meaning |
| --- | --- | --- |
| Original full `flutter test` before audit artifacts | **284 passed, 1 failed** | Independently matches Phase 8 baseline |
| Discovery UI with BOND_QUOTE_PREVIEW=true and screenshot capture | **19 passed** | Mocked internal activation/rendering/navigation |
| Temporary 320×568 discovery/back-navigation variant | **20 passed** | Mocked small-screen/back behavior; not device testing |
| Audit-only characterization file | **6 passed** | Demonstrates F03/F04/F05/F06/F09/F10; these passes are evidence of defects |
| Full suite including characterization artifact | **290 passed, 1 failed** | Same original failure; six added characterization cases |
| Flutter analyzer, before and after audit artifact | **0 errors, 36 warnings, 80 infos = 116** | Matches previous baseline; no new diagnostic count |
| `git diff --check` | Clean | Formatting/whitespace check only |
| `flutter build bundle --release --no-pub --dart-define=BOND_QUOTE_PREVIEW=true` | Exit **0** | Local release asset-bundle check; not a signed APK/IPA, installed release test or proof of end-to-end AOT behavior |

No skipped tests were reported. Preview-only scenarios are conditionally registered and therefore run separately; they must not be counted as default-run passes. Transient audit-harness timing/finder failures were corrected only in audit artifacts, then rerun; final results above are the verified results.

The sole regression-suite failure is [Counter increments smoke test](/Users/applecare/diaa/Projects/ITI/bond/test/widget_test.dart): missing GlobalCubit setup and obsolete template counter expectations. It was not fixed or marked green.

Covered suites: structured networking, promotion/bundle/product/quote models and repositories, product UI, bundle cart, Quote lifecycle, preview checkout/API, discovery Cubits, routing/gates/UI and existing regressions. No live production operation was performed.

Audit artifact: [phase9_findings_test.dart](/Users/applecare/diaa/Projects/ITI/bond/test/audit/phase9_findings_test.dart). Its assertions intentionally characterize current defects; after approved fixes, replace/retire these reverse assertions with acceptance regressions. Temporary small-screen artifact: [/tmp/bond_phase9_small_screen_test.dart](/tmp/bond_phase9_small_screen_test.dart). Execution logs are under `/tmp/bond-phase9-*`; source hashes are in [/tmp/bond-phase9-before.json](/tmp/bond-phase9-before.json).

## N. Device and real-integration status

**No live-backend compatibility claim is supported.** No staging endpoint/test-account authorization was supplied for this audit; production probing was prohibited. The app's configured production environment was not launched against the API.

Read-only device inventory detected an Android emulator and an iOS physical target; no Android physical target was listed. They were not launched/installed/used for purchasing tests. Hardware visibility is not an end-to-end test result.

Required integration checklist — all pending:

- [ ] Authorized staging public GETs: all promotion/bundle/product endpoints, nullable/404 behavior, language, auth independence and real pagination sequences.
- [ ] Authenticated staging Quote: products-only/bundles-only/mixed, address changes, valid/invalid coupons, hints, limits, exclusivity, numeric fixtures and 429.
- [ ] Dedicated staging cash order and bundle order, with explicit authorization and controlled cleanup.
- [ ] Staging pricing_changed and coupon/bundle conflicts; new review required; no automatic POST retry.
- [ ] Auth/session switch while requests are queued and during response processing; validate request-side ownership and isolation.
- [ ] Timeout/connection-loss reconciliation and server idempotency, including process death/logout/reinstall scenarios.
- [ ] Trusted backend payment callback/status verification, success=false/failed/canceled/pending outcomes, payment resumption and cart preservation.
- [ ] Android physical-device navigation, cache restoration, lifecycle and accessibility checks.
- [ ] iOS physical-device equivalent, WebView/network/callback checks and platform permissions.
- [ ] Signed Android/iOS release builds with preview requested false and true; verify the new paths remain unreachable and no preview Quote calls occur.
- [ ] Regression of approved legacy/default production behavior against its supported backend API version.

## O. Backend blocker register

**B01 — Trusted Paymob verification. Priority P0. Production blocker: yes for card completion and paid-state claims.**
Description/impact: no authenticated payment verification or signed callback contract establishes when an order is paid; legacy URL matching is unsafe. Affected: [PaymentScreen](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/pages/payment_screen.dart), [CheckoutCubit](/Users/applecare/diaa/Projects/ITI/bond/lib/features/orders/presentation/cubit/checkout/checkout_cubit.dart). Required: trusted status endpoint/callback origin/signature/order association, terminal/nonterminal states, replay/cancellation rules. Temporary: keep new positive card blocked; no invented callback semantics. Acceptance: staging evidence for paid/failed/canceled/pending, success=false cannot authorize cleanup, verified identity and no duplicated order/payment.

**B02 — Positive-total card checkout completion. Priority P1. Production blocker: yes for a release claiming supported card checkout.**
Impact: preview intentionally cannot complete positive card purchases. Components: CheckoutCubit/PreviewCheckoutSection and existing PaymentType mapping. Required: B01 plus checkout URL issuance, resume/recovery/expiry behavior after order creation. Temporary: blocked before POST; unexpected card responses retain identity/cart. Acceptance: approved verified payment lifecycle, no false success/no new order on missing URL or cancellation. A cash-only rollout would require separate explicit scope approval.

**B03 — Pharmacy pickup Quote/Order contract. Priority P1. Production blocker: yes for Promotions pickup support.**
Impact: shipping/address/branch semantics cannot be accurately quoted. Components: QuoteCubit, CartBody, PromotionOrderParams. Required: exact delivery_way/pharmacy_branch_id fields, whether address_id is required, ownership/branch validation and shipping rules. Temporary: preview pickup blocked; legacy behavior unchanged. Acceptance: documented requests/responses and staging pickup/address/branch/error tests, with no locally invented shipping.

**B04 — Idempotency and uncertain-order reconciliation. Priority P0. Production blocker: yes.**
Impact: timeouts cannot distinguish created from not-created; a local boolean cannot guarantee no duplicate order. Components: CheckoutCubit, CartCubit persistence, Orders repository. Required: durable client attempt/idempotency contract scoped to authenticated ownership, same-attempt response replay, attempt lookup/definite rejection semantics and retention. Temporary: uncertain state/no automatic retry; existing marker is additionally weakened by F04/F05. Acceptance: repeated requests with the same authorized attempt produce one order; timeout/logout/process death reconcile reliably without heuristic matching or new charges.

**B05 — GET /orders/{id} response contract. Priority P1. Production blocker: yes for reliable details/payment/reconciliation depending on it.**
Impact: data method is unimplemented; passed order snapshots cannot establish current status. Components: OrderRemoteDataSourceImpl.getOrderDetails, Orders/Items. Required: success/error/envelope/auth/ownership schema, discounts/bundles/payment states, timestamps/currency and consistency guarantees. Temporary: no fabricated implementation/status check. Acceptance: contract fixtures plus staging authorized/unauthorized/404/current-state tests; no cross-account access.

**B06 — Affected bundle identification in errors. Priority P1. Production blocker: conditional — required for automatic targeted correction; approved manual selection can remain a temporary UX.**
Impact: multiple bundles cannot be reliably corrected from a code/message alone. Components: Checkout recovery and bundle rows. Required: failed promotion IDs and, for conflicts, involved selections/reasons in documented structured fields. Temporary: retain all, show message, require explicit customer correction/requote. Acceptance: multi-bundle tests remove only confirmed/customer-selected entries and preserve unrelated items; never guess an ID.

**B07 — notes versus legacy note/other order fields. Priority P1. Production blocker: yes before payload migration/legacy compatibility claims.**
Impact: default and preview contracts differ; backend support for aliases/old snapshots is unverified. Components: CartParams versus PromotionOrderParams, order data source. Required: supported versions, accepted/deprecated fields, validation and notes alias behavior. Temporary: preview uses documented notes; active legacy payload untouched. Acceptance: contract and staging tests for intended old/new app versions, no unintended local snapshots on the new path, no silently dropped notes.

**B08 — Quote validity and pricing guarantees. Priority P1. Production blocker: requires explicit backend/product agreement before final pricing guarantees.**
Impact: input freshness alone supplies no expiry/reservation/shipping guarantee. Components: QuoteCubit.isCurrent and expected_items_total checkout. Required: TTL or explicit no-reservation policy, authoritative revalidation of stock/promotions/customer limits/coupon/shipping, exact comparison/precision rules and pricing_changed semantics. Temporary: server items_total comparison and explicit requote/review; do not invent TTL. Acceptance: expired/concurrently changed quotes fail safely and updated totals require appropriate customer review; no unexpected final charge.

**B09 — Request pagination indexing. Priority P1. Production blocker: yes for complete multi-page discovery.**
Impact: users currently see only the backend default first page. Components: OffersCubit, BundlesCubit, PromotionProductsCubit/DiscoveryListCubit. Required: first/next request page values per endpoint/role, response mapping, deterministic ordering, empty/out-of-range metadata and max perPage. Temporary: omit initial page, block additional requests. Acceptance: supplied fixtures or authorized staging pages 1/2/last prove no skip/repeat; wire only the confirmed base and test refresh/retry/overlap across all three endpoints.

## P. Prioritized issue list

Confirmed defects and missing verification are deliberately separate.

| Priority | Confirmed current-source findings | Release implication |
| --- | --- | --- |
| P0 | F01 invalid-certificate acceptance; F02 unverified legacy payment success; F03 mutable-token transport race; F10 duplicate legacy POST dispatch | Fix/verify before production activation; F01/F02/F10 also affect the current source's default production path |
| P1 | F04 cleanup failure loses recovery boundary; F05 logout erases uncertain protection; F06 queued product resurrects after session change; F07 catalog/default-cart price mismatch; F08 debug secrets/plain preference credentials; F13 legacy payment response/zero-total mismatch | Required financial/session/security rollout work; mock/static confirmation does not establish deployed exploitation |
| P2 | F09 null-envelope empty product; F12 inconsistent badge counts; F14 whole-unit legacy order display | User-visible correctness/robustness fixes before declaring polished release |
| P3 | F11 controller disposal; stale secure-storage/phase comments and ownership coupling | Follow-up hygiene; not proof of wrong charges by themselves |

Missing guarantees/verification: B01/B04 are P0 release blockers; B02/B03/B05/B07/B08/B09 require the scoped decisions/contracts above; B06 supports manual temporary correction only if explicitly accepted. V01 — no live staging/device/signed-release verification — remains a P1 release-readiness gap, not a confirmed backend defect. The known counter-test failure remains visible and separately owned; no full-suite green claim is made.

## Q. Required fixes before production

With separate approval, address the P0 defects first: restore validated TLS, replace unverified payment success with an agreed trusted mechanism or disable the unsafe path, bind non-idempotent request transport to the authorized session, and guard legacy duplicate placement. Fix marker/cleanup/logout/product-queue session semantics and establish server idempotency/reconciliation. Resolve catalog/default checkout coherence and response-authority mismatches. Harden secret logging/storage and complete the backend acceptance contracts and multi-page browsing.

Do not remediate these by adding a blanket network retry, guessing callbacks/page numbering, silently deleting bundles, recalculating discounts, or clearing uncertain orders to unlock another POST.

## R. Recommended implementation order

1. Approved security/financial containment: F01/F02/F03/F10; keep preview/release restrictions intact.
2. Backend B01/B04/B05 agreements, coordinated with F04/F05/F06 recovery/session fixes and fault-injection acceptance tests.
3. Decide approved catalog/legacy migration behavior (F07/F13/B07), then implement only that scope.
4. Resolve payment/pickup/quote guarantee contracts; maintain blocks until verified implementations pass staging.
5. Confirm B09 and enable complete paged discovery; resolve remaining bundle correction UX.
6. Correct null parsing/badges/currency/controller issues; improve physical-device/accessibility/performance coverage.
7. Review all accumulated changes, establish a versioned release candidate and complete staging/device/signed-release acceptance before rollout approval.

This is a recommended sequence, not authorization or work already performed.

## S. Production rollout prerequisites

- Explicit product/security/backend approval of supported purchasing/payment/delivery scope and every accepted limitation.
- No unresolved P0; documented treatment of release-blocking P1 items and backend guarantees.
- Approved staging environment/test accounts; no production credential logging or permissive TLS.
- Durable reconciliation/idempotency, session-bound requests and transactional/recoverable local cleanup.
- Matching quote/order contract and coherent catalog/cart/checkout amounts, without client promotion math.
- Full baseline and acceptance tests, known unrelated failure explicitly resolved or formally waived; no hidden/skipped financial tests.
- Physical Android/iOS and signed release checks; backend observability/correlation, rollback/kill strategy and staged rollout plan.
- Separate explicit production activation approval. A code-level feature flag or a passing asset build is not that approval.

## T. Final Go/No-Go recommendation

**NO-GO for production activation.** The implementation is suitable for continued mocked/internal review, not a certified financial release. The new flow's positive-card and pickup blocks and the default/release gate remain intact; do not bypass them. Existing-source TLS, legacy payment and duplicate-dispatch risks require attention independently of Promotions activation.

Only this audit report and non-production characterization/temporary rendering artifacts were created. Application code, existing tests, storage schema, payment behavior, production configuration and preview implementation were not modified. No APIs were implemented, live endpoints probed, orders created, payments initiated or deployment performed. Stop after Phase 9 pending explicit approval for remediation or activation.
