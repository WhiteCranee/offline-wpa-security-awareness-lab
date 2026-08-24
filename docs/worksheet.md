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

Record:

| Observation | Answer |
|---|---|
| SSID | |
| Number of complete four-message groups visible | |
| Recovered lab key | |
| Pairwise cipher | |

Questions:

1. Why does WPA2/CCMP not protect a predictable PSK from offline guessing?

   ______________________________________________________________________

2. The WPA1 and WPA2 fixtures use the same SSID and key. What changed, and
   what did not change, from the attacker's password-testing perspective?

   ______________________________________________________________________

3. Would a much larger wordlist guarantee recovery of a random 20-character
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

Record:

| Observation | Answer |
|---|---|
| SSID | |
| SAE Commit frames | |
| SAE Confirm frames | |
| EAPOL frames after SAE | |
| Offline hash written by hcxtools? | |

Questions:

1. Why does seeing EAPOL in this capture not prove that WPA2-style password
   recovery is possible?

   ______________________________________________________________________

2. The fixture password is publicly documented as `abcdefgh`. Why does
   knowing it not make the passive cracking workflow succeed?

   ______________________________________________________________________

3. Does SAE mean password strength no longer matters? Explain.

   ______________________________________________________________________

## Comparison

Complete the table:

| Property | WPA1 Personal | WPA2 Personal | Pure WPA3-SAE |
|---|---|---|---|
| Authentication evidence visible passively | | | |
| Password candidate testable passively | | | |
| Legacy TKIP used | | | |
| CCMP used in fixture | | | |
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
