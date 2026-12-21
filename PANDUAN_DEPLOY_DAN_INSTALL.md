# DOMISOL Virtual Keyboard v2.0 — Paket PWA (Android & PC)

## Isi Paket
- `index.html` — Aplikasi utama v2.0 (GM-128 Studio) sudah terhubung dengan manifest, service worker, tombol **Install**, dan banner **Update Baru**.
- `manifest.json` — Konfigurasi PWA (`display: fullscreen`, fallback `standalone`, orientasi `landscape`, path relatif `./`).
- `sw.js` — Service Worker offline (`domisol-vk-v2.0`) dengan mode network-first untuk `index.html` & `version.json`, dan cache-first untuk ikon.
- `version.json` — Informasi versi (`2.0`) untuk deteksi pembaruan otomatis dari GitHub Pages.
- `icon-192.png` — Ikon asli 192×192 PNG (`purpose: any`).
- `icon-512.png` — Ikon asli 512×512 PNG hasil konversi lossless dari `icon-512.jpg` agar memenuhi syarat install PWA Chrome/Edge (`image/png`).
- `icon-maskable-192.png` & `icon-maskable-512.png` — Versi adaptive/maskable (`purpose: maskable`) dengan margin aman ~80% agar tulisan **DOMISOL** dan tuts pelangi tidak terpotong oleh bentuk ikon bulat/squircle di Android.
- `apple-touch-icon.png` (180×180) & `favicon.png` (64×64) — Ikon tambahan untuk tab browser & iOS Safari.
- `.nojekyll` — Menjaga proses deploy GitHub Pages tetap bersih.
- `preview-local.ps1` — Script server lokal Windows (tanpa Python) untuk uji PWA di PC sebelum upload.

## 1. Uji Coba Lokal di PC (Tanpa Python)
1. Ekstrak folder `DOMISOL-Virtual-Keyboard-v2.0-PWA`.
2. Klik kanan `preview-local.ps1` → **Run with PowerShell** (atau jalankan `powershell -ExecutionPolicy Bypass -File .\preview-local.ps1` di folder tersebut).
3. Browser otomatis terbuka ke `http://localhost:8080/` (jika port 8080 dipakai, otomatis pindah ke `8088`).
4. Karena `localhost` termasuk *secure context*, Service Worker dan tombol **Install** bisa langsung diuji.

## 2. Upload ke GitHub Pages
1. Buka repository GitHub Pages Anda.
2. Upload **semua isi** folder `DOMISOL-Virtual-Keyboard-v2.0-PWA` langsung ke root repository (`index.html`, `manifest.json`, `sw.js`, `version.json`, semua `.png`, `.nojekyll`). *File `preview-local.ps1` dan panduan ini boleh ikut atau tidak diupload.*
3. Buka **Settings → Pages**, pastikan sumber deploy dari branch `main` folder `/ (root)`.
4. Tunggu 1–2 menit lalu akses `https://<username>.github.io/<nama-repo>/`.

## 3. Install sebagai Aplikasi PWA
- **Android (Chrome / Edge):**
  1. Buka URL GitHub Pages di Chrome.
  2. Tekan tombol **📲 Install** di bar atas aplikasi, atau buka menu `⋮` → **Tambahkan ke layar utama / Install app**.
  3. Setelah terpasang, buka dari ikon **DOMISOL** di layar utama — aplikasi berjalan **layar penuh landscape tanpa bilah browser** dan tetap bisa dimainkan **offline**.
- **PC Windows / Mac / Linux (Chrome / Edge):**
  1. Buka URL GitHub Pages di Chrome atau Edge.
  2. Klik tombol **📲 Install** di bar atas atau ikon Install di sisi kanan address bar.
  3. Aplikasi berjalan sebagai jendela terpisah fullscreen. Tekan `Esc` atau `F11` jika ingin keluar dari mode layar penuh, atau klik tombol **EXIT** untuk berhenti dan menutup aplikasi.
- **iPhone / iPad (Safari):**
  - Buka URL → tombol **Share** → **Add to Home Screen**.

## 4. Cara Merilis Update Versi Berikutnya (Contoh: v2.1)
Agar notifikasi update otomatis muncul di HP & PC pengguna yang sudah meng-install:
1. Perbarui `APP_VERSION` di `index.html` (misal `"2.1"`) dan badge versi di `<title>` / top-bar / About.
2. Perbarui `CACHE_NAME` di `sw.js` (misal `"domisol-vk-v2.1"`).
3. Perbarui `"version"` dan `"cacheName"` di `version.json` (misal `"2.1"` dan `"domisol-vk-v2.1"`).
4. Push / upload ulang ketiga file tersebut ke GitHub.
5. Saat pengguna membuka aplikasi (online), banner **“Versi baru v2.1 tersedia! [Perbarui]”** akan muncul otomatis.
