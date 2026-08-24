# Offline WPA Security Awareness Lab

**Student:** ____________________  **Date:** ____________________

**Estimated time:** 60-90 minutes

## Purpose

Analyze public WPA1, WPA2, and WPA3 packet-capture fixtures without using a
wireless adapter or contacting a wireless network. The lab connects protocol
design to password risk and corrects a common misconception: a weak WPA3-SAE
password cannot be tested from a passive capture in the same way as a WPA2-PSK
password.

## Safety And Scope

This worksheet only reads the supplied fixture files. Do not replace these
steps with live collection against networks you do not own and have explicit
permission to test. No live capture is required for any objective.

## Learning Objectives

After completing the lab, you should be able to:

1. Distinguish WPA/TKIP, WPA2/CCMP, and WPA3/SAE evidence.
2. Explain the role of the WPA/WPA2 four-way handshake.
3. Demonstrate offline verification of a deliberately weak WPA/WPA2 PSK.
4. Explain why a passive SAE exchange does not provide the same verifier.
5. Recommend practical wireless-security controls.

Use `docs/packet-analysis-guide.md` when you need field definitions, message
diagrams, or Wireshark filter examples.

## Environment Check

Open a Kali terminal in the repository, then run:

```bash
./scripts/verify-fixtures.sh
```

Record the result:

| Capture | Frames | EAPOL frames | Checksum valid? |
|---|---:|---:|---|
| WPA1 | | | |
| WPA2 | | | |
| WPA3 | | | |

Why are checksums useful when distributing a classroom capture?

________________________________________________________________________

## Background: What Is Being Tested?

For WPA/WPA2 Personal, the passphrase and SSID feed PBKDF2 to derive the PMK.
Captured handshake values then allow a guessed PMK to be checked against an
EAPOL MIC. A capture does not reveal the password directly; it provides a way
to test each candidate without interacting with the access point.

WPA3 Personal replaces PSK authentication with SAE. SAE incorporates a
password-authenticated key exchange and per-session ephemeral values. A
passive observer cannot turn only a guessed password and SSID into the PMK for
that recorded association. Each guess normally requires active participation
in a new exchange.

## Packet Reading Primer

Run the labeled frame inspector:

```bash
./scripts/inspect-frames.sh all
```

For each fixture, identify four different kinds of evidence:

| Evidence | Frame type | What it answers |
|---|---|---|
| Beacon RSN information | 802.11 management | Which cipher and AKM did the AP advertise? |
| SAE Commit/Confirm | 802.11 Authentication management | How did WPA3 establish the PMK? |
| Association Request/Response | 802.11 management | Which advertised security parameters were selected? |
| EAPOL-Key M1-M4 | EAPOL carried in 802.11 data | How were session keys derived and installed? |

Remember:

- `eapol.type == 3` means EAPOL-Key; it does not identify M3.
- M1-M4 are inferred from direction, flags, nonce use, replay counters, and key
  data.
- 802.11 ACK control frames confirm radio delivery and are not extra handshake
  messages.

## Exercise 1: WPA1-PSK And TKIP

Run:

```bash
./scripts/exercise-wpa1.sh
```

Open the fixture in Wireshark if desired:

```bash
wireshark fixtures/wpa1-psk-tkip.cap
```

Apply the display filter:

```text
eapol
```

Record:

| Observation | Answer |
|---|---|
| SSID | |
| AP address | |
| Station address | |
| Number of EAPOL frames | |
| Recovered lab key | |

Questions:

1. Did Aircrack-ng decrypt a password field, or test candidates?

   ______________________________________________________________________

2. What made recovery fast in this exercise?

   ______________________________________________________________________

3. Why should WPA1/TKIP be removed even when the passphrase is strong?

   ______________________________________________________________________

## Exercise 2: WPA2-PSK And CCMP

Run:

```bash
./scripts/exercise-wpa2.sh
```

Open the fixture and filter on `eapol`:

