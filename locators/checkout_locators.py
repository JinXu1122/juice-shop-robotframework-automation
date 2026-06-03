# === Address Select Page (/address/select) ===
ADDRESS_TABLE = "mat-table.mat-mdc-table"
ADDRESS_ROW = "mat-row.mat-mdc-row"
ADDRESS_RADIO = "mat-radio-button"
ADD_NEW_ADDRESS_BUTTON = "button[aria-label='Add a new address']"

# Address Form Fields
ADDRESS_COUNTRY_INPUT = "input[placeholder='Please provide a country.']"
ADDRESS_FULL_NAME_INPUT = "input[placeholder='Please provide a name.']"
ADDRESS_MOBILE_INPUT = "input[placeholder='Please provide a mobile number.']"
ADDRESS_ZIP_INPUT = "input[placeholder='Please provide a ZIP code.']"
ADDRESS_STREET_INPUT = "textarea[placeholder='Please provide an address.']"
ADDRESS_CITY_INPUT = "input[placeholder='Please provide a city.']"
ADDRESS_STATE_INPUT = "input[placeholder='Please provide a state.']"
    
ADDRESS_SUBMIT_BUTTON = "#submitButton"

# Address Actions
ADDRESS_CONTINUE_BUTTON = "button[aria-label='Proceed to payment selection']"

# === Delivery Method Page (/delivery-method) ===
DELIVERY_TABLE = "mat-table"
DELIVERY_ROW = "mat-row.mat-mdc-row"
DELIVERY_RADIO = "mat-radio-button"
DELIVERY_NAME_CELL = "mat-cell.mat-column-name"
DELIVERY_PRICE_CELL = "mat-cell.mat-column-price"
DELIVERY_CONTINUE_BUTTON = "button[aria-label='Proceed to delivery method selection']"
DELIVERY_RETURN_BUTTON = "button.btn-return"

# === Payment Method Page (/payment-method) ===
PAYMENT_TABLE = "mat-table"
PAYMENT_ROW = "mat-row"
PAYMENT_RADIO = "mat-radio-button"
CARD_NUMBER_CELL = "mat-cell.mat-column-number"
CARD_NAME_CELL = "mat-cell.mat-column-name"
CARD_EXPIRY_CELL = "mat-cell.mat-column-expiry"

# Add New Card Panel
ADD_NEW_CARD_PANEL = "mat-panel-title:has-text('Add new card')"
CARD_NAME_INPUT = "mat-form-field:has(mat-label:has-text('Name')) >> input"
CARD_NUMBER_INPUT = "mat-form-field:has(mat-label:has-text('Card Number')) >> input"
CARD_MONTH_SELECT = "mat-form-field:has(mat-label:has-text('Expiry Month')) >> select"
CARD_YEAR_SELECT = "mat-form-field:has(mat-label:has-text('Expiry Year')) >> select"
SUBMIT_BUTTON = "#submitButton"

# Add Coupon Panel
ADD_COUPON_PANEL = "mat-panel-title:has-text(' Add a coupon')"
COUPON_INPUT = "mat-form-field:has(mat-label:has-text('Coupon')) >> input"
REDEEM_BUTTON = "#applyCouponButton"

# === Order Summary Page (/order-summary) ===
DELIVERY_ADDRESS_DISPLAY = ".addressCont"
PAYMENT_METHOD_DISPLAY = ".mdc-card"
ITEMS_TOTAL_LABEL = "td.label:has-text('ITEMS')"
ITEMS_TOTAL_PRICE = "td.label:has-text('ITEMS') + td.price"
DELIVERY_TOTAL_LABEL = "td.label:has-text('DELIVERY')"
DELIVERY_TOTAL_PRICE = "td.label:has-text('DELIVERY') + td.price"
PROMOTION_LABEL = "td.label:has-text('PROMOTION')"
PROMOTION_PRICE = "td.label:has-text('PROMOTION') + td.price"
TOTAL_PRICE = "td.mat-footer-cell.price"
PLACE_ORDER_BUTTON = "#checkoutButton"
BONUS_POINTS_DISPLAY = ".bonus-points"

# === Order Completion Page ===
THANK_YOU_MESSAGE = "h1.confirmation"
CONTINUE_SHOPPING_BUTTON = "button.continue"

# Continue Button on payment page
CONTINUE_BUTTON = "button[aria-label='Proceed to review']"
