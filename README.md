# Attendance Tracker — Project Setup

This repository contains `setup_project.sh`, a Bash script that bootstraps an `attendance_tracker_{suffix}` project folder with required files and configuration.

## Overview

The script:

- Creates:
  - `attendance_tracker_{suffix}/attendance_checker.py`
  - `attendance_tracker_{suffix}/Helpers/assets.csv`
  - `attendance_tracker_{suffix}/Helpers/config.json`
  - `attendance_tracker_{suffix}/reports/reports.log`
- Optionally updates `warning` and `failure` thresholds in `Helpers/config.json`
- Runs a Python 3 health check
- Handles SIGINT (Ctrl+C) by archiving and removing an incomplete project folder

## How to run

1. Make the script executable (one-time):

```bash
chmod +x setup_project.sh
```

2. Run the script from the repository root:

```bash
./setup_project.sh
```

The script will prompt for a short suffix and create a directory named `attendance_tracker_{suffix}`, then walk through configuration options.

## Testing the archive-on-interrupt feature

To test the archive-and-cleanup behavior, press Ctrl+C while the script is running. The script will:

1. Create an archive named `attendance_tracker_{suffix}_archive.tar.gz` in the repository root
2. Delete the incomplete `attendance_tracker_{suffix}` folder

Verify the archive contents:

```bash
tar -tzf attendance_tracker_{suffix}_archive.tar.gz | head
# Expect entries like: attendance_tracker_{suffix}/attendance_checker.py
```

## Notes

- The script uses `sed` to edit `Helpers/config.json` in-place.
- The script checks for `python3` but does not install it.


## Video Link
https://drive.google.com/file/d/1W-SvrgEzTu9cXmGbWBmvelexb5qYMfOf/view?usp=sharing
