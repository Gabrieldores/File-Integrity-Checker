# Log Integrity Checker (FIM Tool)

Project Link: https://roadmap.sh/projects/file-integrity-checker

A lightweight **File Integrity Monitoring (FIM)** utility developed in Bash. This tool ensures the security and integrity of sensitive data by using cryptographic hashing (**SHA-256**) to detect unauthorized modifications or tampering in log files.

##  Purpose

In Information Security, log files are the "black box" of a system. Attackers often attempt to modify or delete logs to hide their activities. This tool allows security administrators to create a "digital fingerprint" (baseline) of files and verify their integrity regularly.

## Features

* **Recursive Scanning:** Monitor individual files or entire directories.
* **SHA-256 Hashing:** Uses a collision-resistant cryptographic algorithm.
* **Persistent Database:** Stores file signatures in a secure local file for comparison.
* **Change Detection:** Reports exactly when a file has been modified.
* **Update Management:** Allows for manual baseline updates when logs are legitimately rotated or modified.

##  Installation

1.  **Clone or download** the script to your Linux environment.
2.  **Grant execution permissions:**
    ```bash
    chmod +x integrity-check.sh
    ```

## Usage

### 1. Initialize (Create Baseline)
Computes and stores the initial hashes for a file or directory.
```bash
./integrity-check.sh init /var/log
2. Check Integrity
Compares the current state of files against the stored baseline.

Bash
./integrity-check.sh check /var/log/syslog
Status: Unmodified – File is safe.

Status: MODIFIED – Potential tampering detected!

3. Update Baseline
Updates the stored hash for a specific file after a legitimate change.

Bash
./integrity-check.sh update /var/log/syslog
📝 Example Output
Bash
> ./integrity-check.sh init /var/log
Hashes for directory '/var/log' stored successfully.

> ./integrity-check.sh check /var/log/auth.log
Status: Unmodified

> # Manual modification of the file...
> ./integrity-check.sh check /var/log/auth.log
Status: MODIFIED (Warning: Possible tampering detected!)
Original: 5e884898da28047151d0...
Current:  e3b0c44298fc1c149afb...
Security Implementation Details
Permission Hardening: The tool automatically sets the hash database (.file_hashes.db) permissions to 600, ensuring only the owner can read or modify the signatures.

Path Integrity: Uses robust path handling to prevent errors with special characters or spaces in filenames.