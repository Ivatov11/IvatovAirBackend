# Render deployment

1. Upload this project to a GitHub repository.
2. In Render choose **New + → Blueprint**, connect the repository and select `render.yaml`.
3. Render creates the Node web service and PostgreSQL database. Wait for both to become Live.
4. Copy the web service URL, for example `https://ivatovair-api.onrender.com`.
5. Build the Flutter app with that URL:

```bash
flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=https://ivatovair-api.onrender.com
```

The API stores only `phone`, `email`, and `password_hash` in the `users` table. The raw password is never stored; it is hashed with bcrypt. JWT tokens are returned after successful registration/login.

API:
- `GET /health`
- `POST /auth/register` with `{ "phone": "+998901234567", "email": "user@example.com", "password": "at-least-8-chars" }`
- `POST /auth/login` with `{ "identifier": "email or phone", "password": "..." }`
- `GET /auth/me` with `Authorization: Bearer <token>`

Important: use HTTPS service URL in the released app. Render's free web service may sleep when idle and take a little time to wake up. Flight listings and payment in this project are still demo data; this deployment adds real account registration/login only.
