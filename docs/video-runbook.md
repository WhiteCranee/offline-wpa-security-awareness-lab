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
./scripts/inspect-frames.sh wpa2
./scripts/exercise-wpa2.sh
```

Before testing the candidate list, show Beacon frame 7 and expand its RSN
information. Point out pairwise suite type 4 (CCMP-128), AKM type 2 (PSK), and
that PMF is not required in this fixture.

Then filter on `eapol` and expand frames 50, 51, 53, and 54. Show:

1. M1 carries the ANonce and has Key ACK but no MIC.
2. M2 carries the SNonce and MIC.
3. M3 has Key ACK, MIC, Install, Secure, and protected key data.
4. M4 has MIC and Secure with zero key-data length.
5. Replay counter 1 pairs M1/M2; replay counter 2 pairs M3/M4.

State that M1-M4 are analyst labels inferred from these fields.
`eapol.type == 3` only means EAPOL-Key and does not mean M3.

Expected candidate-test result is the same lab key. Explain that CCMP
materially improves traffic protection over TKIP, but it does not make a
predictable WPA2 PSK safe from offline candidate testing after suitable
handshake evidence has been obtained.

The capture has twelve EAPOL frames, representing three handshake sequences.
All four messages are useful for teaching, but a candidate check does not
always require a complete four-message sequence.

## Segment 4: WPA3-SAE

Run:

```bash
./scripts/inspect-frames.sh wpa3
./scripts/exercise-wpa3.sh
```

First show Beacon frame 1. Point out pairwise suite type 4 (CCMP-128), AKM
type 8 (SAE), and that PMF is capable and required. The absence of PSK AKM is
evidence that the fixture is pure SAE rather than transition mode.

Next walk through the protocol timeline:

1. Frames 5 and 7 are SAE Commit messages using group 19. Expand the scalar
   and finite-field element and explain that these are public protocol values.
2. Frames 9 and 11 are SAE Confirm messages.
3. Frames 13 and 15 are Association Request and Response.
4. Frames 17, 19, 21, and 23 are EAPOL M1-M4 for session-key installation.
5. The interleaved ACK control frames only confirm radio delivery.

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
2. SAE establishes the PMK; EAPOL still follows to derive and install the PTK.
3. The EAPOL MIC proves possession of the SAE-derived PMK, but a passive
   observer cannot recompute that PMK for each password guess.
4. The publicly known password `abcdefgh` cannot reconstruct the recorded
   shared secret by itself because private random values are unavailable.
5. A weak password still matters for active guessing, password reuse,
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
