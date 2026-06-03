# Cart Module - Feature Specification

## 1. Feature Overview

### Main Functionality
The Cart module handles shopping cart operations including adding/removing products, updating quantities, calculating prices, and applying discount coupons.

### User Flows

#### Happy Path Flows
1. **Add Item to Cart**: Browse products -> Click add to cart -> Item appears in basket
2. **Update Quantity**: View cart -> Increase/decrease quantity -> Total recalculates
3. **Remove Item**: View cart -> Click remove -> Item removed, total recalculates
4. **Apply Coupon**: View cart -> Enter coupon code -> Discount applied to total

#### Edge Cases
- Adding item with quantity exceeding stock returns error
- Adding item exceeding per-user limit returns error
- Applying invalid coupon returns 404
- Empty cart shows "Your basket is empty" message
- Basket total calculation handles decimal precision

### Backend API Endpoints Used
| Endpoint | Method | Description |
|----------|--------|-------------|
| `/rest/basket/:id` | GET | Retrieves basket with products |
| `/api/BasketItems` | POST | Adds item to basket |
| `/api/BasketItems/:id` | PUT | Updates basket item quantity |
| `/api/BasketItems/:id` | DELETE | Removes item from basket |
| `/rest/basket/:id/coupon/:coupon` | PUT | Applies coupon to basket |

### Frontend Components
- `BasketComponent` - `/basket` route
- `PurchaseBasketComponent` - Shared component for basket display

---

## 2. API Endpoints

### 2.1 Get Basket
**Endpoint**: `/rest/basket/:id`
**Method**: GET
**Authentication**: Bearer Token (required)

#### Response Schema (Success - 200)
```json
{
  "data": {
    "id": "number",
    "UserId": "number",
    "coupon": "string | null",
    "Products": [
      {
        "id": "number",
        "name": "string",
        "price": "number",
        "image": "string",
        "BasketItem": {
          "id": "number",
          "BasketId": "number",
          "ProductId": "number",
          "quantity": "number"
        }
      }
    ]
  }
}
```

#### Response Schema (Empty Basket - 200)
```json
{
  "data": {}
}
```

---

### 2.2 Add Basket Item
**Endpoint**: `/api/BasketItems`
**Method**: POST
**Authentication**: Bearer Token (required)

#### Request Payload
```json
{
  "ProductId": "number (required)",
  "BasketId": "number (optional, defaults to user's basket)",
  "quantity": "number (required, >= 1)"
}
```

#### Response Schema (Success - 200)
```json
{
  "status": "success",
  "data": {
    "id": "number",
    "BasketId": "number",
    "ProductId": "number",
    "quantity": "number"
  }
}
```

#### Response Schema (Insufficient Stock - 400)
```json
{
  "error": "We are out of stock! Sorry for the inconvenience."
}
```

#### Response Schema (Limit Per User Exceeded - 400)
```json
{
  "error": "You can order only up to {{quantity}} items of this product."
}
```

---

### 2.3 Update Basket Item
**Endpoint**: `/api/BasketItems/:id`
**Method**: PUT
**Authentication**: Bearer Token (required)

#### Request Payload
```json
{
  "quantity": "number (required)"
}
```

#### Response Schema (Success - 200)
```json
{
  "data": {
    "id": "number",
    "BasketId": "number",
    "ProductId": "number",
    "quantity": "number"
  }
}
```

#### Response Schema (BasketId Update Blocked - 400)
```json
{
  "message": "null: `BasketId` cannot be updated due `noUpdate` constraint",
  "errors": [
    {
      "field": "BasketId",
      "message": "`BasketId` cannot be updated due `noUpdate` constraint"
    }
  ]
}
```

#### Response Schema (ProductId Update Blocked - 400)
```json
{
  "message": "null: `ProductId` cannot be updated due `noUpdate` constraint",
  "errors": [
    {
      "field": "ProductId",
      "message": "`ProductId` cannot be updated due `noUpdate` constraint"
    }
  ]
}
```

---

### 2.4 Delete Basket Item
**Endpoint**: `/api/BasketItems/:id`
**Method**: DELETE
**Authentication**: Bearer Token (required)

#### Response Schema (Success - 200)
```json
{
  "data": "number (deleted item ID)"
}
```

---

### 2.5 Apply Coupon
**Endpoint**: `/rest/basket/:id/coupon/:coupon`
**Method**: PUT
**Authentication**: Bearer Token (required)

#### Response Schema (Valid Coupon - 200)
```json
{
  "discount": "number (percentage)"
}
```

#### Response Schema (Invalid Coupon - 404)
```
"Invalid coupon."
```

---

## 3. UI Elements

### 3.1 Basket Page (`/basket`)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| Basket Table | `mat-table` | CSS |
| Product Image | `img[alt*="product"]` | CSS |
| Product Name | `.cell-initial-font` | CSS |
| Quantity Minus Button | `button i.fas.fa-minus-square` | CSS |
| Quantity Plus Button | `button i.fas.fa-plus-square` | CSS |
| Remove Button | `button i.far.fa-trash-alt` | CSS |
| Total Price | `#price` | CSS |
| Checkout Button | `#checkoutButton` | CSS |
| Empty Basket Message | (no element, checks data) | - |

#### User Interaction Flows
1. **View Cart Flow**
   - Navigate to `/basket`
   - View all items in table
   - Verify total price displayed

2. **Increase Quantity Flow**
   - Navigate to `/basket`
   - Click plus button on item
   - Verify quantity increases
   - Verify total price updates

3. **Decrease Quantity Flow**
   - Navigate to `/basket`
   - Click minus button on item
   - Verify quantity decreases
   - Verify total price updates

4. **Remove Item Flow**
   - Navigate to `/basket`
   - Click remove (trash) button
   - Verify item removed
   - Verify total updates

5. **Checkout Flow**
   - Navigate to `/basket`
   - Click checkout button
   - Verify redirect to checkout flow

#### Expected States After Actions
| Action | Expected State |
|--------|----------------|
| Add item to cart | Item appears in table |
| Increase quantity | Quantity increments, total updates |
| Decrease quantity to 0 | Item removed |
| Remove item | Item removed, total updates |
| Empty cart | No items in table |
| Click checkout | Redirect to address selection |

---

### 3.2 Purchase Basket Component (Shared)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| Basket Table | `mat-table` | CSS |
| Product Image | `img[alt]` | CSS |
| Product Name Cell | `mat-cell` (2nd column) | CSS |
| Quantity Display | `span.cell-initial-font` | CSS |
| Item Price | `mat-cell` (price column) | CSS |
| Total Price | `mat-footer-cell` | CSS |

#### Expected States
| State | Display |
|-------|---------|
| Items in basket | Table with products, quantities, prices |
| Empty basket | Empty table or "empty" message |
| With discount | Discount line item in total |
| Loading | Loading spinner |

---

## 4. Product Limits

### Per-User Restrictions
- Some products have `limitPerUser` restrictions (e.g., Product 1 limited to 5 per user)
- Stock quantity is checked before adding/updating basket items
- Deluxe users may have different limits

## 5. Coupon System

### Coupon Behavior
- Valid coupons are generated with `security.generateCoupon(discount)`
- Expired coupons have past validOn dates
- Forged coupons with high discounts (>=80%) trigger challenge solutions
- Campaign coupons have specific validOn dates (WMNSDY, ORANGE series)

## 6. Price Calculation

### Formula
```
Total = Sum(item_price * quantity) + delivery_price - discount
Item price based on user type (deluxe vs regular)
Discount applied as percentage from coupon
Bonus points = Sum(item_price / 10 * quantity)
```
