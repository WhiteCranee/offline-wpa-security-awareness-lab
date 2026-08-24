# Video Runbook

## Editorial Position

Title suggestion: **Why Weak Wi-Fi Passwords Break WPA/WPA2, But WPA3 Changes
The Capture**

State at the beginning that all captures are public regression fixtures and no
radio is used. Keep the original SSIDs visible so the footage matches the
cryptographic records.

## Recording Preparation

From PowerShell:

```powershell
.\Start-Kali-Lab.ps1 -Distro kali-linux
```

Inside Kali:

```bash
./scripts/verify-fixtures.sh
```

Expected headline: all three SHA-256 checks pass.

For GUI footage, use the launcher above or start Wireshark through WSLg.
Increase terminal font size before recording.

## Segment 1: Define The Lab

Show:

- `fixtures/SOURCES.md`
- The immutable source commit
- `wordlists/lab-candidates.txt`

Say: "This tiny list is staged for a deterministic lesson. It does not claim
that every password is quickly recoverable."

Avoid saying that a capture contains the password.

## Segment 2: WPA1/TKIP

Run:

```bash
./scripts/exercise-wpa1.sh
```

Expected result:

```text
KEY FOUND! [ dictionary ]
```

Wireshark filter:

```text
eapol
```

Narration points:

1. Four EAPOL key frames are present.
2. The passphrase plus SSID derives a candidate PMK.
3. The MIC says whether the candidate is correct.
4. WPA1 also carries deprecated TKIP risk, but this demonstration is weak-PSK
   verification, not a TKIP packet-injection exploit.

## Segment 3: WPA2/CCMP

Run:

```bash
./scripts/exercise-wpa2.sh
```

Expected result is the same lab key. Explain that CCMP materially improves
traffic protection over TKIP, but it does not make a predictable WPA2 PSK safe
from offline candidate testing after a valid handshake has been obtained.

The capture has twelve EAPOL frames, representing three handshake sequences.

## Segment 4: WPA3-SAE

Run:

```bash
./scripts/exercise-wpa3.sh
```

Highlight:

```text
AUTHENTICATION (SAE): 4
not supported by hashcat/JtR
no hashes written to hash files
```

Wireshark filters:

```text
wlan.fixed.auth.alg == 3
```

```text
eapol
```

Narration points:

1. Two peers exchange SAE Commit and Confirm messages.
2. EAPOL still follows, but its PMK did not come directly from password plus
   SSID.
3. The publicly known password `abcdefgh` cannot validate a passive guess by
   itself because the association PMK includes ephemeral exchange material.
4. A weak password still matters for active guessing, password reuse,
   transition mode, and implementation risk.

## Segment 5: Remediation

End with:

1. Remove WPA1/TKIP and WEP.
2. Prefer pure WPA3, not indefinite WPA2/WPA3 transition mode.
3. Use unique random passphrases even with SAE.
4. Update access points and clients.
5. Use Enterprise authentication for managed environments where appropriate.

## Accuracy Guardrails

Use these phrases:

- "The tool tested candidates against a verifier."
- "The correct candidate was intentionally included in the lab list."
- "Pure SAE prevents this passive WPA2-style dictionary check."

Do not use these phrases:

- "The password is inside the handshake."
- "WPA2 encryption is broken."
- "WPA3 passwords can never be guessed."
- "EAPOL means the network is WPA2."
- "This proves all WPA passwords are easy to crack."
