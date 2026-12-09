# TTD Mobile – iOS Carrier Bundle (Beta 1.0.0)

> **Android version:** see [android/README.md](android/README.md).

Carrier bundle for **TTD Mobile**, an Austrian MVNO on **Magenta Telekom AT** (PLMN **232-03**).
TTD Mobile SIMs are told apart from Magenta's own SIMs by the Service Provider Name (SPN) **"TTD Mobile"**.

> **Status: draft / beta.** This bundle is **unsigned**. iOS only applies carrier bundles that Apple has
> signed and delivers through its carrier update service, so this package is for review and submission
> to Apple. You cannot install it on a normal iPhone yourself.

> **Unofficial draft.** This repository is not made, signed or distributed by Apple or Magenta Telekom.
> The `com.apple.` bundle ID only follows Apple's naming pattern for carrier bundles.
> The Android files are not made or distributed by Google or the Android Open Source Project either.

---

## Folder layout

```
TTD Mobile CarrierBundle Beta 1.0.0/
├── README.md                       ← this file
├── build-ipcc.ps1                  ← validates the plists and builds the .ipcc
├── .gitignore                      ← keeps built .ipcc files out of git
├── android/                        ← Android version (carrier config, APNs, carrier ID, overlays)
└── Payload/
    └── TTDMobile_at.bundle/
        ├── Info.plist              ← bundle identity (ID, name, version, min. iOS)
        ├── version.plist           ← build metadata
        └── carrier.plist           ← the actual carrier configuration
```

An `.ipcc` file is a plain ZIP archive that contains `Payload/<Name>.bundle/`. The build script creates
`TTDMobile_at_1.0.0.ipcc` next to this README.

### Build

```powershell
powershell -ExecutionPolicy Bypass -File .\build-ipcc.ps1
```

The script checks that all three plists are valid XML, lists every placeholder value still in `carrier.plist`, and zips
`Payload/` into the `.ipcc`.

---

## Bundle identity

