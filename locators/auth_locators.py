# --- Login Page ---
LOGIN_EMAIL_INPUT = "#email"
LOGIN_PASSWORD_INPUT = "#password"
LOGIN_SUBMIT_BUTTON = "#loginButton"
LOGIN_ERROR_MESSAGE = ".error"
LOGIN_REMEMBER_ME_CHECKBOX = "#rememberMe"
REG_NAV_LINK = "#newCustomerLink >> a"
FORGOT_PWD_LINK = "a.forgot-pw"

# --- Account Menu ---
ACCOUNT_MENU_LOGOUT = "button:has-text('Logout')"

# --- 2FA Verification Page ---
TOTP_TOKEN_INPUT = "#totpToken"
TOTP_SUBMIT_BUTTON = "#totpSubmitButton"

# --- Registration Page ---
REG_EMAIL_INPUT = "#emailControl"
REG_PASSWORD_INPUT = "#passwordControl"
REG_REPEAT_PASSWORD_INPUT = "#repeatPasswordControl"
REG_SEC_QUESTION_DROPDOWN = "mat-select[name='securityQuestion']"
# Target the specific Material Option overlay by text
# REG_SEC_QUESTION_OPTION = "mat-option >> text='Your favorite book?'"
REG_SEC_QUESTION_OPTION_TEMPLATE = "mat-option >> text='{question_text}'"
REG_SEC_ANSWER_INPUT = "#securityAnswerControl"
REG_SUBMIT_BUTTON = "#registerButton"

# --- Forgot Password Page ---
FORGOT_EMAIL_INPUT = "#email"
FORGOT_SEC_ANSWER_INPUT = "#securityAnswer"
FORGOT_NEW_PWD_INPUT = "#newPassword"
FORGOT_REPEAT_PWD_INPUT = "#newPasswordRepeat"
FORGOT_RESET_BUTTON = "#resetButton"

# --- Change Password Page ---
CHANGE_PWD_CURRENT_INPUT = "#currentPassword"
CHANGE_PWD_NEW_INPUT = "#newPassword"
CHANGE_PWD_REPEAT_INPUT = "#newPasswordRepeat"
CHANGE_PWD_SUBMIT_BTN = "#changeButton"
