# ChatGPT Linux app on Pop!_OS COSMIC — compatibility ("Cosmic Pop" edition)

Make the **ChatGPT desktop app for Linux** work on **Pop!_OS COSMIC** (the COSMIC-edition
"Cosmic Pop" desktop), with concrete, sourced compatibility facts, an install path, a
read-only diagnostic, and the known COSMIC/Wayland/NVIDIA caveats.

> **Lives in:** `Fedora-Pop-OSRemix`. This repo builds its own Fedora-based remix; it does
> **not** ship the ChatGPT app and cannot change it. This is a *compatibility pack* for
> running the upstream app **on Pop!_OS COSMIC**, not a patch to the app and not a claim
> of official support.

---

## 0. What this is / isn't (honesty)

- **Official support list does not include Pop!_OS COSMIC.** The upstream app is in preview
  and formally supports **Ubuntu 24.04/26.04 LTS, Debian 13, Fedora 43/44, Arch Linux**
  (x64 + ARM64). Upstream states: *"Other Linux distributions may work but aren't formally
  supported."* (Source: `https://learn.chatgpt.com/docs/linux/linux-app`.)
- **This repo cannot add Pop!_OS COSMIC to upstream's official support list.** Nothing here
  changes the app's own packaging or repo. "Compatibility" = verified facts + correct
  package route + known workarounds + a checker, clearly marked.
- **What is verified vs. inferred** is labeled per fact below:
  - **[host-verified]** — read from `/etc/os-release`, `/usr/bin`, `uname`, `nvidia-smi`, or
    `lsmod` on the reference Pop!_OS COSMIC 26.04 machine used for this change.
  - **[iso-verified]** — extracted from `~/Downloads/pop-os_26.04_amd64_nvidia_8.iso` and
    inspected (via `linuxmaker`); not a statement about your specific install.
  - **[upstream-doc]** — stated on the official ChatGPT Linux page (also pasted into this
    task); **not re-verified against app behavior here** (the app was not installed/run).
  - **[upstream-issue]** — reported on a public upstream issue; a reporter's environment and
    workaround, **not** an official fix.
- **The ChatGPT app itself was not installed or executed to produce this document.** No claim
  is made that it *does* work on Pop!_OS COSMIC; only that nothing blocks it and this is the
  correct route. **Sign in / run it to confirm.**

---

## 1. Verdict

On **Pop!_OS COSMIC 26.04 LTS (x86_64 or ARM64)**:

| Question | Answer |
|---|---|
| Is Pop!_OS COSMIC officially supported by ChatGPT Linux? | **No.** Not in upstream's list; "may work, not formally supported." |
| Correct package route? | **apt + Ubuntu/Debian `.deb`** (Pop!_OS is `ID=pop`, `ID_LIKE="ubuntu debian"`, Ubuntu base `resolute` = 26.04; apt/dpkg). Choose **x64 `chatgpt_amd64.deb`** or **ARM64 `chatgpt_arm64.deb`** by `uname -m`. **[host-verified]**/**[iso-verified]**/**[upstream-doc]** |
| Wayland/XWayland on COSMIC? | `cosmic-comp`, Wayland session, **XWayland present** (`/usr/bin/Xwayland`, `DISPLAY` set); native Wayland is **experimental** upstream. **[host-verified]**/**[iso-verified]**/**[upstream-doc]** |
| Known COSMIC+Wayland+NVIDIA hazard? | **Yes** — pasting a screenshot can hard-freeze the app on `cosmic-comp`+NVIDIA; workaround = native Wayland + `--disable-gpu`. **[upstream-issue]** openai/codex#59193. |
| Computer Use on Linux? | **No** in the Linux preview. **[upstream-doc]** |

**Bottom line:** expect it to work; it's not formally supported; use the `.deb`; prefer the
**XWayland default first**, and if screenshot-paste freezes on COSMIC+NVIDIA, relaunch with
native Wayland + `--disable-gpu` (§4.3). Run `scripts/chatgpt-linux-pop-cosmic-check.sh`,
then sign in and verify.

---

## 2. Verified target: Pop!_OS COSMIC 26.04 LTS ("Cosmic Pop")

Facts about the target, each with source. (This repo's own remix output is a *different*
distro — see §2.3.)

