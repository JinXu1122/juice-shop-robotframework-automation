*** Settings ***
Library    Browser
Library    String
Variables  ../locators/cart_locators.py
Variables  ../locators/common_locators.py

*** Variables ***
${BASE_URL}    http://localhost:3000

*** Keywords ***
Navigate To Basket Page
    [Documentation]    Navigates to the basket/cart page.

    Click     ${NAV_BASKET_BTN}
       
    Wait For Elements State    ${BASKET_CHECKOUT_BUTTON}    visible    timeout=10s

Verify Basket Page Is Empty
    [Documentation]    Asserts that the checkout button cannot be clicked.

    # Ensure we are actually on the basket page
    ${url}=    Get Url
    Should Contain    ${url}    /basket
    
    Wait For Elements State    ${BASKET_CHECKOUT_BUTTON}    disabled    timeout=5s

Add Specific Products To Basket
    [Arguments]    @{product_names}
    [Documentation]    Locates products by their names on the dashboard and adds them to the cart.

    FOR    ${product_name}    IN    @{product_names}
        ${product_card}=    Set Variable    mat-card:has(.item-name:has-text("${product_name}"))
        Wait For Elements State    ${product_card}    visible    timeout=10s
        ${add_button}=    Set Variable    ${product_card} >> button[aria-label='Add to Basket']
        Click    ${add_button}
        Sleep    300ms
    END    

Verify Cart Badge Count
    [Arguments]    ${expected_count}
    [Documentation]    Asserts that the navigation bar cart badge displays the exact expected number.
    ...                Uses native Playwright polling for maximum reliability.

    # Locate the text inside the badge on the navigation bar
    ${badge_locator}=    Set Variable    ${NAV_BASKET_BTN} >> span.fa-layers-counter

    # Assert that the element is visible and its text strictly equals our expected count
    Wait For Elements State    ${badge_locator}    visible    timeout=5s
    Get Text    ${badge_locator}    ==     ${expected_count}

Verify Product Quantity In Basket
    [Arguments]    ${product_name}    ${expected_quantity}
    [Documentation]    Locates a specific product row and asserts its quantity matches the expected value.
    
    # 1. Find the specific row for this product
    ${row_locator}=    Set Variable    mat-row:has-text("${product_name}")
    
    # 2. Chain the locator to find the quantity cell STRICTLY INSIDE that specific row
    ${quantity_cell}=  Set Variable    ${row_locator} >> mat-cell.mat-column-quantity
    
    # 3. Assert the row and cell are visible
    Wait For Elements State    ${quantity_cell}    visible    timeout=5s
    
    # 4. Use Playwright's exact match (==) to verify the number. 
    Get Text    ${quantity_cell}    ==    ${expected_quantity}
    
    Log    Successfully verified '${product_name}' has a quantity of ${expected_quantity}.

Get Basket Total
    [Documentation]    Returns the current basket total price as a number.

    ${total_text}=    Get Text    ${BASKET_TOTAL_PRICE}
    ${total_clean}=    Remove String    ${total_text}    Total Price:    ¤    ,
    ${total}=    Convert To Number    ${total_clean}
    RETURN    ${total}

Get Product Price And Quantity
    [Arguments]    ${product_name}
    [Documentation]    Returns the price and quantity of a product from the basket row.

    ${row_locator}=    Set Variable    mat-row:has-text("${product_name}")
    ${price_cell}=    Set Variable    ${row_locator} >> mat-cell.mat-column-price
    Wait For Elements State    ${price_cell}    visible    timeout=5s
    ${price_text}=    Get Text    ${price_cell}
    ${price_clean}=    Remove String    ${price_text}    ¤
    ${price}=    Convert To Number    ${price_clean}

    ${quantity_cell}=    Set Variable    ${row_locator} >> mat-cell.mat-column-quantity
    ${quantity_text}=    Get Text    ${quantity_cell}
    ${quantity}=    Convert To Integer    ${quantity_text}

    RETURN    ${price}    ${quantity}

Verify Basket Total Price Calculation
    [Arguments]    @{product_names}
    [Documentation]    Verifies that basket total equals sum of all product prices (price * quantity).

    # Get basket total from UI
    ${basket_total}=    Get Basket Total
    Log    Basket total from UI: ${basket_total}

    # Calculate expected total by summing individual product prices * quantities
    ${expected_total}=    Set Variable    0
    FOR    ${product_name}    IN    @{product_names}
        ${Product}=    Get Product Price And Quantity    ${product_name}
        ${line_total}=    Evaluate    ${Product}[0] * ${Product}[1]
        ${expected_total}=    Evaluate    ${expected_total} + ${line_total}
        Log    ${product_name}: ${Product}[0] x ${Product}[1] = ${line_total}
    END
    Log    Expected total: ${expected_total}

    # Verify basket total matches expected
    Should Be True    ${basket_total} == ${expected_total}    Basket total should equal sum of (price * quantity) for all products

Clear Basket Items
    [Documentation]    Navigates to basket and removes all items to ensure cart is empty.

    Go To    ${BASE_URL}/#/basket
    Sleep    500ms

    ${cart_has_items}=    Run Keyword And Return Status    Wait For Elements State    ${BASKET_CHECKOUT_BUTTON}    enabled    timeout=2s
    IF    ${cart_has_items}
        ${item_count}=    Get Element Count    .fa-trash-alt
        FOR    ${i}    IN RANGE    ${item_count}
            ${remove_btn}=    Get Elements    .fa-trash-alt
            Click    ${remove_btn}[0]
            Sleep    300ms
        END
    END