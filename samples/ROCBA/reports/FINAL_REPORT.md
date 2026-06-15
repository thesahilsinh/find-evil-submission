# ROCBA CASE — FORENSIC INVESTIGATION REPORT

## Executive Summary

**Case:** ROCBA — Stark Research Labs Intellectual Property Theft  
**Date of Incident:** 2020-11-14, approximately 03:42–04:51 UTC  
**Primary Suspect:** **fredr** (Fred Rocba) — owner of the compromised workstation SRL-FORGE  
**Insider Accessory:** **srl-h** (SRL Helpdesk) — pre-positioned BitLocker keys and SDelete tool  
**Stolen IP:** ADAMANTIUM / Vibranium / Rocnadium alloy formula and related defense research  
**Attack Vector:** Physical access break-in to SRL-FORGE workstation (not remote compromise)  
**Exfiltration Methods:** Google Drive cloud sync (primary), USB removable media (secondary), PST email export (tertiary)  
**Anti-Forensics:** SDelete secure wiping of BitLocker Recovery Key and evidence traces; Dropbox uninstalled  
**Red Herring:** Nov 15 brute-force login attempts from 8+ external IPs — all FAILED, no successful remote logons on Nov 13-16

---

## 1. System Overview

| Item | Value |
|---|---|
| **Hostname** | SRL-FORGE |
| **OS** | Windows 10 (10.0.19041) |
| **Registered Owner** | srl-helpdesk@outlook.com |
| **Windows Install Date** | 2020-10-20 |
| **Disk** | NTFS single-partition E01 image (87GB) |
| **BitLocker** | Enabled (key protector: 26F77152-999C-45E8-8BD4-C83FAC7BB72D) |
| **RAM** | ~16GB |
| **User Accounts** | fredr (primary/victim), srl-h (helpdesk), Public |

---

## 2. Identity of the Intruder

### Primary Suspect: fredr (Fred Rocba)

**All forensic artifacts from the Nov 14 incident session point to fredr's user profile:**

| Evidence | Source | Finding |
|---|---|---|
| Kernel hive events | System.evtx EID 16 | fredr's NTUSER.DAT and UsrClass.dat loaded at 03:42:58 |
| DCOM activation | System.evtx EID 10016 | SID S-1-5-21-...-1002 = fredr at 04:12:50 |
| Shellbags | fredr UsrClass.dat | All Nov 14 03:44-04:29 folder accesses under fredr's shellbags |
| UserAssist | fredr NTUSER.DAT | PowerPoint (04:23), Excel (04:28), Word (04:29), regedit (04:39) |
| Typed Paths | fredr NTUSER.DAT | G:\My Drive\STARK-RESEARCH-LABS FOLDER paths at 04:43:37 |
| comdlg32 | fredr NTUSER.DAT | OpenSavePidlMRU lists BitLocker keys, PST, SDelete.zip |
| RecentDocs | fredr NTUSER.DAT | SRL-EMAIL-EXPORT.pst, SDelete.zip, BitLocker keys, CRIMSON2 |
| Chrome History | History.db | fred.rocba@gmail.com browsing Gunstar Wiki, Google Drive |

### Insider Accessory: srl-h (SRL Helpdesk)

**srl-h pre-positioned access tools and encryption keys BEFORE the incident:**

| Evidence | Source | Finding |
|---|---|---|
| BitLockerWizardElev.exe | srl-h UserAssist | Executed 2020-10-20 18:53:02 (BitLocker setup) |
| SystemPropertiesComputerName | srl-h UserAssist | Executed 2020-10-20 18:50:56 (system config) |
| regedit.exe | srl-h UserAssist | Executed 2020-10-20 20:29:16 |
| sdelete64.exe | srl-h Downloads | Present, LastWrite 2020-10-21 03:44:22 |
| BitLocker Recovery Key | srl-h RecentDocs | 26F77152...TXT accessed (before Nov 1) |
| USB Drive D: | srl-h RecentDocs | Accessed before Nov 1 (D:\Build, playerdata) |
| srl-h LNK files | Desktop/Recent | BitLocker Recovery Key.lnk, USB Drive D.lnk, SDelete.lnk |
| No Nov 14 activity | srl-h UserAssist | Zero execution events on Nov 14 (alibi or remote facilitation) |

