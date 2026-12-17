# Volunteer Event Organizer (Flutter Web)ф

Застосунок для організації волонтерських заходів: Firebase Auth, Cloud Firestore,
Supabase Storage, Provider.

## Середовища (ЛР №7)

| Параметр | `.env.dev` | `.env.prod` |
|---|---|---|
| `APP_ENV` | development | production |
| `APP_NAME` | Volunteer DEV | Volunteer Event Organizer |
| `ENABLE_LOGGING` | true | false |
| `STORAGE`, `SUPABASE_URL` | однакові | однакові |

Публічний anon-ключ Supabase не зберігається в репозиторії: локально він лежить у
`supabase.env` (у `.gitignore`), у CI - у GitHub Secret `SUPABASE_KEY`.

```powershell
# dev: позначка DEV, назва «Volunteer DEV», логування в консоль
flutter run -d chrome --dart-define-from-file=.env.dev --dart-define=SUPABASE_KEY=<anon key>

# prod
flutter run -d chrome --dart-define-from-file=.env.prod --dart-define=SUPABASE_KEY=<anon key>
```

## Перевірки

```powershell
flutter analyze
flutter test --dart-define-from-file=.env.prod
```

## CI/CD

`.github/workflows/ci-cd.yml`: push у `main` -> `flutter analyze` -> `flutter test` ->
`flutter build web` з `.env.prod` -> артефакт `web-build-prod` -> Firebase Hosting
(https://volunteer-manager-37733.web.app).

## Firebase

Правила: `firestore.rules`, `storage.rules`. Після першого входу порожня база
наповнюється демо-даними (`SeedService`).
