import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models.dart';
import '../repository.dart';
import '../utils.dart';
import '../widgets.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});
  final Product? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  static const _conditions = ['Seperti baru', 'Baik', 'Ada minus'];

  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _price;
  late final TextEditingController _size;
  late final TextEditingController _desc;
  late Future<List<Category>> _categories;
  int? _categoryId;
  String? _condition;
  XFile? _image;
  bool _saving = false;

  bool get _editing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _title = TextEditingController(text: p?.title ?? '');
    _price = TextEditingController(text: p == null ? '' : '${p.price}');
    _size = TextEditingController(text: p?.size ?? '');
    _desc = TextEditingController(text: p?.description ?? '');
    _categoryId = p?.categoryId;
    _condition = _conditions.contains(p?.condition) ? p?.condition : null;
    _categories = Repo.categories();
  }

  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    _size.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final f = await pickImage();
    if (f != null) setState(() => _image = f);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final hasImage = _image != null || (widget.product?.imageUrl ?? '').isNotEmpty;
    if (!hasImage) {
      showSnack(context, 'Foto barang wajib diunggah', error: true);
      return;
    }
    setState(() => _saving = true);
    try {
      var url = widget.product?.imageUrl;
      if (_image != null) {
        url = await Repo.uploadImage(
            bucket: 'products', folder: Repo.uid!, file: _image!);
      }
      await Repo.saveProduct(id: widget.product?.id, data: {
        'title': _title.text.trim(),
        'description': _desc.text.trim(),
        'price': int.parse(_price.text.trim()),
        'size': _size.text.trim(),
        'condition': _condition,
        'category_id': _categoryId,
        'image_url': url,
      });
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showSnack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit barang' : 'Jual barang')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ImagePickerBox(
            file: _image,
            existingUrl: widget.product?.imageUrl,
            onPick: _pick,
            height: 220,
            label: 'Tambah foto barang',
          ),
          const SizedBox(height: 16),
          Form(
            key: _form,
            child: Column(
              children: [
                TextFormField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Nama barang'),
                  validator: (v) =>
                      (v?.trim().length ?? 0) < 3 ? 'Nama minimal 3 karakter' : null,
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Category>>(
                  future: _categories,
                  builder: (_, snap) {
                    final cats = snap.data ?? const <Category>[];
                    final valid = cats.any((c) => c.id == _categoryId);
                    return DropdownButtonFormField<int>(
                      value: valid ? _categoryId : null,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                      items: [
                        for (final c in cats)
                          DropdownMenuItem(value: c.id, child: Text(c.name)),
                      ],
                      onChanged: (v) => setState(() => _categoryId = v),
                      validator: (v) => v == null ? 'Pilih kategori' : null,
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _price,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Harga (Rp)', prefixText: 'Rp '),
                  validator: (v) {
                    final n = int.tryParse(v?.trim() ?? '');
                    if (n == null) return 'Harga harus berupa angka';
                    if (n <= 0) return 'Harga harus lebih dari 0';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _size,
                        decoration:
                            const InputDecoration(labelText: 'Ukuran', hintText: 'M / 42'),
                        validator: (v) =>
                            (v?.trim().isEmpty ?? true) ? 'Wajib diisi' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _condition,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Kondisi'),
                        items: [
                          for (final c in _conditions)
                            DropdownMenuItem(value: c, child: Text(c)),
                        ],
                        onChanged: (v) => setState(() => _condition = v),
                        validator: (v) => v == null ? 'Wajib dipilih' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _desc,
                  maxLines: 4,
                  decoration: const InputDecoration(
                      labelText: 'Deskripsi', alignLabelWithHint: true),
                  validator: (v) => (v?.trim().length ?? 0) < 10
                      ? 'Deskripsi minimal 10 karakter'
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(_editing ? 'Simpan perubahan' : 'Terbitkan'),
          ),
        ],
      ),
    );
  }
}
