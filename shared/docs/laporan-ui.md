# Laporan Riset: Personalisasi Tampilan opencode-mobile

Sumber: README + docs/ + source branch main. Disusun oleh `repo-scout` (agent explore) via team `opencode-mobile-ui`.

## Bisa diubah langsung (in-app, tanpa rebuild/reinstall)

Semua tersimpan di AsyncStorage key `opencode-mobile.chat-preferences` (Zustand persist), berlaku seketika. `themeMode`/`accentColor`/`language` sengaja app-global (tidak ikut ganti koneksi).

### Settings → Appearance (`features/settings/ui/sections/appearance-section.tsx`)
- **Theme mode**: system (default) / light / dark
- **Opening screen**: Chat (default) atau Mission Control
- **Accent color**: 6 preset — green (default), blue, red, purple, pink, gray. Tiap preset = palet light/dark penuh (background, surface, surfaceAlt, tint, accent, border, muted, bubbleUser/Assistant, tabBackground, onTint)

### Settings → Chat & responses (EditorSection)
- `transcriptFontSize`: ukuran teks chat, default 16, di-clamp 12–24 px
- `timelineDetail`: Messages only / Reasoning / Everything (default everything)
- `flatTranscript`: transcript full-width tanpa bubble (default false)
- `responseScope`: brief/balanced/detailed + `includeNextActions`
- `hideSubagentChats` di Chats overlay

### Settings → Language (LanguageSection)
- System default + en, ar, he, ru, es, hi, de, fr, zh, pt, ja
- RTL otomatis untuk ar/he (ADR 0028), juga mengatur format Intl tanggal/angka
- Diterapkan langsung

### Settings → Notifications
- Toggle "Show widget previews" (Android, default on) — mematikan menghapus teks preview reply/request/step di semua widget; judul/count/status tetap

### Android home widgets (`react-native-android-widget`, 4 entri)
- Latest replies (SessionWidget), Awaiting actions (AttentionWidget), Plan progress (PlanWidget), Mission Control
- Resizable, layout light/dark, label galeri English-only, copy render ikut bahasa app
- iOS widget/Live Activity masih deferred (`docs/product/parity/ios-widget.md`)
- Quick actions launcher ikut bahasa app

### Settings → Voice & audio
- `speechLocale`, `speechRate`, `speechVoiceId`, `ttsEngine` (system/local), `localTtsPackId`/`speaker`, `workingSoundEnabled`/`variant`/`volume`, wake phrase, dll.

### Settings → About & support → UpdateSection
- Cek update on/off + periode When available/Daily/Weekly

### Settings → Diagnostics
- Level recording normal/verbose, remote telemetry switches (kalau build punya OTLP backend)

### Catatan
- Preview/tema juga dipakai widget Android, tab bar, terminal renderer, dan Storybook (toolbar light/dark + accent)

## Butuh build dari source (tidak ada mekanisme runtime/remote)

**Fakta kunci**: TIDAK ada custom theme file yang dibaca saat runtime, tidak ada remote config, dan tidak ada OTA JS (tidak pakai `expo-updates`; `extra.updates` di `app.config.ts` hanya fitur in-app update ke store). Semua perubahan berikut = edit source → build → install/release.

### Struktur design system
- Sumber otoritatif: `shared/ui/theme/ui-tokens.json` (warna base light/dark, 6 preset, fonts platform, spacing 4–32, shape 14/18/24, controls target 48/field 56/row 76/contentWidth 800, typography, Tailwind aliases)
- Jalur generate: `npm run gen:ui-tokens` → `shared/ui/theme/ui-tokens.generated.css` (alias Tailwind v4 + theme awal), `theme.ts` & `design-tokens.ts` (proyeksi TS). Cek basi: `npm run gen:ui-tokens -- --check`. TypeScript/CSS tidak boleh punya nilai independen.
- Preferences/OS appearance = satu-satunya pemilik appearance: `shared/ui/theme/appearance.ts` (THEME_MODES, ACCENT_COLORS, DEFAULT_*), `appearance-context.tsx`, `use-palette.ts` (usePalette()), `use-color-scheme.ts`. Larangan: komponen tidak boleh baca `Colors.light` langsung, wajib semantic role (background/surface/tint/muted/danger/bubbleUser...).
- Styling: Tailwind v4 + Uniwind (registry), `cn()` + CVA variants; komponen reusable dari founded-labs/react-native-reusables commit 385834c (Uniwind registry, MIT), ditambah via pinned CLI: `npx @react-native-reusables/cli@0.7.1 add button --styling-library uniwind` (dilarang `--all`/`-y`; jangan nambah styling engine/font/UI library kedua).
- Font: wajib font platform (ADR 0006; "do not add a font dependency") — font kustom butuh keputusan ADR baru.
- Storybook: web-only (react-native-web + Vite), `npm run storybook` (port 6006) & `npm run build:storybook`; config `.storybook/main.ts` + `preview.tsx` (appearance provider, Uniwind, toolbar light/dark & accent); story kolokasi `features/**/*.stories.tsx`; BUKA bagian bundle app/release/E2E.

