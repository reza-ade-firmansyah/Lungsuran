import 'package:flutter/material.dart';

import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, this.categoryId, this.initialQuery});
  final int? categoryId;
  final String? initialQuery;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late final TextEditingController _search;
  late Future<List<Product>> _products;
  late Future<List<Category>> _categories;
  int? _cat;

  @override
  void initState() {
    super.initState();
    _cat = widget.categoryId;
    _search = TextEditingController(text: widget.initialQuery ?? '');
    _categories = Repo.categories();
    _products = _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<List<Product>> _load() =>
      Repo.products(categoryId: _cat, query: _search.text);

  void _reload() => setState(() {
        _products = _load();
      });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(16, top + 12, 16, 16),
            decoration: const BoxDecoration(
              color: kInk,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Katalog',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.3)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: kAccent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('LUNGSURAN',
                          style: TextStyle(
                              color: kInk,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    style: const TextStyle(fontSize: 14, color: kInk),
                    decoration: InputDecoration(
                      hintText: 'Cari barang',
                      prefixIcon: const Icon(Icons.search, color: kInk, size: 20),
                      filled: false,
                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 13),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close, size: 18, color: kInk),
                              onPressed: () {
                                _search.clear();
                                _reload();
                              },
                            ),
                    ),
                    onSubmitted: (_) => _reload(),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: FutureBuilder<List<Category>>(
              future: _categories,
              builder: (_, snap) {
                final cats = snap.data ?? const <Category>[];
                return ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: const Text('Semua'),
                        selected: _cat == null,
                        onSelected: (_) {
                          _cat = null;
                          _reload();
                        },
                      ),
                    ),
                    for (final c in cats)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(c.name),
                          selected: _cat == c.id,
                          onSelected: (_) {
                            _cat = c.id;
                            _reload();
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _products,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return ErrorView(message: errMsg(snap.error!), onRetry: _reload);
                }
                final list = snap.data!;
                if (list.isEmpty) {
                  return const EmptyState(
                      icon: Icons.search_off, text: 'Barang tidak ditemukan.');
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    _reload();
                    await _products;
                  },
                  child: ProductGrid(
                    products: list,
                    padding: const EdgeInsets.all(16),
                    onReturn: _reload,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
