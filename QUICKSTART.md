# Quick Start Guide

## For Server Administrators

### 1. Install the Mutator (5 minutes)

1. Copy `Mutator/System/UTAdmin.u` to your UT2004's `System/` folder
2. Copy `Mutator/System/UTAdmin.ini` to your UT2004's `System/` folder
3. Edit `UTAdmin.ini` and change the password:
   ```ini
   AdminPasscode=your_secure_password
   ```
4. Start your server with the mutator:
   ```bash
   UT2004.exe "DM-Rankin?Mutator=UTAdmin.UTAdmin" -server
   ```

### 2. Connect from the App

1. Install the APK on your Android device (or build from source)
2. Open the app
3. Enter your server's IP, port (7778), and password
4. Tap Connect!

## For Developers

### Building the Mutator

```bash
cd UT2004/UTAdmin
ucc.exe make
```

### Building the Flutter App

```bash
cd FlutterApp
flutter pub get
flutter build apk --release
```

The APK will be in `build/app/outputs/flutter-apk/app-release.apk`

## Testing Locally

1. Start UT2004 server with the mutator
2. Test with Python:
   ```python
   import socket, json
   s = socket.socket()
   s.connect(('localhost', 7778))
   s.send(b'AUTH changeme\n')
   print(s.recv(1024).decode())
   s.close()
   ```

## Default Settings

- **Port**: 7778
- **Default Password**: `changeme` (CHANGE THIS!)
- **Protocol**: TCP, line-based JSON

## Firewall Configuration

Open TCP port 7778 (or your configured port) in your firewall:

**Windows:**
```powershell
netsh advfirewall firewall add rule name="UTAdmin" dir=in action=allow protocol=TCP localport=7778
```

**Linux:**
```bash
sudo ufw allow 7778/tcp
```

## Need Help?

See the full [README.md](README.md) for detailed documentation.
