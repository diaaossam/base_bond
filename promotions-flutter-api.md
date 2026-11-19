# Promotions API for Flutter

## Headers

```http
Accept: application/json
X-API-KEY: {api_key}
Authorization: Bearer {token}
Accept-Language: ar | en
```

`Authorization` is required only on `/orders` endpoints. `Accept-Language` must be exactly `ar` or `en`. The default is `ar`.

---

## Which screen calls what

| Screen | Call |
|---|---|
| Offers | `GET /promotions`, then `GET /promotions/{id}/products` |
| Bundles | `GET /bundles`, then `GET /bundles/{id}` |
| Product list and details | `GET /products` and `GET /products/{id}` already include `promotions` and `promo_price` |
| Cart | `POST /orders/quote` whenever the cart, coupon or address changes |
| Checkout | `POST /orders` with `expected_items_total` |
| Order details | `GET /orders/{id}` |

---

## Rules for the app

1. Never calculate a discount in the app. Show the numbers from the quote.
2. Debounce the quote, about 500 ms after the last cart change. It allows 60 calls a minute.
3. The quote needs login, so guests see `promotions` and `promo_price` on products until they sign in.
4. Keep bundles and loose products as separate cart rows. Send them in `bundles[]` and `items[]`. A cart with only bundles sends no `items`.
5. Free items are never added for the customer. Show the `hints` so they can add them.
6. Send `items_total` from the last quote as `expected_items_total`. On `pricing_changed`, call the quote again and show the new total.
7. Show `coupon.message` from the quote when `coupon.valid` is `false`. Don't use `POST /coupons/validate` for the cart: it doesn't know about offers.
8. If the order response has no `checkout_url`, don't open Paymob. A total of 0 is stored as `cash`, even when the customer chose card or wallet.
9. Read amounts as `num`, then convert. JSON sends `240` for a whole amount, so `json['total'] as double` crashes:

```dart
final total = (json['total'] as num).toDouble();
```

---

## Hints

Build the message from `type`, `count` and `amount`. `promotion_title` is already in the requested language.

| `type` | English | Arabic |
|---|---|---|
| `add_buy_items` | Add `count` more to get the offer | أضف `count` للحصول على العرض |
| `add_get_items` | Add `count` to get your reward | أضف `count` للحصول على هديتك |
| `spend_more` | Spend `amount` EGP more to get the offer | أنفق `amount` جنيه إضافية للحصول على العرض |
| `limit_reached` | You reached the limit for this offer | لقد وصلت إلى الحد الأقصى لهذا العرض |

---

## Error codes

Check `errors.code` on a `400` response.

| `errors.code` | What to do |
|---|---|
| `pricing_changed` | Call the quote again and show the new total |
| `bundle_unavailable` | Show `message` and remove the bundle from the cart |
| `bundle_not_combinable` | Show `message` and keep one bundle |
| `coupon_not_combinable` | Show `message` and remove the coupon |

A `400` without `errors.code`, such as low stock, only needs `message` shown.

---

## GET `{{base_url}}/api/v1/promotions`

Query: `page`, `perPage` (max 100), `type` (`buy_x_get_y`, `buy_x_get_y_discount`, `spend_x_get_y`, `direct_discount`). `pageNumber` starts at 0.

### Request

```http
GET /api/v1/promotions?perPage=1&type=buy_x_get_y
```

### Response `200`

```json
{
  "ok": true,
  "code": 200,
  "message": "OK",
  "direct": null,
  "pageNumber": 0,
  "totalPages": 1,
  "totalDataCount": 1,
  "timestamp": "2026-10-30T20:04:46.478284Z",
  "correlation_id": "077a61d8-bf49-4055-b0c0-e3ba8cdc8fcf",
  "api_version": "1.0",
  "data": [
    {
      "id": 1,
      "type": "buy_x_get_y",
      "title": "Demo Buy 2 Get 1",
      "description": null,
      "rule": "Buy 2 Get 1 Free",
      "image": "",
      "buy_quantity": 2,
      "get_quantity": 1,
      "get_discount_percentage": 100,
      "get_same_as_buy": true,
      "spend_threshold": null,
      "discount_amount": null,
      "discount_percentage": null,
      "applies_to_all": false,
      "max_applications_per_order": null,
      "per_customer_limit": null,
      "is_exclusive": false,
      "combinable_with_coupons": true,
      "starts_at": "2026-10-29T20:01:55.000000Z",
      "ends_at": "2027-10-30T20:01:55.000000Z"
    }
  ]
}
```

