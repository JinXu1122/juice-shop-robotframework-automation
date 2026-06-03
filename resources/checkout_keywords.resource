*** Settings ***
Library    Browser
Library    String
Variables  ../locators/checkout_locators.py

*** Variables ***
${BASE_URL}    http://localhost:3000

*** Keywords ***
# ==========================================
# Checkout Flow Helper Keywords
# ==========================================
Complete Address Step If Needed
    [Documentation]    Checks if address exists, adds one if needed.

    Navigate To Address Select Page
    ${address_exists}=    Run Keyword And Return Status    Wait For Elements State    ${ADDRESS_ROW}    visible    timeout=2s
    IF    ${address_exists} == ${FALSE}
        Click    ${ADD_NEW_ADDRESS_BUTTON}
        Fill Address Form    @{addr}
    END

Select Address By Index
    [Arguments]    ${index}
    [Documentation]    Selects an address by its index (0-based).

    ${address_row}=    Get Elements    ${ADDRESS_ROW}
    Click    ${address_row}[${index}]
    Wait For Elements State    ${ADDRESS_CONTINUE_BUTTON}    enabled    timeout=2s

Continue From Address
    [Documentation]    Clicks the continue button on the address selection page.

    Wait For Elements State    ${ADDRESS_CONTINUE_BUTTON}    enabled    timeout=2s
    Click    ${ADDRESS_CONTINUE_BUTTON}

Select Delivery Method By Index
    [Arguments]    ${index}
    [Documentation]    Selects a delivery method by its index (0-based).

    ${delivery_radios}=    Get Elements    ${DELIVERY_RADIO}
    Click    ${delivery_radios}[${index}]
    Wait For Elements State    ${DELIVERY_CONTINUE_BUTTON}    enabled    timeout=5s

Continue From Delivery
    [Documentation]    Clicks the continue button on the delivery method selection page.

    Wait For Elements State    ${DELIVERY_CONTINUE_BUTTON}    enabled    timeout=5s
    Click    ${DELIVERY_CONTINUE_BUTTON}

Navigate To Payment Method Page
    [Documentation]    Navigates to the payment method page.

    Go To    ${BASE_URL}/#/payment/shop

Place Order
    [Documentation]    Clicks the place order button on order summary page.

    Wait For Elements State    ${PLACE_ORDER_BUTTON}    visible    timeout=10s
    Click    ${PLACE_ORDER_BUTTON}

Verify Order Confirmation Displayed
    [Documentation]    Verifies the order confirmation/thank you message is displayed.

    Wait For Elements State    ${THANK_YOU_MESSAGE}    visible    timeout=10s

Continue From Payment
    [Documentation]    Clicks the continue button on the payment method selection page.

    Wait For Elements State    ${CONTINUE_BUTTON}    enabled    timeout=2s
    Click    ${CONTINUE_BUTTON}

Complete Payment Step If Needed
    [Documentation]    Checks if payment card exists, creates one if needed.

    ${card_exists}=    Run Keyword And Return Status    Wait For Elements State    ${PAYMENT_ROW}    visible    timeout=2s
    IF    ${card_exists} == ${FALSE}
        Create Payment Card Via UI    @{TEST_CARD}
    END

Select Payment Card By Index
    [Arguments]    ${index}
    [Documentation]    Selects a payment card by its index (0-based).

    ${payment_radios}=    Get Elements    ${PAYMENT_RADIO}
    Click    ${payment_radios}[${index}]

Navigate To Address Select Page
    [Documentation]    Navigates to address selection page.

    Go To    ${BASE_URL}/#/address/select

Navigate To Order History Via UI
    [Documentation]    Navigates to order history by clicking Account > Orders & Payment > Order History.

    # Click Account menu to open sidenav
    Click    ${NAV_ACCOUNT_MENU}
    Sleep    500ms

    # Wait for sidenav to open and click Orders & Payment using aria-label
    Wait For Elements State    button[aria-label='Show Orders and Payment Menu']    attached    timeout=5s
    Click    button[aria-label='Show Orders and Payment Menu']
    Sleep    500ms

    # Click "Go to order history page" in the dropdown menu
    Wait For Elements State    button[aria-label='Go to order history page']    attached    timeout=5s
    Click    button[aria-label='Go to order history page']

Get Address Count
    [Documentation]    Returns the number of addresses in the list.

    ${count}=    Get Element Count    ${ADDRESS_ROW}
    RETURN    ${count}

Fill Address Form
    [Arguments]    ${full_name}    ${mobile}    ${zip_code}    ${street}    ${city}    ${state}    ${country}
    [Documentation]    Fills the address creation form with provided values.
    ...    Country, name, mobile, zip, street, city are required fields.

    # Wait for form to be visible
    Wait For Elements State    ${ADDRESS_COUNTRY_INPUT}    visible    timeout=5s

    Fill Text    ${ADDRESS_COUNTRY_INPUT}    ${country}
    Fill Text    ${ADDRESS_FULL_NAME_INPUT}    ${full_name}
    Fill Text    ${ADDRESS_MOBILE_INPUT}    ${mobile}
    Fill Text    ${ADDRESS_ZIP_INPUT}    ${zip_code}
    Fill Text    ${ADDRESS_STREET_INPUT}    ${street}
    Fill Text    ${ADDRESS_CITY_INPUT}    ${city}
    Fill Text    ${ADDRESS_STATE_INPUT}    ${state}

    # Wait for submit button to be enabled (all required fields filled)
    Wait For Elements State    ${ADDRESS_SUBMIT_BUTTON}    enabled    timeout=500ms
   
    Click    ${ADDRESS_SUBMIT_BUTTON}
    Sleep   500ms