### 2.1 `os-release` **[host-verified]** + **[iso-verified]**

Reference host `/etc/os-release` and ISO `pop-os_26.04_amd64_nvidia_8.iso` →
`casper/.../filesystem.squashfs` `/usr/lib/os-release` agree:

```
NAME="Pop!_OS"
VERSION="26.04 LTS"
ID=pop
ID_LIKE="ubuntu debian"
PRETTY_NAME="Pop!_OS 26.04 LTS"
VERSION_ID="26.04"
VERSION_CODENAME=resolute
UBUNTU_CODENAME=resolute
HOME_URL="https://pop.system76.com"
```

- **Ubuntu base = `resolute` (Ubuntu 26.04 LTS).** Note `ID=pop`, not `ID=ubuntu`; `ID_LIKE`
  still lists `ubuntu debian`. Upstream lists **Ubuntu 26.04 LTS**, but **Pop!_OS ≠ Ubuntu**:
  official support for Ubuntu does not automatically extend to Pop!_OS. **[host-verified]**
- **ISO reference:** `pop-os_26.04_amd64_nvidia_8.iso` = Pop!_OS 26.04 LTS, **amd64**,
  **NVIDIA** variant, `casper` + `LiveOS`, `apt`. **[iso-verified]** (re-run:
  `python3 ~/linuxmaker/linuxmaker.py analyze ~/Downloads/pop-os_26.04_amd64_nvidia_8.iso`.)

### 2.2 COSMIC desktop + Wayland + XWayland **[host-verified]** + **[iso-verified]**

- **Desktop:** `XDG_CURRENT_DESKTOP=COSMIC`; session `XDG_SESSION_TYPE=wayland`;
  `WAYLAND_DISPLAY=wayland-1`. **[host-verified]**
- **Compositor:** `cosmic-comp` (Smithay-based). **[host-verified]**/**[upstream-issue]**
- **Greeter:** `cosmic-greeter` / `cosmic-greeter-daemon`. **[iso-verified]**
- **Wayland session file:** `/usr/share/wayland-sessions/cosmic.desktop`. **[iso-verified]**
- **XWayland:** `/usr/bin/Xwayland` present; `DISPLAY` set (`:1`) in a Wayland session.
  **[host-verified]**/**[iso-verified]**
- **COSMIC apps:** `cosmic-edit`, `cosmic-files`, `cosmic-term`, `cosmic-settings`,
  `cosmic-app-library`, `cosmic-panel`, `cosmic-launcher`, `cosmic-applets`, …
  **[iso-verified]** (also pulled into the Fedora-Pop remix kickstart, `kickstart/fedora-pop.ks`.)

### 2.3 Architecture & package manager **[host-verified]** + **[upstream-doc]**

- `uname -m` → `x86_64` (x64) on reference host; ARM64 = `aarch64`/`arm64`. Upstream ships
  **x64 + ARM64** packages. **[host-verified]**/**[upstream-doc]**
- Package manager **apt/dpkg**. **[host-verified]** Upstream's apt route installs the
  `.deb` and **configures a signed OpenAI package repository**; updates via
  `apt install --only-upgrade chatgpt`. **[upstream-doc]**
- `nvidia-smi` present; **NVIDIA proprietary driver 595.104.02** on reference host (RTX
  5060 Ti); `nvidia-drm` loaded. The Pop NVIDIA ISO implies the NVIDIA variant. **[host-verified]**
  Relevant to §4.3. *(Same driver build `595.104.02` as cited in openai/codex#59193.)*

### 2.4 This remix is a different distro

`Fedora-Pop-OSRemix` currently emits a **Fedora 45-based** remix, **not** Pop!_OS COSMIC:
overlay `etc/os-release` = `NAME="DragonNova OS"`, `ID=dragonnova_os`, `ID_LIKE="fedora"`,
`VERSION_ID=45`; kickstart base `@^workstation-product-environment`; display GNOME + COSMIC
apps; `dnf`. On **that** output, ChatGPT would use the **Fedora `.rpm`** route, not the
`.deb`. This pack targets **Pop!_OS COSMIC**. (Also not formally supported by upstream.)

---

## 3. ChatGPT Linux app — official facts **[upstream-doc]**

Source: `https://learn.chatgpt.com/docs/linux/linux-app` (ChatGPT + Codex user docs;
also `developers.openai.com/codex/linux/linux-app.md`; page content matches the reference
pasted into this task). Mirror `docs.openai.com` not assumed; use the linked page.

- **Preview.** Install package for your distro + arch, **sign in with your ChatGPT account**,
  work with projects, local files, and **Codex**.
- **Supported (desktop versions):** Ubuntu 24.04 LTS & 26.04 LTS; Debian 13; Fedora 43 & 44;
  Arch Linux (current, fully updated). **x64 + ARM64** each. `uname -m`: `x86_64`=x64;
  `aarch64`/`arm64`=ARM64.
- **Not supported:** other distros "may work but aren't formally supported." **Pop!_OS
  COSMIC not listed** → see §4.
- **Package name / binary:** `chatgpt`; real app binary **`/usr/lib/chatgpt/ChatGPT`**;
  CLI launcher `chatgpt`. **[upstream-doc]**/**[upstream-issue]**
