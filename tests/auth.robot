*** Settings ***
Documentation    Automated test cases for Authentication Module
Resource         ../resources/auth_keywords.resource
Resource         ../resources/api_keywords.resource
Resource         ../resources/common.resource
Suite Setup       Run Keywords      Initialize Automation Suite     AND     Create Fresh Test User Via API
Suite Teardown    Teardown Automation Suite
Test Setup        Start Test Session    /login
Test Teardown     Close Test Session

*** Variables ***
${WRONG_PASSWORD}    ThisIsDefinitelyNotThePassword123!
${UNREGISTERED_EMAIL}    doesnotexist12345@juice-sh.op
${NEW_EMAIL}        robot_${{random.randint(1000, 9999)}}@juice-sh.op
${NEW_PASSWORD}     StrongPass123!
${2FA_EMAIL}         automation_2fa_${{time.time()}}@juice-sh.op
${2FA_PASSWORD}      StrongAuth123!

*** Test Cases ***
TC-AUTH-001: Standard User Login
    [Documentation]    Verify that a user can successfully log in with valid credentials.
    [Tags]             Authentication   Login

    # --- ARRANGE ---
    # Overrides the default Test Setup
    [Setup]    Start Test Session    /
    
    # --- ACT ---
    Navigate To Login Page
    Login As User    ${VALID_EMAIL}    ${VALID_PASSWORD}

    # --- ASSERT ---
    Verify Successful Login

TC-AUTH-002: Invalid Login Credentials
    [Documentation]    Verify that a user cannot log in with invalid credentials (wrong password or unregistered email) and a generic error is shown to prevent enumeration.
    [Tags]             Authentication   Login    
    [Template]         Attempt Login And Verify Error
    
    # EMAIL                    PASSWORD               EXPECTED ERROR MESSAGE
    ${VALID_EMAIL}             ${WRONG_PASSWORD}      Invalid email or password.
    ${UNREGISTERED_EMAIL}      ${VALID_PASSWORD}      Invalid email or password.

TC-AUTH-003: Registration Success
    [Documentation]    Verify that a user can successfully register.
    [Tags]    Authentication    Registration    
    Navigate To Registration Page

    Fill Out Registration Form    ${NEW_EMAIL}    ${NEW_PASSWORD}   ${NEW_PASSWORD}     Your favorite book?     MyBook
    Submit Registration
    
    Verify Snackbar Message    Registration completed successfully.
    Get Url    should end with    /login

TC-AUTH-004: Registration - Existing Email
    [Documentation]    Verify that attempting to register with an email already in the database results in an API error and UI notification.
    [Tags]             Authentication    Registration
    [Setup]    Start Test Session    /register

    Fill Out Registration Form    
    ...    admin@juice-sh.op    
    ...    ValidPass123!    
    ...    ValidPass123!    
    ...    Your favorite book?    
    ...    TheAutomationBook
    
    Submit Registration
    
    Verify Form Level Error    Email must be unique

TC-AUTH-005: Registration - Password Mismatch
    [Documentation]    Verify that the Angular client-side form validation disables the submit button if passwords do not match.
    [Tags]             Authentication    Registration        
    [Setup]    Start Test Session    /register
    
    Fill Out Registration Form    
    ...    new_user@juice-sh.op    
    ...    ValidPass123!    
    ...    Mismatch456!    
    ...    Your favorite book?    
    ...    TheAutomationBook
    
   Verify Inline Form Error     Passwords do not match
   Verify Register Button Is Disabled

TC-AUTH-006: Successful Password Reset
    [Documentation]    Verify the E2E flow of resetting a forgotten password.
    [Tags]             Authentication     PasswordReset
    Navigate To Forgot Password Page

    Reset Password Via Security Question    
    ...    admin@juice-sh.op    
    ...    @xI98PxDO+06!   
    ...    ${NEW_PASSWORD}
    
    Verify Form Confirmation Message    Your password was successfully changed.

TC-AUTH-007: Login With 2FA Enabled Account
    [Documentation]    Verify that a user with 2FA enabled is prompted for a TOTP token and can log in.
    [Tags]             Authentication    Login    2FA    
    
    ${dynamic_secret}=    Setup 2FA User Via API    ${2FA_EMAIL}    ${2FA_PASSWORD}

    Submit Initial Credentials    ${2FA_EMAIL}    ${2FA_PASSWORD}
    Complete 2FA Verification     ${dynamic_secret}
    
    Verify Successful Login

TC-AUTH-008: Login With Invalid 2FA Token
    [Documentation]    Verify that submitting an incorrect 6-digit TOTP token prevents login and displays a security error.
    [Tags]             Authentication    Login    2FA    
    
    # --- ARRANGE ---
    # 1. Create a fresh user via API and instantly bind a 2FA secret to them
    ${invalid_2fa_email}=    Set Variable    bad_token_${{random.randint(1000, 9999)}}@juice-sh.op
    ${dynamic_secret}=       Setup 2FA User Via API    ${invalid_2fa_email}    Pass123!
    
    # --- ACT ---
    Submit Initial Credentials    ${invalid_2fa_email}    Pass123!
    
    # Submit a totally invalid, but properly formatted, 6-digit token
    Submit Invalid 2FA Token      123456
    
    # --- ASSERT ---
    Verify Error Message Displays    The token appears to be invalid.

TC-AUTH-009: Change Password (Authenticated)
    [Documentation]    Verify a logged-in user can successfully change their password.
    [Tags]             Authentication    PasswordChange

    # 2. Log in and go to the change password page
    Login As User          ${VALID_EMAIL}    ${VALID_PASSWORD}
    Navigate To Change Password Page

    Change Password Via UI    ${VALID_PASSWORD}    ${NEW_PASSWORD}

    Verify Form Confirmation Message    Your password was successfully changed.

    Set Suite Variable    ${VALID_PASSWORD}    ${NEW_PASSWORD}

    # Try logging in with the NEW password!
    Go To    ${BASE_URL}/#/login
    Login As User    ${VALID_EMAIL}    ${VALID_PASSWORD}
    Verify Successful Login

TC-AUTH-010: Remember Me Session Persistence
    [Documentation]    Verify that checking 'Remember me' allows session to persist after closing the browser context.
    [Tags]             Authentication    Login    Session


    # Login with Remember Me checked
    Login With Remember Me    ${VALID_EMAIL}    ${VALID_PASSWORD}

    # Verify session is active
    Verify Successful Login

    # Simulate closing the browser by closing the current context
    Close Page

    # Reopen the browser and navigate to Juice Shop - session should persist
    New Page    ${BASE_URL}/#/

    # User should still be logged in (basket button visible)
    Verify Successful Login

TC-AUTH-011: Logout Clears Session
    [Documentation]    Verify that clicking Logout from the account menu terminates the session and clears the token.
    [Tags]             Authentication    Login    Session

    # Login first
    Login As User    ${VALID_EMAIL}    ${VALID_PASSWORD}
    Verify Successful Login

    # Logout via the account menu
    Logout From Account Menu

    # User should be logged out - login button should be visible
    Verify User Is Logged Out
