# WeatherSphere Pro - Release Checklist

## Pre-Release Checklist

### 1. Code Quality ✅
- [x] Remove all debug print statements
- [x] Remove console.log statements
- [x] Clean up unused imports
- [x] Fix all linting warnings
- [x] Remove TODO/FIXME comments (or document them)
- [x] Code review completed

### 2. Configuration ✅
- [x] API key configured (currently in code - consider moving to environment variables for production)
- [x] App name set correctly (Android & iOS)
- [x] Package name/Bundle ID configured
- [x] Version number updated in `pubspec.yaml`
- [x] Version code incremented

### 3. Android Release Configuration
- [x] `minSdk` version set appropriately
- [x] `targetSdk` version set to latest
- [x] Permissions configured in `AndroidManifest.xml`
- [x] App label set to "WeatherSphere Pro"
- [ ] **TODO**: Create release signing key
- [ ] **TODO**: Configure ProGuard rules (if needed)
- [ ] **TODO**: Test on multiple Android versions

### 4. iOS Release Configuration
- [x] Bundle identifier configured
- [x] Display name set to "WeatherSphere Pro"
- [x] Location permissions configured in `Info.plist`
- [ ] **TODO**: Configure App Store Connect
- [ ] **TODO**: Test on multiple iOS versions
- [ ] **TODO**: Configure code signing

### 5. Security
- [ ] **IMPORTANT**: Move API key to environment variables or secure storage
- [x] Remove hardcoded sensitive data
- [x] Review permissions (only request what's needed)
- [ ] **TODO**: Enable ProGuard/R8 for Android (obfuscation)

### 6. Testing
- [ ] Test all features on physical devices
- [ ] Test location services
- [ ] Test network error handling
- [ ] Test offline behavior
- [ ] Test on different screen sizes
- [ ] Test on Android and iOS
- [ ] Performance testing
- [ ] Memory leak testing

### 7. Assets & Resources
- [x] All Lottie animations present
- [x] App icons configured
- [x] Splash screen configured
- [ ] **TODO**: Add app screenshots for store listings
- [ ] **TODO**: Add app description for stores

### 8. Documentation
- [x] README.md updated
- [x] Code comments added where needed
- [ ] **TODO**: Add user guide/documentation
- [ ] **TODO**: Add changelog

### 9. Build & Release
- [ ] Build release APK: `flutter build apk --release`
- [ ] Build release App Bundle: `flutter build appbundle --release`
- [ ] Build iOS release: `flutter build ios --release`
- [ ] Test release builds thoroughly
- [ ] Upload to Google Play Console
- [ ] Upload to App Store Connect

### 10. Post-Release
- [ ] Monitor crash reports
- [ ] Monitor user feedback
- [ ] Plan next version features
- [ ] Update documentation based on feedback

## Current Version
- **Version**: 1.0.0+1
- **Build Date**: $(date)

## Notes
- API key is currently hardcoded in `lib/core/constants/api_constants.dart`
- Consider using `flutter_dotenv` or `--dart-define` for production
- PrettyDioLogger is only enabled in debug mode (good!)
- All debug prints have been removed

## Security Recommendations
1. **API Key Management**: 
   - For production, use environment variables or Flutter's `--dart-define`
   - Example: `flutter build apk --release --dart-define=API_KEY=your_key`
   - Or use `flutter_dotenv` package

2. **Code Obfuscation**:
   - Enable ProGuard for Android
   - Enable code obfuscation in Flutter: `flutter build apk --release --obfuscate --split-debug-info=./debug-info`

3. **API Key Restrictions**:
   - Set up API key restrictions in OpenWeatherMap dashboard
   - Limit to specific app package names/IPs if possible

## Build Commands

### Android
```bash
# Release APK
flutter build apk --release

# Release App Bundle (for Play Store)
flutter build appbundle --release

# With obfuscation
flutter build apk --release --obfuscate --split-debug-info=./debug-info
```

### iOS
```bash
# Release build
flutter build ios --release

# Archive for App Store
flutter build ipa --release
```

## Testing Commands
```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Analyze code
flutter analyze

# Check for unused dependencies
flutter pub deps
```