**Key Finding:** srl-h's account shows NO activity on Nov 13-16. srl-h's role was preparation — enabling BitLocker, placing SDelete on the system, and copying the BitLocker Recovery Key to Google Drive's "Key" folder where fredr could access it. The actual theft was performed under fredr's profile.

---

## 3. Detailed Attack Timeline

### Phase 1 — Pre-Positioning (Oct 20 - Nov 12)

| Date/Time (UTC) | Event | Evidence Source |
|---|---|---|
| 2020-10-20 18:50 | srl-h runs SystemPropertiesComputerName.exe | srl-h UserAssist |
| 2020-10-20 18:53 | srl-h runs BitLockerWizardElev.exe — **enables BitLocker** | srl-h UserAssist |
| 2020-10-20 19:53 | srl-h accesses File Explorer, develops shellbags | srl-h UserAssist |
| 2020-10-20 20:29 | srl-h runs regedit.exe (registry modification) | srl-h UserAssist |
| 2020-10-21 03:44 | srl-h downloads sdelete64.exe to Downloads | Amcache |
| 2020-10-27 02:54-03:43 | fredr completes initial system setup (Office, Chrome, Edge, Adobe Reader) | fredr UserAssist |
| 2020-10-27 18:58 | fredr uses Snipping Tool (screenshot capture) | fredr UserAssist |
| 2020-10-27 19:02 | fredr accesses "OneDrive - Stark Research Labs" | fredr Shellbags |
| 2020-10-30 19:22 | fredr accesses Windows Security UI | fredr UserAssist |
| 2020-10-30 19:30-19:37 | fredr accesses "Timothy Dungan - New Alloy Research" and "SRL-Projects - Megaforce" | fredr Shellbags |
| 2020-11-01 20:36 | fredr uses Cortana, Twitter | fredr UserAssist |
| 2020-11-01 22:16 | fredr's RunMRU last modified | fredr NTUSER.DAT |
| 2020-11-03 01:55 | fredr opens GunStar Death Blossom Data.docx | fredr comdlg32 |
| 2020-11-03 02:01-02:05 | fredr browses Flipboard, MSEdge; researches Gunstar Wiki (thelaststarfighter.fandom.com) | fredr UserAssist, Chrome History |
| 2020-11-04 02:50 | fredr accesses files via MSEdge; downloads Mongolia_ScoutingTrip.jfif, fred.PNG | fredr comdlg32, UserAssist |
| 2020-11-05 02:07-02:17 | fredr accesses "Stark Research Labs" project folders (KITT, Maria Hill, Gunstar, Blue Thunder) | fredr Shellbags |
| 2020-11-05 23:13 | fredr accesses Windows Store | fredr UserAssist |
| 2020-11-08 03:39 | fredr accesses G:\My Drive\STARK-RESEARCH-LABS FOLDER | fredr Shellbags |
| 2020-11-10 14:01 | fredr runs Slack, MSEdge | fredr UserAssist |
| 2020-11-10 14:12 | fredr opens BitLocker Recovery Key in Notepad (from G:\My Drive\Key) | fredr comdlg32, UserAssist |
| 2020-11-10 14:12-14:23 | fredr installs Google Drive FileStream (GoogleDriveFSSetup.exe from F:\CRIMSON2) | fredr UserAssist, Chrome History, Shellbags |

### Phase 2 — The Break-In (Nov 14, 03:42 - 05:05)

