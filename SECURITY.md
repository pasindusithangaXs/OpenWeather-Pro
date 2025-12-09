# Security Guidelines for WeatherSphere Pro

## API Key Security

### Current Implementation
The OpenWeatherMap API key is currently stored in `lib/core/constants/api_constants.dart`. This is acceptable for development but should be improved for production.

### Recommended Production Approach

#### Option 1: Using Dart Defines (Recommended)
Build with API key as a define:
```bash
flutter build apk --release --dart-define=API_KEY=your_actual_api_key
```

Update `api_constants.dart`:
```dart
static const String apiKey = String.fromEnvironment('API_KEY', defaultValue: '');
```

#### Option 2: Using Environment Variables
Use `flutter_dotenv` package:
1. Add to `pubspec.yaml`: `flutter_dotenv: ^5.1.0`
2. Create `.env` file (add to `.gitignore`)
3. Load in `main.dart`: `await dotenv.load(fileName: ".env")`
4. Access: `dotenv.env['API_KEY']`

#### Option 3: Remote Configuration
- Store API key on a secure backend
- Fetch on app startup
- Cache securely using Flutter Secure Storage

## Code Obfuscation

### Android
Enable ProGuard/R8:
```bash
flutter build apk --release --obfuscate --split-debug-info=./debug-info
```

### iOS
Enable code obfuscation in Xcode build settings.

## Network Security

### Certificate Pinning (Optional)
For enhanced security, consider implementing certificate pinning for API calls:
- Use `dio_certificate_pinning` package
- Pin OpenWeatherMap certificates

### HTTPS Only
- All API calls use HTTPS
- No HTTP endpoints

## Data Storage

### Sensitive Data
- Use `flutter_secure_storage` for sensitive data
- Never store API keys in SharedPreferences
- Encrypt sensitive user data

### Local Storage
- Hive is used for non-sensitive data (favorites)
- SharedPreferences for app settings (non-sensitive)

## Permissions

### Location Permissions
- Only request when needed
- Explain why location is needed
- Handle permission denials gracefully

### Network Permissions
- Required for weather data
- Handled automatically by Android/iOS

## Best Practices

1. **Never commit API keys to version control**
   - Use `.gitignore` for `.env` files
   - Use environment variables or secure storage

2. **Rotate API keys regularly**
   - Change keys if compromised
   - Monitor API usage

3. **Implement rate limiting**
   - Handle 429 (Too Many Requests) errors
   - Implement request throttling

4. **Error Handling**
   - Don't expose sensitive information in error messages
   - Log errors securely

5. **Update Dependencies**
   - Regularly update packages for security patches
   - Use `flutter pub outdated` to check

## Security Checklist

- [ ] API key not in version control
- [ ] Code obfuscation enabled for release
- [ ] HTTPS only for network calls
- [ ] Sensitive data encrypted
- [ ] Permissions properly requested
- [ ] Error messages don't expose sensitive info
- [ ] Dependencies up to date
- [ ] Security testing completed

## Reporting Security Issues

If you discover a security vulnerability, please:
1. Do NOT open a public issue
2. Email security concerns privately
3. Provide detailed information about the vulnerability
4. Allow time for the issue to be addressed before public disclosure


