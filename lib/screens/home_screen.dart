import 'package:flutter/material.dart';

import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets.dart';
import 'catalog_screen.dart';

class _HomeData {
  _HomeData(this.banners, this.categories, this.products);
  final List<BannerItem> banners;
  final List<Category> categories;
  final List<Product> products;
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HomeData> _load() async {
    final banners = await Repo.banners();
    final cats = await Repo.categories();
    final products = await Repo.products(limit: 12);
    return _HomeData(banners, cats, products);
  }

  void _reload() => setState(() => _future = _load());

  void _openCatalog({int? categoryId, String? query}) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CatalogScreen(categoryId: categoryId, initialQuery: query),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<_HomeData>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
            }
            if (snap.hasError) {
              return ErrorView(message: errMsg(snap.error!), onRetry: _reload);
            }
            final d = snap.data!;
            return RefreshIndicator(
              onRefresh: () async {
                _reload();
                await _future;
              },
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _Header(onSearch: (v) => _openCatalog(query: v)),
                  const SizedBox(height: 16),
                  if (d.banners.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _Banners(banners: d.banners, onTap: () => _openCatalog()),
                    ),
                  if (d.categories.isNotEmpty) ...[
                    const SizedBox(height: 26),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: _SectionTitle(kicker: 'JELAJAHI', title: 'Kategori'),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 96,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: d.categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) => _CategoryTile(
                          category: d.categories[i],
                          onTap: () => _openCatalog(categoryId: d.categories[i].id),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 26),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _SectionTitle(
                      kicker: 'FRESH DROP',
                      title: 'Baru masuk',
                      action: 'Lihat semua',
                      onAction: () => _openCatalog(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: d.products.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 32),
                            child: EmptyState(
                                icon: Icons.checkroom_outlined,
                                text: 'Belum ada barang. Jadi yang pertama menjual!'),
                          )
                        : ProductGrid(
                            products: d.products, shrinkWrap: true, onReturn: _reload),
                  ),
                  const SizedBox(height: 28),
                  const _PromoStrip(),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// HEADER — blok arang penuh dengan search putih & chip kategori cepat
// ---------------------------------------------------------------------------
class _Header extends StatelessWidget {
  const _Header({required this.onSearch});
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.fromLTRB(16, top + 14, 16, 20),
      decoration: const BoxDecoration(
        color: kInk,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: kAccent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.recycling_rounded, color: kInk, size: 21),
              ),
              const SizedBox(width: 10),
              const Text('LUNGSURAN',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.4)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white24),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_shipping_outlined, size: 13, color: kAccent),
                    SizedBox(width: 4),
                    Text('COD & KIRIM',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Fashion bekas,\ngaya tetap keren.',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  height: 1.12,
                  letterSpacing: -0.6)),
          const SizedBox(height: 14),
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TextField(
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontSize: 14, color: kInk),
              decoration: const InputDecoration(
                hintText: 'Cari jaket, kemeja, sepatu...',
                prefixIcon: Icon(Icons.search, color: kInk),
                filled: false,
                border: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 15),
              ),
              onSubmitted: onSearch,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.kicker,
    required this.title,
    this.action,
    this.onAction,
  });
  final String kicker;
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(kicker,
                    style: const TextStyle(
                        color: kAccentDark,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6)),
                const SizedBox(height: 2),
                Text(title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.2)),
              ],
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(action!,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
            ),
        ],
      );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});
  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = category;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: kSand,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: kInk, width: 1.2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: c.imageUrl == null || c.imageUrl!.isEmpty
                    ? Center(
                        child: Text(c.name[0].toUpperCase(),
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w900, color: kInk)),
                      )
                    : NetImage(c.imageUrl),
              ),
            ),
            const SizedBox(height: 7),
            Text(c.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 11.5, fontWeight: FontWeight.w700, color: kInk)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// BANNER — kartu tinggi dengan nomor edisi & garis lime
// ---------------------------------------------------------------------------
class _Banners extends StatelessWidget {
  const _Banners({required this.banners, required this.onTap});
  final List<BannerItem> banners;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (banners.isEmpty) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: 176,
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: kInk,
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Pakaian bekas pilihan,\nharga masuk akal.',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      height: 1.15)),
              SizedBox(height: 8),
              Text('Telusuri katalog  →', style: TextStyle(color: kAccent, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      );
    }
    return SizedBox(
      height: 186,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.93),
        itemCount: banners.length,
        itemBuilder: (_, i) {
          final b = banners[i];
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(22),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NetImage(b.imageUrl),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            kInk.withOpacity(0.85),
                            kInk.withOpacity(0.25),
                            Colors.transparent,
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          stops: const [0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: kAccent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('EDISI 0${i + 1}',
                            style: const TextStyle(
                                color: kInk,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2)),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 90,
                      bottom: 18,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(b.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  height: 1.1,
                                  letterSpacing: -0.4)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(width: 18, height: 2.5, color: kAccent),
                              const SizedBox(width: 6),
                              const Text('Belanja sekarang',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// STRIP PROMO — blok lime penutup halaman
// ---------------------------------------------------------------------------
class _PromoStrip extends StatelessWidget {
  const _PromoStrip();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: kAccent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: kInk,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.sell_outlined, color: kAccent, size: 22),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Punya barang nganggur?',
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w900, color: kInk)),
                  SizedBox(height: 2),
                  Text('Jual dalam 1 menit, gratis.',
                      style: TextStyle(fontSize: 12, color: kInk)),
                ],
              ),
            ),
          ],
        ),
      );
}
