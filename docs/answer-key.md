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
| Complete groups | 3 groups of four EAPOL frames |
| Recovered key | `dictionary` |
| Pairwise cipher | CCMP/AES |

1. CCMP protects traffic, but WPA2-Personal still derives the PMK
   deterministically from SSID and password. The captured MIC checks guesses.
2. TKIP changed to CCMP and WPA information elements changed to RSN. The PSK
   candidate-verification concept remained available offline.
3. No. A list only succeeds if it contains the correct candidate or generates
   it through a rule. A random long value has an infeasible search space.

## Exercise 3

| Observation | Expected answer |
|---|---|
| SSID | `WPA3-Network` |
| SAE Commit frames | 2 |
| SAE Confirm frames | 2 |
| EAPOL frames | 4 |
| Offline hash written | No |

1. WPA3 still uses a four-way handshake to install traffic keys after SAE.
   Its presence does not mean the PMK is password-plus-SSID derived.
2. SAE's PMK also depends on ephemeral exchange secrets. A passive observer
   cannot reconstruct the association PMK from only a guessed password.
3. Password strength still matters because an attacker can attempt guesses
   actively, users may reuse the password elsewhere, transition modes can
   expose WPA2 behavior, and implementations can contain flaws.

## Comparison

| Property | WPA1 Personal | WPA2 Personal | Pure WPA3-SAE |
|---|---|---|---|
| Authentication evidence visible passively | Yes | Yes | Yes |
| Password candidate testable passively | Yes | Yes | No |
| Legacy TKIP used | Yes | No | No |
| CCMP used in fixture | No | Yes | Yes |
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
