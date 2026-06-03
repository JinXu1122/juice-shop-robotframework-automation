*** Settings ***
Library    Browser
Variables  ../locators/auth_locators.py

*** Keywords ***
Navigate To Login Page
    [Documentation]    Accesses the login route through the top navigation bar.
    Click    ${NAV_ACCOUNT_MENU}
    Click    ${NAV_LOGIN_BUTTON}
    # Ensure the login form has finished rendering
    Wait For Elements State    ${LOGIN_EMAIL_INPUT}    visible

Login As User
    [Arguments]    ${email}    ${password}
    [Documentation]    Fills out the login form and submits it.
    Fill Text    ${LOGIN_EMAIL_INPUT}       ${email}
    Fill Text    ${LOGIN_PASSWORD_INPUT}    ${password}
    Click        ${LOGIN_SUBMIT_BUTTON}

Submit Initial Credentials
    [Arguments]    ${email}    ${password}
    [Documentation]    Submits the first step of a 2FA login flow.
    Fill Text    ${LOGIN_EMAIL_INPUT}       ${email}
    Fill Text    ${LOGIN_PASSWORD_INPUT}    ${password}
    Click        ${LOGIN_SUBMIT_BUTTON}

Navigate To Registration Page
    [Documentation]    Clicks the 'Not yet a customer?' link from the login page.
    Click    ${REG_NAV_LINK}
    Wait For Elements State    ${REG_EMAIL_INPUT}    visible

Navigate To Forgot Password Page
    [Documentation]    Clicks the forgot password link from the login screen.
    Click    ${FORGOT_PWD_LINK}
    Wait For Elements State    ${FORGOT_EMAIL_INPUT}    visible    timeout=5s

Navigate To Change Password Page
    [Documentation]    Uses the top navigation bar to reach the Change Password page.
    
    # 1. Click the main 'Account' dropdown in the top right
    Wait For Elements State    ${NAV_ACCOUNT_MENU}    visible
    Click    ${NAV_ACCOUNT_MENU}
    
    # 2. Click the 'Privacy & Security' submenu
    Wait For Elements State    ${NAV_PRIVACY_MENU}    visible
    Click    ${NAV_PRIVACY_MENU}
    
    # 3. Click 'Change Password'
    Wait For Elements State    ${NAV_CHANGE_PWD_MENU}    visible
    Click    ${NAV_CHANGE_PWD_MENU}
    
    # 4. Verify we actually landed on the correct page before proceeding!
    Get Url    should end with    /privacy-security/change-password

Fill Out Registration Form
    [Arguments]    ${email}    ${password}    ${repeat_password}    ${security_question}    ${security_answer}
    [Documentation]    Populates all required fields, including the Angular Material dropdown.
    Fill Text    ${REG_EMAIL_INPUT}              ${email}
    Fill Text    ${REG_PASSWORD_INPUT}           ${password}
    Fill Text    ${REG_REPEAT_PASSWORD_INPUT}    ${repeat_password}

    # Interact with Angular Material Select Dropdown
    Click    ${REG_SEC_QUESTION_DROPDOWN}
    ${dynamic_option}=    Replace String    ${REG_SEC_QUESTION_OPTION_TEMPLATE}    {question_text}    ${security_question}
    Wait For Elements State    ${dynamic_option}    visible
    Click    ${dynamic_option}

    Fill Text    ${REG_SEC_ANSWER_INPUT}    ${security_answer}

Reset Password Via Security Question
    [Arguments]    ${email}    ${security_answer}    ${new_password}
    [Documentation]    Fills out the dynamic reset form.
    
    Fill Text    ${FORGOT_EMAIL_INPUT}    ${email}
    
    # Force a 'blur' event. 
    Keyboard Key    press    Tab
    
    Wait For Elements State    ${FORGOT_SEC_ANSWER_INPUT}    visible    timeout=5s
    
    Fill Text    ${FORGOT_SEC_ANSWER_INPUT}    ${security_answer}
    Fill Text    ${FORGOT_NEW_PWD_INPUT}       ${new_password}
    Fill Text    ${FORGOT_REPEAT_PWD_INPUT}    ${new_password}
    
    Click    ${FORGOT_RESET_BUTTON}

