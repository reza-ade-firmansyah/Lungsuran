# Checklist Pemrograman Mobile — LUNGSURAN

| No | Kewajiban modul | Status | Bukti |
|---|---|---|---|
| 1 | Flutter + backend/database | ✅ | `pubspec.yaml`, `lib/main.dart`, Supabase Cloud `thriftly-app` |
| 2 | Backend bukan lokal/static | ✅ | `https://dhleubzrkvlzhwqzmmie.supabase.co`, schema & data di `supabase/schema.sql` |
| 3 | Data tersimpan di database | ✅ | 7 tabel + 4 storage bucket (lihat `docs/VERIFIKASI_BACKEND.md`) |
| 4 | Aplikasi bisa dijalankan | ✅ | `flutter run -d chrome --web-port=7357` (HTTP 200) |
| 5 | Register / Login / Logout | ✅ | Supabase Auth; verifikasi signup + login HTTP 200; `Repo.signOut()` |
| 6 | Dashboard | ✅ | Beranda (banner, kategori, produk) setelah masuk |
| 7 | Create | ✅ | Jual barang, keranjang, checkout, admin kategori/banner |
| 8 | Read | ✅ | Katalog/detail/profil/pesanan dari Supabase |
| 9 | Update | ✅ | Edit barang, profil, status pesanan admin |
| 10 | Delete | ✅ | Hapus barang/kategori/banner, batalkan pesanan |
| 11 | Validasi form | ✅ | Email, password, nama, harga, alamat, foto |
| 12 | RLS / keamanan akses | ✅ | RLS semua tabel; uji pembeli gagal mengubah harga penjual lain |
| 13 | Git repository + README + `.env.example` | ✅ | Repo lokal: commit `5932d23`; `.env` di-ignore; README & `.env.example` ada |
| 14 | Video demo 5–10 menit | ⏳ | Perlu direkam oleh mahasiswa (lihat alur di bawah) |
| 15 | Laporan PDF | ⏳ | Bisa disusun dari README + `docs/VERIFIKASI_BACKEND.md` + checklist ini |

## Alur yang perlu direkam untuk video (5–10 menit)

1. Buka aplikasi → tampil beranda dengan banner/kategori/produk dari Supabase.
2. Daftar akun pembeli → login → ubah nama di profil.
3. Login sebagai penjual → jual barang (foto, harga, kategori) → muncul di katalog.
4. Login sebagai pembeli → tambah keranjang → checkout → unggah bukti bayar.
5. Buka Supabase Table Editor → tunjukkan baris `products`, `orders`, `order_items` bertambah.
6. Login admin → verifikasi pembayaran → status berubah → bukti di Table Editor.
7. Hapus/edit barang → tunjukkan perubahan langsung di database.
8. Tunjukkan RLS: akun lain tidak bisa mengubah barang penjual lain.

> Akun demo dibuat lokal di luar repo agar tidak membocorkan kata sandi ke Git.
