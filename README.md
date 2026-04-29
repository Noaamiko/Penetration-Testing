# Penetration-Testing
Automated network scanner and penetration testing tool written in Bash
# Automated Network Scanner & Pentest Tool 🛡️
**Developed by:** Noam Shafir

A comprehensive **Bash**-based automation tool designed for the key phases of a Network Penetration Test. This script streamlines host discovery, service enumeration, vulnerability research, and credential testing into a single, efficient workflow.

---

## 🚀 Key Features

*   **Host Discovery:** Rapidly identifies live hosts within a specified CIDR range using Nmap ping scans.
*   **Service Enumeration:** Performs deep port scanning with service version detection (Banner Grabbing).
*   **Vulnerability Assessment:** Automatically identifies known CVEs using Nmap Scripting Engine (NSE) vulnerability categories.
*   **Automated Brute Force:** Executes targeted credential attacks against identified services (like SSH, FTP, and RDP) using Hydra.
*   **Exploit Research:** Queries the Exploit-DB offline database via Searchsploit based on discovered service versions.
*   **Reporting & Archiving:** Generates a structured workspace, summarizes findings, and compresses all logs into a ZIP archive for easy delivery.

---

## 🛠️ Tech Stack & Requirements

The script integrates industry-standard security tools (typically found on **Kali Linux**):
*   **Language:** Bash Scripting
*   **Scanning:** Nmap
*   **Exploitation:** Hydra, Searchsploit
*   **Archiving:** Zip

---

## ⚙️ Installation & Usage

1. **Clone the repository:**
   ```bash
   git clone https://github.com
   cd Penetration-Testing
   ```

2. **Grant execution permissions:**
   ```bash
   chmod +x pentest.sh
   ```

3. **Run with Root privileges:**
   ```bash
   sudo ./pentest.sh
   ```

---

## 📊 Scan Workflow

The script follows a logical attack path:
`Root Check` ➔ `Host Discovery` ➔ `Full Scan` ➔ `Brute Force (WEAK)` ➔ `Searchsploit` ➔ `Reporting` ➔ `Cleanup/Zip`

---

## ⚠️ Disclaimer

This project is for **educational and ethical hacking purposes only**. Usage of this tool for attacking targets without prior mutual consent is illegal. The developer assumes no liability and is not responsible for any misuse or damage caused by this program.
