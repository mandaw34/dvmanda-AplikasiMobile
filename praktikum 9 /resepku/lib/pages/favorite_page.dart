import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resepku/models/favorite.dart';
import 'package:resepku/pages/detail_page.dart';
import 'package:resepku/providers/favorite_provider.dart';
import 'package:resepku/providers/settings_provider.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  Future<void> _editNote(BuildContext context, Favorite item) async {
    final note = await showDialog<String>(
      context: context,
      builder: (context) => _NoteDialog(initial: item.note),
    );
    if (note == null || !context.mounted) return;
    await context
        .read<FavoriteProvider>()
        .updateNote(item.recipe.id, note.trim());
  }

  Future<void> _confirmClear(
    BuildContext context,
    FavoriteProvider favorite,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Semua Favorit'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus semua daftar resep favorit?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await favorite.clear();
  }

  @override
  Widget build(BuildContext context) {
    final favorite = context.watch<FavoriteProvider>();
    final settings = context.watch<SettingsProvider>();
    final items = [...favorite.items];
    if (settings.favoriteSort == FavoriteSort.name) {
      items.sort((a, b) => a.recipe.name.compareTo(b.recipe.name));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorit Saya'),
        actions: [
          PopupMenuButton<FavoriteSort>(
            tooltip: 'Urutkan favorit',
            icon: const Icon(Icons.sort),
            onSelected: settings.setFavoriteSort,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: FavoriteSort.newest,
                child: Text('Terbaru disimpan'),
              ),
              PopupMenuItem(
                value: FavoriteSort.name,
                child: Text('Nama A-Z'),
              ),
            ],
          ),
          IconButton(
            tooltip: 'Hapus semua',
            icon: const Icon(Icons.delete_sweep),
            onPressed: favorite.count == 0
                ? null
                : () => _confirmClear(context, favorite),
          ),
        ],
      ),
      body: favorite.count == 0
          ? const Center(
              child: Text(
                'Belum ada resep favorit.\nTekan ikon hati di daftar resep.',
                textAlign: TextAlign.center,
              ),
            )
          : ListView(
              children: [
                for (final item in items)
                  ListTile(
                    title: Text(item.recipe.name),
                    subtitle: Text(
                      item.note.isEmpty ? 'Belum ada catatan' : item.note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            DetailPage(recipe: item.recipe),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Catatan',
                          icon: const Icon(Icons.edit_note),
                          onPressed: () => _editNote(context, item),
                        ),
                        IconButton(
                          tooltip: 'Hapus dari favorit',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => favorite.toggle(item.recipe),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.initial});

  final String initial;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catatan pribadi'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 3,
        decoration: const InputDecoration(hintText: 'Contoh: kurangi garam'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
