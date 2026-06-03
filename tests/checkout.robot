*** Settings ***
Documentation    Automated test cases for Checkout Module
Resource         ../resources/api_keywords.resource
Resource         ../resources/checkout_keywords.resource
Resource         ../resources/common.resource
Resource         ../resources/cart_keywords.resource
Suite Setup     Run Keywords    Initialize Automation Suite
...     AND     Create Fresh Test User Via API
Suite Teardown     Close Browser
Test Setup        Run Keywords    Start Test Session
...     AND     Login via UI
...     AND     Complete Address Step If Needed
Test Teardown     Close Test Session

*** Variables ***
@{addr}=    John Doe    1234567890    10001    Main St    Toronto    ON    Canada
@{addr2}=    Jack Smith    1234567890    10001    Main St    Toronto    ON    Canada
@{TEST_CARD}    Test User    4111111111111111    12    2085
${VALID_COUPON}    o*I]qhz3Tv
${INVALID_COUPON}    INVALIDSCO

*** Keywords ***
Login via UI
    Navigate To Login Page
    Login As User    ${VALID_EMAIL}    ${VALID_PASSWORD}


*** Test Cases ***
TC-CHK-001: Add New Address
    [Documentation]    Verify that a user can add a new address via the address selection page.
    [Tags]    Checkout    Address    HappyPath

    # Verify address added via test setup
    Verify Address In List    ${addr}[0]

    # Add a second address
    Click    ${ADD_NEW_ADDRESS_BUTTON}
    Fill Address Form    @{addr2}

    Verify Address In List    ${addr2}[0]

    ${new_count}=    Get Address Count
    Should Be True    ${new_count} == 2

TC-CHK-002: Delivery Method Select
    [Documentation]    Verify that user can select a delivery method and proceed to payment.
    [Tags]    Checkout    Delivery    HappyPath

    Select Address By Index    0
    Continue From Address

    # Verify 3 Delivery Methods are listed, and select the first one
    ${delivery_radios}=    Get Elements    ${DELIVERY_RADIO}
    ${count}=    Get Length    ${delivery_radios}
    Should Be True    ${count} == 3

    Select Delivery Method By Index    0

TC-CHK-003: Add Payment Card
    [Documentation]    Verify that a user can add a new payment card via the payment method page.
    [Tags]    Checkout    Payment    HappyPath

    Go To    ${BASE_URL}/#/payment/shop

    # Add new card
    Create Payment Card Via UI    @{TEST_CARD}

    # Verify card was added
    Wait For Elements State     ${DELIVERY_ROW}:has-text('${TEST_CARD}[0]')     visible     timeout=5s

TC-CHK-004: Apply Valid Coupon
    [Documentation]    Verify that applying a valid coupon code reduces the basket total.
    [Tags]             Cart    Coupon

    Go To    ${BASE_URL}/#/payment/shop

    # Apply coupon on payment page
    # First expand the coupon panel if it's collapsed
    Add A Coupon     ${VALID_COUPON} 
    
    # Verify coupon was applied - check for discount confirmation in the panel
    Wait For Elements State    .confirmation:has-text("%")    visible    timeout=2s

TC-CHK-005: Apply Invalid Coupon
    [Documentation]    Verify that applying an invalid coupon code displays an error message.
    [Tags]             Cart    Coupon    Negative

    Go To    ${BASE_URL}/#/payment/shop

    Add A Coupon     ${INVALID_COUPON} 

    Wait For Elements State    .error:has-text("Invalid coupon")    visible    timeout=2s

TC-CHK-006: Standard Checkout Flow
    [Documentation]    Verify the complete E2E checkout flow from cart to order confirmation.
    ...    Cart > Checkout > Address > Delivery > Card > Redeem Coupon > Place Order
    [Tags]    Checkout    E2E    HappyPath

    # Add items to cart and navigate to checkout
    Go To    ${BASE_URL}/
    Add Specific Products To Basket    Apple Juice    Banana Juice
    Navigate To Basket Page
    Click    ${BASKET_CHECKOUT_BUTTON}

    # Address step
    Select Address By Index    0
    Continue From Address

    # Delivery step
    Select Delivery Method By Index    0
    Continue From Delivery

    # Payment step - add card and select it
    Navigate To Payment Method Page
    Create Payment Card Via UI    @{TEST_CARD}
    Select Payment Card By Index    0

    # Redeem Coupon step
    Add A Coupon    ${VALID_COUPON}

    # Continue to order summary and place order
    Continue From Payment
    Place Order

    # Verify order confirmation
    Verify Order Confirmation Displayed

TC-CHK-007: Order Summary UI Calc
    [Documentation]    Verify that order summary displays correct price calculations.
    [Tags]    Checkout    OrderSummary

    # Add items to cart and checkout
    Go To    ${BASE_URL}/
    Add Specific Products To Basket    Apple Juice    Banana Juice
    Navigate To Basket Page
    Click    ${BASKET_CHECKOUT_BUTTON}

    # Address step
    Select Address By Index    0
    Continue From Address

    # Delivery step
    Select Delivery Method By Index    0
    Continue From Delivery

    # Payment step - add card if needed and apply coupon
    Complete Payment Step If Needed
    Select Payment Card By Index    0
    Add A Coupon    ${VALID_COUPON}

    # Continue to order summary
    Continue From Payment

    # Verify order summary calculation
    Verify Order Total Calculation

TC-CHK-008: View Order History
    [Documentation]    Verify that user can view their order history after placing orders.
    [Tags]    Checkout    OrderHistory

    # Clear cart first
    Navigate To Basket Page
    Clear Basket Items

    # Add items to cart and checkout
    Go To    ${BASE_URL}/
    Add Specific Products To Basket    Apple Juice
    Navigate To Basket Page
    Click    ${BASKET_CHECKOUT_BUTTON}

    # Address step
    Select Address By Index    0
    Continue From Address

    # Delivery step
    Select Delivery Method By Index    0
    Continue From Delivery

    # Payment step
    Complete Payment Step If Needed
    Select Payment Card By Index    0

    # Continue to order summary and place order
    Continue From Payment
    Place Order

    # Navigate to order history via Account > Orders & Payment
    Navigate To Order History Via UI

    # Verify order history page loaded
    Wait For Elements State    mat-card-title:has-text("Order History")    visible    timeout=5s

    # Verify order details are displayed - check for total price 2.98¤
    Wait For Elements State    text="2.98¤"    visible    timeout=5s

TC-CHK-009: State Transition - Back Navigation
    [Documentation]    Verify back navigation returns to address select with address still selected.
    [Tags]    Checkout    StateTransition

    # Start at address selection
    Select Address By Index    0
    Continue From Address

    # Delivery step - select first delivery method
    Select Delivery Method By Index    0

    # Click back button to return
    Click    ${DELIVERY_RETURN_BUTTON}

    # Verify redirected to address select page
    ${url}=    Get Url
    Should Contain    ${url}    /address/select