---

## GET `{{base_url}}/api/v1/promotions/{id}`

### Request

```http
GET /api/v1/promotions/1
```

### Response `200`

```json
{
  "ok": true,
  "code": 200,
  "message": null,
  "timestamp": "2026-10-30T20:04:46.489334Z",
  "correlation_id": "4f173682-f6bf-4d2a-9d11-1194b8747389",
  "direct": null,
  "api_version": "1.0",
  "meta": null,
  "data": {
    "id": 1,
    "type": "buy_x_get_y",
    "title": "Demo Buy 2 Get 1",
    "description": null,
    "rule": "Buy 2 Get 1 Free",
    "image": "",
    "buy_quantity": 2,
    "get_quantity": 1,
    "get_discount_percentage": 100,
    "get_same_as_buy": true,
    "spend_threshold": null,
    "discount_amount": null,
    "discount_percentage": null,
    "applies_to_all": false,
    "max_applications_per_order": null,
    "per_customer_limit": null,
    "is_exclusive": false,
    "combinable_with_coupons": true,
    "starts_at": "2026-10-29T20:01:55.000000Z",
    "ends_at": "2027-10-30T20:01:55.000000Z"
  }
}
```

### Response `404` (inactive, expired or deleted)

```json
{
  "ok": false,
  "code": 404,
  "message": "No query results for model [App\\Models\\Promotion] 999999",
  "direct": null,
  "timestamp": "2026-10-30T20:04:46.499564Z",
  "correlation_id": "aa74244b-6dd4-445d-adca-ad1e8de75174",
  "errors": null,
  "api_version": "1.0",
  "meta": null,
  "data": null
}
```

---

## GET `{{base_url}}/api/v1/promotions/{id}/products`

Query: `role` (`buy`, `get`, `discount`), `page`, `perPage` (max 100). Without `role`, all listed products are returned.

### Request

```http
GET /api/v1/promotions/4/products?role=discount&perPage=1
```

### Response `200`

```json
{
  "ok": true,
  "code": 200,
  "message": "OK",
  "direct": null,
  "pageNumber": 0,
  "totalPages": 2,
  "totalDataCount": 2,
  "timestamp": "2026-10-30T20:04:46.512422Z",
  "correlation_id": "7855c828-31cc-4682-9767-6627c3f1f7b6",
  "api_version": "1.0",
  "data": [
    {
      "id": 4,
      "sku": "DEMO-SYR",
      "international_number": null,
      "title": "Demo Product SYR",
      "description": null,
      "category": null,
      "sub_category": null,
      "brand": null,
      "active_substance": null,
      "division_category": null,
      "discount_percentage": null,
      "sale_price": 100,
      "promo_price": 75,
      "promotions": [
        {
          "id": 4,
          "type": "direct_discount",
          "label": "20% off"
        },
        {
          "id": 11,
          "type": "bundle",
          "label": "Bundle"
        }
      ],
      "weight_kg": null,
      "dimensions": null,
      "is_featured": false,
      "is_new_arrival": false,
      "is_best_seller": false,
      "total_views": 0,
      "average_rating": 0,
      "total_reviews": 0,
      "current_stock": 100000,
      "feature_image": "",
      "images": [],
      "status": "active",
      "is_added_to_wishlist": false
    }
  ]
}
```

---

## GET `{{base_url}}/api/v1/bundles`

Query: `page`, `perPage` (max 100). Disable the buy button when `available_units` is 0.

### Request

```http
GET /api/v1/bundles?perPage=1
```

### Response `200`

