import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/item_model.dart';

class ItemFormScreen extends StatefulWidget {
  final ArtItem? existingItem;
  final VoidCallback? onDelete;

  const ItemFormScreen({
    super.key,
    this.existingItem,
    this.onDelete,
  });

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  late TextEditingController _titleCtrl;
  late TextEditingController _purchaseCtrl;
  late TextEditingController _estimatedCtrl;
  late TextEditingController _saleCtrl;
  late TextEditingController _dimensionsCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _yearCtrl;
  late TextEditingController _commentCtrl;

  late String _category;
  late ItemStatus _status;
  late List<String> _photoPaths;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _titleCtrl = TextEditingController(text: item?.title ?? '');
    _purchaseCtrl = TextEditingController(
      text: item != null ? item.purchasePrice.toStringAsFixed(0) : '',
    );
    _estimatedCtrl = TextEditingController(
      text: item != null ? item.estimatedValue.toStringAsFixed(0) : '',
    );
    _saleCtrl = TextEditingController(
      text: item?.salePrice != null ? item!.salePrice!.toStringAsFixed(0) : '',
    );
    _dimensionsCtrl = TextEditingController(text: item?.dimensions ?? '');
    _weightCtrl = TextEditingController(
      text: item?.weightKg != null ? item!.weightKg.toString() : '',
    );
    _yearCtrl = TextEditingController(
      text: item?.year != null ? item!.year.toString() : '',
    );
    _commentCtrl = TextEditingController(text: item?.comment ?? '');

    _category = item?.category ?? kCategories.first;
    _status = item?.status ?? ItemStatus.enStock;
    _photoPaths = List<String>.from(item?.photoPaths ?? []);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _purchaseCtrl.dispose();
    _estimatedCtrl.dispose();
    _saleCtrl.dispose();
    _dimensionsCtrl.dispose();
    _weightCtrl.dispose();
    _yearCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 85);
      if (picked != null && mounted) {
        setState(() => _photoPaths.add(picked.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible d\'ajouter la photo : $e')),
        );
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette pièce ?'),
        content: Text(
          '« ${widget.existingItem?.title ?? ''} » sera retiré du stock et de GitHub.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      widget.onDelete?.call();
      Navigator.pop(context);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final purchase =
        double.tryParse(_purchaseCtrl.text.replaceAll(',', '.')) ?? 0;
    final estimated =
        double.tryParse(_estimatedCtrl.text.replaceAll(',', '.')) ?? 0;
    final sale = _status == ItemStatus.vendu
        ? double.tryParse(_saleCtrl.text.replaceAll(',', '.'))
        : null;
    final weight = double.tryParse(_weightCtrl.text.replaceAll(',', '.'));
    final year = int.tryParse(_yearCtrl.text);

    final result = ArtItem(
      id: widget.existingItem?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleCtrl.text.trim(),
      category: _category,
      purchasePrice: purchase,
      estimatedValue: estimated,
      salePrice: sale,
      status: _status,
      dateAdded: widget.existingItem?.dateAdded ?? DateTime.now(),
      dateSold: _status == ItemStatus.vendu
          ? (widget.existingItem?.dateSold ?? DateTime.now())
          : null,
      photoPaths: _photoPaths,
      dimensions: _dimensionsCtrl.text.trim(),
      weightKg: weight,
      year: year,
      comment: _commentCtrl.text.trim(),
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingItem != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier la pièce' : 'Ajouter au stock'),
        actions: [
          if (isEdit && widget.onDelete != null)
            IconButton(
              onPressed: _confirmDelete,
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: 'Supprimer',
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check, size: 18),
              label: const Text('Enregistrer'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 750),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Photos',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ..._photoPaths.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final path = entry.value;
                      final file = File(path);
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: file.existsSync()
                                ? Image.file(
                                    file,
                                    width: 96,
                                    height: 96,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _brokenPhotoPlaceholder(),
                                  )
                                : _brokenPhotoPlaceholder(),
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: InkWell(
                              onTap: () =>
                                  setState(() => _photoPaths.removeAt(idx)),
                              child: const CircleAvatar(
                                radius: 12,
                                backgroundColor: Colors.black87,
                                child: Icon(
                                  Icons.close,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                    _AddPhotoButton(
                      icon: Icons.photo_library_outlined,
                      label: 'Galerie',
                      onTap: () => _pickPhoto(ImageSource.gallery),
                    ),
                    if (Platform.isAndroid || Platform.isIOS)
                      _AddPhotoButton(
                        icon: Icons.camera_alt_outlined,
                        label: 'Photo',
                        onTap: () => _pickPhoto(ImageSource.camera),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nom / Titre de l\'objet *',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Champ obligatoire'
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _category,
                        decoration: const InputDecoration(
                          labelText: 'Catégorie',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        items: kCategories
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _category = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<ItemStatus>(
                        value: _status,
                        decoration: const InputDecoration(
                          labelText: 'Statut',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: ItemStatus.enStock,
                            child: Text('En stock'),
                          ),
                          DropdownMenuItem(
                            value: ItemStatus.vendu,
                            child: Text('Vendu'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _purchaseCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Prix d\'achat (€) *',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Requis' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _estimatedCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Valeur estimée (€) *',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Requis' : null,
                      ),
                    ),
                  ],
                ),
                if (_status == ItemStatus.vendu) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _saleCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Prix de vente réel (€)',
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _dimensionsCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Taille / Dimensions',
                          hintText: 'ex: 60 x 45 x 4 cm',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _weightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Poids (kg)',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _yearCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Année',
                          hintText: 'ex: 1920',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _commentCtrl,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Commentaire / Notes',
                    hintText: 'État, signature, provenance, restauration...',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _brokenPhotoPlaceholder() {
    return Container(
      width: 96,
      height: 96,
      color: const Color(0xFFF0EBE5),
      child: const Icon(
        Icons.broken_image_outlined,
        color: Color(0xFF8D6E63),
      ),
    );
  }
}

class _AddPhotoButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AddPhotoButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF6D4C41)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}