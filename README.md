# Share a Folder From Your PC (WiFi / Internet)

Turn a folder on your Windows PC into a share you can open from your phone, laptop or another PC. No cloud, no accounts. Just a small program and one command (or a double-click on a `.bat` file).

**Tools covered:** rclone (recommended), Dufs, Miniserve.

## Contents

1. [Quick start (3 steps)](#quick-start-3-steps)
2. [Which tool should I use?](#which-tool-should-i-use)
3. [Before you start](#before-you-start)
4. [Option 1: rclone (recommended)](#option-1-rclone-recommended)
5. [Option 2: Dufs](#option-2-dufs)
6. [Option 3: Miniserve](#option-3-miniserve)
7. [Easy start/stop with .bat files](#easy-startstop-with-bat-files)
8. [Comparison table](#comparison-table)
9. [Troubleshooting](#troubleshooting)
10. [Access from anywhere (Tailscale)](#access-from-anywhere-tailscale)
11. [Security notes](#security-notes)

---

## Quick start (3 steps)

The fastest way: share a folder over FTP with rclone.

**Step 1: Get rclone**

Download it from https://rclone.org/downloads/ (Windows, 64-bit) and extract `rclone.exe` to `C:\Tools\`.

**Step 2: Start the share**

Open **cmd** or **PowerShell** and run (change the folder and password):

```
C:\Tools\rclone.exe serve ftp "D:\Share" --addr :2121 --user admin --pass yourpass
```

When Windows Firewall asks for permission, tick **Private networks** and click Allow. Leave this window open while sharing.

**Step 3: Open it on another device (same WiFi)**

1. On the PC, run `ipconfig` and find the **IPv4 Address** (for example `192.168.1.5`).
2. On another PC or laptop, paste this into the File Explorer address bar:

   ```
   ftp://192.168.1.5:2121
   ```

3. On your phone, open a file manager that supports FTP (for example ES Explorer), add an FTP connection with that IP, port `2121`, and your username and password.

To stop sharing, press `Ctrl+C` or close the window.

> Prefer a double-click instead of typing? Use the `.bat` files in [Easy start/stop with .bat files](#easy-startstop-with-bat-files).

---

## Which tool should I use?

| I want to... | Use |
|---|---|
| Open the share from Windows Explorer (`ftp://...`) or a phone file manager | **rclone FTP** |
| Mount the share as a drive letter on another PC | **rclone WebDAV or SFTP** + `rclone mount` |
| An encrypted connection (SFTP) | **rclone SFTP** |
| Use only a web browser, with drag-and-drop upload and delete | **Dufs** |
| Quick one-off transfer to a phone by scanning a QR code | **Miniserve** |

If you are not sure, start with **rclone FTP** (Option 1).

---

## Before you start

You need:

- **Both devices on the same WiFi / router.** Not mobile data, and not a guest network.
- **Your PC's IP address.** Run `ipconfig` and read the **IPv4 Address**. If you see several, use the one that starts with the same numbers as your phone's WiFi address.
- **A folder to share**, for example `D:\Share`.
- **Windows Firewall set to allow the program on Private networks.** Windows asks the first time you start a tool. If you miss the popup, other devices will not connect. See [Troubleshooting](#troubleshooting).
- **The network set to Private.** Settings -> Network & Internet -> WiFi -> your network -> **Network profile type: Private**.

> The commands below use `D:\Share`, `admin` and `yourpass` as examples. Change all three to your own values.

---

## Option 1: rclone (recommended)

rclone is mainly a sync tool, but it can also serve a folder over **FTP, WebDAV, SFTP or HTTP**. One program gives you the most ways to connect.

### Install (Windows)

1. Go to https://rclone.org/downloads/
2. Download the Windows 64-bit zip.
3. Extract `rclone.exe` to a folder, for example `C:\Tools\`.

Other install options:

```
# Windows (winget)
winget install Rclone.Rclone

# macOS / Linux (Homebrew)
brew install rclone
```

If `rclone` is not in your PATH, type the full path in commands (`C:\Tools\rclone.exe ...`).

### Choose a mode

```powershell
# FTP: read/write, works from the Windows Explorer address bar and phone file managers
rclone serve ftp "D:\Share" --addr :2121 --user admin --pass yourpass

# WebDAV: read/write, good for mounting as a drive
rclone serve webdav "D:\Share" --addr :8080 --user admin --pass yourpass

# SFTP: read/write, encrypted
rclone serve sftp "D:\Share" --addr :2022 --user admin --pass yourpass

# HTTP: download only (no upload)
rclone serve http "D:\Share" --addr :8080 --user admin --pass yourpass
```

| Mode | Upload | Encrypted | Best for |
|------|--------|-----------|----------|
| `ftp` | Yes | No | Windows Explorer (`ftp://ip:port`), phone file managers like ES Explorer |
| `webdav` | Yes | No | Mounting as a drive, WebDAV apps |
| `sftp` | Yes | Yes | WinSCP, FileZilla, Android file managers |
| `http` | No | No | Simple browser download |

What the flags mean:

| Flag | Meaning |
|------|---------|
| `"D:\Share"` | The folder to share |
| `--addr :2121` | The port to listen on |
| `--user admin` | Username |
| `--pass yourpass` | Password |
| `--read-only` | (optional, for ftp/webdav/sftp) Block all writes |

rclone has no browser upload page. To upload from a phone, use an FTP, WebDAV or SFTP app.

### Connect to the FTP server

After starting it, open this on another device on the same WiFi:

```
ftp://192.168.1.5:2121
```

(Use your PC's IP from `ipconfig`.)

| Device | How to connect |
|--------|----------------|
| **Windows PC / laptop** | Paste the address into the File Explorer address bar, then log in. |
| **Phone (ES Explorer)** | Network section -> add an FTP connection. Enter the PC's IP, port `2121`, username and password. |
| **Other FTP apps** | Host = PC IP, port = `2121`, plus your username and password. |

FTP sends the password unencrypted, so use it on a trusted home WiFi only. For an encrypted option, use SFTP.

### Connect to WebDAV or SFTP

- **WebDAV:** use a WebDAV app on your phone with the URL `http://192.168.1.5:8080`.
- **SFTP:** use WinSCP or FileZilla on a PC, or an SFTP-capable file manager on your phone. Host = PC IP, port = `2022`, protocol = SFTP.

### Mount as a drive letter on another PC (optional)

Use this when you want the shared folder to appear as `Z:` in File Explorer on a laptop.

**On the laptop, one time only:**

1. Install **WinFsp** from https://winfsp.dev/
2. Put `rclone.exe` on the laptop.

**On the PC:** start the WebDAV server.

```
rclone serve webdav "D:\Share" --addr :8080 --user admin --pass yourpass
```

**On the laptop:**

1. Turn your password into rclone's "obscured" form and copy the output:

   ```
   rclone obscure yourpass
   ```

2. Mount (paste the obscured text where it says `OBSCURED`):

   ```
   rclone mount :webdav: Z: --webdav-url http://192.168.1.5:8080 --webdav-user admin --webdav-pass OBSCURED --vfs-cache-mode writes
   ```

`Z:` now appears in File Explorer. Leave that window open. Closing it or pressing `Ctrl+C` unmounts the drive.

SFTP version of the mount (server started with `rclone serve sftp ... --addr :2022`):

```
rclone mount :sftp: Z: --sftp-host 192.168.1.5 --sftp-port 2022 --sftp-user admin --sftp-pass OBSCURED --vfs-cache-mode writes
```

One server is enough for two-way transfer. Copy to `Z:` to send files to the PC, and copy from `Z:` to take files to the laptop.

### Notes

- On the first run, Windows Firewall asks for permission. Allow `rclone.exe` on **Private networks**. FTP also opens extra data ports, so allow the **program**, not just one port.
- If you see `bind: An attempt was made to access a socket in a way forbidden by its access permissions`, Windows has reserved that port. Pick another port, for example `8021`. To see the reserved ranges, run `netsh interface ipv4 show excludedportrange protocol=tcp`.
- Mapping WebDAV as a Windows drive over plain HTTP is blocked by default. Use `rclone mount` as shown above, or use Tailscale / HTTPS.

---

## Option 2: Dufs

Repo: https://github.com/sigoden/dufs

A full file manager in your browser: upload, delete, rename, search, zip download. Best when you want to manage files from any device with just a web browser.

### Install (Windows)

1. Go to https://github.com/sigoden/dufs/releases
2. Download `dufs-<version>-x86_64-pc-windows-msvc.zip`
3. Extract `dufs.exe` to a folder, for example `C:\Tools\`

Other install options:

```bash
# macOS / Linux (Homebrew)
brew install dufs

# Rust / Cargo
cargo install dufs
```

### Quick start

Share a folder (read-only, no password):

```powershell
C:\Tools\dufs.exe "D:\Share" -p 8080
```

Share with uploads, delete and a login:

```powershell
C:\Tools\dufs.exe "D:\Share" -A -p 8080 --auth admin:yourpass@/:rw
```

| Flag | Meaning |
|------|---------|
| `D:\Share` | Folder to serve |
| `-p 8080` | Port |
| `-A` | Allow all write actions (upload, delete, rename, move, search, archive) |
| `--auth user:pass@/:rw` | Login required, read/write access on `/` |

### Open it from another device

1. On the PC, run `ipconfig` and note the IPv4 address (for example `192.168.1.5`).
2. On your phone or laptop (same WiFi), open:

```
http://192.168.1.5:8080
```

3. Allow **Private networks** when Windows Firewall asks.

### Common recipes

**Everyone can read, only admin can write:**

```powershell
dufs.exe "D:\Share" -p 8080 --auth admin:yourpass@/:rw --auth @/
```

**Allow only specific actions instead of `-A`:**

```powershell
dufs.exe "D:\Share" -p 8080 --allow-upload --allow-delete --allow-search --allow-archive
```

**Listen on all interfaces explicitly:**

```powershell
dufs.exe "D:\Share" -b 0.0.0.0 -p 8080
```

**Enable HTTPS (with your own certificate):**

```powershell
dufs.exe "D:\Share" -p 8443 --tls-cert cert.pem --tls-key key.pem
```

**Use a config file:**

```powershell
dufs.exe --config config.yaml
```

Example `config.yaml`:

```yaml
serve-path: 'D:\Share'
bind: 0.0.0.0
port: 8080
auth:
  - admin:yourpass@/:rw
  - '@/'
allow-all: true
```

### Features

- Drag-and-drop upload (files and folders)
- Download a folder as a zip
- Delete, rename, move
- Search
- File preview (images, video, audio, text)
- Resumable upload and download
- WebDAV (can be mounted as a network drive)

### Mount as a drive (WebDAV)

- **macOS:** Finder -> Go -> Connect to Server -> `http://192.168.1.5:8080`
- **Linux:** `davfs2` or your file manager's "Connect to Server"
- **Windows:** This PC -> Map network drive -> `http://192.168.1.5:8080`. Windows blocks basic auth over plain HTTP by default, so this works best over HTTPS or Tailscale. For simple use, the browser UI is easier, or use `rclone mount` from Option 1.

---

## Option 3: Miniserve

Repo: https://github.com/svenstaro/miniserve

Simple and fast. Upload and download from a browser, with a QR code so your phone can open the share by scanning. Best for quick one-off transfers.

### Install (Windows)

1. Go to https://github.com/svenstaro/miniserve/releases
2. Download `miniserve-<version>-x86_64-pc-windows-msvc.exe`
3. Rename it to `miniserve.exe` and put it in a folder, for example `C:\Tools\`

Other install options:

```bash
# macOS / Linux (Homebrew)
brew install miniserve

# Rust / Cargo
cargo install miniserve
```

### Quick start

Share a folder (download only):

```powershell
C:\Tools\miniserve.exe "D:\Share" -p 8080
```

Share with uploads and a login:

```powershell
C:\Tools\miniserve.exe "D:\Share" -p 8080 -u -a admin:yourpass
```

| Flag | Meaning |
|------|---------|
| `D:\Share` | Folder to serve |
| `-p 8080` | Port |
| `-u` | Allow file uploads |
| `-a user:pass` | Require basic auth login |

### Open it from another device

1. Run the command above. Miniserve prints the URLs it is listening on.
2. On your phone or laptop (same WiFi), open the printed address, for example:

```
http://192.168.1.5:8080
```

3. Allow **Private networks** when Windows Firewall asks.

### Scan a QR code from your phone

```powershell
miniserve.exe "D:\Share" -p 8080 -u --qrcode
```

A QR code appears in the terminal. Scan it with your phone camera to open the share.

### Common recipes

**Enable zip download of folders:**

```powershell
miniserve.exe "D:\Share" -p 8080 -z
```

**Upload-enabled share with login and QR code:**

```powershell
miniserve.exe "D:\Share" -p 8080 -u -a admin:yourpass --qrcode
```

**Hide the share behind a random URL path:**

```powershell
miniserve.exe "D:\Share" -p 8080 --random-route
```

**Show hidden files:**

```powershell
miniserve.exe "D:\Share" -p 8080 -H
```

**Enable HTTPS (with your own certificate):**

```powershell
miniserve.exe "D:\Share" -p 8443 --tls-cert cert.pem --tls-key key.pem
```

**See all options:**

```powershell
miniserve.exe --help
```

---

## Easy start/stop with .bat files

Ready-made scripts so you can double-click instead of typing commands.

| File | Tool | What it does |
|------|------|--------------|
| `rclone-ftp-simple.bat` | rclone FTP | Prints the `ftp://` links and starts the FTP server. `Ctrl+C` or close the window to stop. |
| `rclone-share.bat` | rclone WebDAV / SFTP / HTTP | Menu: Start, Stop, Show address, Exit. |
| `dufs-share.bat` | Dufs | Menu: Start, Stop, Show address, Exit. |
| `miniserve-share.bat` | Miniserve | Menu: Start, Stop, Show address, Exit. |

### Setup (all files)

1. Put the tool's `.exe` in a folder, for example `C:\Tools\`.
2. Right-click the `.bat` file -> **Edit** (or open it in Notepad).
3. Change the settings at the top of the file, then save.

**`rclone-ftp-simple.bat`:**

```bat
set "FOLDER=D:\Share"
set "PORT=2121"
set "USER=admin"
set "PASS=yourpass"
```

This file runs `rclone` from your PATH. If rclone is not in your PATH, change the last line of the file to use the full path, for example `C:\Tools\rclone.exe serve ftp ...`.

**`rclone-share.bat`:**

```bat
set "RCLONE_EXE=C:\Tools\rclone.exe"
set "SHARE_DIR=D:\Share"
set "MODE=webdav"
set "PORT=8080"
set "SHARE_USER=admin"
set "SHARE_PASS=changeme"
```

`MODE` can be `webdav`, `sftp` or `http`. For FTP, use `rclone-ftp-simple.bat`.

**`dufs-share.bat`:** uses `DUFS_EXE`, `SHARE_DIR`, `PORT`, `SHARE_USER`, `SHARE_PASS`.

**`miniserve-share.bat`:** uses `MINISERVE_EXE`, `SHARE_DIR`, `PORT`, `SHARE_USER`, `SHARE_PASS`.

> Change the default password. Do not use `%`, `!`, `&`, `^`, quotes or spaces in the password, because they break batch files.

### Using the menu files

Double-click the `.bat` file and choose an option:

```
[1] Start
[2] Stop
[3] Show address to open on phone/laptop
[4] Exit
```

- The menu shows whether the share is **RUNNING** or **stopped**.
- **Start** launches the server and prints the addresses to open.
- **Stop** closes the server. In `rclone-share.bat` this closes **all** running `rclone.exe` processes, so don't use it while another rclone job is running.
- **Show address** prints the addresses again, for when you need them on your phone.

### Notes

- **Dufs** runs minimized in the background. Stop it from the menu, or from Task Manager (`dufs.exe`).
- **Miniserve** opens in its own window with a QR code. Scan it with your phone camera to open the share.
- The scripts use common ports (`8080`, `2121`). Run only one tool at a time on the same port, or give each a different `PORT`.
- On first start, Windows Firewall asks for permission. Allow **Private networks** only.
- To start sharing when Windows boots, press `Win + R`, type `shell:startup`, and put a shortcut to the `.bat` file there.

---

## Comparison table

| | rclone | Dufs | Miniserve |
|---|---|---|---|
| Upload | Yes (FTP / WebDAV / SFTP only) | Yes | Yes |
| Browser upload page | No | Yes | Yes |
| Delete / rename / move | Yes (FTP / WebDAV / SFTP clients) | Yes | No |
| Per-folder permissions | No (only `--read-only`) | Yes | No |
| FTP | Yes | No | No |
| WebDAV | Yes | Yes | No |
| SFTP | Yes | No | No |
| Multiple users | Basic (or htpasswd file) | Yes | Basic |
| QR code | No | No | Yes |
| Size | Large (~50 MB) | Small | Small |
| Best for | FTP / SFTP, mounting as a drive, serving cloud storage | Long-running personal share managed from a browser | Quick one-off transfers |

---

## Troubleshooting

| Problem | What to try |
|---------|-------------|
| Works on the PC (`http://localhost:8080`) but **other devices can't connect** | This is usually the firewall. Set your WiFi network to **Private**, and allow the program on **Private networks** (Windows Security -> Firewall & network protection -> Allow an app through firewall). |
| `ERR_CONNECTION_REFUSED` | Nothing is listening on that port. Make sure the server is running, and check with `netstat -ano \| findstr :8080` (use your port). |
| `bind: ... forbidden by its access permissions` | Windows reserved that port. Use a different port (for example `8021`). See the `netsh ... excludedportrange` command in the rclone notes. |
| Browser shows "site can't be reached" on the phone | The phone must be on the **same WiFi** as the PC (not mobile data or a guest network). Its IP should start with the same numbers as the PC's, for example `192.168.1.`. |
| Still can't reach it on the same WiFi | Your router may have **AP / client isolation** turned on. Turn it off in the router settings. |
| Wrong address | Use `http://` for Dufs / Miniserve / rclone HTTP and WebDAV, and `ftp://` for rclone FTP. The port must match your command. Use the PC IP from `ipconfig`. |
| Login keeps failing | Check the username and password in your command or `.bat` file. Passwords with `%`, `!`, `&`, `^`, quotes or spaces break batch files. |
| The PC's IP changed | Routers hand out new IPs now and then. Re-run `ipconfig`, or set a **DHCP reservation** for your PC in the router. |
| FTP connects but the folder won't list | FTP uses extra data ports. Allow the **program** (`rclone.exe`) on Private networks, not just one port. |

To check that a server really started, run it by hand in a cmd window you keep open. Any error (wrong path, port in use) is printed there.

---

## Access from anywhere (Tailscale)

To reach the share outside your home network without opening router ports:

1. Install [Tailscale](https://tailscale.com/download) on the PC and on every device you want to use.
2. Sign in with the same account on all of them.
3. Find the PC's Tailscale IP (`tailscale ip -4`, usually `100.x.y.z`).
4. Use that IP instead of the WiFi IP, for example `ftp://100.x.y.z:2121` or `http://100.x.y.z:8080`.

Traffic is encrypted, and it works even behind CGNAT.

---

## Security notes

- Do not expose these servers directly to the internet with port forwarding. Use Tailscale or a VPN instead.
- Always set a password when write access is enabled (`-A` in Dufs, `-u` in Miniserve, any rclone mode other than `http`).
- FTP, WebDAV over HTTP and plain HTTP send passwords unencrypted. Use them on a trusted network only, or use SFTP / Tailscale.
- Allow the firewall prompt for **Private networks** only, not Public.
- Use a strong password. Anyone on the same WiFi can reach the port.
- Stop sharing by closing the terminal window or pressing `Ctrl+C`.
