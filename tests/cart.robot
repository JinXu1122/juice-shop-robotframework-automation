*** Settings ***
Documentation    Automated test cases for Cart Module
Resource         ../resources/cart_keywords.resource
Resource         ../resources/api_keywords.resource
Resource         ../resources/common.resource
Suite Setup     Run Keywords    Initialize Automation Suite
...     AND     Create Fresh Test User Via API 
Suite Teardown    Close Browser
Test Setup        Run Keywords    Start Test Session    
...     AND     Login via UI
Test Teardown     Close Test Session

*** Variables ***
${TARGET_PRODUCT}     Apple Pomace
${LIMIT_PER_USER}    5
@{TARGET_PRODUCTS}     Apple Juice      Apple Pomace     Banana
...     Best     Carrot     Eggfruit    Fruit Press       Smoothie
...     Permafrost      Lemon       

*** Keywords ***
Login via UI    
    Navigate To Login Page
    Login As User    ${VALID_EMAIL}    ${VALID_PASSWORD}

*** Test Cases ***
TC-CART-001: Add Item to Empty Cart
    [Documentation]    Verify that a user can add a product to an empty cart from the home page.
    [Tags]             Cart    AddToCart    

    # Verify empty cart firstly
    Verify Cart Badge Count     0
    Navigate To Basket Page
    Verify Basket Page Is Empty   

    Go To    ${BASE_URL}/
    Add Specific Products To Basket      ${TARGET_PRODUCT}

    Verify Snackbar Message     Placed ${TARGET_PRODUCT}    
    Verify Cart Badge Count    1
    Navigate To Basket Page
    Verify Product Quantity In Basket    ${TARGET_PRODUCT}    1
    Wait For Elements State        ${BASKET_CHECKOUT_BUTTON}    enabled    timeout=5s

TC-CART-002: Increase/Decrease Item Quantity
    [Documentation]    Verify that clicking the plus/minus icon increases/decreases item quantity and recalculates total price.
    [Tags]             Cart    Quantity

    # Precondition: Add item to cart first
    Go To    ${BASE_URL}/
    Add Specific Products To Basket    ${TARGET_PRODUCT}

    # Navigate to basket and get initial values
    Navigate To Basket Page

    ${product_row}=    Set Variable    mat-row:has-text("${TARGET_PRODUCT}")
    Wait For Elements State    ${product_row}    visible    timeout=10s
    ${initial_count}=    Get Text    ${product_row} >> mat-cell.mat-column-quantity
    ${initial_total}=    Get Basket Total

    # Increase quantity by clicking plus button
    ${plus_button}=    Set Variable    ${product_row} >> .fa-plus-square
    Wait For Elements State    ${plus_button}    visible    timeout=5s
    Click    ${plus_button}

    # Verify quantity increased by 1
    ${expected_count}=    Evaluate    int(${initial_count}) + 1
    ${expected_count_str}=    Convert To String    ${expected_count}
    Verify Product Quantity In Basket    ${TARGET_PRODUCT}    ${expected_count_str}

    # Verify total price updated (should be higher than initial)
    ${new_total}=    Get Basket Total
    Should Be True    ${new_total} > ${initial_total}
    Log    Quantity increased from ${initial_count} to ${expected_count}, total from ${initial_total} to ${new_total}

    # Decrease quantity by clicking minus button
    ${minus_button}=    Set Variable    ${product_row} >> .fa-minus-square
    Wait For Elements State    ${minus_button}    visible    timeout=5s
    Click    ${minus_button}

    # Verify quantity decreased back to initial
    Verify Product Quantity In Basket    ${TARGET_PRODUCT}    ${initial_count}

    # Verify total price back to initial
    ${final_total}=    Get Basket Total
    Should Be True    ${final_total} == ${initial_total}
    Log    Quantity decreased back to ${initial_count}, total back to ${final_total}

TC-CART-003: Remove Item via Trash Icon
    [Documentation]    Verify that clicking the trash icon removes an item from the basket and recalculates total.
    [Tags]             Cart    Remove

    # Precondition: Add item to cart first
    Go To    ${BASE_URL}/
    Add Specific Products To Basket    ${TARGET_PRODUCT}

    # Navigate to basket
    Navigate To Basket Page

    ${product_row}=    Set Variable    mat-row:has-text("${TARGET_PRODUCT}")
    Wait For Elements State    ${product_row}    visible    timeout=10s

    # Remove item by clicking trash button
    ${remove_button}=    Set Variable    ${product_row} >> .fa-trash-alt
    Wait For Elements State    ${remove_button}    visible    timeout=5s
    Click    ${remove_button}

    # Verify basket is now empty
    Verify Basket Page Is Empty
    Verify Cart Badge Count    0

TC-CART-004: Add Exceeding Stock Limit
    [Documentation]    Verify that a product cann't be selected when it's out of stock
    [Tags]             Cart    StockLimit     BVA

    Go To    ${BASE_URL}/
    Add Specific Products To Basket    OWASP Juice Shop

    Verify Snackbar Message     out of stock

TC-CART-005: Add Exceeding User Limit
    [Documentation]    Verify that adding an item with quantity exceeding limitPerUser is blocked and displays a message.
    [Tags]             Cart    UserLimit     BVA

    # Precondition: Add item to cart first
    Go To    ${BASE_URL}/
    Add Specific Products To Basket    ${TARGET_PRODUCT}

    # Navigate to basket
    Navigate To Basket Page

    ${product_row}=    Set Variable    mat-row:has-text("${TARGET_PRODUCT}")
    Wait For Elements State    ${product_row}    visible    timeout=10s

    ${plus_button}=    Set Variable    ${product_row} >> .fa-plus-square
    Wait For Elements State    ${plus_button}    visible    timeout=2s

    # Click plus button until reaching limit number of the product
    FOR    ${i}    IN RANGE    ${LIMIT_PER_USER}
        Click    ${plus_button}
        Sleep    500ms
    END

    # Verify snackbar message appears
    ${message_visible}=    Run Keyword And Return Status    Wait For Elements State    ${SNACKBAR_MESSAGE}:has-text("order only up to")    visible    timeout=1s
    Verify Snackbar Message     order only up to

TC-CART-006: View Basket Items, Total Price and Bonus Points
    [Documentation]    Verify that the basket displays all items with name, quantity, and price correctly.
    ...    Also verifies basket total calculation and bonus points.
    [Tags]             Cart    ViewBasket    

    # Precondition: empty cart
    Clear Basket Items

    Go To    ${BASE_URL}/
    Add Specific Products To Basket     @{TARGET_PRODUCTS}
    Navigate To Basket Page

    # Verify each product in basket has correct quantity (1)
    FOR    ${product_name}    IN    @{TARGET_PRODUCTS}
        Verify Product Quantity In Basket    ${product_name}    1
    END

    # Verify basket total equals sum of all product prices
    Verify Basket Total Price Calculation    @{TARGET_PRODUCTS}

    # Verify bonus points
    ${basket_total}=    Get Basket Total
    ${expected_points}=    Evaluate    int(${basket_total} / 100) * 10

    ${bonus_text}=    Get Text    text=Bonus Points
    ${bonus_clean}=    Remove String    ${bonus_text}    You will gain    Bonus Points    from this order!
    ${bonus_points}=    Convert To Integer    ${bonus_clean}

    Should Be True    ${bonus_points} == ${expected_points}    Bonus points should equal floor(total/10)