```json
{
  "ok": true,
  "code": 200,
  "message": "OK",
  "direct": null,
  "pageNumber": 0,
  "totalPages": 5,
  "totalDataCount": 5,
  "timestamp": "2026-10-30T20:04:46.524928Z",
  "correlation_id": "83e08042-322c-4188-9ef8-3d00d20aad1f",
  "api_version": "1.0",
  "data": [
    {
      "id": 12,
      "title": "Demo Exclusive Bundle",
      "description": null,
      "image": "",
      "original_total": 300,
      "price": 250,
      "savings_amount": 50,
      "savings_percentage": 16.67,
      "available_units": 100000,
      "components": [
        {
          "product_id": 8,
          "sku": "DEMO-PAN",
          "title": "Demo Product PAN",
          "image": "",
          "quantity": 1,
          "unit_price": 300
        }
      ],
      "max_applications_per_order": null,
      "per_customer_limit": null,
      "is_exclusive": true,
      "combinable_with_coupons": false,
      "starts_at": "2026-10-29T20:01:55.000000Z",
      "ends_at": "2027-10-30T20:01:55.000000Z"
    }
  ]
}
```

---

## GET `{{base_url}}/api/v1/bundles/{id}`

### Request

```http
GET /api/v1/bundles/8
```

### Response `200`

```json
{
  "ok": true,
  "code": 200,
  "message": null,
  "timestamp": "2026-10-30T20:04:46.539130Z",
  "correlation_id": "202ddd96-4f91-4bef-8a22-c4e6d452900f",
  "direct": null,
  "api_version": "1.0",
  "meta": null,
  "data": {
    "id": 8,
    "title": "Demo Fixed Bundle",
    "description": null,
    "image": "",
    "original_total": 280,
    "price": 220,
    "savings_amount": 60,
    "savings_percentage": 21.43,
    "available_units": 50000,
    "components": [
      {
        "product_id": 1,
        "sku": "DEMO-VIT",
        "title": "Demo Product VIT",
        "image": "",
        "quantity": 1,
        "unit_price": 120
      },
      {
        "product_id": 2,
        "sku": "DEMO-ZINC",
        "title": "Demo Product ZINC",
        "image": "",
        "quantity": 2,
        "unit_price": 80
      }
    ],
    "max_applications_per_order": null,
    "per_customer_limit": null,
    "is_exclusive": false,
    "combinable_with_coupons": true,
    "starts_at": "2026-10-29T20:01:55.000000Z",
    "ends_at": "2027-10-30T20:01:55.000000Z"
  }
}
```

---

## GET `{{base_url}}/api/v1/products/{id}`

Show `promo_price` as the offer price and `sale_price` crossed out. `promo_price` is `null` when there's no direct discount, or the discount has a per-customer limit. The final price always comes from the quote. `GET /products` and `GET /wishlist` return the same fields.

### Request

```http
GET /api/v1/products/4
```

### Response `200`

```json
{
  "ok": true,
  "code": 200,
  "message": null,
  "timestamp": "2026-10-30T20:04:46.554253Z",
  "correlation_id": "99f1ffcb-4cd1-4782-b028-8edebe35d636",
  "direct": null,
  "api_version": "1.0",
  "meta": null,
  "data": {
    "id": 4,
    "sku": "DEMO-SYR",
    "international_number": null,
    "title": "Demo Product SYR",
    "description": null,
    "category": null,
    "sub_category": null,
    "brand": null,
    "active_substance": null,
    "division_category": null,
    "discount_percentage": null,
    "sale_price": 100,
    "promo_price": 75,
    "promotions": [
      {
        "id": 4,
        "type": "direct_discount",
        "label": "20% off"
      },
      {
        "id": 11,
        "type": "bundle",
        "label": "Bundle"
      }
    ],
    "weight_kg": null,
    "dimensions": null,
    "is_featured": false,
    "is_new_arrival": false,
    "is_best_seller": false,
    "total_views": 0,
    "average_rating": 0,
    "total_reviews": 0,
    "current_stock": 100000,
    "feature_image": "",
    "images": [],
    "status": "active",
    "is_added_to_wishlist": false
  }
}
```

---

## POST `{{base_url}}/api/v1/orders/quote`

Saves nothing. `items` or `bundles` must have at least one entry. `coupon_code` and `address_id` are optional. Without `address_id`, `shipping_price` is 0.

### Request

```http
POST /api/v1/orders/quote
```

