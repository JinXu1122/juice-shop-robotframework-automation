w# Checkout Module - Feature Specification

## 1. Feature Overview

### Main Functionality
The Checkout module handles the complete purchase flow including address selection, payment method selection, delivery method selection, order placement, and order confirmation.

### User Flows

#### Happy Path Flows
1. **Standard Checkout**: Cart -> Select Address -> Select Delivery -> Select Payment -> Review -> Place Order -> Confirmation
2. **Wallet Checkout**: Cart -> Select Address -> Select Delivery -> Select Wallet Payment -> Review -> Place Order -> Confirmation
3. **Saved Card Checkout**: Cart -> Select Address -> Select Delivery -> Select Saved Card -> Review -> Place Order -> Confirmation

#### Edge Cases
- Checkout with no saved addresses requires address creation
- Checkout with expired payment method is rejected
- Checkout with insufficient wallet balance fails
- Checkout with empty cart is blocked
- Order with negative total (vulnerability test) succeeds

### Backend API Endpoints Used
| Endpoint | Method | Description |
|----------|--------|-------------|
| `/rest/basket/:id/checkout` | POST | Places order for basket |
| `/api/Addresss` | GET/POST | Retrieves/creates addresses |
| `/api/Addresss/:id` | GET/PUT/DELETE | Manages individual address |
| `/api/Cards` | GET/POST | Retrieves/creates payment cards |
| `/api/Cards/:id` | GET/DELETE | Manages individual card |
| `/api/Deliverys` | GET | Retrieves delivery methods |
| `/api/Deliverys/:id` | GET | Retrieves specific delivery method |
| `/rest/order-history` | GET | Retrieves user's order history |

### Frontend Components
- `AddressSelectComponent` - `/address/select` route
- `AddressCreateComponent` - `/address/create` route
- `DeliveryMethodComponent` - `/delivery-method` route
- `PaymentMethodComponent` - `/payment-method` route
- `OrderSummaryComponent` - `/order-summary` route
- `OrderCompletionComponent` - `/order-completion/:id` route

---

## 2. API Endpoints

### 2.1 Place Order (Checkout)
**Endpoint**: `/rest/basket/:id/checkout`
**Method**: POST
**Authentication**: Bearer Token (required)

#### Request Payload
```json
{
  "couponData": "string (optional, base64 encoded)",
  "orderDetails": {
    "paymentId": "string (card ID or 'wallet')",
    "addressId": "number",
    "deliveryMethodId": "number"
  }
}
```

#### Response Schema (Success - 200)
```json
{
  "orderConfirmation": "string (format: XXXX-16-char-hex)"
}
```

#### Response Schema (Failure - 500)
```
"Error: Basket with id=X does not exist."
```

OR

```
"Error: Insufficient wallet balance."
```

#### Side Effects
- Basket items are deleted after successful order
- Basket coupon is cleared after successful order
- Product quantities are reduced
- Wallet balance is debited (if wallet payment)
- Bonus points are credited to wallet

---

### 2.2 Get Addresses
**Endpoint**: `/api/Addresss`
**Method**: GET
**Authentication**: Bearer Token (required)

#### Response Schema (Success - 200)
```json
{
  "status": "success",
  "data": [
    {
      "id": "number",
      "fullName": "string",
      "mobileNum": "string",
      "zipCode": "string",
      "streetAddress": "string",
      "city": "string",
      "state": "string",
      "country": "string"
    }
  ]
}
```

---

### 2.3 Create Address
**Endpoint**: `/api/Addresss`
**Method**: POST
**Authentication**: Bearer Token (required)

#### Request Payload
```json
{
  "fullName": "string (required)",
  "mobileNum": "string (required, 10-11 digits)",
  "zipCode": "string (required, max 10 chars)",
  "streetAddress": "string (required)",
  "city": "string (required)",
  "state": "string (required)",
  "country": "string (required)"
}
```

#### Response Schema (Success - 201)
```json
{
  "data": {
    "id": "number",
    "fullName": "string",
    ...
  }
}
```

#### Response Schema (Validation Error - 400)
```json
{
  "errors": [
    {
      "field": "string",
      "message": "string"
    }
  ]
}
```

---

### 2.4 Update Address
**Endpoint**: `/api/Addresss/:id`
**Method**: PUT
**Authentication**: Bearer Token (required)

#### Request Payload
```json
{
  "fullName": "string (optional)",
  "mobileNum": "string (optional)",
  "zipCode": "string (optional)",
  "streetAddress": "string (optional)",
  "city": "string (optional)",
  "state": "string (optional)",
  "country": "string (optional)"
}
```

#### Response Schema (Success - 200)
```json
{
  "data": {
    "id": "number",
    "fullName": "string",
    ...
  }
}
```

