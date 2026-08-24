# WPA2 And WPA3 Frame Analysis Guide

This guide explains which saved 802.11 frames matter, how to recognize them,
and what each one proves. It uses only the public fixtures included with this
repository.

## Start With The Labeled Timeline

Run this from the repository root:

```bash
./scripts/inspect-frames.sh all
```

The command extracts RSN advertisements, classifies EAPOL-Key messages as
M1-M4, labels SAE Commit and Confirm frames, and verifies that the expected
fixture sequences are present.

## Frame, Packet, And Protocol Layers

People often say "packet" for every captured item, but this lab primarily
examines IEEE 802.11 **frames**:

| Layer or object | Examples in this lab | Why it matters |
|---|---|---|
| 802.11 management frame | Beacon, Authentication, Association | Advertises and negotiates security |
| 802.11 control frame | ACK | Confirms radio delivery; not a handshake step |
| 802.11 data frame | Carries EAPOL | Transports key-management messages |
| EAPOL-Key message | M1, M2, M3, M4 | Derives, checks, and installs session keys |

An 802.11 ACK between two security messages is normal radio behavior. Do not
count ACK frames as SAE messages or four-way-handshake messages.

## The Four Questions To Ask

For any wireless authentication capture, work in this order:

1. **What did the AP advertise?** Inspect the Beacon's RSN information.
2. **How was the PMK established?** WPA2-PSK and WPA3-SAE differ here.
3. **How were session keys installed?** Both fixtures use EAPOL-Key M1-M4.
4. **What can a passive observer recompute?** This determines whether offline
   password-candidate testing is possible.

## Reading The RSN Advertisement

The Robust Security Network (RSN) information element in a Beacon describes
the cipher, authentication and key management (AKM) suites, and management
frame protection policy.

Important suite type values in these fixtures:

| RSN field | Value | Meaning |
|---|---:|---|
| Pairwise cipher | 4 | CCMP-128, which is AES-based |
| AKM | 2 | PSK, used by WPA2-Personal |
| AKM | 8 | SAE, used by WPA3-Personal |

Useful Wireshark filters:

```text
wlan.fc.type_subtype == 8
```

```text
wlan.rsn.akms.type == 2
```

```text
wlan.rsn.akms.type == 8
```

### Fixture Evidence

| Fixture | Beacon | Pairwise | AKM | PMF capable | PMF required |
|---|---:|---|---|---|---|
| WPA2 | 7 | CCMP-128 (4) | PSK (2) | No | No |
| WPA3 | 1 | CCMP-128 (4) | SAE (8) | Yes | Yes |

The WPA3 Beacon advertises SAE but not PSK and requires Protected Management
Frames (PMF). That is evidence that this is pure WPA3-SAE rather than
WPA2/WPA3 transition mode.

## WPA2-PSK: What Happens Before M1

For a WPA2 passphrase, the client and AP independently derive the same
Pairwise Master Key (PMK):

```text
PMK = PBKDF2-HMAC-SHA1(passphrase, SSID, 4096 iterations, 256 bits)
```

This formula applies to passphrases. A directly configured 256-bit raw PSK is
already the PMK and does not use passphrase PBKDF2.

The PMK is not transmitted. The four-way handshake combines it with public
session values to derive a Pairwise Transient Key (PTK). Conceptually, those
inputs include:

- AP and station MAC addresses
- The AP nonce (ANonce)
- The station nonce (SNonce)
- The previously established PMK

The PTK contains keys for integrity checking, key-data protection, and traffic
protection. These are commonly described as the KCK, KEK, and TK.

## WPA2 EAPOL-Key M1-M4

`eapol.type == 3` means **EAPOL-Key**. It does not mean message 3. M1-M4 are
analyst labels inferred from direction, Key Information flags, nonce use, key
data, and replay counters.

