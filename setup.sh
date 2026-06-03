#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "==========================================================="
echo "   Setting up Robot Framework Environment for Juice Shop   "
echo "==========================================================="

# 1. Create a Python Virtual Environment
echo "[1/4] Creating Python virtual environment 'venv'..."
python3 -m venv venv

# 2. Activate the Virtual Environment
echo "[2/4] Activating virtual environment..."
source venv/bin/activate

# 3. Install Python Dependencies
echo "[3/4] Installing dependencies from requirements.txt..."
pip install --upgrade pip
pip install -r requirements.txt

# 4. Initialize Playwright for the Browser Library
echo "[4/4] Initializing Browser Library (Downloading Playwright binaries)..."
rfbrowser init

echo "==========================================================="
echo " Setup Complete! "
echo " To begin working, activate your environment using: "
echo " source venv/bin/activate "
echo "==========================================================="