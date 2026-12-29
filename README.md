<div align="center">
  <h1>🏎️ BOX BOX — Everything Before and After Lights Out</h1>
  <p><strong>Offline-first Formula 1 companion app built with Flutter, Drift SQLite, Firebase, and a Node.js + React Admin Panel.</strong></p>
</div>

---

## Project Structure

- **`box_box/`** — Flutter mobile app (Android / iOS / Web)
  - Sharp 0px brutalistic motorsport telemetry UI (`Bebas Neue`, `Montserrat`, `Space Mono`, `#0B0B0D` / `#171719` / `#E10600` / `#FFD600`)
  - Offline-first architecture using **Drift (SQLite)**, Stale-While-Revalidate streams, `WorkManager` background sync, `flutter_cache_manager`, and verified 2027 seed data
  - OpenF1 API integration for calendar, sessions, standings, results, and driver grids
  - Firebase Auth (Email/Password + Google Sign-In + in-app Account Deletion), FCM push notifications, Crashlytics, Analytics, and Google AdMob
  - Interactive zoomable vector circuit maps (S1/S2/S3 sector coloring)
- **`admin-panel/backend/`** — Express + MongoDB + Firebase Admin SDK + Cloudinary API (deployed on Render)
- **`admin-panel/frontend/`** — React + Vite + Tailwind Admin Control Panel (deployed on Vercel)
- **`playstore_website/`** — Static Privacy Policy, Terms & Conditions, Account Deletion, Support page, and `ads.txt`

---

## Running Locally

### Flutter App
```bash
cd box_box
flutter pub get
flutter run
```

### Admin Panel Backend
```bash
cd admin-panel/backend
npm install
npm run dev
```

### Admin Panel Frontend
```bash
cd admin-panel/frontend
npm install
npm run dev
```

---

## Disclaimer
BOX BOX is an **unofficial**, community-driven fan application and is not affiliated with Formula 1, FOM, FIA, or any racing team.