| Message | Direction | Important evidence | Meaning |
|---|---|---|---|
| M1 | AP to station | Key ACK set, MIC not set, ANonce | AP starts PTK derivation |
| M2 | Station to AP | MIC set, SNonce, key data present | Station proves PTK possession |
| M3 | AP to station | ACK, MIC, Install and Secure set | AP proves PTK possession and sends protected key data |
| M4 | Station to AP | MIC and Secure set, zero key-data length | Station confirms key installation |

Important Wireshark fields:

| Display-filter field | What to inspect |
|---|---|
| `eapol.keydes.replay_counter` | Pairs M1/M2 and M3/M4 and detects stale messages |
| `wlan_rsna_eapol.keydes.nonce` | Carries ANonce or SNonce where applicable |
| `wlan_rsna_eapol.keydes.mic` | Integrity proof in MIC-bearing messages |
| `wlan_rsna_eapol.keydes.key_info.key_ack` | Usually identifies AP-originated key messages |
| `wlan_rsna_eapol.keydes.key_info.key_mic` | Says whether the MIC field is meaningful |
| `wlan_rsna_eapol.keydes.key_info.install` | Requests installation of the pairwise key |
| `wlan_rsna_eapol.keydes.key_info.secure` | Signals progress to a secured association |
| `wlan_rsna_eapol.keydes.data_len` | Helps distinguish M2 from M4 in these fixtures |

Do not classify a message from only one flag. For example, the Secure flag can
be set on an M2 during a later exchange. Use the complete pattern.

### WPA2 Fixture Timeline

The fixture contains three complete exchanges:

| Exchange | M1 | M2 | M3 | M4 | Replay counters |
|---|---:|---:|---:|---:|---|
| 1 | 50 | 51 | 53 | 54 | 1, then 2 |
| 2 | 89 | 90 | 92 | 93 | 3, then 4 |
| 3 | 339 | 340 | 343 | 344 | 5, then 6 |

A complete four-message exchange is easiest to teach, but offline WPA/WPA2
candidate verification does not always require all four messages. A suitable
MIC-bearing message plus the required addresses, nonces, and EAPOL bytes can
be enough.

### Why WPA2 Enables Passive Candidate Testing

A passive observer has the SSID, addresses, ANonce, SNonce, and a MIC-bearing
EAPOL message. For each candidate passphrase, the observer can:

1. Derive a candidate PMK from the candidate and SSID.
2. Derive the candidate PTK from the public handshake inputs.
3. Recalculate the EAPOL MIC with the candidate KCK.
4. Compare it with the captured MIC.

A match validates the candidate. The password is not stored in or decrypted
from the capture.

## WPA3-SAE: The Additional Authentication Phase

Pure WPA3-Personal uses Simultaneous Authentication of Equals (SAE) to
establish the PMK before association and before EAPOL M1-M4.

Useful filters:

```text
wlan.fixed.auth.alg == 3
```

```text
wlan.fixed.sae_message_type == 1
```

```text
wlan.fixed.sae_message_type == 2
```

### WPA3 Fixture Timeline

| Frame | Direction | Protocol step | What to inspect |
|---:|---|---|---|
| 1 | AP to broadcast | Beacon | SAE AKM, CCMP, PMF required |
| 5 | Station to AP | SAE Commit | Group 19, scalar, finite-field element |
| 7 | AP to station | SAE Commit | Group 19, scalar, finite-field element |
| 9 | Station to AP | SAE Confirm | Send-confirm counter and confirm value |
| 11 | AP to station | SAE Confirm | Send-confirm counter and confirm value |
| 13 | Station to AP | Association Request | Selects SAE and CCMP parameters |
| 15 | AP to station | Association Response | Status success |
| 17 | AP to station | EAPOL M1 | ANonce and Key ACK |
| 19 | Station to AP | EAPOL M2 | SNonce and MIC |
| 21 | AP to station | EAPOL M3 | MIC, Install, Secure, protected key data |
| 23 | Station to AP | EAPOL M4 | MIC, Secure, zero key-data length |

Frames `4, 6, 8, 10, 12, 14, 16, 18, 20, 22, and 24` are 802.11 ACK
control frames. They confirm radio delivery but are not extra SAE or EAPOL
messages.

