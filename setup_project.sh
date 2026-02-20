#!/bin/bash

# Automated Attendance Tracker Project Setup
# Creates project structure, copies files, configures thresholds with sed,
# validates environment, and handles Ctrl+C interrupts.

set -e  # Exit on error

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Cleanup on Ctrl+C
cleanup() {
    echo ""
    echo "Script interrupted! Creating archive..."
    
    if [ -d "$PROJECT_PATH" ]; then
        archive_name="$(basename "$PROJECT_PATH")_archive.tar.gz"
        archive_dir="$(dirname "$PROJECT_PATH")"
        
        # Change to the parent directory and archive the project folder
        tar -C "$archive_dir" -czf "$archive_name" "$(basename "$PROJECT_PATH")"
        echo "Archive created: $archive_name"
        rm -rf "$PROJECT_PATH"
        echo "Incomplete directory removed."
    fi
    
    exit 1
}

# Register 'cleanup' to run on SIGINT (Ctrl+C)
trap cleanup SIGINT

echo "=== Attendance Tracker Setup ==="
echo ""

# Step 0 - Verify source files exist
echo "[Step 0/5] Checking source files..."
[ -f "$SCRIPT_DIR/attendance_checker.py" ] || { echo "Missing: attendance_checker.py"; exit 1; }
[ -f "$SCRIPT_DIR/helpers/assets.csv" ] || { echo "Missing: helpers/assets.csv"; exit 1; }
[ -f "$SCRIPT_DIR/helpers/config.json" ] || { echo "Missing: helpers/config.json"; exit 1; }
[ -f "$SCRIPT_DIR/reports/reports.log" ] || { echo "Missing: reports/reports.log"; exit 1; }
echo "  All source files found."
echo ""

# Step 1 - Get project name from the user
echo "[Step 1/5] Project name..."
read -p "  Enter suffix for attendance_tracker_{input}: " INPUT

# Ensure INPUT (suffix) is provided; exit if empty.
if [ -z "$INPUT" ]; then
    echo "Error: Suffix cannot be empty."
    exit 1
fi

# Sets Variables for the project name and path based on user input
PROJECT_NAME="attendance_tracker_${INPUT}"
PROJECT_PATH="$SCRIPT_DIR/$PROJECT_NAME"

# Abort if the target project directory already exists to avoid overwriting
if [ -d "$PROJECT_PATH" ]; then
    echo "Error: Directory $PROJECT_PATH already exists."
    exit 1
fi
echo ""

# Step 2 - Create structure and copy files
echo "[Step 2/5] Creating folders and copying files..."

mkdir -p "$PROJECT_PATH/Helpers"
mkdir -p "$PROJECT_PATH/reports"

cp "$SCRIPT_DIR/attendance_checker.py" "$PROJECT_PATH/attendance_checker.py"
cp "$SCRIPT_DIR/helpers/assets.csv" "$PROJECT_PATH/Helpers/assets.csv"
cp "$SCRIPT_DIR/helpers/config.json" "$PROJECT_PATH/Helpers/config.json"
cp "$SCRIPT_DIR/reports/reports.log" "$PROJECT_PATH/reports/reports.log"

echo "  Project structure created."
echo ""

# Step 3 - Configure thresholds
echo "[Step 3/5] Threshold configuration..."
read -p "  Update thresholds? (y/n): " CHOICE

if [ "$CHOICE" = "y" ] || [ "$CHOICE" = "Y" ]; then
    
    read -p "  Warning threshold (default 75): " WARNING
    read -p "  Failure threshold (default 50): " FAILURE
    
    # Use default if empty (when user presses Enter)
    WARNING=${WARNING:-75}
    FAILURE=${FAILURE:-50}
    
    # Validate numeric input and range
    if ! [[ "$WARNING" =~ ^[0-9]+$ ]] || [ "$WARNING" -gt 100 ]; then
        echo "Error: Warning must be a number between 0 and 100."
        exit 1
    fi
    
    if ! [[ "$FAILURE" =~ ^[0-9]+$ ]] || [ "$FAILURE" -gt 100 ]; then
        echo "Error: Failure must be a number between 0 and 100."
        exit 1
    fi
    
    # Update config.json using sed
    sed -i "s/\"warning\": [0-9]\+/\"warning\": $WARNING/" "$PROJECT_PATH/Helpers/config.json"
    sed -i "s/\"failure\": [0-9]\+/\"failure\": $FAILURE/" "$PROJECT_PATH/Helpers/config.json"
    
    echo ""
    echo "  Updated: warning=$WARNING%, failure=$FAILURE%"
else
    # Use defaults when the user chose not to update thresholds
    echo "  Skipped. Using defaults."
    echo "  warning=75%, failure=50%"
fi
echo ""

# Step 4 - Environment check
echo "[Step 4/5] Environment check..."

# Check if Python3 is installed
if python3 --version > /dev/null 2>&1; then
    echo "  Python3 is installed."
else
    echo "  Warning: Python3 not found."
fi
echo ""

# Step 5 - Validate structure
echo "[Step 5/5] Validating structure..."

# Verify if all expected files and directories exist in the new project structure
if [ -d "$PROJECT_PATH/Helpers" ] && \
   [ -d "$PROJECT_PATH/reports" ] && \
   [ -f "$PROJECT_PATH/attendance_checker.py" ] && \
   [ -f "$PROJECT_PATH/Helpers/assets.csv" ] && \
   [ -f "$PROJECT_PATH/Helpers/config.json" ] && \
   [ -f "$PROJECT_PATH/reports/reports.log" ]; then
    echo "  Structure verified."
else
    echo "Error: Structure validation failed."
    exit 1
fi

echo ""
echo "=== Setup Complete ==="
echo "Project: $PROJECT_PATH"
echo "Run: cd $PROJECT_NAME && python3 attendance_checker.py"

