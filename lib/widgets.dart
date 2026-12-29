import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'format.dart';
import 'models.dart';
import 'screens/product_detail_screen.dart';
import 'theme.dart';

class _ImgPlaceholder extends StatelessWidget {
  const _ImgPlaceholder();
  @override
  Widget build(BuildContext context) => Container(
        color: kSand,
        alignment: Alignment.center,
        child: Icon(Icons.checkroom_outlined, color: kInk.withOpacity(0.25), size: 40),
      );
}

class NetImage extends StatelessWidget {
  const NetImage(this.url, {super.key, this.fit = BoxFit.cover});
  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || u.isEmpty) return const _ImgPlaceholder();
    return Image.network(
      u,
      fit: fit,
      errorBuilder: (_, __, ___) => const _ImgPlaceholder(),
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return Container(
          color: kSand,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: kInk),
          ),
        );
      },
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard(this.product, {super.key, this.onReturn});
  final Product product;
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) {
    final p = product;
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p.id)),
        );
        onReturn?.call();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 0.86,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  NetImage(p.imageUrl),
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: kInk,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(rupiah(p.price),
                          style: const TextStyle(
                              color: kAccent,
                              fontSize: 12,
                              fontWeight: FontWeight.w900)),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.94),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_border, size: 15, color: kInk),
                    ),
                  ),
                  if (p.isSold)
                    Container(
                      color: Colors.black45,
                      alignment: Alignment.center,
                      child: Transform.rotate(
                        angle: -0.12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: kInk,
                            border: Border.all(color: kAccent, width: 1.6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text('SOLD',
                              style: TextStyle(
                                  color: kAccent,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(p.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: kSand,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  [p.size, p.condition].whereType<String>().where((e) => e.isNotEmpty).join(' · ').isEmpty
                      ? 'Preloved'
                      : [p.size, p.condition].whereType<String>().where((e) => e.isNotEmpty).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: kMuted, fontSize: 10.5, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    this.shrinkWrap = false,
    this.padding = EdgeInsets.zero,
    this.onReturn,
  });
  final List<Product> products;
  final bool shrinkWrap;
  final EdgeInsets padding;
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: shrinkWrap,
      physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
      padding: padding,
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemBuilder: (_, i) => ProductCard(products[i], onReturn: onReturn),
    );
  }
}

const orderStatusLabels = {
  'menunggu_pembayaran': 'Menunggu pembayaran',
  'menunggu_verifikasi': 'Menunggu verifikasi',
  'dibayar': 'Dibayar',
  'dikirim': 'Dikirim',
  'selesai': 'Selesai',
  'dibatalkan': 'Dibatalkan',
};

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'selesai' || 'dibayar' || 'dikirim' => Colors.green.shade700,
      'dibatalkan' => Colors.red.shade700,
      _ => Colors.orange.shade800,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(orderStatusLabels[status] ?? status,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: kMuted),
              const SizedBox(height: 12),
              Text(text, textAlign: TextAlign.center, style: const TextStyle(color: kMuted)),
            ],
          ),
        ),
      );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 48, color: kMuted),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              OutlinedButton(
                style: OutlinedButton.styleFrom(minimumSize: const Size(140, 44)),
                onPressed: onRetry,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
}

class ImagePickerBox extends StatelessWidget {
  const ImagePickerBox({
    super.key,
    required this.file,
    required this.onPick,
    this.existingUrl,
    this.height = 180,
    this.label = 'Pilih foto',
  });
  final XFile? file;
  final String? existingUrl;
  final VoidCallback onPick;
  final double height;
  final String label;

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (file != null) {
      content = FutureBuilder<Uint8List>(
        future: file!.readAsBytes(),
        builder: (_, s) => s.hasData
            ? Image.memory(s.data!, fit: BoxFit.cover, width: double.infinity)
            : const SizedBox.shrink(),
      );
    } else if (existingUrl != null && existingUrl!.isNotEmpty) {
      content = NetImage(existingUrl);
    } else {
      content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add_photo_alternate_outlined, size: 36, color: kMuted),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: kMuted)),
        ],
      );
    }
    return GestureDetector(
      onTap: onPick,
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: kSand,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ClipRRect(borderRadius: BorderRadius.circular(12), child: content),
      ),
    );
  }
}
