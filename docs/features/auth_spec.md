# Authentication Module - Feature Specification

## 1. Feature Overview

### Main Functionality
The Authentication module handles user identity verification including login, registration, password reset, two-factor authentication (2FA), and session management.

### User Flows

#### Happy Path Flows
1. **Standard Login**: User enters email/password -> System validates -> Returns JWT token + basket ID
2. **Registration**: User fills form (email, password, security question) -> System creates account -> Auto-login
3. **Password Reset**: User provides email + correct security answer -> System allows new password set
4. **2FA Login**: User enters credentials -> System requests TOTP token -> User enters 6-digit code -> Authenticated

#### Edge Case Flows
- Login with 2FA-enabled account returns `totp_token_required` status with temporary token
- Registration with existing email returns error
- Password reset with wrong security answer is rejected
- Empty or malformed inputs are validated client-side and server-side

### Backend API Endpoints Used
| Endpoint | Method | Description |
|----------|--------|-------------|
| `/rest/user/login` | POST | Authenticates user credentials |
| `/api/Users` | POST | Creates new user account |
| `/rest/user/reset-password` | POST | Resets password via security question |
| `/rest/user/change-password` | GET | Changes password for logged-in user |
| `/rest/2fa/verify` | POST | Verifies TOTP token for 2FA |
| `/rest/2fa/status` | GET | Checks 2FA setup status |
| `/rest/2fa/setup` | POST | Configures 2FA for user |
| `/rest/2fa/disable` | POST | Disables 2FA for user |
| `/rest/user/whoami` | GET | Returns current user info |

### Frontend Components
- `LoginComponent` - `/login` route
- `RegisterComponent` - `/register` route
- `ForgotPasswordComponent` - `/forgot-password` route
- `TwoFactorAuthComponent` - `/privacy-security/two-factor-authentication` route
- `TwoFactorAuthEnterComponent` - `/2fa/enter` route
- `ChangePasswordComponent` - `/privacy-security/change-password` route

---

## 2. API Endpoints

### 2.1 User Login
**Endpoint**: `/rest/user/login`
**Method**: POST
**Authentication**: None

#### Request Payload
```json
{
  "email": "string (required)",
  "password": "string (required)"
}
```

#### Response Schema (Success - 200)
```json
{
  "authentication": {
    "token": "string (JWT)",
    "umail": "string (user email)",
    "bid": "number (basket ID)"
  }
}
```

#### Response Schema (2FA Required - 401)
```json
{
  "status": "totp_token_required",
  "data": {
    "tmpToken": "string (temporary token for 2FA)"
  }
}
```

#### Response Schema (Failure - 401)
```json
"Invalid email or password."
```

---

### 2.2 User Registration
**Endpoint**: `/api/Users`
**Method**: POST
**Authentication**: None

#### Request Payload
```json
{
  "email": "string (required)",
  "password": "string (required, 5-40 chars)",
  "passwordRepeat": "string (required, must match password)",
  "securityQuestion": "number (question ID, required)",
  "securityAnswer": "string (required)"
}
```

#### Response Schema (Success - 201)
```json
{
  "data": {
    "id": "number",
    "email": "string",
    "role": "string"
  }
}
```

#### Response Schema (Validation Error - 400)
```json
{
  "errors": [
    {
      "field": "string",
      "message": "string"
    }
  ]
}
```

---

### 2.3 Password Reset
**Endpoint**: `/rest/user/reset-password`
**Method**: POST
**Authentication**: None

#### Request Payload
```json
{
  "email": "string (required)",
  "answer": "string (security answer, required)",
  "new": "string (new password, required)",
  "repeat": "string (repeat password, required)"
}
```

#### Response Schema (Success - 200)
```json
{
  "user": {
    "id": "number",
    "email": "string"
  }
}
```

#### Response Schema (Failure - 401)
```
"Wrong answer to security question."
```

OR

```
"Password cannot be empty."
```

