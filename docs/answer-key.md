# Offline WPA Lab: Instructor Answer Key

## Environment Check

Expected counts:

| Capture | Frames | EAPOL frames | Checksum valid? |
|---|---:|---:|---|
| WPA1 | 587 | 4 | Yes |
| WPA2 | 499 | 12 | Yes |
| WPA3 | 24 | 4 | Yes |

Checksums establish that every student analyzes the intended, unmodified
fixture and make troubleshooting reproducible.

## Exercise 1

| Observation | Expected answer |
|---|---|
| SSID | `linksys` |
| AP address | `00:0b:86:c2:a4:85` |
| Station address | `00:13:ce:55:98:ef` |
| EAPOL frames | 4 |
| Recovered key | `dictionary` |

1. Aircrack-ng derives key material from each candidate and checks the
   resulting MIC. It does not decrypt a password field.
2. The correct value is in an eight-entry purpose-built list. The exercise
   demonstrates the verifier, not the time required for broad guessing.
3. WPA1 depends on deprecated TKIP and has protocol weaknesses and poor modern
   interoperability. It should not remain enabled as a compatibility mode.

## Exercise 2

| Observation | Expected answer |
|---|---|
| SSID | `linksys` |
| Pairwise cipher | Suite type 4, CCMP-128 (AES-based) |
| AKM | Suite type 2, PSK |
| PMF capable / required | No / No |
| Complete groups | 3 groups of four EAPOL frames |
| Recovered key | `dictionary` |

Beacon frame 7 supplies the RSN evidence. The first EAPOL-Key exchange is:

| Message | Frame | Direction | Replay | Nonce | MIC | Purpose |
|---|---:|---|---:|---|---|---|
| M1 | 50 | AP to station | 1 | ANonce | No | Starts PTK derivation |
| M2 | 51 | Station to AP | 1 | SNonce | Yes | Sends SNonce and proves PTK possession |
| M3 | 53 | AP to station | 2 | ANonce | Yes | Authenticates AP and sends protected key data |
| M4 | 54 | Station to AP | 2 | None | Yes | Confirms key installation |

The other complete exchanges are frames `89, 90, 92, 93` and
`339, 340, 343, 344`.

1. EAPOL type 3 identifies an EAPOL-Key frame, not its M number. Direction,
   Key ACK, Key MIC, Install and Secure flags, nonce use, replay counter, and
   key-data length distinguish M1-M4.
2. The observer has the SSID, AP and station addresses, ANonce, SNonce, and a
   MIC-bearing EAPOL frame. These values allow derivation of a candidate PMK
   and PTK and recalculation of the MIC.
3. CCMP protects traffic, but WPA2-Personal still derives the PMK
   deterministically from SSID and password. The captured MIC checks guesses.
4. TKIP changed to CCMP and WPA information elements changed to RSN. The PSK
   candidate-verification concept remained available offline.
5. No. A list only succeeds if it contains the correct candidate or generates
   it through a rule. A random long value has an infeasible search space.

## Exercise 3

| Observation | Expected answer |
|---|---|
| SSID | `WPA3-Network` |
| Pairwise cipher | Suite type 4, CCMP-128 (AES-based) |
| AKM | Suite type 8, SAE |
| PMF capable / required | Yes / Yes |
| SAE Commit frames | 2: frames 5 and 7 |
| SAE Confirm frames | 2: frames 9 and 11 |
| EAPOL frames | 4: frames 17, 19, 21 and 23 |
| Candidate-verification record written | No |

Expected timeline:

| Phase | Frames | Evidence and meaning |
|---|---|---|
| Beacon | 1 | SAE-only AKM, CCMP-128 and PMF required |
| SAE Commit | 5, 7 | Group 19 with public scalar and finite-field element |
| SAE Confirm | 9, 11 | Counter and confirm value prove shared-secret agreement |
| Association | 13, 15 | Station selects parameters; AP returns success |
| EAPOL M1-M4 | 17, 19, 21, 23 | Derives and installs PTK from the SAE-derived PMK |

1. Beacon frame 1 advertises AKM type 8 (SAE), not AKM type 2 (PSK), and both
   PMF Capable and PMF Required are set. A transition network would advertise
   both PSK and SAE AKMs.
2. The group, scalar, and finite-field element are public. The private random
   values required to derive the shared secret are not recoverable from a
   normal passive Commit/Confirm transcript.
3. WPA3 still uses a four-way handshake to install traffic keys after SAE.
   Its presence does not mean the PMK is password-plus-SSID derived.
4. Knowing a candidate password does not supply either peer's private random
   values, so the passive observer cannot derive the recorded SAE shared
   secret, PMK, PTK, or a candidate EAPOL MIC in the WPA2-PSK way.
5. Password strength still matters because an attacker can attempt guesses
   actively, users may reuse the password elsewhere, transition modes can
   expose WPA2 behavior, and implementations can contain flaws.

## Comparison

| Property | WPA1 Personal | WPA2 Personal | Pure WPA3-SAE |
|---|---|---|---|
| Authentication evidence visible passively | Yes | Yes | Yes |
| Password candidate testable passively | Yes | Yes | No |
| PMK established directly from PSK/passphrase and SSID | Yes | Yes | No |
| SAE Commit/Confirm used | No | No | Yes |
| EAPOL M1-M4 used | Yes | Yes | Yes |
| Legacy TKIP used | Yes | No | No |
| CCMP used in fixture | No | Yes | Yes |
| PMF required in fixture | No | No | Yes |
| Strong unique password recommended | Yes | Yes | Yes |

## Recommended Controls

Acceptable responses include:

1. Disable WPA1, TKIP, WEP, WPS, and obsolete compatibility modes.
2. Prefer pure WPA3-Personal where all clients support it.
3. Use a long, unique, randomly generated passphrase.
4. Avoid WPA2/WPA3 transition mode when it is no longer required.
5. Update access-point and client firmware.
6. Use WPA2-Enterprise or WPA3-Enterprise with appropriate certificate
   validation for managed organizations.
7. Separate guest, unmanaged, and internal devices.
8. Monitor configuration drift rather than attempting unauthorized radio tests.

## Key Teaching Point

Do not title the WPA3 segment "cracking a WPA3 handshake." The accurate result
is that the same passive workflow succeeds against weak WPA/WPA2 PSKs but does
not yield an offline password verifier for pure SAE.
