*** Settings ***
Library    Browser
Library    String
Variables  ../locators/common_locators.py
Resource   auth_keywords.resource

*** Variables ***
# Global environment variable.
${BASE_URL}    http://localhost:3000

*** Keywords ***
# ==========================================
# SUITE LEVEL KEYWORDS
# ==========================================
Initialize Automation Suite
    [Documentation]    Starts the heavy browser engine ONCE per test execution suite.
    # Set headless=True for CI/CD pipelines
    New Browser    browser=chromium    headless=False

Teardown Automation Suite
    [Documentation]    Kills the browser engine process after all tests finish.
    Close Browser

# ==========================================
# TEST LEVEL KEYWORDS
# ==========================================
Start Test Session
    [Arguments]    ${route}=/
    [Documentation]    Creates a clean, incognito-like context, navigates, and clears initial popups.

    New Context    viewport={'width': 1280, 'height': 800}    tracing=${True}
    Set Browser Timeout    10s

    Open Juice Shop And Dismiss Banners    ${route}

Close Test Session
    [Documentation]    Closes the context, wiping all cookies and localStorage immediately.
    Close Context

# ==========================================
# HELPER KEYWORDS
# ==========================================
Open Juice Shop And Dismiss Banners
    [Arguments]    ${route}=/
    [Documentation]     Navigates directly to a specific SPA route and clears initial popups.
    New Page       ${BASE_URL}/#${route}

    Wait For Elements State    ${WELCOME_BANNER_CLOSE}    visible    timeout=10s
    Click    ${WELCOME_BANNER_CLOSE}
    Click    ${COOKIE_CONSENT_DISMISS}

Verify Snackbar Message
    [Arguments]    ${expected_text}
    [Documentation]    Verify a snackbar containing expected text.

    ${locator}=    Set Variable    ${SNACKBAR_MESSAGE}:has-text("${expected_text}")

    Wait For Elements State    ${locator}    visible    timeout=5s

Verify Inline Form Error
    [Arguments]    ${expected_text}
    [Documentation]    Finds an Angular Material inline form error containing specific text.
    
    ${dynamic_locator}=    Set Variable    mat-error:has-text("${expected_text}")
    Wait For Elements State    ${dynamic_locator}    visible    timeout=2s

Verify Form Level Error
    [Arguments]    ${expected_text}
    [Documentation]    Finds a global form error (usually at the top of the form) by exact text.
    
    ${dynamic_locator}=    Set Variable    text="${expected_text}"
    Wait For Elements State    ${dynamic_locator}    visible    timeout=5s

Verify Form Confirmation Message
    [Arguments]    ${expected_text}
    [Documentation]    Verifies a static success/confirmation div on the page.
    
    ${dynamic_locator}=    Set Variable    .confirmation:has-text("${expected_text}")
     Wait For Elements State    ${dynamic_locator}    visible    timeout=5s
