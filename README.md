# PowerShell Automation Portfolio
**Identity Lifecycle • Governance Visibility • Operational Automation**

This repository contains a curated set of PowerShell scripts designed to demonstrate structured automation within Microsoft 365 and Windows environments.

Each script reflects practical, repeatable workflows implemented to improve identity management, licensing clarity, storage hygiene, and operational consistency.

---

## Purpose

To demonstrate automation patterns that:

- Standardize new user provisioning
- Improve Microsoft 365 license visibility
- Reduce storage-related incidents
- Support clean and repeatable migrations
- Introduce modular configuration practices

---

## 📁 Repository Structure

### desktop_cleanup_windows/

- `desktop_cleanup.ps1`  
  Organizes desktop files into structured folders by type and date.  
  Useful for migrations, storage cleanup, and user environment standardization.

- `desktop_restore.ps1`  
  Restores archived desktop files from structured backup directories.

---

### Identity & Governance Scripts

| Script Name                          | Description                                                                 |
|--------------------------------------|-----------------------------------------------------------------------------|
| `new_user_provision.ps1`             | Creates a Microsoft 365 user, assigns licenses, and adds required group membership. |
| `m365_licensing_group_audit.ps1`     | Exports user licensing and group membership data to support governance and cost review. |
| `global_vars.ps1`                    | Centralized configuration file storing reusable variables for provisioning workflows. |

---

## 🛠 Technologies Used

- PowerShell 7+
- Microsoft Graph SDK
- Exchange Online Management
- Windows File System Automation
- Microsoft 365 / Entra ID

---

## Portfolio Note

All scripts are sanitized and designed for demonstration purposes.  
No tenant-specific identifiers or confidential information are included.

---

## Author

Crafted with precision by  
**Amiel Terry**  
Arcane Systems LLC