```json
{
  "items": [
    {
      "product_id": 1,
      "quantity": 3
    },
    {
      "product_id": 4,
      "quantity": 1
    }
  ],
  "bundles": [
    {
      "promotion_id": 8,
      "quantity": 1
    }
  ],
  "coupon_code": "DEMO10",
  "address_id": 1
}
```

### Response `200`

```json
{
  "ok": true,
  "code": 200,
  "message": null,
  "timestamp": "2026-10-30T20:04:46.576896Z",
  "correlation_id": "013230e7-ba5c-4acb-a136-c475a06709e7",
  "direct": null,
  "api_version": "1.0",
  "meta": null,
  "data": {
    "lines": [
      {
        "product_id": 1,
        "quantity": 3,
        "unit_price": 120,
        "discount_amount": 120,
        "total_price": 240,
        "bundle_id": null
      },
      {
        "product_id": 4,
        "quantity": 1,
        "unit_price": 100,
        "discount_amount": 25,
        "total_price": 75,
        "bundle_id": null
      },
      {
        "product_id": 1,
        "quantity": 1,
        "unit_price": 120,
        "discount_amount": 25.71,
        "total_price": 94.29,
        "bundle_id": 8
      },
      {
        "product_id": 2,
        "quantity": 2,
        "unit_price": 80,
        "discount_amount": 34.29,
        "total_price": 125.71,
        "bundle_id": 8
      }
    ],
    "promotions": [
      {
        "id": 1,
        "type": "buy_x_get_y",
        "title": "Demo Buy 2 Get 1",
        "applications": 1,
        "discount_amount": 120
      },
      {
        "id": 4,
        "type": "direct_discount",
        "title": "Demo Direct 20%",
        "applications": 1,
        "discount_amount": 25
      },
      {
        "id": 8,
        "type": "bundle",
        "title": "Demo Fixed Bundle",
        "applications": 1,
        "discount_amount": 60
      }
    ],
    "hints": [],
    "coupon": {
      "code": "DEMO10",
      "valid": true,
      "message": "Coupon applied successfully",
      "discount_amount": 10
    },
    "subtotal": 740,
    "promotion_discount_amount": 205,
    "items_total": 535,
    "coupon_discount_amount": 10,
    "shipping_price": 73,
    "total": 598
  }
}
```

### Request

```http
POST /api/v1/orders/quote
```

```json
{
  "items": [
    {
      "product_id": 1,
      "quantity": 2
    }
  ]
}
```

### Response `200` (with a hint)

```json
{
  "ok": true,
  "code": 200,
  "message": null,
  "timestamp": "2026-10-30T20:04:46.597213Z",
  "correlation_id": "bccfafb3-9e03-4a68-9487-7acc1e42bb8a",
  "direct": null,
  "api_version": "1.0",
  "meta": null,
  "data": {
    "lines": [
      {
        "product_id": 1,
        "quantity": 2,
        "unit_price": 120,
        "discount_amount": 0,
        "total_price": 240,
        "bundle_id": null
      }
    ],
    "promotions": [],
    "hints": [
      {
        "promotion_id": 1,
        "promotion_title": "Demo Buy 2 Get 1",
        "type": "add_get_items",
        "count": 1,
        "amount": 0
      }
    ],
    "coupon": null,
    "subtotal": 240,
    "promotion_discount_amount": 0,
    "items_total": 240,
    "coupon_discount_amount": 0,
    "shipping_price": 0,
    "total": 240
  }
}
```

### Request

```http
POST /api/v1/orders/quote
```

```json
{
  "items": [
    {
      "product_id": 7,
      "quantity": 1
    }
  ],
  "coupon_code": "DEMO10"
}
```

### Response `200` (coupon blocked by an offer)

