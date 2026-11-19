# Phase 8 — Promotions & Bundles UI integration

## A. Summary

Implemented all four discovery screens behind the existing internal preview:

1. AllOffersScreen.
2. PromotionDetailsScreen.
3. AllBundlesScreen.
4. BundleDetailsScreen.

Added screen-scoped state, promotion filters, metadata-aware product roles, bundle selection controls, Home entry points, product badge navigation and promotion hint navigation. Existing Phase 3 repositories/models and Phase 5 cart operations are reused. No pricing, Quote, checkout, order or payment business logic was changed.

**Pagination limitation:** initial requests omit page and use the backend default. Additional-page loading in the shipped preview is blocked until request indexing is confirmed. Pagination mechanics, duplicate suppression, retry/loading states and both confirmed zero/one-based request mappings are implemented and tested; no unverified mapping was enabled.

## B. Created files

Paths below are relative to the repository root.

| File | Responsibility |
| --- | --- |
| `lib/features/promotions/presentation/pages/all_offers_screen.dart` | Offers list, supported type filters and details actions |
| `lib/features/promotions/presentation/pages/promotion_details_screen.dart` | Current offer details, conditions, products and Offers/back navigation |
| `lib/features/promotions/presentation/pages/all_bundles_screen.dart` | Bundle cards with backend amounts, components and availability |
| `lib/features/promotions/presentation/pages/bundle_details_screen.dart` | Current bundle details, components and existing cart controls |
| `lib/features/promotions/presentation/cubit/discovery_list_cubit.dart` | Shared BaseState pagination behavior and scoped OffersCubit, BundlesCubit, PromotionProductsCubit |
| `lib/features/promotions/presentation/cubit/discovery_details_cubit.dart` | Scoped PromotionDetailsCubit/BundleDetailsCubit, deduplication and stale-response protection |
| `lib/features/promotions/presentation/promotion_navigation.dart` | Preview route guard and typed badge/hint destination resolution |
| `lib/features/promotions/presentation/widgets/discovery_widgets.dart` | Shared images, cards, backend bundle prices, list/footer, empty/error/retry states and screen gate |
| `lib/features/promotions/presentation/widgets/promotion_conditions.dart` | Read-only backend quantities, amounts, limits, booleans and localized dates |
| `lib/features/promotions/presentation/widgets/promotion_products_section.dart` | Role selection and existing ProductsGridList/product card integration |
| `lib/features/promotions/presentation/widgets/bundle_purchase_controls.dart` | Existing cart quantity/add/remove operations with local busy feedback and known availability checks |
| `lib/features/promotions/presentation/widgets/home_offers_entries.dart` | Lightweight Offers/Bundles navigation; no API calls |
| `test/features/promotions/discovery_cubit_test.dart` | 24 state, filters, roles, pagination and details tests |
| `test/features/promotions/discovery_ui_test.dart` | 5 default-disabled and 19 preview-enabled UI/navigation scenarios; optional visual QA capture |
| `PHASE8_REPORT.md` | Implementation and validation report |

## C. Modified files

- `lib/config/router/app_router.dart`: four additional guarded routes. Existing main tabs and routes retain their structure.
- `lib/config/router/app_router.gr.dart`: regenerated AutoRoute output.
- `lib/config/dependencies/injectable_dependencies.config.dart`: regenerated five screen-scoped Cubit factory registrations using the existing repository registration.
- `lib/features/main/presentation/widget/home/home_body.dart`: one small gated Home entry section; existing banners, categories, product sections and bottom navigation remain unchanged.
- `lib/features/product/presentation/widgets/common/product_catalog_price.dart`: ProductPromotionLabels now resolve ID plus type and handle independent badge taps in preview. ProductCatalogPrice calculations/presentation are unchanged.
- `lib/features/orders/presentation/widgets/cart/quote/promotion_hints.dart`: supported hint navigation only; displayed backend values and cart behavior remain unchanged.
- `lib/l10n/intl_ar.arb`, `lib/l10n/intl_en.arb`: static discovery, condition, role, availability and selection text.
- `lib/generated/l10n.dart`, `lib/generated/intl/messages_ar.dart`, `lib/generated/intl/messages_en.dart`: regenerated localization outputs.

No API/data-layer duplication, dependency changes, new product models/cards, new main tabs, global screen state or financial refactoring were introduced. Earlier uncommitted phase changes were preserved.

## D. Screen behavior