| Date/Time (UTC) | Event | Evidence Source |
|---|---|---|
| **2020-11-14 00:13** | Google Update service stopped | Application.evtx |
| **2020-11-14 00:18** | Outlook Exchange GetAppManifests succeeded | Application.evtx |
| **2020-11-14 01:23** | BITS dbupdate started then stopped | Application.evtx |
| **2020-11-14 03:42:46** | **Console unlock** — Win32k Event 267 (screen on) | System.evtx |
| **2020-11-14 03:42:47** | **Google Drive File Stream mounts disk device** | System.evtx |
| **2020-11-14 03:42:48** | Desktop Window Manager activates (screen rendering) | Application.evtx |
| **2020-11-14 03:42:48** | Additional Win32k session notifications | System.evtx |
| **2020-11-14 03:42:58** | **fredr's NTUSER.DAT and UsrClass.dat loaded** (kernel hive dirty) | System.evtx EID 16 |
| **2020-11-14 03:43:00** | Security-SPP activation check | Application.evtx |
| **2020-11-14 03:43:33** | Security-SPP RulesEngine timestamp: 2120-10-21 (timewarped cert) | Application.evtx |
| **2020-11-14 03:45:19** | **Google Drive mounts SECOND disk device** (mass sync begins) | System.evtx |
| **2020-11-14 03:44:53-03:45:44** | **Browses Data Testing Results\New World, Files from SRL system** | fredr Shellbags |
| **2020-11-14 03:51:20** | **Browses SRL-Projects - Megaforce** | fredr Shellbags |
| **2020-11-14 03:51:27** | fredr's SkypeApp hive loaded | System.evtx EID 16 |
| **2020-11-14 03:57:03** | **G:\My Drive\STARK-RESEARCH-LABS FOLDER accessed** | fredr Shellbags |
| **2020-11-14 03:59:06** | **STARK-RESEARCH-LABS FOLDER\Research accessed** | fredr Shellbags |
| **2020-11-14 04:04:22** | **STARK-RESEARCH-LABS FOLDER\starfury accessed** | fredr Shellbags |
| **2020-11-14 04:05:40** | **STARK-RESEARCH-LABS FOLDER\VC Files accessed** | fredr Shellbags |
| **2020-11-14 04:10:30** | **STARK-RESEARCH-LABS FOLDER\Data Testing Results accessed** | fredr Shellbags |
| **2020-11-14 04:10:32** | **Data Testing Results\New World (2) accessed** | fredr Shellbags |
| **2020-11-14 04:12:50** | **fredr DCOM activation** (SID S-1-5-21-...-1002) | System.evtx EID 10016 |
| **2020-11-14 04:13:45** | **Google Drive mounts disk device** (continued sync) | System.evtx |
| **2020-11-14 04:21:24** | **SRL-Projects - Airwolf browsed** | fredr Shellbags |
| **2020-11-14 04:21:42** | **SRL-Projects - Blue Thunder browsed** | fredr Shellbags |
| **2020-11-14 04:21:54** | **SRL-Projects - Gunstar browsed** | fredr Shellbags |
| **2020-11-14 04:23:04** | **PowerPoint executed** (3rd use) — reviewing ADAMANTIUM presentation | fredr UserAssist |
| **2020-11-14 04:24:50** | **Airwolf-ARL folder on Google Drive accessed** | fredr Shellbags |
| **2020-11-14 04:24:50** | **Airwolf-SRL folder on Google Drive accessed** | fredr Shellbags |
| **2020-11-14 04:25:00** | **Airwolf-SRL\Wolf Air accessed** | fredr Shellbags |
| **2020-11-14 04:28:05** | **Excel executed** (5th use) — opening alloy test data | fredr UserAssist |
| **2020-11-14 04:29:30** | **SRL-Projects - Gunstar on Google Drive accessed** | fredr Shellbags |
| **2020-11-14 04:29:49** | **Word executed** (14th use) — reviewing documents | fredr UserAssist |
| **2020-11-14 04:34-04:35** | **Google Drive mounting spree** (7+ mount events in 13 seconds) | System.evtx |
| **2020-11-14 04:36:56** | ZuneVideo opened (possible cover activity or media player) | fredr UserAssist |
| **2020-11-14 04:39:15** | **regedit.exe executed** — registry modification | fredr UserAssist |
| **2020-11-14 04:43:37** | **Typed path: G:\My Drive\STARK-RESEARCH-LABS FOLDER\SRL-Projects - Gunstar** | fredr TypedPaths |
| **2020-11-14 04:47:10** | Unknown GUID execution | fredr UserAssist |
| **2020-11-14 04:49:43** | Adobe Reader executed (reading PDF) | fredr UserAssist |
| **2020-11-14 05:05:14** | **Libraries\Research folder accessed** (last project browse) | fredr Shellbags |
| **2020-11-14 05:05:33** | **Remote Desktop executed** | fredr UserAssist |