### Validasi wajib untuk perubahan theme/token
- `npm run gen:ui-tokens -- --check`
- `npm run test:ci:static` (termasuk tes kontras palet)
- `npm run build:storybook`
- `npx playwright test tests/e2e/<flow>.spec.mjs`
- QA visual: `docs/design/qa/template.md` (light/dark, 6 accent, 200% text scale, 320pt, RTL, TalkBack/VoiceOver)

### Daftar hal yang butuh rebuild
- Ganti nilai warna/typography/spacing/radius: edit `ui-tokens.json` + `npm run gen:ui-tokens` + build ulang (bundle JS ikut berubah)
- Tambah preset warna baru: `ui-tokens.json` + `ACCENT_COLORS` di `appearance.ts` + tile di `accent-color-field.tsx` + tes kontras + terjemahan + build
- Nama app, icon, adaptive icon (bg #202020), splash (image/bg light+dark), scheme, package/bundle id, daftar `supportedLocales` OS, plugin native (widget, kamera, TTS, IAP): `app.config.ts` + `assets/images/*` → `npx expo prebuild` / `npm run build:android` / `npm run ios`. Release resmi via tag `v*` → `.github/workflows/release.yml` (Play, F-Droid FOSS, TestFlight). Varian: `npm run build:android`, `build:foss:android`, `build:ios:local`, `build:development:android`
- Tambah kategori/baris Settings baru: daftar sekali di `buildSettingsSections()` + `settingsTargets()` (harus gate sama dengan kontrolnya) + komponen + terjemahan SEMUA locale (`npm run gen:i18n`) + story Storybook
- Bahasa baru: file locale di `shared/i18n/locales` + `gen:i18n` + `supportedLocales` di `app.config.ts` → build (fallback Inggris = fitur belum lengkap)
- Perubahan native (patch-package react-native/llama.rn/sherpa-onnx, widget receiver, splash/icon) wajib rebuild native — reload JS/OTA tidak cukup
- Komponen baru di `shared/ui`: jalur registry Uniwind di atas, lalu build

### ADR relevan
- 0013 source-owned UI & complex forms (React Hook Form + zod, menggantikan Paper)
- 0006 semantic design tokens (superseded)
- 0007 Storybook catalog
- 0028 RTL dari bahasa antarmuka
- 0031/0036 update store, bukan OTA

## Sumber
- https://raw.githubusercontent.com/alvarolorentedev/opencode-mobile/main/README.md
- `docs/README.md`, `docs/design/README.md` (peta docs; token & appearance files)
- `docs/design/design-system.md` (foundations, settings organization, token flow, Uniwind/reusables, validation)
- `docs/design/storybook.md`, `docs/design/component-inventory.md`, `docs/design/components/settings.md` (AppearanceSection, AccentColorField, EditorSection text size, LanguageSection), `docs/design/components/screens.md` (widget + "Show widget previews")
- `docs/product/README.md` + `docs/product/functional-spec.md` (Settings Screen Detailed Behavior, Language Section, Quick Actions And Home Widget, Mission Control opening screen)
- `docs/architecture/state-and-data.md` (§ chatPreferences: themeMode, accentColor, transcriptFontSize 12–24, timelineDetail, flatTranscript, language; persist `opencode-mobile.chat-preferences`)
- `docs/engineering/development.md` (perintah build/Storybook/gen:i18n), `docs/engineering/known-gaps.md`
- `docs/adr/0006-semantic-design-tokens-and-paper.md`, 0013, 0007, 0028, 0031/0036
- Source: `shared/ui/theme/{ui-tokens.json,appearance.ts,accent-color-field.tsx,use-palette.ts}`, `features/settings/ui/sections/appearance-section.tsx`, `app.config.ts`