```json
{
  "ok": true,
  "code": 200,
  "message": null,
  "timestamp": "2026-10-30T20:04:46.614532Z",
  "correlation_id": "7c9681ed-dfe7-45ac-bcda-3e531293a0d1",
  "direct": null,
  "api_version": "1.0",
  "meta": null,
  "data": {
    "lines": [
      {
        "product_id": 7,
        "quantity": 1,
        "unit_price": 200,
        "discount_amount": 60,
        "total_price": 140,
        "bundle_id": null
      }
    ],
    "promotions": [
      {
        "id": 7,
        "type": "direct_discount",
        "title": "Demo Exclusive Direct",
        "applications": 1,
        "discount_amount": 60
      }
    ],
    "hints": [],
    "coupon": {
      "code": "DEMO10",
      "valid": false,
      "message": "This coupon cannot be combined with the applied offer",
      "discount_amount": 0
    },
    "subtotal": 200,
    "promotion_discount_amount": 60,
    "items_total": 140,
    "coupon_discount_amount": 0,
    "shipping_price": 0,
    "total": 140
  }
}
```

---

## POST `{{base_url}}/api/v1/orders`

Same body as the quote, plus `payment_method`, `notes` and `expected_items_total`. `address_id` is required here.

`discount_amount` is the promotion and coupon discounts together. On each item, `total_price = unit_price * quantity - discount_amount`. Items with a `bundle` key belong to that bundle.

### Request

```http
POST /api/v1/orders
```

```json
{
  "items": [
    {
      "product_id": 1,
      "quantity": 3
    },
    {
      "product_id": 4,
      "quantity": 1
    }
  ],
  "bundles": [
    {
      "promotion_id": 8,
      "quantity": 1
    }
  ],
  "coupon_code": "DEMO10",
  "address_id": 1,
  "payment_method": "cash",
  "expected_items_total": 535
}
```

### Response `200`

```json
{
  "ok": true,
  "code": 200,
  "message": "Order placed successfully",
  "timestamp": "2026-10-30T20:04:49.029502Z",
  "correlation_id": "44377f61-d9fe-4129-9b47-848473080b5f",
  "direct": null,
  "api_version": "1.0",
  "meta": null,
  "data": {
    "id": 13,
    "order_number": "ORD-WA417G2X",
    "status": "pending",
    "payment_method": "cash",
    "payment_status": "unpaid",
    "paid_at": null,
    "currency": "EGP",
    "checkout_url": null,
    "address": "Demo street, Building 1, Floor 1, Apartment 1, Demo address, ElMontazah, Alexandria",
    "address_data": {
      "id": 1,
      "city": {
        "id": 1,
        "title": "ElMontazah"
      },
      "governorate": {
        "id": 1,
        "title": "Alexandria"
      },
      "address_type": "home",
      "address": "Demo address",
      "street_address": "Demo street",
      "apartment_number": "1",
      "floor_number": "1",
      "building_number": "1",
      "postal_code": null,
      "latitude": null,
      "longitude": null,
      "additional_notes": null
    },
    "coupon_code": "DEMO10",
    "subtotal": 740,
    "discount_amount": 215,
    "coupon_discount_amount": 10,
    "promotion_discount_amount": 205,
    "promotions": [
      {
        "id": 1,
        "type": "buy_x_get_y",
        "title": "Demo Buy 2 Get 1",
        "applications": 1,
        "discount_amount": 120
      },
      {
        "id": 4,
        "type": "direct_discount",
        "title": "Demo Direct 20%",
        "applications": 1,
        "discount_amount": 25
      },
      {
        "id": 8,
        "type": "bundle",
        "title": "Demo Fixed Bundle",
        "applications": 1,
        "discount_amount": 60
      }
    ],
    "shipping_price": 73,
    "total": 598,
    "notes": null,
    "items": [
      {
        "id": 19,
        "product": {
          "id": 1,
          "sku": "DEMO-VIT",
          "title": "Demo Product VIT",
          "image": ""
        },
        "quantity": 3,
        "unit_price": 120,
        "discount_amount": 120,
        "total_price": 240
      },
      {
        "id": 20,
        "product": {
          "id": 4,
          "sku": "DEMO-SYR",
          "title": "Demo Product SYR",
          "image": ""
        },
        "quantity": 1,
        "unit_price": 100,
        "discount_amount": 25,
        "total_price": 75
      },
      {
        "id": 21,
        "product": {
          "id": 1,
          "sku": "DEMO-VIT",
          "title": "Demo Product VIT",
          "image": ""
        },
        "quantity": 1,
        "unit_price": 120,
        "discount_amount": 25.71,
        "total_price": 94.29,
        "bundle": {
          "id": 8,
          "title": "Demo Fixed Bundle"
        }
      },
      {
        "id": 22,
        "product": {
          "id": 2,
          "sku": "DEMO-ZINC",
          "title": "Demo Product ZINC",
          "image": ""
        },
        "quantity": 2,
        "unit_price": 80,
        "discount_amount": 34.29,
        "total_price": 125.71,
        "bundle": {
          "id": 8,
          "title": "Demo Fixed Bundle"
        }
      }
    ],
    "created_at": "2026-10-30 20:04:46",
    "updated_at": "2026-10-30 20:04:46"
  }
}
```