- **Download URLs (verified on the official page):**
  - Ubuntu/Debian x64: `https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_amd64.deb`
  - Ubuntu/Debian ARM64: `https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_arm64.deb`
  - Fedora x64: `https://persistent.oaistatic.com/codex-app-prod/linux/rpm/latest/chatgpt.x86_64.rpm`
  - Fedora ARM64: `https://persistent.oaistatic.com/codex-app-prod/linux/rpm/latest/chatgpt.aarch64.rpm`
  - Arch: `https://persistent.oaistatic.com/codex-app-prod/linux/install-arch.sh`
- **Ubuntu/Debian install:** `sudo apt install ./chatgpt_amd64.deb` (ARM64: `./chatgpt_arm64.deb`).
- **Arch install:** `curl --proto '=https' --tlsv1.2 -fL -o install-arch.sh <url> && sudo bash
  install-arch.sh`; detects arch, configures signed OpenAI repo, **full system upgrade +
  confirmation**.
- **Update:** installation configures a signed OpenAI repo; `sudo apt update && sudo apt
  install --only-upgrade chatgpt` (apt); `sudo dnf upgrade --refresh chatgpt`; `sudo pacman -Syu`.
- **Wayland:** native Wayland **experimental**; on a Wayland session **XWayland is used when
  available**; force native Wayland (fully quit first):
  `chatgpt --ozone-platform=wayland`. Native-Wayland caveats: **floating windows, window
  positioning, focus, keyboard shortcuts** may not fully work.
- **Computer Use:** available on macOS & Windows, **not yet in the Linux preview**.
- **After install:** `chatgpt`, sign in; quickstart `/codex/quickstart?setup=app`; Chrome
  extension `/codex/chrome-extension`; review permissions `/codex/permissions`.

---

## 4. Compatibility on Pop!_OS COSMIC

### 4.1 Package: apt + Ubuntu/Debian `.deb`

Pop!_OS COSMIC is apt/dpkg and Ubuntu-`resolute`-based with `ID_LIKE="ubuntu debian"`, so
the upstream **Ubuntu/Debian `.deb`** is the correct package type. **Not officially
supported**; dependencies resolve against Pop!_OS/Ubuntu repos. Choose by `uname -m`.
The Fedora `.rpm` and Arch script are **not** applicable on Pop!_OS COSMIC.
**[host-verified]**/**[iso-verified]**/**[upstream-doc]** — app itself untested here.

### 4.2 Wayland on `cosmic-comp` (XWayland vs native)

