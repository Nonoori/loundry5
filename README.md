# Kasir Laundry Multi-Role SaaS (Cloudflare + GitHub + D1 SQL)

## Struktur Folder
- `public/index.html` — Antarmuka Landing Page + Dashboard Multi-Role (Admin, Owner, Karyawan)
- `functions/api/[[path]].js` — Backend API Serverless Cloudflare Pages Functions
- `db/schema.sql` — Skema database D1 SQLite lengkap
- `db/seed_dummy.sql` — Data awal / dummy untuk pengujian
- `db/clean_dummy.sql` — Skrip pembersihan data dummy (`is_dummy = 1`)
- `wrangler.toml` — Konfigurasi Cloudflare Pages & D1 Binding (`DB`)

## Panduan Deploy ke GitHub & Cloudflare Pages
1. Upload seluruh isi folder ke repository GitHub Anda.
2. Buat database D1 di Cloudflare:
   ```bash
   npx wrangler d1 create kasir-laundry-db
   ```
3. Salin `database_id` ke `wrangler.toml`.
4. Jalankan skema dan seed dummy:
   ```bash
   npx wrangler d1 execute kasir-laundry-db --file=./db/schema.sql
   npx wrangler d1 execute kasir-laundry-db --file=./db/seed_dummy.sql
   ```
5. Di Cloudflare Pages, hubungkan repository GitHub dengan:
   - **Build output directory**: `public`
   - **D1 Database Binding**: Variable name `DB` → pilih `kasir-laundry-db`

## Akun Demo
- **Super Admin**: `admin` / `admin123`
- **Owner Outlet**: `owner` / `owner123`
- **Karyawan**: `karyawan` / `karyawan123`
