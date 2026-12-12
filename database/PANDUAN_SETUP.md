# VOKASIR PRO — Persiapan Database Online

## Arsitektur
- Website tetap dipublikasikan melalui GitHub Pages.
- Supabase digunakan untuk database PostgreSQL dan autentikasi.
- Setiap toko memiliki data terpisah melalui store_id.
- Peran awal: owner, manager, cashier.
- File `hardware.html` tetap menjadi halaman uji perangkat.

## Langkah setup
1. Buat project baru di https://supabase.com/.
2. Buka menu SQL Editor.
3. Salin seluruh isi file `database/supabase-schema.sql`, lalu jalankan.
4. Buka Project Settings → API. Salin Project URL dan publishable/anon key.
5. Kirimkan hanya Project URL dan publishable/anon key agar konfigurasi frontend dapat disambungkan. Jangan kirim password akun atau service_role key.
6. Buat akun pemilik toko melalui Authentication → Users.
7. Setelah akun dibuat, jalankan SQL berikut dengan mengganti UUID dan nama toko:

```sql
insert into public.stores (name) values ('Nama Toko Anda') returning id;
-- Salin UUID hasil query di atas, lalu:
insert into public.store_members (store_id, user_id, role)
values ('UUID_TOKO', 'UUID_USER_AUTH', 'owner');
```

## Status saat ini
Skema database dan aturan Row Level Security sudah disiapkan. Frontend yang saat ini tayang masih menggunakan penyimpanan browser (LocalStorage), sehingga belum melakukan sinkronisasi cloud. Tahap berikutnya adalah menghubungkan login, pemilihan toko, produk, transaksi, dan stok ke Supabase.

## Keamanan
- Jangan pernah memasukkan service_role key ke JavaScript atau GitHub.
- Gunakan publishable/anon key di frontend bersama RLS.
- Setiap akun hanya boleh membaca data toko tempat ia terdaftar.
- Uji hak akses owner, manager, dan cashier sebelum dipakai pelanggan.
