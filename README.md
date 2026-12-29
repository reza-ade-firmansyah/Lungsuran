# LUNGSURAN

Aplikasi mobile marketplace barang thrift (jual-beli pakaian bekas) berbasis **Flutter** dengan backend **Supabase** (Auth, PostgreSQL, Storage, Row Level Security).
Dibuat untuk Project AAS mata kuliah Pemrograman Mobile.

## Tampilan

![Beranda Lungsuran](/beranda.png)

## Fitur

| Kebutuhan tugas | Implementasi |
|---|---|
| Autentikasi | Register, login, logout (Supabase Auth). Aplikasi bisa dijelajahi tanpa login; login dibutuhkan saat beli/jual |
| Dashboard | Beranda (banner, kategori, barang terbaru), katalog dengan pencarian dan filter, profil |
| Create | Jual barang baru, tambah ke keranjang, buat pesanan, pembayaran QRIS, admin menambah kategori/banner |
| Read | Daftar dan detail barang, keranjang, pesanan, penjualan |
| Update | Edit barang, ubah nama profil, admin mengubah kategori/banner dan status pesanan |
| Delete | Hapus barang (dengan konfirmasi), hapus dari keranjang, batalkan pesanan, admin menghapus kategori/banner |
| Validasi form | Email, kata sandi, nama, harga, alamat, no. HP, foto wajib, dll. |
| Integrasi backend | Semua data di Supabase; foto di Supabase Storage |
| Keamanan | RLS di seluruh tabel + kebijakan Storage (lihat `supabase/schema.sql`) |

## Backend aktif

Aplikasi ini terhubung ke **Supabase Cloud** (bukan data lokal/static):

- Project: `thriftly-app` — `https://dhleubzrkvlzhwqzmmie.supabase.co` (region `ap-southeast-1`)
- Schema `supabase/schema.sql` sudah dijalankan: 7 tabel, RLS, 8 fungsi/RPC, 4 storage bucket, 6 kategori awal.
- Email auth tanpa konfirmasi untuk memudahkan demo; register/login/langsung aktif.
- Kredensial aplikasi ada di `.env` lokal (git-ignored). Gunakan **anon/publishable key**, jangan `service_role`.
- Role admin diubah lewat SQL Editor (lihat langkah 6 di bawah), bukan dari aplikasi.

Peran: **pembeli/penjual** (pengguna biasa) dan **admin** (kelola kategori, banner, verifikasi pembayaran).
Pembayaran manual: transfer/QRIS, unggah bukti, admin memverifikasi. Ubah rekening di `lib/config.dart`.



## Pembayaran QRIS (setelah checkout)

Setelah pesanan dibuat (status **Menunggu pembayaran**), pembeli diarahkan ke halaman pesanan dengan kartu **Pembayaran Scan QRIS**:

- **Kode QR dinamis per nominal pesanan** — payload mengikuti struktur EMVCo/QRIS (tag nominal `54`, mata uang IDR `360`, referensi pesanan `LNS-xxxxx`, checksum CRC16) dirender menggunakan paket `qr_flutter` dan dapat dipindai aplikasi QR reader.
- **Opsi 1 — Sudah Scan & Bayar (Simulasi QRIS):** memanggil RPC `confirm_qris_payment(p_order)` di Supabase (security definer + cek pembeli pemilik pesanan), status pesanan langsung menjadi `dibayar` dan `payment_method = 'qris'`. Tombol ini disediakan agar demo/presentasi tugas tidak memindahkan uang asli.
- **Opsi 2 — Unggah Bukti Scan / Screenshot:** pembeli mengunggah screenshot hasil pembayaran ke bucket Storage `payments`; status menjadi `menunggu_verifikasi` dan diverifikasi oleh Admin.
- Metode lama (transfer bank manual) tetap tersedia di menu lipat *Metode lain: Transfer bank manual*.

> Catatan: ini adalah simulasi QRIS untuk kebutuhan tugas. Pencairan dana QRIS nyata memerlukan merchant ID resmi dari penyedia pembayaran (bank/PSP). Unit test payload & CRC16 ada di `test/qris_test.dart`.

## Akun demo (untuk pengujian / presentasi)

| Peran | Email | Password |
|---|---|---|
| Admin | `admin@lungsuran.test` | `password123` |
| Penjual | `penjual@lungsuran.test` | `password123` |
| Pembeli | `pembeli@lungsuran.test` | `password123` |

Login lewat tab **Profil → Masuk**. Akun Admin memiliki menu tambahan **Admin** untuk mengelola kategori, banner, dan pesanan.

## Build APK

```bash
flutter build apk --release
```

Hasil build: `build/app/outputs/flutter-apk/app-release.apk` (juga tersedia di menu **Releases** repository ini).

## Teknologi

Flutter, Dart, supabase_flutter, flutter_dotenv, image_picker, PostgreSQL (Supabase).

## Struktur folder

```
lib/
  main.dart            # inisialisasi dotenv + Supabase
  app_state.dart       # profil login & jumlah keranjang
  repository.dart      # seluruh akses Supabase (Auth/DB/Storage/RPC)
  models.dart          # model data
  widgets.dart         # komponen UI bersama
  screens/             # layar aplikasi
supabase/schema.sql    # tabel, RLS, fungsi RPC, storage
scripts/setup_android.sh
.github/workflows/build-apk.yml
```

## Cara menjalankan

1. **Buat proyek Supabase** di supabase.com.
2. Buka **SQL Editor**, tempel isi `supabase/schema.sql`, lalu jalankan.
3. (Disarankan untuk demo) **Authentication > Providers > Email**: matikan *Confirm email*.
4. Salin `.env.example` menjadi `.env`, isi `SUPABASE_URL` dan `SUPABASE_ANON_KEY` (Project Settings > API). Jangan pakai `service_role` key.
5. Siapkan Android lalu jalankan:
   ```bash
   bash scripts/setup_android.sh
   flutter pub get
   flutter run
   ```
6. **Jadikan akunmu admin**: daftar dulu lewat aplikasi, lalu jalankan di SQL Editor:
   ```sql
   update public.profiles set role = 'admin'
   where id = (select id from auth.users where email = 'emailmu@contoh.com');
   ```
   Setelah itu menu Admin muncul di tab Profil (isi kategori, banner, dan verifikasi pesanan).

## Build APK

Lokal:
```bash
bash scripts/setup_android.sh
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
```

Otomatis lewat GitHub Actions (`.github/workflows/build-apk.yml`):
1. Di repo GitHub: **Settings > Secrets and variables > Actions**, tambahkan `SUPABASE_URL` dan `SUPABASE_ANON_KEY`.
2. Push ke `main`, lalu ambil APK dari tab **Actions > Build APK > Artifacts**.
3. Untuk rilis publik: `git tag v1.0.0 && git push --tags`. APK muncul di **Releases**.

## Verifikasi

Bukti integrasi backend, RLS, dan alur checkout ada di [`docs/VERIFIKASI_BACKEND.md`](docs/VERIFIKASI_BACKEND.md).

## Keamanan

- `.env` ada di `.gitignore`; hanya `anon` key yang dipakai di aplikasi.
- Akses data dibatasi RLS: penjual hanya mengubah barangnya sendiri, keranjang dan pesanan hanya milik sendiri, bukti bayar bersifat privat, kategori/banner hanya bisa ditulis admin.
- Checkout, unggah bukti bayar, dan pembatalan dilakukan lewat fungsi RPC di database supaya konsisten (stok thrift hanya satu).
