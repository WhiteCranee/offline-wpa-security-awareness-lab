# Offline WPA Security Awareness Lab

An offline, hardware-free classroom lab for comparing WPA1/TKIP,
WPA2/CCMP, and WPA3-SAE authentication evidence. It uses pinned public
Aircrack-ng regression fixtures and never contacts a wireless network.

## What The Lab Demonstrates

| Exercise | Passive evidence | Expected result |
|---|---|---|
| WPA1-PSK/TKIP | Four-way handshake | Supplied weak candidate matches offline |
| WPA2-PSK/CCMP | Four-way handshake | Supplied weak candidate matches offline |
| Pure WPA3-SAE | SAE and EAPOL frames | No WPA2-style offline verifier produced |

The WPA3 result is intentional. Pure SAE does not let a passive observer test
password guesses in the same way as WPA/WPA2 Personal, even when the fixture's
password is publicly known.

## Safety And Privacy

- The scripts only read fixed packet-capture files under `fixtures/`.
- There are no monitor-mode, deauthentication, injection, association, or
  live-capture steps.
- The captures are public upstream test fixtures, not personal network data.
- Their original test SSIDs, MAC addresses, timestamps, and packet contents are
  retained for reproducibility.
- No credentials, API tokens, Win-KeX passwords, WSL disks, or user profiles are
  included.

Use security tools only on systems and networks you own or are explicitly
authorized to test.

## Included Material

- Reproducible WPA1, WPA2, and WPA3 exercise scripts
- Labeled WPA2 and WPA3 frame timelines with fixture assertions
- Field-by-field packet analysis guide with Wireshark filters
- SHA-256 fixture verification and pinned provenance
- Student worksheet and instructor answer key in Markdown and PDF
- Video recording runbook
- Kali package bootstrap script
- Portable Win-KeX launcher for Windows

## Requirements

- Docker Desktop or Docker Engine with Compose
- Internet access for the initial image pull or build

The exercises are offline after setup. A wireless adapter, Kali installation,
or host security tools are not required.

## Quick Start

Run the published container directly:

```bash
docker run --rm -it ghcr.io/whitecranee/offline-wpa-security-awareness-lab:latest
```

At the container prompt:

```bash
make verify
```

To study the important frames before running password-candidate tests:

```bash
make frames
```

`make verify` prints a short pass/fail summary. Use `make lab` for the complete
exercise output and `make frames` for the detailed WPA2/WPA3 frame timelines.

The image contains the complete lab under `/lab` and runs as an unprivileged
user. To edit worksheets or keep regenerated PDFs, clone the repository and
use Compose:

```bash
git clone https://github.com/WhiteCranee/offline-wpa-security-awareness-lab.git
cd offline-wpa-security-awareness-lab
docker compose run --rm lab
```

The repository is mounted at `/workspace` in the Compose shell. Run:

```bash
make verify
```

Generated PDFs remain in the host `deliverables/` folder. To build the image
locally instead of pulling it:

```bash
docker compose build
```

## Container Scope

The container supports the complete command-line lab, Tshark packet analysis,
and PDF generation on Linux, macOS, and Windows. It deliberately does not run a
desktop environment or privileged packet capture. Optional Wireshark viewing
can be done with a host installation against the files under `fixtures/`.

## Optional Kali WSL Setup

Windows users who want Win-KeX and GUI Wireshark can install the same tools in
an existing Kali WSL distribution. From PowerShell in the repository folder:

```powershell
wsl.exe --list --verbose
$distro = Read-Host 'Enter the Kali distribution name exactly as listed'
$repo = (Resolve-Path .).Path
wsl.exe -d $distro -u root --cd $repo -- ./scripts/bootstrap-kali.sh
wsl.exe -d $distro --cd $repo -- make verify
```

For example, this might be `kali-linux` for a Microsoft Store installation or
`Kali-WPA-Lab` for a custom imported distribution.

## Graphical Desktop

Start Win-KeX from the repository folder:

```powershell
.\Start-Kali-Lab.ps1 -Distro $distro
```

Win-KeX asks for a local display password on first launch. The repository does
not set or store it. The launcher uses windowed/multiscreen mode to avoid WSL
fullscreen geometry issues. Wireshark can also run through WSLg on supported
systems.

## Commands

From the repository root inside Kali:

```bash
make fixtures
make frames
./scripts/exercise-wpa1.sh
./scripts/exercise-wpa2.sh
./scripts/exercise-wpa3.sh
make docs
make verify
```

Generated documents:

- `deliverables/worksheet.pdf`
- `deliverables/answer-key.pdf`
- `deliverables/packet-analysis-guide.pdf`

Detailed frame reference:

- [`docs/packet-analysis-guide.md`](docs/packet-analysis-guide.md)

## Fixture Provenance

The captures are unmodified Aircrack-ng regression fixtures pinned to commit
`115693aa2abf44616ed0272f8d450baa8793756c`. Checksums, upstream names,
published test keys, and license links are documented in
[`fixtures/SOURCES.md`](fixtures/SOURCES.md).

## Repository Layout

| Path | Purpose |
|---|---|
| `scripts/` | Setup, verification, exercise, and document scripts |
| `fixtures/` | Public captures, checksums, and provenance |
| `wordlists/` | Small lab-only candidate list |
| `docs/` | Frame guide, worksheet, answer key, runbook, and print styling |
| `deliverables/` | Generated classroom PDFs |
| `Dockerfile` | Kali-based, unprivileged lab image |
| `compose.yaml` | Editable bind-mounted lab shell |
| `Start-Kali-Lab.ps1` | Win-KeX launcher with configurable distro name |

## License

This project is released under the GNU General Public License v2.0. The
Aircrack-ng fixtures retain their upstream provenance and licensing; see
`fixtures/SOURCES.md`.
