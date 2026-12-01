# Anti-Lag Shield

**Network Latency & TCP Dynamic Buffer Optimizer for iPadOS & iOS**

> [!IMPORTANT]
> **Jailbreak only** — this tool requires a jailbroken iPhone or iPad (root access and private Apple entitlements signed via `ldid`). It does **not** work on stock iOS/iPadOS, and no setting will make it work.

[![iOS 12.0 - 18.x](https://img.shields.io/badge/iOS-12.0_--_18.x-00d2f5.svg)](https://github.com/NightKnight24/AntiLagShield)
[![Architecture](https://img.shields.io/badge/Architecture-arm64_%7C_Rootless_%7C_Rootful-30d158.svg)](https://github.com/NightKnight24/AntiLagShield)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](license.html)
[![YouTube Showcase](https://img.shields.io/badge/YouTube-Watch_Showcase-red.svg)](https://www.youtube.com/@NightKnight24)

Anti-Lag Shield is a lightweight, passive network tuning suite and latency optimizer for 64-bit iPadOS and iOS devices. Built specifically to eliminate micro-stutters and bufferbloat in high-throughput video streaming (Stremio, YouTube, Netflix, Disney+) and cloud gaming (Moonlight, GeForce NOW, RetroArch, Roblox).

---

## 🎥 YouTube Showcase & Demo

Watch the official 1080p feature walkthrough and demonstration on YouTube:

[![Watch Anti-Lag Shield Showcase](assets/AntiLagShield_Banner.png)](https://www.youtube.com/@NightKnight24)

> 📺 **[Click here to watch the full Video Showcase on YouTube](https://www.youtube.com/@NightKnight24)**  
> *(Leave feedback, questions, or device benchmark results in the video comments!)*

---

## ⚡ Key Features & Architecture

### 1. 🎛️ Three Quick-Toggle Options
Switch modes instantly from anywhere on your device:
* **Control Center Module (`CCSupport`):** Swipe down from the top-right corner inside any app or game, and tap the Anti-Lag Shield module to toggle between Active and Off.
* **Notification Bar Banner (`SpringBoard` Adjunct Platter):** Swipe down the Notification Center / Lock Screen for 1-tap controls right inside a persistent native platter — switch between **Streaming**, **Gaming**, and **Normal** modes, or tap **Clear RAM** and **Clear Cache** with live megabyte readouts (without dismissing the banner).
* **Custom URL Scheme (`shield://`):** Launch the app with `shield://streaming`, `shield://gaming`, `shield://normal`, or `shield://banner` from Home Screen bookmarks or Shortcuts (mode changes prompt for in-app confirmation before modifying kernel state).

### 2. 🚀 100% Passive Kernel Model (0% Background CPU)
* **Zero Background Loops:** No persistent daemon loops, no process forks, and 0% idle CPU drain.
* **XNU Kernel Resident:** Network optimizations are applied directly to the Darwin kernel (`sysctl`) and remain locked in kernel memory.
* **Adaptive Delayed ACK:**
  * **Streaming Mode (`net.inet.tcp.delayed_ack=3`):** Adaptive RFC 5681 delayed ACK rate delivers high-throughput TCP window scaling without flooding the router with ACK packets.
  * **Gaming Mode (`net.inet.tcp.delayed_ack=0`):** 0ms instant acknowledgment for real-time competitive gaming packet response.
* **4MB Dynamic Socket Buffers:**
  * `net.inet.tcp.autorcvbufmax=4194304` (4 MB)
  * `net.inet.tcp.recvspace=2097152` (2 MB)
  * Eliminates memory pressure while ensuring smooth 1080p60 / 4K streaming buffers.
* **TSO Offload:** Hardware TCP Segmentation Offload enabled (`net.inet.tcp.tso=1`) to offload packet processing directly to the network interface controller.

### 3. 🔒 Static Hardware ARP Gateway Lock
* Auto-discovers your local Wi-Fi router's default gateway IP and queries its hardware MAC address.
* Permanently locks the gateway into the Darwin kernel ARP table (`arp -s <ip> <mac> permanent`), completely eliminating ARP discovery latency and protecting against LAN packet poisoning.

### 4. 🧹 Inactive RAM & Flash Storage Cleaners
* **Mach Kernel Memory Purge:** Flushes stale inactive memory pages via native Mach kernel calls and measures exact megabytes reclaimed before and after.
* **Safe Storage Purge:** Reclaims flash storage by clearing expired WebKit caches, crash reporter logs, and stale diagnostic dumps without touching user data.

### 5. 🎯 Priority Process Scheduling
* Elevates critical media and gaming streaming engines (`mediaserverd`, `Stremio`, `NodeMobile`, `YouTube`, gamepads) to high CPU scheduling priority (`nice -10`), preventing background tasks from starving real-time audio/video decoding threads.

---

## 📦 Installation

### Option 1: Add to Sileo or Zebra (APT Repository)
Add the official personal repository to your package manager:
```text
https://nightknight24.github.io/repo/
```
* **[⚡ Add to Sileo](sileo://source/https://nightknight24.github.io/repo/)**
* **[🦓 Add to Zebra](zbra://sources/add/https://nightknight24.github.io/repo/)**

### Option 2: Direct Debian Package (.deb)
Download the clean Debian package directly from releases:
* **[`com.nightknight.antilagshield_1.0.0_iphoneos-arm64.deb`](https://github.com/NightKnight24/AntiLagShield/releases/latest)**

Install via Filza or terminal:
```bash
dpkg -i com.nightknight.antilagshield_1.0.0_iphoneos-arm64.deb
```

---

## 📱 Device Compatibility

Compiled with universal 64-bit arm64 architecture (`minos 12.0`):

| Device Family | Models Supported | iOS / iPadOS Range |
| :--- | :--- | :--- |
| **iPads (A9 - A10X)** | iPad 5th/6th/7th Gen, iPad Air 2, iPad mini 4, iPad Pro 1st/2nd Gen | iPadOS 12.0 – 17.7.x |
| **Modern iPads (M1 - M4)** | iPad mini 5/6, iPad Air 3–5 (M2), iPad Pro (M1, M2, M4) | iPadOS 13.0 – 18.x |
| **iPhones (A9 - A17)** | iPhone 6s through iPhone 16 Pro Max | iOS 12.0 – 18.x |

---

## 🛠️ CLI Quick Reference

The suite includes the standalone `/var/jb/usr/bin/shield_ctl` controller:

### 🔒 Security & Trust Model
* `shield_ctl` elevates to root (`uid=0`) to modify XNU sysctls, lock ARP entries, adjust process priorities, and clean caches.
* Privileged commands (`start`, `stop`, `purge`, `clean`, `daemon`, `run`, `check-root`) enforce a parent-process allow-list (`AntiLagShield`, `SpringBoard`, `backboardd`) when invoked by `mobile`, and otherwise require real root (`sudo` / LaunchDaemon).
* Preferences and state IPC plists (`/var/mobile/Library/Preferences/com.nightknight.antilagshield.plist` and `/var/mobile/Library/Caches/com.nightknight.antilagshield.state.plist`) are `mobile`-writable so the app can persist settings without root; `shield_ctl`, the SpringBoard banner, and the Control Center module enforce strict class/type validation on every read key so malformed or unexpected values safely fall back to defaults instead of crashing SpringBoard. Note that another `mobile`-scoped tweak or terminal process can still modify those plists directly.
* On a jailbroken device, shipping a setuid/persona-elevated helper is still a deliberate trust trade-off. If you prefer CLI-only execution with no setuid/auto-elevation exposure, run `chmod 0755 /var/jb/usr/bin/shield_ctl` and invoke `shield_ctl` via `sudo` in a terminal.

```bash
# Check current active mode
shield_ctl status

# Start Streaming Mode (Adaptive ACK rate 3, 4MB buffer)
shield_ctl start streaming

# Start Gaming Mode (0ms instant ACK, low latency)
shield_ctl start gaming

# Stop shield and restore stock iOS settings
shield_ctl stop

# Clean inactive RAM memory pages
shield_ctl purge

# Safe flash cache clean
shield_ctl clean

# Show or hide the persistent Notification Bar Banner
shield_ctl banner enable
shield_ctl banner disable

# View or auto-detect gateway configuration
shield_ctl config show
shield_ctl config auto
```

---

## 📄 License & Credits

* **Author:** [@NightKnight24](https://github.com/NightKnight24)
* **License:** [MIT License](license.html)
* **Feedback & Discussions:** Check the [YouTube Video Comments](https://www.youtube.com/@NightKnight24) or open an issue on GitHub!