#### Response Schema (Malicious Activity - 400)
```json
{
  "status": "error",
  "data": "Malicious activity detected."
}
```

---

### 2.5 Delete Address
**Endpoint**: `/api/Addresss/:id`
**Method**: DELETE
**Authentication**: Bearer Token (required)

#### Response Schema (Success - 200)
```json
{
  "status": "success",
  "data": "Address deleted successfully."
}
```

#### Response Schema (Malicious Activity - 400)
```json
{
  "status": "error",
  "data": "Malicious activity detected."
}
```

---

### 2.6 Get Payment Methods
**Endpoint**: `/api/Cards`
**Method**: GET
**Authentication**: Bearer Token (required)

#### Response Schema (Success - 200)
```json
{
  "status": "success",
  "data": [
    {
      "id": "number",
      "UserId": "number",
      "fullName": "string",
      "cardNum": "string (masked, e.g., ************1234)",
      "expMonth": "number",
      "expYear": "number"
    }
  ]
}
```

---

### 2.7 Create Payment Card
**Endpoint**: `/api/Cards`
**Method**: POST
**Authentication**: Bearer Token (required)

#### Request Payload
```json
{
  "fullName": "string (required)",
  "cardNum": "number (required, 13-16 digits)",
  "expMonth": "number (required, 1-12)",
  "expYear": "number (required, >= current year)"
}
```

#### Response Schema (Success - 201)
```json
{
  "data": {
    "id": "number",
    "fullName": "string",
    "cardNum": "number",
    "expMonth": "number",
    "expYear": "number"
  }
}
```

#### Response Schema (Validation Error - 400)
```json
{
  "errors": [
    {
      "field": "string",
      "message": "string"
    }
  ]
}
```

---

### 2.8 Delete Payment Card
**Endpoint**: `/api/Cards/:id`
**Method**: DELETE
**Authentication**: Bearer Token (required)

#### Response Schema (Success - 200)
```json
{
  "status": "success",
  "data": "Card deleted successfully."
}
```

#### Response Schema (Malicious Activity - 400)
```json
{
  "status": "error",
  "data": "Malicious activity detected."
}
```

---

### 2.9 Get Delivery Methods
**Endpoint**: `/api/Deliverys`
**Method**: GET
**Authentication**: None (public)

#### Response Schema (Success - 200)
```json
{
  "status": "success",
  "data": [
    {
      "id": "number",
      "name": "string",
      "price": "number",
      "eta": "number",
      "icon": "string (CSS class)"
    }
  ]
}
```

#### Delivery Methods
| ID | Name | Regular Price | Deluxe Price | ETA |
|----|------|---------------|--------------|-----|
| 1 | One Day Delivery | 0.99 | 0.50 | 1 day |
| 2 | Fast Delivery | 0.50 | 0.00 | 3 days |
| 3 | Standard Delivery | 0.00 | 0.00 | 5 days |

---

### 2.10 Get Order History
**Endpoint**: `/rest/order-history`
**Method**: GET
**Authentication**: Bearer Token (required)

#### Response Schema (Success - 200)
```json
{
  "data": [
    {
      "orderId": "string",
      "totalPrice": "number",
      "delivered": "boolean",
      "products": [
        {
          "quantity": "number",
          "name": "string",
          "price": "number",
          "total": "number",
          "bonus": "number"
        }
      ],
      "bonus": "number",
      "deliveryPrice": "number",
      "eta": "string"
    }
  ]
}
```

---

## 3. UI Elements

### 3.1 Address Select Page (`/address/select`)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| Address Table | `mat-table` | CSS |
| Address Selection Radio | `mat-radio-button` | CSS |
| Add New Address Button | (in expansion panel) | CSS |
| Continue Button | `button.nextButton` | CSS |
| Back Button | `button.btn-return` | CSS |

#### User Interaction Flows
1. **Select Saved Address Flow**
   - Navigate to `/address/select`
   - View saved addresses
   - Select radio button for desired address
   - Click continue button
   - Verify redirect to delivery method

2. **Add New Address Flow**
   - Navigate to `/address/select`
   - Expand "Add New Address" panel
   - Fill address form
   - Submit
   - Verify address appears in list

#### Expected States After Actions
| Action | Expected State |
|--------|----------------|
| Select address + Continue | Redirect to delivery method |
| No address selected + Continue | Continue button disabled |
| Add new address | Address added to list |
| Delete address | Address removed from list |

---

### 3.2 Address Create Page (`/address/create`)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| Full Name Input | `input[formControlName="fullName"]` | CSS |
| Mobile Number Input | `input[formControlName="mobileNum"]` | CSS |
| Zip Code Input | `input[formControlName="zipCode"]` | CSS |
| Street Address Input | `input[formControlName="streetAddress"]` | CSS |
| City Input | `input[formControlName="city"]` | CSS |
| State Input | `input[formControlName="state"]` | CSS |
| Country Input | `input[formControlName="country"]` | CSS |
| Submit Button | `button[type="submit"]` | CSS |

