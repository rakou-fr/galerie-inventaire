import 'dart:io';
import 'package:flutter/material.dart';
import '../models/item_model.dart';
import 'item_form_screen.dart';

class StockScreen extends StatefulWidget {
  final List<ArtItem> items;
  final ValueChanged<ArtItem> onAdd;
  final ValueChanged<ArtItem> onUpdate;
  final ValueChanged<String> onDelete;

  const StockScreen({
    super.key,
    required this.items,
    required this.onAdd,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  String _search = '';
  String _selectedCategory = 'Toutes';
  String _selectedStatus = 'Tous';
  int? _selectedYear;

  List<ArtItem> get _filteredItems {
    return widget.items.where((item) {
      final q = _search.toLowerCase();
      final matchesSearch = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.comment.toLowerCase().contains(q) ||
          item.dimensions.toLowerCase().contains(q) ||
          (item.year?.toString().contains(q) ?? false);

      final matchesCategory = _selectedCategory == 'Toutes' ||
          item.category == _selectedCategory;

      final matchesStatus = _selectedStatus == 'Tous' ||
          (_selectedStatus == 'En stock' &&
              item.status == ItemStatus.enStock) ||
          (_selectedStatus == 'Vendu' && item.status == ItemStatus.vendu);

      final matchesYear = _selectedYear == null || item.year == _selectedYear;

      return matchesSearch && matchesCategory && matchesStatus && matchesYear;
    }).toList();
  }

  Future<void> _openForm([ArtItem? existing]) async {
    final result = await Navigator.push<ArtItem>(
      context,
      MaterialPageRoute(
        builder: (_) => ItemFormScreen(
          existingItem: existing,
          onDelete:
              existing != null ? () => widget.onDelete(existing.id) : null,
        ),
      ),
    );
    if (result != null) {
      if (existing == null) {
        widget.onAdd(result);
      } else {
        widget.onUpdate(result);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;
    final years = widget.items
        .map((e) => e.year)
        .whereType<int>()
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    return Scaffold(
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Rechercher (titre, note, taille, année)...',
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: const Color(0xFFF7F5F2),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Tous'),
                        selected: _selectedStatus == 'Tous',
                        onSelected: (_) =>
                            setState(() => _selectedStatus = 'Tous'),
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: const Text('En stock'),
                        selected: _selectedStatus == 'En stock',
                        onSelected: (_) =>
                            setState(() => _selectedStatus = 'En stock'),
                      ),
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: const Text('Vendu'),
                        selected: _selectedStatus == 'Vendu',
                        onSelected: (_) =>
                            setState(() => _selectedStatus = 'Vendu'),
                      ),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: _selectedCategory,
                        underline: const SizedBox(),
                        items: ['Toutes', ...kCategories]
                            .map((c) => DropdownMenuItem(
                                  value: c,
                                  child: Text('Cat: $c'),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _selectedCategory = v);
                          }
                        },
                      ),
                      const SizedBox(width: 12),
                      DropdownButton<int?>(
                        value: _selectedYear,
                        underline: const SizedBox(),
                        hint: const Text('Année'),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('Toutes années'),
                          ),
                          ...years.map(
                            (y) => DropdownMenuItem<int?>(
                              value: y,
                              child: Text('$y'),
                            ),
                          ),
                        ],
                        onChanged: (v) => setState(() => _selectedYear = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text('Aucun objet ne correspond à vos filtres.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 10),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          onTap: () => _openForm(item),
                          leading: _buildThumbnail(item),
                          title: Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              [
                                item.category,
                                if (item.year != null) '${item.year}',
                                if (item.dimensions.isNotEmpty) item.dimensions,
                                if (item.weightKg != null)
                                  '${item.weightKg} kg',
                              ].join(' • '),
                            ),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${(item.status == ItemStatus.vendu ? (item.salePrice ?? item.estimatedValue) : item.estimatedValue).toStringAsFixed(0)} €',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: item.status == ItemStatus.vendu
                                      ? const Color(0xFF2E7D32)
                                      : const Color(0xFF6D4C41),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.status == ItemStatus.vendu
                                    ? 'Vendu'
                                    : 'En stock',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: item.status == ItemStatus.vendu
                                      ? const Color(0xFF2E7D32)
                                      : Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
    );
  }

  Widget _buildThumbnail(ArtItem item) {
    if (item.photoPaths.isNotEmpty) {
      final file = File(item.photoPaths.first);
      if (file.existsSync()) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            file,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _placeholderIcon(),
          ),
        );
      }
    }
    return _placeholderIcon();
  }

  Widget _placeholderIcon() {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFFF0EBE5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.image_outlined, color: Color(0xFF8D6E63)),
    );
  }
}