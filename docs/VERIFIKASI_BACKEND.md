# Verifikasi Backend LUNGSURAN

Dokumen ini membuktikan aplikasi memenuhi syarat modul **Pemrograman Mobile** tentang
backend yang **tidak lokal**: semua data tersimpan di Supabase Cloud (Auth, PostgreSQL, Storage, RLS).

## Backend yang dipakai

- Project Supabase: `thriftly-app` (ref `dhleubzrkvlzhwqzmmie`), region `ap-southeast-1`
- URL: `https://dhleubzrkvlzhwqzmmie.supabase.co`
- Kunci aplikasi: **anon/publishable key** di `.env` (git-ignored). Tidak ada `service_role` di aplikasi.
- Schema: `supabase/schema.sql` dijalankan penuh di SQL Editor.

## Hasil verifikasi (18 Des 2026)

### 1. Skema & keamanan
- 7 tabel: `profiles`, `categories`, `banners`, `products`, `cart_items`, `orders`, `order_items`.
- Row Level Security aktif di semua tabel (policy: 4 banners, 1 cart_items, 4 categories,
  1 order_items, 2 orders, 4 products, 2 profiles).
- 8 fungsi/RPC: `is_admin`, `my_role`, `is_order_buyer`, `is_order_seller`, `handle_new_user`,
  `checkout`, `submit_payment`, `cancel_order`.
- 4 storage bucket: `products`, `banners`, `categories` (publik), `payments` (privat).
- 6 kategori awal: Atasan, Bawahan, Jaket & Outer, Sepatu, Tas, Aksesori.

### 2. Auth (Register / Login / Logout)
- Signup 3 akun demo via Supabase Auth → HTTP 200.
- Login via `/auth/v1/token?grant_type=password` → HTTP 200 + access token.
- Profil otomatis dibuat trigger `handle_new_user` dengan role `user`.
- Auto-confirm email aktif supaya demo tidak perlu verifikasi email.
- Logout: `Repo.signOut()` memanggil `client.auth.signOut()` (kode: `lib/repository.dart`).

### 3. CRUD + integrasi database nyata
- **Create**: 3 produk dibuat penjual via REST → HTTP 201; 1 banner dibuat admin → HTTP 201.
- **Read**: kategori & produk terbaca via anonymous key → HTTP 200; UI menampilkan banner
  "Diskon Akhir Pekan", kategori, dan produk ("Sepatu Sneakers Putih", "Jaket Denim Vintage",
  "Kaos Thrift Cotton Classic") langsung dari Supabase (terverifikasi via screenshot aplikasi).
- **Update**: admin mengubah status pesanan `menunggu_verifikasi` → `dibayar` → HTTP 200.
- **Delete**: `Repo.deleteProduct`/`deleteBanner`/`deleteCategory` tersedia di `lib/repository.dart`
  dengan RLS yang membatasi hanya pemilik/admin.
- Checkout RPC berhasil membuat pesanan id 1; bukti bayar diunggah ke bucket privat `payments`;
  `submit_payment` mengubah status; penjual melihat item pesanan melalui RLS.

### 4. RLS / keamanan akses
- Percobaan pembeli mengubah harga produk penjual lain → HTTP 200 dengan `[]` (tidak ada baris
  yang diubah). Ini membuktikan RLS menolak perubahan lintas akun.
- Bukti pembayaran hanya bisa dibaca pembeli pemilik pesanan atau admin (policy `payments_read`).

## Cara mengulang verifikasi

1. Pastikan `.env` berisi URL dan anon/publishable key yang benar.
2. `flutter run -d chrome --web-port=7357` lalu buka `http://localhost:7357/`.
3. Daftar/login dengan akun apa pun; coba jual barang, checkout, unggah bukti, lalu lihat
   perubahan langsung di Supabase > Table Editor.
4. Untuk akun admin: daftar dulu, lalu jalankan di SQL Editor:
   ```sql
   update public.profiles set role = 'admin'
   where id = (select id from auth.users where email = 'emailmu@contoh.com');
   ```
   Setelah itu menu Admin muncul di tab Profil.
