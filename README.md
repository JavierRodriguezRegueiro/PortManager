# PortManager

A lightweight macOS menu bar application for monitoring and managing TCP ports on your system. PortManager allows you to maintain a whitelist of ports to monitor and provides the ability to kill processes directly from the menu bar.

![macOS](https://img.shields.io/badge/macOS-13.0+-blue)
![Swift](https://img.shields.io/badge/Swift-5.0+-orange)
![SwiftUI](https://img.shields.io/badge/SwiftUI-blue)

## Features

### Core Functionality
- **Port Monitoring**: Automatically scans for active TCP ports listening on your system
- **Whitelist Filtering**: Only displays ports you've explicitly added to your whitelist
- **Process Information**: Shows process name and PID for each port
- **Process Termination**: Kill processes directly from the UI with confirmation dialogs
- **Auto-Refresh**: Continuously monitors ports every 5 seconds while the menu is open
- **Persistent Storage**: Whitelist is saved to UserDefaults and persists across app launches

### User Interface
- **Menu Bar Only**: Lives exclusively in the menu bar (no dock icon)
- **Tabbed Interface**: Switch between "Active Ports" and "Whitelist" views
- **Empty States**: Clear messaging when no ports are monitored or active
- **Input Validation**: Prevents invalid port numbers and duplicates
- **Confirmation Dialogs**: Prevents accidental process termination

## Requirements

- **macOS 13.0+** (Ventura or later)
- **Xcode 15.0+** (for building)
- **Swift 5.0+**

## Building the Project

### Prerequisites

1. Install Xcode from the Mac App Store
2. Ensure Xcode Command Line Tools are installed:
   ```bash
   xcode-select --install
   ```

3. If Xcode hasn't been launched before, run first-launch setup:
   ```bash
   sudo xcodebuild -runFirstLaunch
   ```

### Build Steps

#### Option 1: Build with Xcode GUI
1. Open `PortManager.xcodeproj` in Xcode
2. Select the "PortManager" scheme
3. Press `Cmd+B` to build, or `Cmd+R` to build and run

#### Option 2: Build with xcodebuild CLI
```bash
cd /Users/javierrodriguezregueiro/workspaces/PortManager
xcodebuild -project PortManager.xcodeproj \
           -scheme PortManager \
           -configuration Release \
           build
```

The compiled app will be located in `DerivedData/PortManager/Build/Products/Release/PortManager.app`

#### Option 3: Build with Swift compiler (type-check only)
```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swiftc \
  -typecheck \
  -target x86_64-apple-macosx13.0 \
  -sdk $(xcrun --sdk macosx --show-sdk-path) \
  PortManager/Models/*.swift \
  PortManager/Services/*.swift \
  PortManager/ViewModels/*.swift \
  PortManager/Views/*.swift \
  PortManager/App/*.swift
```

## Launching the Application

### From Xcode
1. Open the project in Xcode
2. Press `Cmd+R` to run
3. Look for the network icon (📡) in your menu bar

### From Finder
1. Build the project using one of the methods above
2. Navigate to the built app location
3. Double-click `PortManager.app`
4. The app will appear in your menu bar (no dock icon will be shown)

### Important: Security Permissions

**PortManager requires Full Disk Access or Developer Tools permissions to function properly.**

This is because the app needs to:
- Run `lsof` to scan for listening ports
- Run `ps` to resolve full process names
- Send `kill` signals to terminate processes

#### Granting Permissions
1. Open **System Settings** → **Privacy & Security** → **Full Disk Access**
2. Click the `+` button
3. Add `PortManager.app`
4. Restart the application

Alternatively, if running from Xcode, grant permission to Xcode itself.

## Using PortManager

### Adding Ports to Whitelist
1. Click the PortManager icon in the menu bar
2. Switch to the **Whitelist** tab
3. Enter a port number (1-65535) in the text field
4. Click **Add** or press Enter
5. The port will appear in the whitelist

### Monitoring Active Ports
1. Add ports to your whitelist first
2. Switch to the **Active Ports** tab
3. Any whitelisted ports that are currently listening will appear
4. Each entry shows:
   - Port number (e.g., `:3000`)
   - Process name (e.g., `node`)
   - Process ID (e.g., `PID 1234`)
   - **Kill** button

### Killing a Process
1. Click the **Kill** button next to a port
2. Confirm the action in the dialog
3. The process will be terminated with `SIGKILL`
4. The port will disappear from the list immediately

### Refreshing
- **Automatic**: The port list refreshes every 5 seconds while the menu is open
- **Manual**: Click the **Refresh Now** button for immediate update

### Quitting
Click the **Quit** button in the menu, or use the standard macOS quit methods.

## Architecture

### Project Structure
```
PortManager/
├── App/
│   └── PortManagerApp.swift         # @main entry point, MenuBarExtra
├── Models/
│   ├── PortInfo.swift                # Port data model
│   └── Whitelist.swift               # Whitelist wrapper
├── Services/
│   ├── PortScanner.swift             # lsof/ps integration
│   ├── ProcessKiller.swift           # POSIX kill wrapper
│   └── WhitelistStore.swift          # UserDefaults persistence
├── ViewModels/
│   └── PortListViewModel.swift       # Business logic & timer
└── Views/
    ├── MenuBarIcon.swift             # Root view with tabs
    ├── PortListView.swift            # Active ports list
    ├── PortRowView.swift             # Individual port row
    └── WhitelistEditorView.swift     # Whitelist management
```

### Technical Implementation

#### Port Scanning
- Executes `/usr/sbin/lsof -iTCP -sTCP:LISTEN -nP`
- Parses output to extract PID and port from column 1 and 8
- Resolves full process names via `/bin/ps -p <pid> -o comm=`
- Deduplicates entries by `(pid, port)` tuple

#### Process Termination
- Uses direct POSIX `Darwin.kill(pid, SIGKILL)` call
- Handles errors: `ESRCH` (no such process), `EPERM` (permission denied)
- No subprocess spawning required

#### State Management
- `WhitelistStore`: ObservableObject with automatic UserDefaults persistence
- `PortListViewModel`: @MainActor for thread-safe UI updates
- Auto-refresh uses `Task.sleep()` in async loop
- Whitelist changes trigger immediate port scan refresh

#### UI Architecture
- `MenuBarExtra` with `.window` style for full SwiftUI support (macOS 13+)
- `LSUIElement = true` in Info.plist hides dock icon
- App Sandbox disabled to allow system tool execution
- Confirmation dialogs prevent accidental terminations

## Configuration Files

### Info.plist
```xml
<key>LSUIElement</key>
<true/>
```
Hides the app from the dock.

### PortManager.entitlements
```xml
<key>com.apple.security.app-sandbox</key>
<false/>
```
Disables App Sandbox (required for lsof, ps, kill access).

## Testing

### Manual Testing Steps
1. **Verify menu bar appearance**: No dock icon should appear
2. **Add ports to whitelist**: Try 3000, 8080, 5432
3. **Start test server**:
   ```bash
   python3 -m http.server 3000
   ```
4. **Verify detection**: Port 3000 should appear with process name `python3`
5. **Kill process**: Click Kill button, confirm the process terminates
6. **Test persistence**: Quit and relaunch, whitelist should remain
7. **Test auto-refresh**: Start/stop processes, verify updates within 5 seconds
8. **Test validation**: Try invalid inputs (letters, 0, 99999, duplicates)

### Edge Cases Handled
- Empty whitelist (shows helpful message)
- No active ports (shows empty state)
- Process already terminated (error handling)
- Permission denied (error message)
- Invalid port input (validation prevents submission)
- Duplicate whitelist entries (prevented)

## Known Limitations

1. **Requires elevated permissions**: Cannot function without Full Disk Access
2. **macOS only**: Uses Darwin/POSIX APIs specific to macOS
3. **TCP only**: Does not monitor UDP ports
4. **LISTEN state only**: Does not show established connections
5. **No process grouping**: Each PID/port combination shown separately

## Future Enhancements

Potential features for future versions:
- UDP port monitoring
- Export/import whitelist
- Process details view
- Port history tracking
- Notifications for new ports
- Custom refresh intervals
- Search/filter in whitelist
- Dark mode icon variants

## Troubleshooting

### App doesn't appear in menu bar
- Check that `LSUIElement` is set to `true` in Info.plist
- Verify the app is actually running (check Activity Monitor)

### No ports showing
- Add ports to whitelist first
- Ensure processes are actually listening on those ports
- Grant Full Disk Access permission
- Click Refresh Now manually

### Kill button doesn't work
- Check Full Disk Access permission
- Some system processes may require `sudo` (not supported in current version)
- Process may have already terminated

### Whitelist not persisting
- Check UserDefaults access
- Verify app bundle identifier is correct
- Check Console.app for error messages

## License

This project is created for educational and personal use.

## Credits

Built with SwiftUI and modern Swift concurrency (async/await).
