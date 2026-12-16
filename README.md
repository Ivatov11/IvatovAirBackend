# IvatovAir

Flutter ilovasi va Render uchun Node.js autentifikatsiya serveri.

## Tuzilishi
- `lib/` — Flutter Android ilovasi
- `backend/` — Node.js + Express API
- `render.yaml` — Render Blueprint (Web Service + PostgreSQL)

## Ishga tushirish
`flutter pub get` so‘ng:

```bash
flutter run --dart-define=API_BASE_URL=https://YOUR-SERVICE.onrender.com
```

Renderga joylash va APK yig‘ish bo‘yicha `backend/README_RENDER.md` fayliga qarang.

## Eslatma
Ro‘yxatdan o‘tish uchun telefon raqami, email va parol talab qilinadi. Server bazasida foydalanuvchi uchun faqat telefon, email va parolning bcrypt xeshi saqlanadi. Parolning o‘zi saqlanmaydi. Reyslar va to‘lovlar hozircha demo.
