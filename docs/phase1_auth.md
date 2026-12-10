# RideX Captain – Phase 1 Auth Notes

## Demo authentication

- Enabled when `APP_ENV != production` **and** `DEMO_AUTH_ENABLED=true` (default in development).
- Demo OTP: `123456` (`DEMO_OTP` dart-define).
- Production must launch with:

```bash
flutter run --dart-define=APP_ENV=production --dart-define=DEMO_AUTH_ENABLED=false
```

In production mode, `DemoAuthRemoteDataSource` rejects OTP requests.

## Demo mobile numbers

| Number | Behaviour |
|--------|-----------|
| `9876543210` | Existing approved demo captain |
| Numbers ending in `0000` | Existing approved demo captain |
| Any other valid Indian mobile | New captain (`approvalStatus: notStarted`) |

## Session storage

- Access / refresh tokens → Flutter Secure Storage
- Driver session snapshot → Shared Preferences (non-secret profile fields only)