| File | Key | Value |
|---|---|---|
| Info.plist | `CFBundleIdentifier` | `com.apple.TTDMobile_at` (Apple's naming: `com.apple.<Carrier>_<country>`) |
| Info.plist | `CFBundleName` / `CFBundleDisplayName` | TTD Mobile |
| Info.plist | `CFBundlePackageType` | `BNDL` |
| Info.plist | `CFBundleShortVersionString` / `CFBundleVersion` | 1.0.0 |
| Info.plist | `MinimumOSVersion` | 18.0 (needed for RCS) |
| version.plist | `ProjectName` / `BuildVersion` | TTDMobile_at / 1 |

---

## What carrier.plist configures

### Identity and status bar
- `CarrierName` **TTD Mobile**, home country `at`, MCC 232 / MNC 03, SPN **TTD Mobile**.
- `SupportsNITZ`: the phone takes its time and time zone from the network.
- `StatusBarImages` (text only, no logo images): shows **TTD Mobile** both for our own name and for the
  name that Magenta's cells broadcast, so customers always see the TTD brand.
- On Wi-Fi Calling the status bar shows **TTD Wi-Fi Call**.

### Mobile data (APNs)

| Purpose | APN | Login | Auth | IP | Type |
|---|---|---|---|---|---|
| Internet + MMS | `ttd-internet.net` | `TTD Mobile` / `TTD` | PAP | IPv4v6 | default, mms |
| Personal Hotspot | `ttd-hotspot.net` | `TTD Mobile` / `TTD` | PAP | IPv4v6 | dun |
| VoLTE / VoWiFi / SMS / RCS | `ims` | – | – | IPv4v6 | ims |
| LTE attach | *(blank = network default)* | – | – | IPv4v6 | – |

Users can see and edit the APN, MMS and hotspot settings (`AllowEDGEEditing` and related keys).

### MMS
MMSC `https://mms.ttd-mobile.net/`, no proxy, max. 300 KB per message, images scaled to 1600 × 1600,
group MMS on.

### Messaging
SMS over IMS, RCS (iOS 18+), SMS fallback when iMessage can't be delivered.

### Voice
- **VoLTE:** supported, on by default, switch visible, also abroad.
- **Wi-Fi Calling:** supported, **off until the user enables it**, also abroad.
  ePDG `epdg.epc.mnc003.mcc232.pub.3gppnetwork.org` (the 3GPP default address for 232-03).
  No emergency address needed (Austria has no E911-style requirement).
- **Voicemail:** none (no number, no Voicemail tab, no Visual Voicemail).
- Call settings shown: call forwarding, call waiting, caller ID.

### 5G
- 5G NSA and 5G SA on. Options under *Mobile Data Options → Voice & Data*: 5G Auto / 5G On / LTE / 3G / 2G,
  default **5G Auto**. A separate **5G Standalone** switch is shown and on by default.
- Network icon (first match wins):

  | Icon | When |
  |---|---|
  | **5G UC** | on band n78 (3.5 GHz) |
  | **5G+** | 2 or more 5G carriers combined (NR-CA) |
  | **5G** | any other 5G connection |
  | **LTE+** | 2 or more LTE carriers combined |
  | **LTE** | plain LTE |

- The 5G icon only appears while 5G is actually connected, not when an LTE cell just advertises it.

### Roaming
EU "roam like at home" for the EU-27 plus Iceland, Liechtenstein and Norway. Data roaming itself stays off
until the user turns it on (iOS default).

### eSIM
eSIM only (no physical SIM), eSIM Quick Transfer on. Needs a GSMA TS.43 entitlement server and an SM-DP+.

### Emergency
- **AT-Alert** (EU-Alert / cell broadcast) channels 4370–4397: national alert always on; extreme danger,
  severe danger, missing person and information can be switched off; test alerts off by default.
- Emergency numbers: 112, 122 (fire), 133 (police), 144 (ambulance), 140 (mountain rescue), 128 (gas).

### Carrier services and links
- Kundenservice, Guthaben abfragen, Guthaben aufladen (Settings → Mobile Data → Carrier Services).
- **Mein TTD Mobile** account link and a **TTD Mobile Hilfe** bookmark.

---

## Open items (must be done before submission)

`carrier.plist` has no comments (like Apple's own bundles), so the open items are tracked here.
Run `build-ipcc.ps1`: it lists the placeholder values still in the file (`TODO-…`, `+43 1 0000000`).

| # | Item | Where | Who supplies it |
|---|---|---|---|
| 1 | Real customer-service hotline number | `CarrierServices` | TTD Mobile |
| 2 | Confirm USSD codes `*100#` / `*101#` | `CarrierServices` | Magenta |
| 3 | SM-DP+ address (**required**, bundle is eSIM-only) | `SMDPPlusAddress` | eSIM vendor |
| 4 | TS.43 entitlement server live at `entitlement.ttd-mobile.net` | `EntitlementServerURL` | TTD Mobile / vendor |
| 5 | APN auth type (PAP / CHAP / none) | `apns` | Magenta |
| 6 | Network name broadcast on 232-03 | `StatusBarImages` | test with a Magenta SIM |
| 7 | Account and help URLs exist | `MyAccountURL`, `CarrierBookmarks` | TTD Mobile |
| 8 | Check AT-Alert channel list against the current Austrian spec | `CellBroadcastConfig` | BMI / Magenta |

### What Magenta has to enable for TTD SIMs
Setting a key in the bundle does not switch a feature on in the network. These need host provisioning:
VoLTE, VoLTE roaming (IMS roaming agreements), Wi-Fi Calling (ePDG access), 5G SA for MVNO SIMs,
RCS (Jibe / host RCS), and SPN/GID-based routing of TTD SIMs.

---

## Verifying key names

Apple doesn't publish the carrier.plist format. The keys in `carrier.plist` fall into two groups:

- **Documented by the community** (e.g. The iPhone Wiki): `CarrierName`, `SupportsNITZ`,
  `StatusBarImages`, `apns`, `AllowEDGEEditing`, `MMS`, `ShowCallForwarding`, `ShowCallForwarded`,
  `ShowCallWaiting`, `ShowCallerID`, `MyAccountURL`, `MyAccountURLTitle`, `MNC`.
- **Best-effort names, must be verified.** iOS silently ignores keys it doesn't know, so a wrong name
  means that setting simply does nothing:
  - Identity: `OperatorNames`, `HomeCountryCode`, `MCC`, `SPN`, `StatusBarCarrierName`,
    `WiFiCallingStatusBarName`, and the second `StatusBarImages` entry (`Magenta T` is a guess at the
    name Magenta broadcasts)
  - Data: `AllowMMSEditing`, `AllowTetheringEditing`, `AllowsTethering`, `AttachAPN`, and inside `apns`:
    `auth-type`, `ip-type`, `roaming-ip-type`, `type`
  - MMS: the layout of the `MMS` dict, `GroupMessagingEnabled`
  - Messaging: `SMSOverIMS`, `SupportsRCS`, `AllowSMSFallbackForiMessage`
  - VoLTE / Wi-Fi Calling: `VoLTESupported`, `VoLTEEnabledByDefault`, `ShowVoLTESwitch`,
    `AllowVoLTERoaming`, `WiFiCallingSupported`, `WiFiCallingEnabledByDefault`, `ShowWiFiCallingSwitch`,
    `AllowWiFiCallingRoaming`, `ePDGAddress`, `WiFiCallingRequiresEmergencyAddress`
  - 5G: `Supports5GNSA`, `Supports5GSA`, `Show5GSwitch`, `VoiceAndDataOptions`,
    `DefaultVoiceAndDataOption`, `Show5GStandaloneSwitch`, `5GStandaloneEnabledByDefault`,
    `DataIndicatorRules`, `Show5GIconWhenNRAvailableOnly` (`false` = 5G icon only while 5G is connected)
  - Voicemail: `VoicemailNumber`, `ShowVoicemailTab`, `SupportsVisualVoicemail`
  - Services and links: `CarrierServices`, `CarrierBookmarks`
  - Roaming: `EURoamLikeHome`, `RoamLikeHomeCountries`
  - eSIM: `SupportsESIM`, `SupportsPhysicalSIM`, `SupportsESIMQuickTransfer`, `EntitlementServerURL`,
    `SMDPPlusAddress`
  - Emergency: `CellBroadcastConfig` (layout), `EmergencyNumbers`

How to check:
1. Get a current Apple bundle for Magenta AT (`Magenta_at.bundle`): on a Mac, from the iOS restore image
   (IPSW) under `System/Library/Carrier Bundles/iPhone/`, or from Apple's carrier update catalog.
2. Convert it to XML: `plutil -convert xml1 carrier.plist` on macOS, or on Windows with Python:
   `python -c "import plistlib; d=plistlib.load(open('carrier.plist','rb')); open('carrier.xml','wb').write(plistlib.dumps(d))"`
3. Compare each best-effort key above and fix names and structures.
4. Note: older bundles use an integer `type-mask` in `apns` instead of the readable `type` array.
   Use whichever the current Magenta bundle uses.

---

## How iOS picks this bundle

Apple maps a SIM to a bundle on its side, by MCC/MNC plus, for MVNOs, SPN, GID1 or IMSI range. The MCC,
MNC and SPN keys in this file document the intended match, but the actual mapping is set up by Apple when
the bundle is accepted. Tell Apple: **232-03, SPN "TTD Mobile"** (add GID1 if Magenta assigns one).

## Getting it signed

1. Close the open items above.
2. Join Apple's carrier program (through Magenta as the host network, or directly as an MVNO).
3. Submit the `.ipcc` / configuration; Apple reviews, signs and distributes it via the carrier
   settings update (Settings → General → About).

## Changelog

- **1.0.0 beta (Android)** – Added the Android version in `android/`: CarrierConfig XML, APN entries
  a proposed carrier ID entry, a 5G UC icon overlay, AT-Alert overlay and Austrian emergency numbers.
- **1.0.0 beta** – Moved files into `Payload/TTDMobile_at.bundle/`, added `StatusBarImages`, account link,
  help bookmark, `MinimumOSVersion`, build script and this README; removed all comments from `carrier.plist` (open items and key notes are in this README).