Verify Address In List
    [Arguments]    ${expected_text}
    [Documentation]    Verifies an address containing the expected text appears in the list.

    ${address_row}=    Set Variable    ${ADDRESS_ROW}:has-text("${expected_text}")
    Wait For Elements State    ${address_row}    visible    timeout=5s

Create Payment Card Via UI
    [Arguments]    ${card_name}    ${card_number}    ${expiry_month}    ${expiry_year}
    [Documentation]    Creates a new payment card via UI.

    # Expand Add New Card panel
    Wait For Elements State    ${ADD_NEW_CARD_PANEL}    visible    timeout=5s
    Click    ${ADD_NEW_CARD_PANEL}
    Sleep    500ms

    # Fill card details
    Fill Text    ${CARD_NAME_INPUT}    ${card_name}
    Fill Text    ${CARD_NUMBER_INPUT}    ${card_number}
    Select Options By    ${CARD_MONTH_SELECT}    value    ${expiry_month}
    Select Options By    ${CARD_YEAR_SELECT}    value    ${expiry_year}

    # Submit
    Wait For Elements State    ${SUBMIT_BUTTON}    enabled    timeout=5s
    Click    ${SUBMIT_BUTTON}
    Sleep    500ms

    # Collapse Add new card panel after submission
    Click    ${ADD_NEW_CARD_PANEL}

Add A Coupon
    [Arguments]     ${coupon}
    [Documentation]     Add a coupon

    # Expand Add a coupon panel
    Wait For Elements State    ${ADD_COUPON_PANEL}    visible    timeout=5s
    Click    ${ADD_COUPON_PANEL}
    Sleep    500ms

   # Fill coupon code
    Fill Text    ${COUPON_INPUT}    ${coupon}

    # Redeem 
    Wait For Elements State    ${REDEEM_BUTTON}    visible    timeout=2s
    Click    ${REDEEM_BUTTON} 
    Sleep    500ms

# ==========================================
# Order Summary Page Keywords
# ==========================================
Get Items Total
    [Documentation]    Extracts and returns the items total price from order summary page.

    Wait For Elements State    ${ITEMS_TOTAL_PRICE}    visible    timeout=5s
    ${items_text}=    Get Text    ${ITEMS_TOTAL_PRICE}
    ${items_clean}=    Remove String    ${items_text}    ¤
    ${items}=    Convert To Number    ${items_clean}
    RETURN    ${items}

Get Delivery Total
    [Documentation]    Extracts and returns the delivery fee from order summary page.

    Wait For Elements State    ${DELIVERY_TOTAL_PRICE}    visible    timeout=5s
    ${delivery_text}=    Get Text    ${DELIVERY_TOTAL_PRICE}
    ${delivery_clean}=    Remove String    ${delivery_text}    ¤
    ${delivery}=    Convert To Number    ${delivery_clean}
    RETURN    ${delivery}

Get Promotion Discount
    [Documentation]    Extracts and returns the promotion/discount amount from order summary page.
    ...    Returns 0 if no promotion is applied.

    ${has_promotion}=    Run Keyword And Return Status    Wait For Elements State    ${PROMOTION_PRICE}    visible    timeout=2s
    IF    ${has_promotion}
        ${promotion_text}=    Get Text    ${PROMOTION_PRICE}
        ${promotion_clean}=    Remove String    ${promotion_text}    ¤    -
        ${promotion}=    Convert To Number    ${promotion_clean}
        RETURN    ${promotion}
    ELSE
        RETURN    ${0}
    END

Get Order Total
    [Documentation]    Extracts and returns the final order total price from order summary page.

    Wait For Elements State    ${TOTAL_PRICE}    visible    timeout=5s
    ${total_text}=    Get Text    ${TOTAL_PRICE}
    ${total_clean}=    Remove String    ${total_text}    ¤
    ${total}=    Convert To Number    ${total_clean}
    RETURN    ${total}

Verify Order Total Calculation
    [Documentation]    Verifies that the order total equals (Items - Promo) + Delivery on order summary page.

    ${items}=    Get Items Total
    ${delivery}=    Get Delivery Total
    ${promotion}=    Get Promotion Discount
    ${total}=    Get Order Total

    ${expected_total}=    Evaluate    (${items} - ${promotion}) + ${delivery}

    Log    Order Summary: Items=${items}, Promo=${promotion}, Delivery=${delivery}, Total=${total}, Expected=${expected_total}
    Should Be True    ${total} == ${expected_total}
    ...    Order total should equal (Items - Promo) + Delivery.

