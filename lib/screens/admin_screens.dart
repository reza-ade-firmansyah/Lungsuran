import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../repository.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets.dart';

class _MediaItem {
  _MediaItem(this.id, this.name, this.imageUrl);
  final int id;
  final String name;
  final String? imageUrl;
}

/// Layar CRUD generik untuk entitas "nama + gambar" (kategori dan banner).
class _MediaListScreen extends StatefulWidget {
  const _MediaListScreen({
    required this.title,
    required this.nameLabel,
    required this.bucket,
    required this.load,
    required this.save,
    required this.remove,
  });

  final String title;
  final String nameLabel;
  final String bucket;
  final Future<List<_MediaItem>> Function() load;
  final Future<void> Function(int? id, String name, String? imageUrl) save;
  final Future<void> Function(int id) remove;

  @override
  State<_MediaListScreen> createState() => _MediaListScreenState();
}

class _MediaListScreenState extends State<_MediaListScreen> {
  late Future<List<_MediaItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  void _reload() => setState(() => _future = widget.load());

  Future<void> _openForm([_MediaItem? item]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _MediaForm(
        title: item == null ? 'Tambah ${widget.title}' : 'Ubah ${widget.title}',
        nameLabel: widget.nameLabel,
        bucket: widget.bucket,
        item: item,
        save: widget.save,
      ),
    );
    if (saved == true) _reload();
  }

  Future<void> _delete(_MediaItem item) async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus?',
      message: '"${item.name}" akan dihapus.',
      yes: 'Hapus',
    );
    if (!ok) return;
    try {
      await widget.remove(item.id);
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, errMsg(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kInk,
        foregroundColor: kAccent,
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<_MediaItem>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return ErrorView(message: errMsg(snap.error!), onRetry: _reload);
          }
          final list = snap.data!;
          if (list.isEmpty) {
            return const EmptyState(icon: Icons.image_outlined, text: 'Belum ada data.');
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final it = list[i];
              return Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(width: 72, height: 56, child: NetImage(it.imageUrl)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text(it.name,
                          style: const TextStyle(fontWeight: FontWeight.w600))),
                  IconButton(
                      icon: const Icon(Icons.edit_outlined), onPressed: () => _openForm(it)),
                  IconButton(
                      icon: const Icon(Icons.delete_outline), onPressed: () => _delete(it)),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _MediaForm extends StatefulWidget {
  const _MediaForm({
    required this.title,
    required this.nameLabel,
    required this.bucket,
    required this.save,
    this.item,
  });
  final String title;
  final String nameLabel;
  final String bucket;
  final _MediaItem? item;
  final Future<void> Function(int? id, String name, String? imageUrl) save;

  @override
  State<_MediaForm> createState() => _MediaFormState();
}

class _MediaFormState extends State<_MediaForm> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.item?.name ?? '');
  XFile? _image;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      var url = widget.item?.imageUrl;
      if (_image != null) {
        url = await Repo.uploadImage(bucket: widget.bucket, folder: 'admin', file: _image!);
      }
      await widget.save(widget.item?.id, _name.text.trim(), url);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) showSnack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ImagePickerBox(
                file: _image,
                existingUrl: widget.item?.imageUrl,
                height: 130,
                onPick: () async {
                  final f = await pickImage();
                  if (f != null) setState(() => _image = f);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: widget.nameLabel),
                validator: (v) =>
                    (v?.trim().length ?? 0) < 2 ? 'Minimal 2 karakter' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context, false),
            child: const Text('Batal')),
        TextButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Simpan')),
      ],
    );
  }
}

class AdminCategoriesScreen extends StatelessWidget {
  const AdminCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) => _MediaListScreen(
        title: 'Kategori',
        nameLabel: 'Nama kategori',
        bucket: 'categories',
        load: () async => (await Repo.categories())
            .map((c) => _MediaItem(c.id, c.name, c.imageUrl))
            .toList(),
        save: (id, name, url) => Repo.saveCategory(id: id, name: name, imageUrl: url),
        remove: Repo.deleteCategory,
      );
}

class AdminBannersScreen extends StatelessWidget {
  const AdminBannersScreen({super.key});

  @override
  Widget build(BuildContext context) => _MediaListScreen(
        title: 'Banner',
        nameLabel: 'Judul banner',
        bucket: 'banners',
        load: () async => (await Repo.banners())
            .map((b) => _MediaItem(b.id, b.title, b.imageUrl))
            .toList(),
        save: (id, name, url) => Repo.saveBanner(id: id, title: name, imageUrl: url),
        remove: Repo.deleteBanner,
      );
}
