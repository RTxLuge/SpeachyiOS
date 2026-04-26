# Speachy iOS — Xcode Project Setup

Step-by-step guide to set up the Xcode project with the main app and keyboard extension.

---

## 1. Create a New Xcode Project

1. Open Xcode → **File → New → Project**
2. Choose **iOS → App**
3. Settings:
   - **Product Name:** `Speachy`
   - **Team:** Your Apple Developer Team
   - **Organization Identifier:** `com.luisgaertner`
   - **Interface:** SwiftUI
   - **Language:** Swift
4. Save the project

---

## 2. Add Keyboard Extension Target

1. In Xcode: **File → New → Target**
2. Choose **iOS → Custom Keyboard Extension**
3. Settings:
   - **Product Name:** `SpeachyKeyboard`
   - **Language:** Swift
   - **Embed in Application:** Speachy
4. Activate the scheme when prompted

---

## 3. Add Source Files

### Shared Files (both targets):

1. Create a group named **Shared** in Xcode (Right-click → New Group)
2. Create these Swift files and copy the code from `Shared/`:
   - `SharedSettings.swift`
   - `WhisperService.swift`
   - `RewriteService.swift`
   - `AudioRecorderiOS.swift`

3. **Important — Target Membership:** Select each file and check both targets:
   - [x] Speachy
   - [x] SpeachyKeyboard

### Main App Files (Speachy target only):

Replace the auto-generated files:
- `SpeachyApp.swift` — replace with code from `SpeachyApp/SpeachyApp.swift`
- `ContentView.swift` — replace with code from `SpeachyApp/ContentView.swift`
- Create new file `RecordingView.swift` — copy from `SpeachyApp/RecordingView.swift`

### Keyboard Extension Files (SpeachyKeyboard target only):

- Replace `KeyboardViewController.swift` with code from `SpeachyKeyboard/KeyboardViewController.swift`
- Create new file `KeyboardView.swift` — copy from `SpeachyKeyboard/KeyboardView.swift`

---

## 4. Configure Info.plist

### Speachy (Main App):

Add to Info.plist:
- `NSMicrophoneUsageDescription` = `Speachy needs microphone access to record speech and convert it to text.`

Also add a URL Type:
- **Identifier:** `com.luisgaertner.speachy`
- **URL Schemes:** `speachy`

### SpeachyKeyboard:

Open Info.plist as Source Code and ensure this exists:
```xml
<key>NSExtension</key>
<dict>
    <key>NSExtensionAttributes</key>
    <dict>
        <key>IsASCIICapable</key>
        <false/>
        <key>PrefersRightToLeft</key>
        <false/>
        <key>PrimaryLanguage</key>
        <string>de-DE</string>
        <key>RequestsOpenAccess</key>
        <true/>
    </dict>
    <key>NSExtensionPointIdentifier</key>
    <string>com.apple.keyboard-service</string>
    <key>NSExtensionPrincipalClass</key>
    <string>$(PRODUCT_MODULE_NAME).KeyboardViewController</string>
</dict>
```

---

## 5. Set Deployment Target

Set **iOS Deployment Target** to **18.0** for both targets under **General → Minimum Deployments**.

---

## 6. Build & Run

1. Select your iPhone as the target device
2. Select the **Speachy** scheme
3. **Cmd+R** to build and run

> First run on a physical iPhone: Go to **Settings → General → VPN & Device Management** and trust your developer profile.

---

## 7. Activate Keyboard on iPhone

1. Open the **Speachy** app and enter your OpenAI API key
2. Go to **Settings → General → Keyboard → Keyboards**
3. Tap **Add New Keyboard**
4. Select **Speachy** under third-party keyboards
5. Tap **Speachy** → Enable **Allow Full Access**

---

## 8. Usage

### Recording (in the Speachy App):
1. Open the Speachy app
2. Tap **Normal** or **Formal** recording
3. Tap the mic button to start, tap again to stop
4. The transcribed text is copied to your clipboard
5. Go back to your app and paste

### Keyboard (quick paste):
1. In any text field, switch to the Speachy keyboard (hold globe icon)
2. Tap **Insert** to paste the last transcription

---

## Project Structure

```
Speachy.xcodeproj
├── Speachy/                        (Main App Target)
│   ├── SpeachyApp.swift            (App Entry Point)
│   ├── ContentView.swift           (Settings UI)
│   ├── RecordingView.swift         (Recording + Transcription UI)
│   └── Info.plist
├── SpeachyKeyboard/                (Keyboard Extension Target)
│   ├── KeyboardViewController.swift (Extension Controller)
│   ├── KeyboardView.swift          (Keyboard UI)
│   └── Info.plist
└── Shared/                         (Both Targets)
    ├── SharedSettings.swift        (UserDefaults Settings)
    ├── WhisperService.swift        (OpenAI Whisper API)
    ├── RewriteService.swift        (GPT-4o-mini Formal Rewriting)
    └── AudioRecorderiOS.swift      (AVAudioEngine Recording)
```