- **Default:** app runs on **XWayland** (X11 compat) in a Wayland session when XWayland is
  available; XWayland **is** present on Pop!_OS COSMIC. **[host-verified]**/**[upstream-doc]**
- **Native Wayland:** `chatgpt --ozone-platform=wayland` after fully quitting; experimental;
  floating-windows/positioning/focus/shortcuts caveats. **[upstream-doc]**
- Upstream Wayland/Vulkan note (from issue evidence): `'--ozone-platform=wayland' is not
  compatible with Vulkan. Consider switching to '--ozone-platform=x11' or disabling Vulkan`;
  Chromium may **silently fall back to X11/XWayland**. **[upstream-issue]**

### 4.3 Known hazard: COSMIC + Wayland + NVIDIA screenshot-paste freeze **[upstream-issue]**

**openai/codex#59193** (open; labels Linux/app/bug/performance). Environment matching
Pop!_OS COSMIC + NVIDIA:

- **Reported env:** Pop!_OS **24.04** LTS COSMIC/Wayland; `cosmic-comp` (Smithay); NVIDIA
  RTX 3060, driver **595.104.02**; ChatGPT **26.1027.30824** `chatgpt_amd64.deb`; Chromium
  156 (Owl). (Our target is Pop!_OS **26.04**; driver **595.104.02** verified on reference
  host; the issue's Pop!_OS version differs.) **[upstream-issue]**/**[host-verified]**
- **Symptom:** pasting a **screenshot/image from clipboard** into the prompt composer →
  window **freezes permanently**; main + renderer ~30–50% CPU; `futex_wait` deadlock.
- **Reported root causes:** (1) Ozone-Wayland rejects Vulkan → silent X11/XWayland fallback;
  (2) synchronous clipboard inspection (`clipboard.readImage()`, `readBuffer(...)` over all
  formats); (3) `cosmic-comp: Failed to handle X11 event`; **`XConvertSelection` never
  returns** → XWayland deadlock; (4) NVIDIA proprietary block-linear modifiers
  (`0x0300000000000014`) rejected by compositor → redraw spin. **[upstream-issue]**
- **Working workaround (reported):** native Wayland + GPU off + window decorations; bypasses
  XWayland; direct `wl_data_device` clipboard:
  ```bash
  /usr/lib/chatgpt/ChatGPT --ozone-platform=wayland --enable-features=WaylandWindowDecorations --disable-gpu
  ```
  `chatgpt --ozone-platform=wayland --enable-features=WaylandWindowDecorations --disable-gpu`
  should reach the same launcher. **Fully quit first.** **[upstream-issue]** *(Not applied by
  this repo; not verified here.)*
- **Suggested upstream fix (reported):** in `codex-launcher`, auto-apply
  `--ozone-platform=wayland` when `$WAYLAND_DISPLAY` is set, disable Vulkan/hardware
  compositing on NVIDIA/Wayland, and add timeouts around synchronous clipboard image reads.
  **[upstream-issue]**

**If you hit it:** try default (XWayland) first; if screenshot-paste hangs, use the §4.3
workaround; then check clipboard screenshot paste specifically. Official upstream native
Wayland is still experimental (§3), so a working `--disable-gpu` combo here is
issue-reported, not officially blessed.

### 4.4 NVIDIA on Pop!_OS COSMIC