**Offers:** default listing plus precisely the four documented filters: buy_x_get_y, buy_x_get_y_discount, spend_x_get_y and direct_discount. Cards show backend image/title/description/rule and a human-readable type label. Loading skeletons, empty/error/retry, pull refresh and pagination footer states are present.

**Promotion details:** fetches the current resource, displays backend descriptive fields and nullable conditions, quantities, reward discount, spend threshold, discount amounts/percentages, exclusivity/coupon flags, limits and dates. These are informational values, not locally evaluated eligibility or customer allowances. Null/404 resources get a localized unavailable message rather than raw model exceptions. Offers navigation reuses an existing Offers stack entry when present.

**Bundles:** cards show image/title/description, a short component summary, original/backend price, backend savings and availability. Amounts are never derived from other fields. Missing images use themed placeholders.

**Bundle details:** fetches current bundle data, shows each component's own image/title/quantity/unit_price, and uses backend bundle price/original_total/savings/availability. Components remain partial component models; they are not fabricated ProductModels or individual cart items.

## E. Reused UI

Reused CustomAppBar/BackArrowWidget, AppText, AppImage, CustomButton, ProductShimmer, ProductsGridList and ProductItemWidget, ProductCatalogPrice/ProductPromotionLabels, existing WishlistCubit behavior, existing theme/color schemes, Flutter Intl and AutoRoute. Existing product card Add to Cart, Wishlist and Product Details actions were retained.

Screens use rounded cards, directional alignment, wrapping layouts, lazy SliverList/SliverGrid content and existing colors/typography. Light/dark and Arabic/English rendering were checked at 360px. Rendered Offers and Arabic dark Bundle Details previews were visually reviewed with the app's theme/font/icons. No additional UI packages or image assets were needed.

## F. Existing API integration

The new Cubits call only the existing PromotionsRepositoryImpl methods:

- GET /promotions.
- GET /promotions/{id}.
- GET /promotions/{id}/products, with optional documented role.
- GET /bundles.
- GET /bundles/{id}.

Existing Dio, API key, language normalization and Failure handling are reused. Errors remain local to discovery UI. No real orders or payment operations were performed.

Product role selection follows metadata:

- Direct discount: discount products.
- Buy/get types: buy products; separate get section when get_same_as_buy=false. Missing metadata does not invent a reward section.
- get_same_as_buy=true: a get hint resolves to the same buy-product section.
- Spend/get: default unfiltered endpoint for offer products; a distinct reward role is shown only when metadata or a backend get hint supports it. No unsupported buy-role assumption is made for spend eligibility.
- Unknown future promotion types safely use unfiltered offer products.

Only the selected role is fetched. Same-role/filter selection and widget rebuilds do not create additional requests. Refresh/filter/role revisions prevent older responses from replacing current data. Screen Cubits are closed with their owners.

## G. Pagination

Phase 3 PaginationParams and PaginatedResponse are used directly, with perPage=20 and omitted initial page. Response pageNumber/totalPages/totalDataCount are retained.

The documentation/fixtures establish zero-based response metadata but do not establish whether requests use page=0 or page=1 for the first page. Existing product APIs using 1 do not prove the new endpoints share that contract. No live credential-dependent probing or speculative follow-up requests were made.

Additional-page requests are therefore blocked by default and the preview shows a localized notice. No infinite auto-loading or repeated first-page requests occur.

The Cubit supports `loadMore(confirmedRequestBase: 0 or 1)` only after that mapping is confirmed. It retains a confirmed mapping for later footer actions; this is not a new environment flag. Tests cover both mappings, request spacing by current response page, in-flight duplicate suppression, overlapping IDs, refusing repeated/skipped response pages, page failure/retry, and refresh invalidation of in-flight pages. Backend confirmation and wiring that confirmed mapping are required before full multi-page browsing is enabled.

## H. Navigation

Added actual guarded AutoRoute screens: AllOffersRoute, PromotionDetailsRoute, AllBundlesRoute and BundleDetailsRoute. Full project build_runner regeneration succeeded; generated files were not edited manually.

Route guards and screen gates both use the existing Environment.quotePreviewEnabled. Direct route access cannot bypass the preview restriction. Home adds two small entry cards without fetching offers/bundles until tapped. MainLayout and bottom tabs were not restructured.

ProductPromotionLabels resolves both ID and type: the four promotion types open PromotionDetailsRoute; bundle opens BundleDetailsRoute. Unknown/invalid summaries remain informational. Gesture tests include the existing ProductItemWidget and verify that badge navigation does not invoke product navigation, Wishlist or Cart actions. Outside preview, label behavior remains informational.

## I. Bundle cart selection