### SAE Commit

Each peer sends a Commit containing public protocol values:

- A finite cyclic group identifier
- A scalar
- A finite-field element

This fixture uses group 19, the NIST P-256 elliptic-curve group. The scalar and
element are visible, but they do not reveal the peer's private random values.

### SAE Confirm

Each peer sends a Confirm value demonstrating that it reached the same shared
secret. A success status and matching exchange let the peers derive the PMK.
The Confirm does not give a passive observer a value that can be recomputed
from only a password guess and the transcript.

### EAPOL Still Appears In WPA3

WPA3-SAE does not remove the four-way handshake. It changes how the PMK is
established:

```text
WPA2-PSK: passphrase + SSID -> PMK -> EAPOL M1-M4 -> PTK
WPA3-SAE: SAE Commit/Confirm -> PMK -> EAPOL M1-M4 -> PTK
```

The WPA3 EAPOL MIC proves that a peer possesses the SAE-derived PMK. A passive
observer cannot derive that PMK for each password guess, so the MIC is not a
WPA2-style passive password verifier.

This statement is scoped to a normal, protocol-compliant pure-SAE exchange.
Password quality still matters for active guessing, reuse, transition-mode
connections, implementation flaws, and side channels.

## WPA2 And WPA3 Compared

| Question | WPA2-Personal | Pure WPA3-SAE |
|---|---|---|
| What does the Beacon advertise? | PSK AKM type 2 | SAE AKM type 8 and PMF required |
| What establishes the PMK? | Password/SSID PBKDF2 or raw PSK | SAE password-authenticated exchange |
| Are Commit/Confirm frames present? | No | Yes, before association |
| Does EAPOL M1-M4 appear? | Yes | Yes |
| What does the EAPOL MIC prove? | Possession of PSK-derived PMK/PTK | Possession of SAE-derived PMK/PTK |
| Can a passive password guess recreate the PMK? | Yes, for a passphrase candidate | No, not from a normal pure-SAE transcript |
| Is a strong unique password still needed? | Yes | Yes |

In WPA2/WPA3 transition mode, an AP advertises both PSK and SAE AKMs. A client
that connects with PSK produces WPA2-style evidence, while a client that uses
SAE retains SAE's passive-guessing resistance. Do not assume that seeing WPA3
support means every connection used SAE.

## Practical Wireshark Workflow

1. Open the fixture and select a Beacon.
2. Expand **IEEE 802.11 wireless LAN management frame** and then **RSN
   information**.
3. Record pairwise cipher, AKM suite, and PMF capability/requirement.
4. For WPA3, filter `wlan.fixed.auth.alg == 3` and inspect Commit and Confirm.
5. Filter `eapol` and inspect Key Information, replay counter, nonce, MIC, and
   key-data length.
6. Compare your labels with `./scripts/inspect-frames.sh all`.

## Common Interpretation Errors

- `eapol.type == 3` means EAPOL-Key, not M3.
- An 802.11 ACK is not an authentication or key-handshake message.
- EAPOL in a WPA3 capture does not imply WPA2 authentication.
- A captured MIC is not the password.
- CCMP protects traffic but does not strengthen a predictable WPA2 passphrase.
- SAE prevents this passive verification workflow; it does not make weak
  passwords or flawed implementations harmless.
- Converter output is supporting evidence, not the cryptographic proof. First
  establish the advertised AKM and the source of the PMK.

## References

- [Aircrack-ng test fixtures](https://github.com/aircrack-ng/aircrack-ng/tree/115693aa2abf44616ed0272f8d450baa8793756c/test)
- [Wireshark display-filter reference: WLAN](https://www.wireshark.org/docs/dfref/w/wlan.html)
- [Wireshark display-filter reference: EAPOL](https://www.wireshark.org/docs/dfref/e/eapol.html)
- [RFC 7664: Dragonfly Key Exchange](https://www.rfc-editor.org/rfc/rfc7664)