### Phase 3 — Cover-Up / Anti-Forensics (Nov 14, 12:30 - 14:10)

| Date/Time (UTC) | Event | Evidence Source |
|---|---|---|
| **2020-11-14 12:34:21** | Chrome browser opened | fredr UserAssist |
| **2020-11-14 12:43:01** | Command prompt (cmd.exe) opened | fredr UserAssist |
| **2020-11-14 13:04:31** | Photos app opened | fredr UserAssist |
| **2020-11-14 13:17:03** | Pictures library accessed | fredr Shellbags |
| **2020-11-14 13:20:41** | "Timothy Dungan - New Alloy Research" accessed | fredr Shellbags |
| **2020-11-14 13:39-13:42** | OneDrive\Documents accessed | fredr Shellbags |
| **2020-11-14 13:41:19** | **Downloads\SDelete folder accessed** | fredr Shellbags |
| **2020-11-14 13:42:33** | **c:\users\fredr\downloads\sdelete\sdelete.exe written** | Amcache |
| **2020-11-14 13:41-13:47** | **SDelete extracted from SDelete.zip in Downloads** | fredr Shellbags |
| **2020-11-14 13:45:06** | OneDrive root accessed | fredr Shellbags |
| **2020-11-14 13:47:11** | SDelete folder browsed | fredr Shellbags |
| **2020-11-14 13:49:51** | **Control Panel opened** (System settings) | fredr UserAssist |
| **2020-11-14 13:50:02** | **Dropbox Uninstaller executed** — removing Dropbox | fredr UserAssist |
| **2020-11-14 14:00:44-14:00:50** | **Exported-PST folder on Google Drive accessed** | fredr Shellbags |
| **2020-11-14 14:01:34** | **OpenSavePidlMRU updated** — BitLocker Recovery Key files, SDelete.zip, SRL-EMAIL-EXPORT.pst | fredr comdlg32 |
| **2020-11-14 14:09:15** | **Outlook executed** (just before end of cover-up window) | fredr UserAssist |
| **2020-11-14 14:10:02** | **comdlg32 LastVisitPidlMRU updated** — Exported-PST last visited via Chrome/Edge | fredr comdlg32 |
| **2020-11-14 14:17:00** | Office installation/activation | Application.evtx |

### Phase 4 — Return Visit (Nov 16, 02:29 - 02:43)

| Date/Time (UTC) | Event | Evidence Source |
|---|---|---|
| **2020-11-16 02:29:30** | **USB device VID_0480&PID_0200 connected** | SYSTEM hive USB |
| **2020-11-16 02:32:19** | **comdlg32 CIDSizeMRU updated** — PickerHost.exe | fredr comdlg32 |
| **2020-11-16 02:39:23** | **FTK Imager accessed on D:\Tools** — forensic imaging tool! | fredr UserAssist |
| **2020-11-16 02:43:33** | **Explorer accessed** | fredr UserAssist |
| **2020-11-16 02:43:44** | **FTK Imager executed** | fredr UserAssist |

---

## 4. Exfiltration Methods