OR

```
"New and repeated password do not match."
```

---

### 2.4 Change Password (Authenticated)
**Endpoint**: `/rest/user/change-password`
**Method**: GET
**Authentication**: Bearer Token (required)

#### Query Parameters
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| current | string | Yes | Current password |
| new | string | Yes | New password (5-40 chars) |
| repeat | string | Yes | Repeat new password |

#### Response Schema (Success - 200)
```json
{
  "user": {
    "id": "number",
    "password": "string (hashed)"
  }
}
```

#### Response Schema (Failure - 401)
```
"Current password is not correct."
```

OR

```
"Password cannot be empty."
```

OR

```
"New and repeated password do not match."
```

---

### 2.5 Two-Factor Authentication Status
**Endpoint**: `/rest/2fa/status`
**Method**: GET
**Authentication**: Bearer Token (required)

#### Response Schema (Setup Not Complete - 200)
```json
{
  "setup": false,
  "secret": "string (TOTP secret)",
  "email": "string",
  "setupToken": "string"
}
```

#### Response Schema (Setup Complete - 200)
```json
{
  "setup": true
}
```

---

### 2.6 Two-Factor Authentication Verify
**Endpoint**: `/rest/2fa/verify`
**Method**: POST
**Authentication**: None

#### Request Payload
```json
{
  "tmpToken": "string (from login response)",
  "totpToken": "string (6-digit TOTP)"
}
```

#### Response Schema (Success - 200)
```json
{
  "authentication": {
    "token": "string (JWT)",
    "umail": "string",
    "bid": "number"
  }
}
```

#### Response Schema (Failure - 401)
```
(empty body)
```

---

### 2.7 Two-Factor Authentication Setup
**Endpoint**: `/rest/2fa/setup`
**Method**: POST
**Authentication**: Bearer Token (required)

#### Request Payload
```json
{
  "password": "string (current password)",
  "setupToken": "string (from /2fa/status)",
  "initialToken": "string (6-digit TOTP from authenticator)"
}
```

#### Response Schema (Success - 200)
```
(empty)
```

#### Response Schema (Failure - 401)
```
(empty)
```

---

### 2.8 Two-Factor Authentication Disable
**Endpoint**: `/rest/2fa/disable`
**Method**: POST
**Authentication**: Bearer Token (required)

#### Request Payload
```json
{
  "password": "string (current password)"
}
```

#### Response Schema (Success - 200)
```
(empty)
```

---

## 3. UI Elements

### 3.1 Login Page (`/login`)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| Email Input | `#email` | CSS |
| Password Input | `#password` | CSS |
| Login Button | `#loginButton` | CSS |
| Remember Me Checkbox | `#rememberMe` | CSS |
| Show/Hide Password Button | `button[aria-label*="password"]` | CSS |
| Forgot Password Link | `a[routerLink="/forgot-password"]` | CSS |
| Error Message | `.error` | CSS |
| Google Login Button | `#loginButtonGoogle` | CSS |
| Register Link | `#newCustomerLink a` | CSS |

#### User Interaction Flows
1. **Standard Login Flow**
   - Navigate to `/login`
   - Enter email in `#email`
   - Enter password in `#password`
   - Click `#loginButton`
   - Verify redirect or error message

2. **Show/Hide Password Flow**
   - Enter password in `#password`
   - Click show password button
   - Verify password is visible
   - Click hide password button
   - Verify password is masked

3. **2FA Login Flow**
   - Enter credentials for 2FA-enabled account
   - Verify redirect to `/2fa/enter`
   - Enter 6-digit TOTP code
   - Click submit button
   - Verify successful login

#### Expected States After Actions
| Action | Expected State |
|--------|----------------|
| Login success | Redirect to home/basket |
| Login failure | Error message displayed |
| 2FA required | Redirect to `/2fa/enter` |
| Empty email | Validation error below field |
| Empty password | Validation error below field |
| Remember me checked | Session persists longer |