### Request

```http
POST /api/v1/orders
```

```json
{
  "items": [
    {
      "product_id": 1,
      "quantity": 1
    }
  ],
  "address_id": 1,
  "payment_method": "cash",
  "expected_items_total": 1
}
```

### Response `400` (price changed)

```json
{
  "ok": false,
  "code": 400,
  "message": "Prices have changed, please review your order",
  "direct": null,
  "timestamp": "2026-10-30T20:04:49.096436Z",
  "correlation_id": "da383696-80ff-4a1a-90b1-4a4b04a92b11",
  "errors": {
    "code": "pricing_changed"
  },
  "api_version": "1.0",
  "meta": null,
  "data": null
}
```

### Request

```http
POST /api/v1/orders
```

```json
{
  "items": [
    {
      "product_id": 7,
      "quantity": 1
    }
  ],
  "coupon_code": "DEMO10",
  "address_id": 1,
  "payment_method": "cash"
}
```

### Response `400` (coupon blocked by an offer)

```json
{
  "ok": false,
  "code": 400,
  "message": "This coupon cannot be combined with the applied offer",
  "direct": null,
  "timestamp": "2026-10-30T20:04:49.128059Z",
  "correlation_id": "78575a87-873a-4508-b0a5-8ba4b039ed07",
  "errors": {
    "code": "coupon_not_combinable"
  },
  "api_version": "1.0",
  "meta": null,
  "data": null
}
```

### Request

```http
POST /api/v1/orders
```

```json
{
  "bundles": [
    {
      "promotion_id": 11,
      "quantity": 2
    }
  ],
  "address_id": 1,
  "payment_method": "cash"
}
```

### Response `400` (bundle unavailable)

```json
{
  "ok": false,
  "code": 400,
  "message": "This bundle is no longer available",
  "direct": null,
  "timestamp": "2026-10-30T20:04:49.154570Z",
  "correlation_id": "8c5ac081-8af9-4e21-928e-35a917113cc2",
  "errors": {
    "code": "bundle_unavailable"
  },
  "api_version": "1.0",
  "meta": null,
  "data": null
}
```

---

## Other errors

### Response `401` (not logged in)

```json
{
  "ok": false,
  "code": 401,
  "message": "Unauthenticated.",
  "direct": null,
  "timestamp": "2026-10-30T20:04:49.170087Z",
  "correlation_id": "b7657cd0-871c-42c4-913a-6a87898f694c",
  "errors": null,
  "api_version": "1.0",
  "meta": null,
  "data": null
}
```

### Response `422` (validation failed)

```json
{
  "ok": false,
  "code": 422,
  "message": "The items.0.quantity must be at least 1.",
  "direct": null,
  "timestamp": "2026-10-30T20:04:49.188854Z",
  "correlation_id": "8db6ebb7-2c8b-4ff5-b502-391d583df5b1",
  "errors": {
    "items.0.quantity": [
      "The items.0.quantity must be at least 1."
    ]
  },
  "api_version": "1.0",
  "meta": null,
  "data": null
}
```

### Response `429` (too many quotes)

```json
{
  "ok": false,
  "code": 429,
  "message": "Too many requests. Please try again later. Retry after 56 seconds.",
  "direct": null,
  "timestamp": "2026-10-30T20:04:50.353596Z",
  "correlation_id": "b78d4d1b-cdde-4e1b-b3c9-e91611f8bc31",
  "errors": null,
  "api_version": "1.0",
  "meta": {
    "retry_after": 56,
    "rate_limit_exceeded": true
  },
  "data": null
}
```

