# 🚀 VS Code Launch Configurations - Quick Reference

## 📱 Available Launch Configurations

### Development Configurations

**🚀 Development (Auto-select Device)** - Default  
Runs on any available device in debug mode

**📱 iPhone (Physical)** - Your iPhone wirelessly  
Best for iOS testing (avoids Xcode 26.1.1 simulator issues)

**📱 iOS Simulator** - iOS Simulator  
⚠️ Known issue with Xcode 26.1.1 - may fail

**🤖 Android Emulator** - Android API 36  
Works perfectly, no known issues

**🌐 Chrome (Web)** - Web browser  
Quick UI testing, fast hot reload

**💻 macOS Desktop** - Native macOS app  
Great for quick iterations

---

### Environment-Specific Configurations

**🧪 Staging - iOS Simulator**  
Tests staging environment on iOS

**🧪 Staging - Android Emulator**  
Tests staging environment on Android

**🚀 Production - Physical iPhone**  
Release mode on physical device

---

### Performance Profiling

**📊 Profile Mode - iOS**  
Performance profiling for iOS

**📊 Profile Mode - Android**  
Performance profiling for Android

---

### Multi-Platform Testing

**🎯 Multi-Platform Test (iOS + Android)**  
Runs on both iOS and Android simultaneously

**🌈 All Platforms**  
Runs on iOS, Android, Web, and macOS all at once!

---

## 🎯 How to Use

### In VS Code:

1. **Open Run Panel**: View → Run (⇧⌘D)
2. **Select Configuration**: Choose from dropdown
3. **Press F5** or click green play button

### Keyboard Shortcuts:

- **F5** - Start Debugging
- **⇧F5** - Stop Debugging  
- **⇧⌘F5** - Restart Debugging
- **⌘K F5** - Run Without Debugging

---

## 🛠️ Available Tasks

Access via: Terminal → Run Task (⇧⌘B)

### Build Tasks:
- **Flutter: Clean** - Clean build artifacts
- **Flutter: Get Packages** - Download dependencies
- **Flutter: Build Runner (Watch)** - Auto-generate code on save
- **Flutter: Build Runner (Build Once)** - Generate code once
- **Flutter: Format Code** - Format all Dart files

### iOS Tasks:
- **iOS: Pod Install** - Install CocoaPods dependencies
- **iOS: Clean Pods** - Remove and reinstall pods
- **Launch iOS Simulator** - Start iOS Simulator

### Android Tasks:
- **Android: Clean Build** - Clean Android build
- **Launch Android Emulator** - Start Android Emulator

### Testing Tasks:
- **Flutter: Analyze** - Run static analysis
- **Flutter: Test** - Run all tests
- **Flutter: Test with Coverage** - Run tests with coverage report

### One-Click Tasks:
- **🚀 Full Clean & Rebuild** - Complete clean and dependency refresh

---

## 🎨 Environment Variables

Each configuration sets `ENV` variable:

- **development** → Dev API, debug features enabled
- **staging** → Staging API, testing features
- **production** → Prod API, analytics enabled

Access in code:
```dart
import 'package:eureka_square/core/config/environment.dart';

final env = Environment.current;
final apiUrl = AppEnvironment.apiBaseUrl;
```

---

## 🚨 Known Issues & Solutions

### iOS Simulator (Xcode 26.1.1)
**Issue**: `Flutter.framework did not contain an Info.plist`  
**Solution**: Use physical iPhone or Android emulator

### How to Use Physical iPhone:
1. Connect iPhone via WiFi to same network
2. Select **📱 iPhone (Physical)** configuration
3. Press F5

### Android Emulator Not Starting:
```bash
# In terminal
flutter emulators --launch Medium_Phone_API_36.1
```

---

## 💡 Pro Tips

### Hot Reload
**During debug session:**
- Type `r` in terminal for hot reload 🔥
- Type `R` for hot restart
- Type `p` to print widget tree

### Multiple Devices
Use **Compounds** to run on multiple devices:
- Select "🎯 Multi-Platform Test"
- Press F5
- App launches on iOS AND Android!

### Quick Device Switch
1. Stop current debug session (⇧F5)
2. Select different configuration
3. Start again (F5)

---

## 📊 Recommended Workflow

### Daily Development:
1. Select **🚀 Development (Auto-select Device)**
2. Press F5
3. Make changes, use hot reload (r)

### Testing on Multiple Platforms:
1. Select **🎯 Multi-Platform Test**
2. Make changes once
3. See updates on iOS and Android simultaneously!

### Before PR/Commit:
1. Run Task: **Flutter: Analyze**
2. Run Task: **Flutter: Test with Coverage**
3. Run Task: **Flutter: Format Code**

### Performance Testing:
1. Select **📊 Profile Mode - iOS** or Android
2. Use DevTools for profiling
3. Check for jank, memory leaks

---

## 🔧 Troubleshooting

### "No devices found"
```bash
flutter devices
flutter emulators
```

### Build errors after git pull
Run Task: **🚀 Full Clean & Rebuild**

### Code generation not working
Run Task: **Flutter: Build Runner (Build Once)**

### iOS build issues
Run Task: **iOS: Clean Pods**

---

## 📝 Customization

### Add New Configuration

Edit `.vscode/launch.json`:

```json
{
  "name": "My Custom Config",
  "request": "launch",
  "type": "dart",
  "program": "lib/main.dart",
  "deviceId": "YOUR_DEVICE_ID",
  "args": [
    "--dart-define=ENV=development",
    "--dart-define=CUSTOM_VAR=value"
  ],
  "flutterMode": "debug"
}
```

### Find Device ID:
```bash
flutter devices
```

---

## 🎓 Learn More

- [Flutter Debugging](https://docs.flutter.dev/testing/debugging)
- [VS Code Dart](https://dartcode.org/)
- [DevTools](https://docs.flutter.dev/tools/devtools)

---

**Happy Coding! 🚀**
