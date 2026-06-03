# Juice Shop Robot Framework Automation

E2E test automation for OWASP Juice Shop using Robot Framework with Browser and Request libraries.

## About the Project

The web application under test is [OWASP Juice Shop](https://github.com/juice-shop/juice-shop), an open-source project on GitHub. It is a mature, enterprise-level web application featuring a complete e-commerce business workflow including user authentication, product browsing, shopping cart management, checkout process, order tracking, and account management.

This project focuses on UI testing and contains automated E2E UI test cases covering three main modules:

- **Auth Module** - User authentication, login, registration, 2FA, password reset
- **Cart Module** - Shopping cart operations, product management, quantity control
- **Checkout Module** - Checkout flow, address management, payments, coupons

## Tech Stack

| Component | Library/Framework |
|-----------|-------------------|
| Test Framework | Robot Framework |
| UI Automation | Browser Library (Playwright) |
| API Testing | Request Library |
| Language | Python |

## Prerequisites

- Python 3.9+
- Node.js (for Playwright)
- Docker (optional, for Juice Shop)

## Setup

### 1. Clone the repository
```bash
git clone https://github.com/JinXu1122/juice-shop-robotframework-automation.git
cd juice-shop-robotframework-automation
```

### 2. Start Juice Shop (Docker)
```bash
docker run -d -p 3000:3000 --name juice-shop bkimminich/juice-shop
```

Or run without Docker - ensure Juice Shop is accessible at http://localhost:3000

### 3. Create virtual environment and install dependencies
```bash
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate

pip install robotframework robotframework-browser robotframework-requests
rfbrowser init
```

## Running Tests

```bash
# Run all tests
robot tests/

# Run specific test file
robot tests/checkout.robot
robot tests/cart.robot
robot tests/auth.robot

# Run specific test case
robot -t "TC-CHK-001*" tests/checkout.robot

# Run with results directory
robot -d results tests/

# Dry run (validate syntax only)
robot --dryrun tests/

# Using tags
robot --include HappyPath tests/
robot --include Authentication tests/
robot --exclude E2E tests/
```

## Project Structure

```
juice-shop-robotframework-automation/
├── docs/
│   └── UI_Test_Plan.xlsx          # Manual test cases
├── locators/                       # UI element locators
│   ├── auth_locators.py
│   ├── cart_locators.py
│   ├── checkout_locators.py
│   └── common_locators.py
├── resources/                      # Shared keywords
│   ├── auth_keywords.resource      # Auth module keywords
│   ├── cart_keywords.resource     # Cart module keywords
│   ├── checkout_keywords.resource # Checkout module keywords
│   └── common.resource           # Common utilities
├── tests/                        # Test cases
│   ├── auth.robot               # TC-AUTH-001 to TC-AUTH-011
│   ├── cart.robot               # TC-CART-001 to TC-CART-006
│   └── checkout.robot           # TC-CHK-001 to TC-CHK-009
└── results/                     # Test outputs (gitignored)
```

## Test Cases

### Auth Module (11 tests)

| ID | Name | Description |
|----|------|-------------|
| TC-AUTH-001 | Standard User Login | Login with valid credentials |
| TC-AUTH-002 | Invalid Login Credentials | Wrong password / unregistered email |
| TC-AUTH-003 | Registration Success | New user registration |
| TC-AUTH-004 | Registration - Existing Email | Duplicate email rejection |
| TC-AUTH-005 | Registration - Password Mismatch | Client-side validation |
| TC-AUTH-006 | Successful Password Reset | Reset via security question |
| TC-AUTH-007 | Login With 2FA Enabled | TOTP authentication |
| TC-AUTH-008 | Login With Invalid 2FA Token | Invalid TOTP rejection |
| TC-AUTH-009 | Change Password | Authenticated password change |
| TC-AUTH-010 | Remember Me Session Persistence | Session persistence |
| TC-AUTH-011 | Logout Clears Session | Session termination |

### Cart Module (6 tests)

| ID | Name | Description |
|----|------|-------------|
| TC-CART-001 | Add Item to Empty Cart | Add product to empty cart |
| TC-CART-002 | Increase/Decrease Item Quantity | Quantity +/- controls |
| TC-CART-003 | Remove Item via Trash Icon | Remove item from cart |
| TC-CART-004 | Add Exceeding Stock Limit | Out of stock validation |
| TC-CART-005 | Add Exceeding User Limit | Per-user limit validation |
| TC-CART-006 | View Basket Items Total and Bonus Points | Basket calculations |

### Checkout Module (9 tests)

| ID | Name | Description |
|----|------|-------------|
| TC-CHK-001 | Add New Address | Multiple delivery addresses |
| TC-CHK-002 | Delivery Method Select | Select delivery method |
| TC-CHK-003 | Add Payment Card | Add new payment card |
| TC-CHK-004 | Apply Valid Coupon | Valid coupon application |
| TC-CHK-005 | Apply Invalid Coupon | Invalid coupon rejection |
| TC-CHK-006 | Standard Checkout Flow | Complete E2E checkout |
| TC-CHK-007 | Order Summary UI Calc | Price calculation verification |
| TC-CHK-008 | View Order History | View past orders |
| TC-CHK-009 | Back Navigation | State transition back |

## Key Libraries

### Browser Library (Playwright)
Used for UI automation across all modules - clicking, filling forms, verifying elements.

### Request Library
Used for API-level operations (e.g., creating test users, setting up 2FA secrets) before UI testing.


