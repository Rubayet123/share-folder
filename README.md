# Share a Folder Over WiFi / Internet

Serve any folder from your PC and access it from your laptop or phone with just a browser. Two tools, both single-file, no install needed:

1. [Dufs](#1-dufs) - full file manager (upload, delete, rename, WebDAV, per-user permissions)
2. [Miniserve](#2-miniserve) - simple and fast (upload, download, QR code)

> Both tools serve over plain HTTP by default. Use them on a trusted network, or over [Tailscale](#access-from-anywhere-tailscale), which encrypts the traffic.

---

## 1. Dufs

Repo: https://github.com/sigoden/dufs

### Install (Windows)

1. Go to https://github.com/sigoden/dufs/releases
2. Download `dufs-<version>-x86_64-pc-windows-msvc.zip`
3. Extract `dufs.exe` to a folder, e.g. `C:\Tools\`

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

1. On the PC, run `ipconfig` and note the IPv4 address (e.g. `192.168.1.5`).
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
- **Windows:** This PC -> Map network drive -> `http://192.168.1.5:8080`. Windows blocks basic auth over plain HTTP by default, so it works best over HTTPS or Tailscale. For simple use, the browser UI is easier.

### Auto-start with a `.bat` file

Create `start-share.bat`:

```bat
@echo off
C:\Tools\dufs.exe "D:\Share" -A -p 8080 --auth admin:yourpass@/:rw
pause
```

Double-click it to start sharing.

---

## 2. Miniserve

Repo: https://github.com/svenstaro/miniserve

### Install (Windows)

1. Go to https://github.com/svenstaro/miniserve/releases
2. Download `miniserve-<version>-x86_64-pc-windows-msvc.exe`
3. Rename it to `miniserve.exe` and put it in e.g. `C:\Tools\`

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
2. On your phone or laptop (same WiFi), open the printed address, e.g.:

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

### Auto-start with a `.bat` file

Create `start-share.bat`:

```bat
@echo off
C:\Tools\miniserve.exe "D:\Share" -p 8080 -u -a admin:yourpass --qrcode
pause
```

---


## 3. rclone (optional)

rclone is mainly a sync tool, but it can also serve a folder over FTP, WebDAV, SFTP or HTTP.

Download: https://rclone.org/downloads/ (extract `rclone.exe` to e.g. `C:\Tools\`)

### Quick start

```powershell
# FTP (read/write, works from the Windows Explorer address bar)
rclone serve ftp "D:\Share" --addr :2121 --user admin --pass yourpass

# WebDAV (read/write, add --read-only to block writes)
rclone serve webdav "D:\Share" --addr :8080 --user admin --pass yourpass

# SFTP (read/write, encrypted)
rclone serve sftp "D:\Share" --addr :2022 --user admin --pass yourpass

# HTTP (download only, no upload)
rclone serve http "D:\Share" --addr :8080 --user admin --pass yourpass
```

| Mode | Upload | Best for |
|------|--------|----------|
| `ftp` | Yes | Windows Explorer (`ftp://ip:port`), phone file managers like ES Explorer |
| `webdav` | Yes | Mounting as a drive, WebDAV apps |
| `sftp` | Yes | WinSCP, FileZilla, Android file managers (encrypted) |
| `http` | No | Simple browser download |

rclone has no browser upload page. For uploads from a phone, use an FTP, WebDAV or SFTP app.

### Connect to the FTP server

After starting it, open this on another device on the same WiFi:

```
ftp://192.168.0.106:2121
```

- **Windows PC / laptop:** paste the address into the File Explorer address bar and log in.
- **Phone (ES Explorer):** add an FTP connection with the PC's IP, port `2121`, and your username and password.

FTP sends passwords unencrypted, so use it on a trusted home WiFi only. For an encrypted option, use SFTP.

### Easy start with `.bat` files

**FTP: `rclone-ftp-simple.bat`**

Edit the settings at the top of the file:

```bat
set "FOLDER=D:\Share"
set "PORT=2121"
set "USER=admin"
set "PASS=yourpass"
```

Double-click it. It prints the `ftp://` links to open on your other devices and starts the server. Press `Ctrl+C` or close the window to stop.

**WebDAV / SFTP / HTTP: `rclone-share.bat`**

Edit the settings at the top of the file:

```bat
set "RCLONE_EXE=C:\Tools\rclone.exe"
set "SHARE_DIR=D:\Share"
set "MODE=webdav"
set "PORT=8080"
set "SHARE_USER=admin"
set "SHARE_PASS=changeme"
```

Double-click the file and choose **Start**, **Stop** or **Show address**.

Notes:

- In `rclone-share.bat`, `MODE` can be `webdav`, `sftp` or `http`.
- **Stop** closes all running `rclone.exe` processes, so don't use it while another rclone job is running.
- Do not use `%`, `!`, `&`, `^`, quotes or spaces in the password.
- On the first run, Windows Firewall will ask for permission. Allow `rclone.exe` on **Private networks**. FTP also uses extra data ports, so allow the program, not just one port.
- If you get `bind: An attempt was made to access a socket in a way forbidden by its access permissions`, Windows has reserved that port. Pick another port (e.g. `8021`). To see the reserved ranges, run `netsh interface ipv4 show excludedportrange protocol=tcp`.
- Mapping WebDAV as a Windows drive over plain HTTP is blocked by default. Use Tailscale or HTTPS, or use a WebDAV app instead.

---

## Dufs vs Miniserve vs rclone

| | Dufs | Miniserve | rclone |
|---|---|---|---|
| Upload | Yes | Yes | Yes (FTP / WebDAV / SFTP only) |
| Browser upload page | Yes | Yes | No |
| Delete / rename / move | Yes | No | Yes (FTP / WebDAV / SFTP clients) |
| Per-folder permissions | Yes | No | No (only `--read-only`) |
| FTP | No | No | Yes |
| WebDAV | Yes | No | Yes |
| SFTP | No | No | Yes |
| Multiple users | Yes | Basic | Basic (or htpasswd file) |
| QR code | No | Yes | No |
| Size | Small | Small | Large (~50 MB) |
| Best for | Long-running personal share | Quick one-off transfers | FTP / SFTP, or serving cloud storage |

---

## Access from anywhere (Tailscale)

To reach the share outside your home network, without opening router ports:

1. Install [Tailscale](https://tailscale.com/download) on the PC and on every device you want to use.
2. Sign in with the same account on all of them.
3. Find the PC's Tailscale IP (`tailscale ip -4`, usually `100.x.y.z`).
4. Open `http://100.x.y.z:8080` from any of your devices.

Traffic is encrypted, and it works even behind CGNAT.

---

## Security notes

- Do not expose these servers directly to the internet with port forwarding. Use Tailscale or a VPN instead.
- Always set a password when write access (`-A` or `-u`) is enabled.
- Allow the firewall prompt for **Private networks** only, not Public.
- Use a strong password. Anyone on the same WiFi can reach the port.
- Stop sharing by closing the terminal window or pressing `Ctrl+C`.


---

## Easy Start / Stop (Windows .bat files)

Two ready-made menu scripts, one per tool. Double-click to start or stop sharing, with no typing commands.

| File | Tool |
|------|------|
| `dufs-share.bat` | Dufs |
| `miniserve-share.bat` | Miniserve |

### Setup

1. Put `dufs.exe` and/or `miniserve.exe` in a folder, e.g. `C:\Tools\`.
2. Right-click the `.bat` file -> **Edit** (or open it in Notepad).
3. Change the settings at the top of the file:

```bat
set "DUFS_EXE=C:\Tools\dufs.exe"      REM (miniserve-share.bat uses MINISERVE_EXE)
set "SHARE_DIR=D:\Share"
set "PORT=8080"
set "SHARE_USER=admin"
set "SHARE_PASS=changeme"
```

4. Save the file.

> Change `SHARE_PASS` from the default. Do not use `%`, `!`, `&`, `^`, quotes or spaces in the password, because they break batch files.

### Usage

Double-click the `.bat` file and pick an option:

```
[1] Start
[2] Stop
[3] Show address to open on phone/laptop
[4] Exit
```

- The menu shows whether the share is currently **RUNNING** or **stopped**.
- **Start** launches the server and prints the addresses to open, e.g. `http://192.168.1.5:8080`.
- **Stop** closes the server.
- **Show address** prints the addresses again, for when you need them on your phone.

### Notes

- **Dufs** runs minimized in the background. Stop it from the menu, or from Task Manager (`dufs.exe`).
- **Miniserve** opens in its own window with a QR code. Scan it with your phone camera to open the share.
- Both scripts use port `8080` by default, so run only one at a time, or give one a different `PORT`.
- On first start, Windows Firewall will ask for permission. Allow **Private networks** only.
- To start sharing when Windows boots, press `Win + R`, type `shell:startup`, and put a shortcut to the `.bat` file there.
