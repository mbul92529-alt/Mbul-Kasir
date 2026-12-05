# VOKASIR PRO — All-in-One POS

Starter project untuk produk kasir multi-jenis usaha: retail, minimarket, fashion, elektronik, kafe/restoran, dan UMKM.

## Isi paket
- `public/`: frontend demo responsif (HTML/CSS/JS), dapat dicoba tanpa backend.
- `server/`: REST API Node.js + Express + PostgreSQL, autentikasi JWT dan endpoint produk/transaksi.
- `database/schema.sql`: struktur database dasar.
- Data demo disimpan di `localStorage` browser. Data demo tidak otomatis tersinkron antar perangkat.

## Menjalankan demo frontend
Cara cepat: buka `public/index.html` di browser. Untuk pengalaman lebih baik jalankan static server:
```bash
cd public
python -m http.server 5500
```
Buka `http://localhost:5500`.

Fitur demo: dashboard, POS, produk/stok, transaksi, pelanggan, supplier, laporan, karyawan, pengaturan, cetak struk via dialog printer, ekspor CSV dan backup JSON. Pembayaran QRIS/kartu adalah simulasi UI saja, bukan transaksi pembayaran nyata.

## Menjalankan backend
Persyaratan: Node.js 20+ dan PostgreSQL.
```bash
cd server
cp .env.example .env
npm install
```
Buat database PostgreSQL dan jalankan `database/schema.sql`. Atur `DATABASE_URL`, `JWT_SECRET` (nilai acak kuat), `CLIENT_ORIGIN`, lalu:
```bash
npm run dev
```
Health check: `GET http://localhost:4000/api/health`.

### Catatan penting backend sebelum produksi
1. Alur registrasi perlu membuat record `stores` terlebih dahulu, lalu mengaitkan `users.store_id`. Endpoint register pada starter ini perlu dilengkapi transaksi provisioning tenant.
2. Tambahkan rate limiting, validasi schema (mis. Zod/Joi), helmet, logging, refresh-token/session management, reset password dan verifikasi email.
3. Terapkan RBAC di setiap endpoint, audit log untuk perubahan penting, backup otomatis, monitoring, serta kebijakan retensi data.
4. Tambahkan endpoint pelanggan, supplier, pembelian, retur, shift kasir, kas masuk/keluar, multi-outlet, dan laporan agregat.
5. Integrasikan QRIS melalui payment gateway resmi (webhook tervalidasi); jangan menyimpan data kartu.
6. Untuk operasi multi-cabang, tambahkan `branch_id` pada semua tabel transaksional dan validasi akses cabang di server.
7. Jangan gunakan demo/localStorage untuk transaksi bisnis nyata. Gunakan backend sebagai sumber data tunggal dan transaksi database atomik.

## Deploy
- Frontend: GitHub Pages (folder `public` dapat dipublikasikan melalui workflow/static hosting).
- Backend: deploy folder `server` ke layanan Node hosting.
- Database: PostgreSQL terkelola.
- Atur CORS hanya untuk domain frontend produksi dan gunakan HTTPS.

## Status
Ini adalah fondasi produk dan demo yang bisa dicoba, bukan sistem produksi yang telah diaudit. Lakukan pengujian keamanan, rekonsiliasi transaksi, dan uji beban sebelum dijual untuk operasional nyata.


## Edisi Premium — arah produk komersial
Desain frontend telah diperbarui dengan visual premium: sidebar navy, aksen indigo, tipografi Manrope/DM Sans, kartu statistik, tabel, modal, dan layout responsif.

### Modul yang direkomendasikan untuk rilis komersial
- Core POS: katalog, cart, diskon, pajak per toko, multi-metode pembayaran, struk.
- Inventory: mutasi stok, stok opname, reorder point, batch/expiry untuk kategori terkait.
- Procurement: purchase order, penerimaan barang, retur supplier.
- Customer & loyalty: segmentasi, poin, histori belanja.
- Finance: kas shift, cash-in/out, tutup kas, rekonsiliasi.
- Restaurant: meja, dine-in/takeaway, modifier, kitchen order ticket.
- SaaS control plane: tenant, paket, subscription, invoice langganan, grace period, suspend/activate.
- Security: RBAC server-side, audit trail, MFA opsional, backup dan pemulihan.

### Catatan status fitur
UI demo menyimpan data pada browser yang sedang dipakai. Jangan menggunakannya sebagai sistem transaksi produksi atau menjualnya sebagai layanan siap pakai sebelum backend, multi-tenant isolation, validasi, keamanan, payment gateway, dan pengujian operasional selesai.


## Retail POS workflow (v1.2 demo)
The POS preview supports SKU/barcode lookup (USB/Bluetooth scanners that type into the focused field and send Enter), product selection, cart quantity controls, stock validation, customer selection, fixed-amount discount, configurable tax rate, cash received/change calculation, simulated non-cash methods, transaction history, CSV export and printable receipt. Set the store tax rate in Settings. Confirm the correct tax treatment with the company's tax/accounting team before operational use.

**Operational limitation:** this package remains a single-browser demo using `localStorage`. It is suitable for demonstrations and workflow testing, not yet for live multi-cashier/multi-branch company operations. Transactions are not synchronized between devices. Real QRIS/card settlement requires a payment provider/EDC integration; production use also requires deployed API/database, authentication and role permissions, tenant/branch isolation, backups, audit logs, concurrency-safe stock updates and tested recovery procedures.