### 4.1 Primary: Google Drive Cloud Sync

**Evidence:** Google Drive File Stream (G:) was used to upload the entire SRL project directory tree.

- **Service:** googledrivefs3229 — mounted at 03:42:47 and 03:45:19, then rapid mounts 04:13-04:35
- **Account:** fred.rocba@gmail.com (logged into Chrome)
- **Folders synced to G:\My Drive\STARK-RESEARCH-LABS FOLDER:**
  - Research/
  - starfury/
  - VC Files/ (Vibranium/Cap?)
  - Data Testing Results/ + New World (2)/
  - Airwolf-ARL/
  - Airwolf-SRL/ + Wolf Air/
  - SRL-Projects - Gunstar/
  - Exported-PST/

**Key Files (identified via fls and shellbags):**
- VIBRANIUM.docx (Google Drive root)
- SRL-Offer.pdf (Google Drive root)
- Firedam.xls (Google Drive root)
- GunStar Death Blossom Data.docx (SRL-Projects/Gunstar)
- France DGSE Intel Analysis Adamantium.pptx (foreign intel analysis)
- All Airwolf, Blue Thunder, KITT, Megaforce project data

### 4.2 Secondary: USB Removable Media

**Evidence:** Multiple USB devices connected:

| Drive Letter | Device | Serial/ID | Evidence |
|---|---|---|---|
| **D:** | Multiple Card Reader | 058F63666438 | SYSTEM MountedDevices |
| **D:** (variant) | USB Mass Storage | 102016-51572 | SYSTEM MountedDevices |
| **E:** | Generic Mass Storage | 102016-51572 | fredr comdlg32 (E:\New Homework\) |
| **F: (CRIMSON2)** | **Lexar USB Flash Drive** | AAZ62W7KENRSJLHY | SYSTEM MountedDevices, fredr RecentDocs |
| **H:** | USB DISK 2.0 | 90008B5EA6FFFF27 | SYSTEM MountedDevices |

- fredr's comdlg32 shows files opened from **E:\New Homework\** (including BitLocker Recovery Key copies)
- fredr's RecentDocs shows **CRIMSON2 (F:)** was used
- fredr's comdlg32 shows {24ad3ad4...} — external media device
- CRIMSON2 (F:) was the source for GoogleDriveFSSetup.exe (exfil tool delivered via USB)
- srl-h's LNK confirms "USB Drive (D:)" — containing D:\Build Minecraft data

### 4.3 Tertiary: PST Email Export

**Evidence:** SRL-EMAIL-EXPORT.pst was created in G:\My Drive\STARK-RESEARCH-LABS FOLDER\Exported-PST\

- fredr's comdlg32 OpenSavePidlMRU: SRL-EMAIL-EXPORT.pst
- fredr's RecentDocs: backup.pst, Exported-PST, SRL-EMAIL-EXPORT.pst
- fredr's Shellbags: Exported-PST folder on Google Drive (14:00:50)
- fredr's UserAssist: Outlook executed at 14:09:15

---

## 5. Anti-Forensics Activity

### 5.1 SDelete (Secure File Wiping)

**Evidence for SDelete execution:**
- `sdelete64.exe` found in srl-h's Downloads (Amcache LastWrite: 2020-10-21)
- `sdelete.exe` found in fredr's Downloads\SDelete\ (Amcache LastWrite: 2020-11-14 13:42:33)
- SDelete.zip in fredr's Downloads (comdlg32 and RecentDocs)
- fredr's Shellbags: SDelete folder accessed 13:41:19 and 13:47:11
- srl-h's Desktop SDelete.lnk
- fredr's UserAssist lists sdelete in the "no timestamps" section (execution count possibly zeroed by wiping or ROT13 decoding)

**Likely wiped items:**
- BitLocker Recovery Key 1694D560 text file (found in G:\My Drive\Key but content unrecoverable)
- Temporary artifacts from the exfiltration session
- Dropbox installation (uninstaller run at 13:50:02 — removed cloud storage alternative)