```bash
wireshark fixtures/wpa2-psk-ccmp.cap
```

First inspect Beacon frame 7. Expand its RSN information and record:

| Observation | Answer |
|---|---|
| SSID | |
| Pairwise cipher suite type and name | |
| AKM suite type and name | |
| PMF capable / required | |
| Number of complete four-message groups visible | |
| Recovered lab key | |

Study the first four-way exchange and complete the table:

| Message | Frame | Direction | Replay counter | Nonce | MIC set? | Purpose |
|---|---:|---|---:|---|---|---|
| M1 | | | | | | |
| M2 | | | | | | |
| M3 | | | | | | |
| M4 | | | | | | |

Questions:

1. Why is `eapol.type == 3` insufficient to decide whether a frame is M1,
   M2, M3, or M4?

   ______________________________________________________________________

2. Which captured values let an observer test a WPA2 passphrase candidate?

   ______________________________________________________________________

3. Why does WPA2/CCMP not protect a predictable PSK from offline guessing?

   ______________________________________________________________________

4. The WPA1 and WPA2 fixtures use the same SSID and key. What changed, and
   what did not change, from the attacker's password-testing perspective?

   ______________________________________________________________________

5. Would a much larger wordlist guarantee recovery of a random 20-character
   passphrase? Explain.

   ______________________________________________________________________

## Exercise 3: WPA3-SAE

Run:

```bash
./scripts/exercise-wpa3.sh
```

Open the capture:

```bash
wireshark fixtures/wpa3-sae.pcap
```

Useful Wireshark filters:

```text
wlan.fixed.auth.alg == 3
```

```text
eapol
```

First inspect Beacon frame 1 and record:

| Observation | Answer |
|---|---|
| SSID | |
| Pairwise cipher suite type and name | |
| AKM suite type and name | |
| PMF capable / required | |
| SAE Commit frames | |
| SAE Confirm frames | |
| EAPOL frames after SAE | |
| Candidate-verification record written by hcxtools? | |

Complete the WPA3 timeline:

| Phase | Frames | Direction | Important fields | Meaning |
|---|---|---|---|---|
| Beacon | | | | |
| SAE Commit | | | | |
| SAE Confirm | | | | |
| Association | | | | |
| EAPOL M1-M4 | | | | |

Questions:

1. How do the Beacon's AKM and PMF fields show that this is pure WPA3-SAE
   rather than WPA2/WPA3 transition mode?

   ______________________________________________________________________

2. What is public in an SAE Commit, and what private information is still
   unavailable to a passive observer?

   ______________________________________________________________________

3. Why does seeing EAPOL in this capture not prove that WPA2-style password
   recovery is possible?

   ______________________________________________________________________

4. The fixture password is publicly documented as `abcdefgh`. Why can the
   passive transcript not validate that value or reconstruct the recorded
   session keys in the WPA2-PSK way?

   ______________________________________________________________________

5. Does SAE mean password strength no longer matters? Explain.

   ______________________________________________________________________

## Comparison

Complete the table:

| Property | WPA1 Personal | WPA2 Personal | Pure WPA3-SAE |
|---|---|---|---|
| Authentication evidence visible passively | | | |
| Password candidate testable passively | | | |
| PMK established directly from PSK/passphrase and SSID | | | |
| SAE Commit/Confirm used | | | |
| EAPOL M1-M4 used | | | |
| Legacy TKIP used | | | |
| CCMP used in fixture | | | |
| PMF required in fixture | | | |
| Strong unique password still recommended | | | |

## Security Recommendations

Write four recommendations for a small organization:

1. ______________________________________________________________________
2. ______________________________________________________________________
3. ______________________________________________________________________
4. ______________________________________________________________________

## Exit Check

In one sentence each:

**Capture:** _____________________________________________________________

**Candidate:** ___________________________________________________________

**Verifier:** ____________________________________________________________

**SAE improvement:** _____________________________________________________