BundlePurchaseControls uses the existing CartCubit:

- addBundle for initial addition and increase, refreshing the selection with the current detail snapshot.
- setBundleQuantity(isIncrease:false) for decrease/removal at zero.
- Existing BundleCartItem.allowsQuantity for known stock/per-order selection bounds; no customer usage allowance or final-price calculation is added.

The selector displays the quantity currently in the cart. Add adds one bundle, including when already selected. Busy state prevents repeated taps while a selection update is pending; failures/successes show localized feedback. available_units=0 disables addition/increase.

Bundles persist using promotionId through the existing store. Cart badge state updates through the existing CartCubit. Components are never added separately. Existing guest bundle-selection policy is preserved; no new authentication rules were added. Quote remains the final pricing/availability authority.

## J. Promotion hints

- add_buy_items: promotion details with buy role.
- add_get_items: promotion details with get role, reconciled with same-as-buy metadata.
- spend_more: promotion details/default backend offer products without inventing eligible-product filters.
- limit_reached and unknown hint types: informational, no navigation/cart mutation.

Backend promotion title/count/amount remain unchanged. No rewards are auto-added, no missing spend amount is calculated, and no pricing/eligibility logic is recreated.

## K. Preview/release safety

The existing BOND_QUOTE_PREVIEW implementation is unchanged: default false and guarded by !kReleaseMode. Added screens, Home entries, label/hint navigation and bundle controls respect it. No second production feature-flag system was introduced. The optional screenshot flag exists only in the test harness.

CartCubit, cart persistence, QuoteCubit, pricing, checkout request/guards, payment implementation and positive-card/pickup restrictions were not changed in Phase 8. Existing production discovery labels and Home layout remain unchanged outside the hidden entry section. No production activation occurred.

## L. Tests

- Full default `flutter test`: **284 passed, 1 failed**.
- Baseline before Phase 8: 255 passed, 1 failed.
- New default coverage: **24 Cubit tests + 5 gate/UI tests**, all passed.
- Preview-enabled `flutter test test/features/promotions/discovery_ui_test.dart --dart-define=BOND_QUOTE_PREVIEW=true`: **19 passed**.
- Visual QA run with app theme/font/icons also passed before the additional card gesture case; the final enabled run includes that case. Captures are temporary QA artifacts, not production assets.
- The sole full-suite failure remains the pre-existing `test/widget_test.dart` counter smoke test, with missing GlobalCubit setup and obsolete counter expectations. It was not changed.

Coverage includes loading/filter/retry/empty/error states, expired/null details, product roles/same-as-buy, backend bundle amounts/components, pagination mapping/blocking/deduplication/races, guest selection/persistence, known availability, cart badge counts, label type/ID resolution, independent card gestures, hints, Home lazy navigation, preview disabled/enabled, Arabic/English, light/dark, long text and missing images.

All data/ordering dependencies were mocked. No production orders or live payments were created. Actual device/release builds were not run; release exclusion was checked through the unchanged !kReleaseMode gate, default-disabled tests and preview-enabled compile-flag tests.

## M. Analyzer/generation

- `flutter analyze`: **0 errors, 36 warnings, 80 informational diagnostics — 116 total**, unchanged from Phase 7.
- `git diff --check`: clean.
- `dart run build_runner build`: succeeded, regenerating routes and Injectable factories. Existing SDK/analyzer-version warning remains; dependencies were not upgraded.
- `dart pub global run intl_utils:generate`: succeeded using the existing installed generator.

## N. Remaining limitations

1. Confirm request page indexing for promotions, bundles and promotion products. Additional-page UI loading is intentionally blocked until the mapping is confirmed.
2. Existing Phase 7 blockers remain: trusted payment verification, positive-total card completion, pickup contract and uncertain-order reconciliation/idempotency. Discovery does not enable or bypass them.
3. No live backend/device/release or payment smoke test was performed.
4. Backend labels/rules remain in the response language; pull refresh obtains fresh content. No automatic eligibility calculation or time-based offer invalidation is performed in Flutter.

## O. Phase 9 readiness

All four screens, existing API reuse, metadata-driven products, safe bundle selection and guarded navigation are implemented for internal review. Full multi-page browsing awaits the backend clarification above. Financial blockers and production activation still require separate work/approval. Phase 9 has not started.

Confirmed: all four screens implemented; existing APIs reused; bundle components never added individually; Cart and Quote business logic unchanged; existing production navigation/checkout retained; positive-card/pickup restrictions preserved; preview remains disabled in release builds. Stop after Phase 8 pending explicit approval.