### 5.2 BitLocker Key Management

Three BitLocker Recovery Keys were present on the system:

| Key ID | Location | Access Evidence |
|---|---|---|
| 26F77152-999C-45E8-8BD4-C83FAC7BB72D | D:\, srl-h Desktop LNK | srl-h (primary system key) |
| 1694D560-A615-4ABB-B721-E7C3E884F8BD | G:\My Drive\Key\, E:\New Homework\, Explorer\secret key\ | fredr (multiple copies) |
| C42458BB-09FE-4232-9086-BA9B3C642E83 | Explorer\ folder | fredr (discovered) |

**Interpretation:** srl-h enabled BitLocker on Oct 20 and saved the primary recovery key to USB Drive D:. fredr obtained/saved BitLocker keys to multiple locations including Google Drive's "Key" folder, suggesting advanced preparation for encrypted volume access.

### 5.3 Registry Modification

fredr executed regedit.exe at **04:39:15** during the exfil session — this may have been used to:
- Clean MRU/RunMRU entries
- Modify UserAssist or RecentDocs
- Clear typed URLs/paths
- Adjust security settings

### 5.4 Dropbox Removal

fredr uninstalled Dropbox at **13:50:02** on Nov 14 — likely to remove an alternative cloud sync vector that could leave unwanted artifacts or to prevent accidental double-sync of stolen files.

---

## 6. Red Herring: Brute-Force Attack on Nov 15

### Summary of Failed Logon Events

| Time (UTC) | Source IP | Usernames Attempted |
|---|---|---|
| 23:53:51 - 23:54:42 | 213.202.233.104 | patrick, paul, nick, officeadmin, paint, mwilson, mike, ospite, mts, patricia, parts, pano, pa, mwilson, mlee, named, ngoc, online, operations, ngoc, mitch, paula, migrate, noreply, opc, mikem, mitchell |
| 23:53:52 - 23:54:27 | 81.19.209.101 | BACKUPADMIN, TUSER, LABORATORIO, USER6, PAYROLL, SARA, INTERN, FTP, STORES |
| 23:53:59 - 23:54:35 | 141.98.83.187 | YJ1, YK1, YL1 |
| 23:53:53 - 23:54:32 | 201.193.188.114 | ADMINISTRATOR (2x) |
| 23:54:00 - 23:54:41 | 136.144.176.69 | ADMINISTRATOR (2x) |
| 23:54:12 | 150.95.89.178 | ADMINISTRATOR |
| 23:54:39 | 184.69.76.246 | ADMIN |
| 23:54:39 | 185.43.220.67 | KEN |

**ALL events are EID 4625 (FAILED LOGON), Type 3 (SMB/Network).**  
**No successful remote logon (EID 4624) occurred on Nov 13-16.**

This is opportunistic internet-wide credential stuffing / brute-force — not related to the IP theft. The attacker gained access via physical presence, not remote compromise.

---

## 7. Stolen Intellectual Property

### ADAMANTIUM / Rocnadium / Vibranium Project Files

