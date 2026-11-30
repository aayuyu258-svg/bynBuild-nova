# NOVA — Smart Inspiration Platform

Flutter Android app starter with a polished RTL-first Arabic UI, local-first features and an admin panel.

## Included and working locally
- Arabic UI / RTL, theme toggle
- Explore/search and category filters
- Inspiration cards (sample items are explicitly seeded demo content)
- Save/like and local boards
- Create posts using an image URL
- Local admin panel (PIN configurable in code) for categories, app display settings, demo post management, and update notice
- Local persistent storage with SharedPreferences
- GitHub Actions APK build workflow

## Important scope note
This starter is **local-first**, not yet a production multi-user service. Accounts, cloud storage, live cross-device boards, real push notifications, server analytics, scheduled publishing, secure server-side admin roles, and a true backend API require a Supabase/Firebase project and credentials. The current admin PIN is local-only and must not be considered secure for production. Dynamic local app settings/content can be changed without rebuilding; code/Android updates still require an APK update.

## Build
Push to GitHub, then Actions → Build NOVA APK. The workflow generates Android platform files, builds release APK, and uploads it as an artifact.

## Admin
Open Profile → Admin panel → enter PIN `2468` (change `adminPin` in `lib/main.dart` before release). This is a local demonstration control only.