#### Validation Rules
| Field | Validation |
|-------|------------|
| fullName | Required, non-empty |
| mobileNum | Required, 10-11 digits |
| zipCode | Required, max 10 chars |
| streetAddress | Required |
| city | Required |
| state | Required |
| country | Required |

---

### 3.3 Delivery Method Page (`/delivery-method`)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| Delivery Table | `mat-table` | CSS |
| Delivery Selection Radio | `mat-radio-button` | CSS |
| Method Name | `mat-cell` (name column) | CSS |
| Method Price | `mat-cell` (price column) | CSS |
| Method ETA | `mat-cell` (ETA column) | CSS |
| Continue Button | `button.nextButton` | CSS |
| Back Button | `button.btn-return` | CSS |

#### User Interaction Flows
1. **Select Delivery Method Flow**
   - Navigate to `/delivery-method`
   - View available delivery methods
   - Select radio button for desired method
   - Click continue button
   - Verify redirect to payment method

---

### 3.4 Payment Method Page (`/payment-method`)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| Saved Cards Table | `mat-table` | CSS |
| Card Selection Radio | `mat-radio-button` | CSS |
| Card Number Display | `mat-cell` (number column) | CSS |
| Card Name Display | `mat-cell` (name column) | CSS |
| Card Expiry Display | `mat-cell` (expiry column) | CSS |
| Delete Card Button | `button i.far.fa-trash-alt` | CSS |
| Add New Card Panel | `mat-expansion-panel` | CSS |
| Card Name Input | `input[formControlName="nameControl"]` | CSS |
| Card Number Input | `input[formControlName="numberControl"]` | CSS |
| Expiry Month Select | `select[formControlName="monthControl"]` | CSS |
| Expiry Year Select | `select[formControlName="yearControl"]` | CSS |
| Submit New Card Button | `#submitButton` | CSS |

#### User Interaction Flows
1. **Select Saved Card Flow**
   - Navigate to `/payment-method`
   - View saved cards
   - Select radio button for desired card
   - Click continue to order summary

2. **Add New Card Flow**
   - Navigate to `/payment-method`
   - Expand "Add New Card" panel
   - Fill card details
   - Submit
   - Verify card appears in list

3. **Wallet Payment Flow**
   - Select wallet option (if available)
   - Verify wallet balance displayed
   - Continue to order summary

#### Expected States After Actions
| Action | Expected State |
|--------|----------------|
| Select card + Continue | Redirect to order summary |
| No payment method + Continue | Continue button disabled |
| Add card success | Card added to saved list |
| Delete card | Card removed from list |

---

### 3.5 Order Summary Page (`/order-summary`)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| Delivery Address Display | `.addressCont` | CSS |
| Payment Method Display | `.mdc-card` (payment) | CSS |
| Items Total | `td.label` (items) | CSS |
| Delivery Total | `td.label` (delivery) | CSS |
| Promotion Discount | `td.label` (promotion) | CSS |
| Total Price | `td.mat-footer-cell` | CSS |
| Place Order Button | `#checkoutButton` | CSS |
| Bonus Points Display | `.bonus-points` | CSS |
| Purchase Basket | `#app-purchase-basket` | CSS |

#### User Interaction Flows
1. **Review Order Flow**
   - Navigate to `/order-summary`
   - Review delivery address
   - Review payment method
   - Review itemized order total
   - Click place order button
   - Verify redirect to order confirmation

#### Order Total Calculation
```
Items Total = Sum(product_price * quantity)
Discount = Items Total * (coupon_discount / 100)
Delivery = selected_delivery_price
Total = Items Total - Discount + Delivery
Bonus Points = Sum(product_price / 10 * quantity)
```

---

### 3.6 Order Completion Page (`/order-completion/:id`)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| Order Confirmation Message | `h1` | CSS |
| Order ID Display | `#order-id` | CSS |
| Thank You Message | `.thank-you` | CSS |
| Continue Shopping Button | `button.continue` | CSS |

#### User Interaction Flows
1. **Order Confirmation Flow**
   - Navigate to `/order-completion/{orderId}`
   - View order confirmation number
   - View thank you message
   - Click continue shopping
   - Verify redirect to home

---

## 4. Payment Validation

### Card Processing
- Cards are not validated against a payment processor (test environment)
- Wallet balance must cover total including delivery
- Card numbers are stored but masked in responses

## 5. Order Processing

### Backend Behavior
- Orders are stored in MongoDB (`db.ordersCollection`)
- Order confirmation PDF is generated and stored in FTP
- Product quantities are decremented from inventory
- Bonus points are credited after order placement
- Coupon is cleared after checkout