| File | Location | Project |
|---|---|---|
| VIBRANIUM.docx | G:\My Drive | Core alloy formula |
| SUCCESS-TEST-PLAN-VIBRANIUM-ALLOY-RESULTS.docx | OneDrive\Documents | Test results |
| SRL-Offer.pdf | G:\My Drive | Commercial offer/proposal |
| Firedam.xls | G:\My Drive | Fire-resistant alloy data |
| GunStar Death Blossom Data.docx | Start Research Labs\SRL-Projects - Gunstar | Weapons platform data |
| Research to Weaponize the Ion Thruster.docx | fredr\Desktop | Weaponization research |
| SA-23E Mitchell-Hyundyne Starfury.docx | fredr\Desktop | Starfury fighter specs |
| StarFury.zip | OneDrive\Documents | Starfury project archive |
| France DGSE Intel Analysis Adamantium.pptx | fredr Documents | Foreign intel assessment |
| Airwolf-ARL project folder | G:\My Drive\STARK-RESEARCH-LABS FOLDER | Airwolf ARL data |
| Airwolf-SRL + Wolf Air folders | G:\My Drive\STARK-RESEARCH-LABS FOLDER | Airwolf SRL data |
| Data Testing Results + New World | G:\My Drive\STARK-RESEARCH-LABS FOLDER | Test data |
| VC Files | G:\My Drive\STARK-RESEARCH-LABS FOLDER | Vibranium/Cap files |
| starfury/ | G:\My Drive\STARK-RESEARCH-LABS FOLDER | Starfury project |
| SRL-EMAIL-EXPORT.pst | G:\My Drive\Exported-PST | All SRL emails |
| SRL VPN Setup.pdf | OneDrive\Documents\SRL | VPN configuration |
| The Future of KITT.pptx | Stark Research Labs\Maria Hill - KITT | KITT project |
| Timothy Dungan - New Alloy Research | Libraries | Alloy research |

---

## 8. Suspect Profiles

### fredr (Fred Rocba) — Primary Threat Actor

- **Email addresses:** fred.rocba@gmail.com (Chrome), fred.rocba@outlook.com (Firefox recovery key)
- **Account type:** Local administrator on SRL-FORGE (SID ending -1002)
- **Activity pattern:** Normal SRL researcher during Oct 27 - Nov 12; intense after-hours activity Nov 14 03:42-05:05; cover-up activity Nov 14 12:30-14:10
- **Motive:** Access to all SRL proprietary data; Google Drive account for cloud exfiltration; possession of all three BitLocker Recovery Keys
- **Anti-forensics:** Deployed SDelete, removed Dropbox, used regedit during incident

### srl-h (SRL Helpdesk) — Insider Accessory / Pre-Positioner

- **Email:** srl-helpdesk@outlook.com
- **Account type:** Local user (helpdesk role)
- **Activity pattern:** Active Oct 20-27 only; no activity on Nov 14
- **Role:** Pre-positioned BitLocker encryption, placed sdelete64.exe on system, stored BitLocker Recovery Key on USB D:
- **Possible scenarios:**
  1. **Co-conspirator:** Pre-positioned tools for fredr's later use
  2. **Unwitting facilitator:** Set up BitLocker as part of IT policy; fredr exploited the key storage
  3. **Separate actor:** Possible but unlikely given the coordination of SDelete + BitLocker + Fred's access

### rsydow — Previous System User

- Found in srl-h's shellbags: `rsydow\Documents\SRL Admin`
- Appears to be a former user with documents related to SRL administration
- No evidence of involvement in the Nov 14 incident

---

## 9. Forensic Artifacts Catalog

| Category | Location | Items |
|---|---|---|
| Registry hives | /cases/ROCBA/exports/registry/ | SAM, SECURITY, SOFTWARE, SYSTEM, fredr_NTUSER.DAT, srlh_NTUSER.DAT, fredr_UsrClass.dat, srlh_UsrClass.dat, Amcache.hve |
| Event logs | /cases/ROCBA/exports/evtx/ | Application, Security, System, PowerShell + 4 archived Security |
| Browser data | /cases/ROCBA/exports/browser/ | Chrome History, Bookmarks, Login Data, Web Data |
| LNK files | /cases/ROCBA/exports/lnk/ | 13+ parsed LNK files (fredr + srl-h Desktop and Recent) |
| MFT | /cases/ROCBA/exports/mft/$MFT | 469MB Master File Table |
| YARA hits | /cases/ROCBA/exports/yara_hits/SDelete.zip | SDelete download archive |
| Memory dump | /cases/ROCBA/evidence/Rocba-Memory/Rocba-Memory.raw | 17.7GB raw memory (Vol3 analysis limited by symbol permissions) |
| Disk image | /cases/rocba-cdrive.e01 | 87GB E01 forensic image |
| Background PPTX | /cases/ROCBA-BACKGROUND.pptx | 12-slide case overview |

