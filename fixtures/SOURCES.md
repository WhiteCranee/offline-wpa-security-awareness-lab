# Capture Fixture Provenance

The three captures are unmodified files from the Aircrack-ng regression-test
repository. The local names describe their role in this worksheet. Downloading
is pinned to repository commit
`115693aa2abf44616ed0272f8d450baa8793756c`.

| Local file | Upstream file | SSID | Published test key | Security |
|---|---|---|---|---|
| `wpa1-psk-tkip.cap` | `test/wpa-psk-linksys.cap` | `linksys` | `dictionary` | WPA-PSK/TKIP |
| `wpa2-psk-ccmp.cap` | `test/wpa2-psk-linksys.cap` | `linksys` | `dictionary` | WPA2-PSK/CCMP |
| `wpa3-sae.pcap` | `test/wpa3-psk.pcap` | `WPA3-Network` | `abcdefgh` | WPA3-SAE/CCMP |

Immutable source prefix:

```text
https://raw.githubusercontent.com/aircrack-ng/aircrack-ng/115693aa2abf44616ed0272f8d450baa8793756c/test/
```

Integrity values are in `fixtures/manifest.sha256` and are checked before every
complete lab run.

Aircrack-ng is distributed under GNU GPL version 2. Repository and license:

- https://github.com/aircrack-ng/aircrack-ng
- https://github.com/aircrack-ng/aircrack-ng/blob/115693aa2abf44616ed0272f8d450baa8793756c/LICENSE

The WPA3 password is documented in Aircrack-ng's test README. It is not a
password that can be recovered from the passive SAE frames with the WPA/WPA2
dictionary method.