Pop!_OS ships an **NVIDIA variant**; reference ISO `pop-os_26.04_amd64_nvidia_8`;
**proprietary driver 595.104.02** verified on host. **[host-verified]**/**[iso-verified]**
The §4.3 hazard is NVIDIA+Wayland+XWayland-specific. Keep your Pop!_OS NVIDIA driver and
`nvidia-drm` current; test `nvidia-smi`. No ChatGPT-specific NVIDIA step is officially
documented. **[upstream-doc]**

---

## 5. Install on Pop!_OS COSMIC 26.04

**Not formally supported; verify afterwards.** Package name `chatgpt`. **[upstream-doc]**

### 5.1 Check first (read-only, installs nothing)

```bash
cd ~/Fedora-Pop-OSRemix   # or wherever this repo is
scripts/chatgpt-linux-pop-cosmic-check.sh
```

Confirms Pop!_OS COSMIC, arch → `.deb` choice, Wayland/XWayland, apt, NVIDIA, and whether
`chatgpt` is already installed; prints recommended launch commands; **exits non-zero on
blockers.** Source: `scripts/chatgpt-linux-pop-cosmic-check.sh`.

### 5.2 Manual (official commands) **[upstream-doc]**

```bash
uname -m                                  # x86_64 -> amd64 ; aarch64/arm64 -> arm64
# Download from https://learn.chatgpt.com/docs/linux/linux-app  (or the verified URLs §3)
cd ~/Downloads
sudo apt install ./chatgpt_amd64.deb      # ARM64: ./chatgpt_arm64.deb
chatgpt                                   # sign in with your ChatGPT account
```

### 5.3 Helper (dry-run by default; `--install` to act; `sudo` only for apt)

```bash
scripts/install-chatgpt-linux-pop-cosmic.sh            # dry run: prints what it would do
scripts/install-chatgpt-linux-pop-cosmic.sh --install  # download .deb + sudo apt install
```

Detects arch, refuses non-apt systems, downloads the official `.deb` over HTTPS from
`persistent.oaistatic.com`, **never runs `apt upgrade`**, uses a temp dir. Source:
`scripts/install-chatgpt-linux-pop-cosmic.sh`. Prefer §5.2 if you want to inspect the
package first.

### 5.4 Updates **[upstream-doc]**

```bash
sudo apt update && sudo apt install --only-upgrade chatgpt
```

### 5.5 Uninstall (not part of install; standard apt) **[not-official-doc]**

```bash
sudo apt remove chatgpt
```

---

## 6. Known limitations

**Upstream (official) [upstream-doc]:**
- Pop!_OS COSMIC **not in formally supported distro list**; "may work, not formally supported."
- **Native Wayland experimental**; XWayland used when available; floating windows, window
  positioning, focus, keyboard shortcuts may not fully work on native Wayland.
- **Computer Use not available in Linux preview.**
- Linux preview feature set may lag macOS/Windows.

**COSMIC-specific [upstream-issue]:**
- openai/codex#59193: COSMIC/Wayland/NVIDIA screenshot-paste **hard freeze** + XWayland
  clipboard deadlock + NVIDIA block-linear reject; workaround §4.3; upstream issue still open.
- More native-Wayland-on-COSMIC rough edges expected while upstream Wayland matures.

**This repo's limits:**
- This pack does **not** ship/patch ChatGPT; cannot change upstream support or bugs.
- Facts marked **[upstream-doc]**/**[upstream-issue]** are sourced, not re-verified against a
  running app here; **the app was not installed/executed** to produce this document.
- This Fedora-based remix (§2.4) is **not** Pop!_OS COSMIC; on it use the Fedora `.rpm`.
- Target here = **Pop!_OS COSMIC 26.04 LTS**; issue evidence includes Pop!_OS **24.04**;
  behavior may vary by version/driver.

---

## 7. Helper scripts

| Script | What |
|---|---|
| `scripts/chatgpt-linux-pop-cosmic-check.sh` | **Read-only** diagnostic: Pop!_OS COSMIC? arch→`.deb`? Wayland/XWayland? apt? NVIDIA? `chatgpt` installed? Prints recommended launch; exit 1 on blockers. `OS_RELEASE=` overridable for testing. |
| `scripts/install-chatgpt-linux-pop-cosmic.sh` | **Dry-run default**; `--install` to download official `.deb` + `sudo apt install`; arch detect; no `apt upgrade`. |
| `tests/chatgpt-pop-cosmic-check-test.sh` | Offline test of the checker against a fixture `os-release`. |

Run tests: `bash tests/chatgpt-pop-cosmic-check-test.sh`.

---

## 8. Sources

- ChatGPT desktop app for Linux (official, preview): `https://learn.chatgpt.com/docs/linux/linux-app`
  (also `https://developers.openai.com/codex/linux/linux-app.md`; content matches the
  reference page pasted into this task).
- Pop!_OS: `https://pop.system76.com`; Pop!_OS COSMIC; COSMIC `cosmic-comp`.
- **openai/codex issue #59193** (open): *[Linux][COSMIC/Wayland][NVIDIA] ChatGPT desktop
  freezes 100% when pasting clipboard screenshot (Ozone Wayland Vulkan collision & Xwayland
  deadlock)* — `https://github.com/openai/codex/issues/59193`.
- Pop!_OS COSMIC 26.04 facts verified on reference host `/etc/os-release` and ISO
  `~/Downloads/pop-os_26.04_amd64_nvidia_8.iso` (+ `linuxmaker analyze/iso`).
- This repo: `kickstart/fedora-pop.ks`, `overlay/etc/os-release`, `README.md`.

**Not claimed:** official Pop!_OS COSMIC support; that the app runs; that upstream fixes
#59193; exact behavior on your driver/COSMIC version. Verify on your machine.