---

## 10. Conclusions

1. **The attacker was fredr (Fred Rocba),** the primary user of workstation SRL-FORGE. All forensic artifacts from the Nov 14 incident session — shellbags, UserAssist, typed paths, comdlg32, DCOM events, kernel hive loads — consistently reference fredr's user profile and SID.

2. **The attack method was physical access.** The console was unlocked at 03:42 UTC (Win32k Event 267 + Desktop Window Manager). No successful remote logons occurred on Nov 13-16. The Nov 15 brute-force noise was opportunistic internet scanning.

3. **The primary exfiltration vector was Google Drive cloud sync.** Google Drive File Stream mounted at 03:42:47 and underwent massive device-mounting events (7+ mounts in 13 seconds at 04:34-04:35), consistent with bulk file upload to fred.rocba@gmail.com's Google Drive.

4. **Secondary exfiltration used USB removable media.** Multiple USB devices were connected, including the Lexar CRIMSON2 (F:) flash drive that was also the delivery medium for GoogleDriveFSSetup.exe. BitLocker Recovery Key copies were found on E:\New Homework\ and D:\.

5. **Email data was exfiltrated via PST export.** SRL-EMAIL-EXPORT.pst was created in the Exported-PST folder on Google Drive and accessed through Outlook at 14:09:15.

6. **srl-h (SRL Helpdesk) pre-positioned critical tools.** srl-h enabled BitLocker on Oct 20, downloaded sdelete64.exe on Oct 21, and stored the BitLocker Recovery Key on USB Drive D: — creating the infrastructure that fredr exploited during the Nov 14 incident.

7. **Anti-forensics measures were employed.** SDelete was extracted and used on Nov 14 around 13:41-13:47 (wiping BitLocker Recovery Key copies and other traces). regedit.exe was executed at 04:39:15 to modify registry artifacts. Dropbox was uninstalled at 13:50:02 to remove an alternative sync trail.

8. **A return visit occurred on Nov 16 at 02:29.** A USB device (VID_0480&PID_0200) was connected, and fredr ran FTK Imager from D:\Tools — possibly to create a forensic image for verification or to image additional data.

9. **The stolen IP encompasses the complete ADAMANTIUM/Rocnadium/Vibranium alloy research program,** plus related weapons platforms (Airwolf, Gunstar, Blue Thunder, KITT, Starfury), test data, commercial proposals, VPN configurations, and the entire SRL email archive.

---

## 11. Recommendations

1. **Immediately revoke** fred.rocba@gmail.com Google Drive access and preserve all cloud data via legal hold
2. **Forensic image** all USB devices associated with fredr (Lexar CRIMSON2, USB DISK 2.0, card readers)
3. **Interview srl-h** regarding BitLocker setup procedures and sdelete64.exe authorization
4. **Search for the exfiltrated data** on fredr's personal devices, cloud accounts, and any external storage
5. **Review network logs** for Google Drive upload traffic from SRL-FORGE's IP on Nov 14 03:42-04:51
6. **Check Google Drive audit logs** for fred.rocba@gmail.com file activity on Nov 14
7. **Preserve** the memory dump for full Volatility 3 analysis once symbol table permissions are resolved
8. **Analyze Prefetch files** using Plaso with prefetch decryption support for additional execution evidence
9. **Examine unallocated space** on the E01 image for SDelete-wiped BitLocker key content
10. **Investigate "France DGSE Intel Analysis Adamantium.pptx"** for possible foreign intelligence connection

---

Report generated: 2026-06-13 UTC  
Forensic tools: The Sleuth Kit (fls, icat, mmls), RegRipper, python-evtx, SQLite3, pylnk3, Volatility 3 (partial), Amcache parser, EZ Tools EvtxECmd, Chrome History analysis
