*** Settings ***
Library    RequestsLibrary
Library    String


*** Variables ***
${BASE_URL}    http://localhost:3000

*** Keywords ***
Create Fresh Test User Via API
    [Documentation]    Dynamically registers a new user via API 
   
    # 1. Generate a random email to avoid collision conflicts
    ${random_str}=    Generate Random String    8    [LOWER][NUMBERS]
    ${dynamic_email}=    Set Variable    qa_auto_${random_str}@juice-sh.op
    ${dynamic_pass}=     Set Variable    Automate123!
    
    # 2. Setup the API payload based 
    ${payload}=       Create Dictionary    
    ...               email=${dynamic_email}    
    ...               password=${dynamic_pass}    
    ...               passwordRepeat=${dynamic_pass}
    
    # 3. Hit the registration endpoint
    ${response}=      POST     ${BASE_URL}/api/Users    json=${payload}     expected_status=201
    
    # 4. Inject these into the suite scope so the UI tests can use them
    Set Suite Variable    ${VALID_EMAIL}       ${dynamic_email}
    Set Suite Variable    ${VALID_PASSWORD}    ${dynamic_pass}

Setup 2FA User Via API
    [Arguments]    ${email}    ${password}
    [Documentation]    Programmatically registers a user, logs in to grab a JWT, and configures 2FA.
    
    # 1. Register the new user
    ${reg_body}=    Create Dictionary    email=${email}    password=${password}    passwordRepeat=${password}    securityQuestion=1    securityAnswer=Automated
    POST    ${BASE_URL}/api/Users    json=${reg_body}    expected_status=201
    
    # 2. Log in to get the JWT Bearer token
    ${login_body}=    Create Dictionary    email=${email}    password=${password}
    ${login_resp}=    POST   ${BASE_URL}/rest/user/login    json=${login_body}    expected_status=200
    ${token}=         Set Variable       ${login_resp.json()}[authentication][token]
    ${headers}=       Create Dictionary  Authorization=Bearer ${token}
    
    # 3. Request 2FA Setup (Gets the TOTP Secret and Setup Token)
    ${status_resp}=    GET    ${BASE_URL}/rest/2fa/status    headers=${headers}    expected_status=200
    ${setup_token}=    Set Variable       ${status_resp.json()}[setupToken]
    ${totp_secret}=    Set Variable       ${status_resp.json()}[secret]
    
    # 4. Generate the initial 6-digit code using native Python pyotp
    ${initial_totp}=   Evaluate    pyotp.TOTP($totp_secret).now()    modules=pyotp
    ${setup_body}=     Create Dictionary  password=${password}    setupToken=${setup_token}    initialToken=${initial_totp}
    POST    ${BASE_URL}/rest/2fa/setup    json=${setup_body}    headers=${headers}    expected_status=200
    
    # Return the secret so our UI test can use it to log in
    RETURN    ${totp_secret}


Verify Basket Is Empty Via API
    [Documentation]    Queries the backend to assert the basket contains exactly 0 items.
    
    ${headers}=     Create Dictionary    Authorization=Bearer ${JWT_TOKEN}
    ${get_resp}=    GET    ${BASE_URL}/rest/basket/${BASKET_ID}    headers=${headers}    expected_status=200
    
    ${products}=         Set Variable    ${get_resp.json()['data']['Products']}
    ${product_count}=    Get Length      ${products}
    
    Should Be Equal As Integers    ${product_count}    0    msg=Basket was not completely cleared!