---

### 3.2 Registration Page (`/register`)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| Email Input | `#emailControl` | CSS |
| Password Input | `#passwordControl` | CSS |
| Repeat Password Input | `#repeatPasswordControl` | CSS |
| Security Question Dropdown | `select[name="securityQuestion"]` | CSS |
| Security Answer Input | `#securityAnswerControl` | CSS |
| Register Button | `#registerButton` | CSS |
| Password Strength Indicator | `app-password-strength` | CSS |
| Already Customer Link | `#alreadyACustomerLink a` | CSS |
| Show Password Advice Toggle | `mat-slide-toggle` | CSS |

#### User Interaction Flows
1. **Registration Flow**
   - Navigate to `/register`
   - Enter email
   - Enter password (observe strength indicator)
   - Confirm password
   - Select security question
   - Answer security question
   - Click register button
   - Verify redirect to login or home

2. **Password Strength Flow**
   - Toggle password advice
   - Enter various passwords
   - Verify strength indicator changes

#### Expected States After Actions
| Action | Expected State |
|--------|----------------|
| Registration success | Redirect to login with success |
| Email already exists | Error message displayed |
| Password too short | Validation error shown |
| Passwords don't match | Validation error shown |
| Missing security answer | Validation error shown |

---

### 3.3 Forgot Password Page (`/forgot-password`)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| Email Input | `#email` | CSS |
| Security Question Answer | `#securityAnswer` | CSS |
| New Password Input | `#newPassword` | CSS |
| Repeat New Password Input | `#newPasswordRepeat` | CSS |
| Reset Button | `#resetButton` | CSS |
| Confirmation Message | `.confirmation` | CSS |
| Error Message | `.error` | CSS |

#### User Interaction Flows
1. **Password Reset Flow**
   - Navigate to `/forgot-password`
   - Enter email address
   - Verify security question is displayed
   - Enter answer to security question
   - Enter new password
   - Confirm new password
   - Click reset button
   - Verify confirmation message

---

### 3.4 Two-Factor Auth Enter Page (`/2fa/enter`)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| TOTP Token Input | `#totpToken` | CSS |
| Submit Button | `#totpSubmitButton` | CSS |
| Error Message | `.two-factor-error` | CSS |

#### User Interaction Flows
1. **2FA Verification Flow**
   - Navigate to `/2fa/enter` (after login with 2FA account)
   - Enter 6-digit TOTP from authenticator app
   - Click submit button
   - Verify redirect to home/basket

---

### 3.5 Two-Factor Auth Setup Page (`/privacy-security/two-factor-authentication`)

#### Key Page Locators
| Element | Locator | Type |
|---------|---------|------|
| Current Password Input | `#currentPasswordSetup` | CSS |
| Initial Token Input | `#initialToken` | CSS |
| Setup Button | `#setupTwoFactorAuth` | CSS |
| Disable Button | `#disableTwoFactorAuth` | CSS |
| QR Code | `qr-code` | CSS |
| Success Message | `#2fa-setup-successfully` | CSS |
| Error Message | `.error` | CSS |

#### User Interaction Flows
1. **Enable 2FA Flow**
   - Navigate to 2FA setup page
   - View QR code for authenticator setup
   - Enter current password
   - Enter initial TOTP token
   - Click setup button
   - Verify success message

2. **Disable 2FA Flow**
   - Navigate to 2FA setup page
   - Enter current password
   - Click disable button
   - Verify 2FA is disabled

---

## 4. Security Considerations

1. The login endpoint uses raw SQL queries (vulnerable to SQL injection - intentional for security testing)
2. Passwords are hashed using MD5 before comparison (known vulnerability)
3. 2FA uses TOTP with 30-second windows
4. JWT tokens are used for session management

### Application Domain
- Default domain: `juice-sh.op`
- Configurable via `config.get<string>('application.domain')`