Submit Registration
    [Documentation]    Ensures the button is enabled before clicking.
    Wait For Elements State    ${REG_SUBMIT_BUTTON}    enabled
    Click    ${REG_SUBMIT_BUTTON}

Change Password Via UI
    [Arguments]    ${current_pwd}    ${new_pwd}
    [Documentation]    Fills out and submits the authenticated change password form.
    
    Wait For Elements State    ${CHANGE_PWD_CURRENT_INPUT}    visible    timeout=5s
    Fill Text    ${CHANGE_PWD_CURRENT_INPUT}    ${current_pwd}
    Fill Text    ${CHANGE_PWD_NEW_INPUT}        ${new_pwd}
    Fill Text    ${CHANGE_PWD_REPEAT_INPUT}     ${new_pwd}
    Click        ${CHANGE_PWD_SUBMIT_BTN}

Complete 2FA Verification
    [Arguments]    ${totp_secret}
    [Documentation]    Waits for the 2FA redirect, generates a live token, and submits it.
    # Wait for the UI to redirect and render the 2FA token input
    Wait For Elements State    ${TOTP_TOKEN_INPUT}    visible
    
    # Generate live 6-digit TOTP code using native Python pyotp
    ${current_totp}=    Evaluate    pyotp.TOTP($totp_secret).now()    modules=pyotp
    
    Fill Text    ${TOTP_TOKEN_INPUT}    ${current_totp}
    Click        ${TOTP_SUBMIT_BUTTON}

Submit Invalid 2FA Token
    [Arguments]    ${bad_token}
    [Documentation]    Waits for the 2FA prompt and intentionally submits an invalid code.
    
    Wait For Elements State    ${TOTP_TOKEN_INPUT}    visible    timeout=5s
    
    Fill Text    ${TOTP_TOKEN_INPUT}    ${bad_token}
    
    ${token_length}=    Get Length    ${bad_token}
    IF    ${token_length} == 6
        Click    ${TOTP_SUBMIT_BUTTON}
    ELSE
        Get Element States    ${TOTP_SUBMIT_BUTTON}    contains    disabled
    END

Verify Successful Login
    [Documentation]    Confirms the login was successful by checking for authenticated UI elements.
    # The basket button only appears in the DOM after successful authentication
    Wait For Elements State    ${NAV_BASKET_BUTTON}    visible    timeout=5s

Verify Error Message Displays
    [Arguments]    ${expected_text}
    [Documentation]    Dynamically checks the error div for specific text.
    Wait For Elements State    ${LOGIN_ERROR_MESSAGE}    visible    timeout=5s
    Get Text                   ${LOGIN_ERROR_MESSAGE}    contains   ${expected_text}

Attempt Login And Verify Error
    [Arguments]    ${email}    ${password}    ${expected_error}
    [Documentation]    This is the wrapper keyword used for the DDT template.
    Navigate To Login Page
    Login As User    ${email}    ${password}
    Verify Error Message Displays    ${expected_error}

Verify Register Button Is Disabled
    [Documentation]    Validates Angular's client-side form validation.
    Wait For Elements State    ${REG_SUBMIT_BUTTON}    disabled    timeout=2s

Login With Remember Me
    [Arguments]    ${email}    ${password}
    [Documentation]    Fills out the login form with Remember Me checked and submits it.
    Click    ${LOGIN_REMEMBER_ME_CHECKBOX}
    Fill Text    ${LOGIN_EMAIL_INPUT}       ${email}
    Fill Text    ${LOGIN_PASSWORD_INPUT}    ${password}
    Click        ${LOGIN_SUBMIT_BUTTON}

Logout From Account Menu
    [Documentation]    Opens the account menu and clicks logout.
    Click    ${NAV_ACCOUNT_MENU}
    Wait For Elements State    ${ACCOUNT_MENU_LOGOUT}    visible
    Click    ${ACCOUNT_MENU_LOGOUT}

Verify User Is Logged Out
    [Documentation]    Confirms the user has been logged out by checking for login button visibility.
    Click    ${NAV_ACCOUNT_MENU}
    Wait For Elements State    ${NAV_LOGIN_BUTTON}    visible    timeout=5s