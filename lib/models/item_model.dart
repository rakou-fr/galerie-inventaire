enum ItemStatus { enStock, vendu }

class ArtItem {
  final String id;
  final String title;
  final String category; // ex: Tableau, Mobilier, Céramique
  final double purchasePrice; // Prix d'achat
  final double estimatedValue; // Valeur estimée de revente
  final double? salePrice; // Prix de vente réel (si vendu)
  final ItemStatus status;
  final DateTime dateAdded;
  final DateTime? dateSold;

  const ArtItem({
    required this.id,
    required this.title,
    required this.category,
    required this.purchasePrice,
    required this.estimatedValue,
    this.salePrice,
    required this.status,
    required this.dateAdded,
    this.dateSold,
  });

  double get margin => (salePrice ?? 0) - purchasePrice;
}

/// Données de démonstration temporaires pour valider le dashboard
final List<ArtItem> mockInventory = [
  ArtItem(
    id: '1',
    title: 'Huile sur toile - Paysage provençal',
    category: 'Tableau',
    purchasePrice: 120,
    estimatedValue: 350,
    status: ItemStatus.enStock,
    dateAdded: DateTime(2026, 12, 10),
  ),
  ArtItem(
    id: '2',
    title: 'Vase en grès émaillé années 60',
    category: 'Céramique',
    purchasePrice: 45,
    estimatedValue: 130,
    status: ItemStatus.enStock,
    dateAdded: DateTime(2026, 12, 14),
  ),
  ArtItem(
    id: '3',
    title: 'Miroir doré ancien (XIXe)',
    category: 'Objet ancien',
    purchasePrice: 180,
    estimatedValue: 420,
    status: ItemStatus.enStock,
    dateAdded: DateTime(2026, 12, 18),
  ),
  ArtItem(
    id: '4',
    title: 'Gravure encadrée - Port de Marseille',
    category: 'Tableau',
    purchasePrice: 60,
    estimatedValue: 150,
    salePrice: 165,
    status: ItemStatus.vendu,
    dateAdded: DateTime(2026, 11, 20),
    dateSold: DateTime(2026, 12, 5),
  ),
  ArtItem(
    id: '5',
    title: 'Horloge de cheminée en laiton',
    category: 'Objet ancien',
    purchasePrice: 90,
    estimatedValue: 240,
    salePrice: 220,
    status: ItemStatus.vendu,
    dateAdded: DateTime(2026, 11, 25),
    dateSold: DateTime(2026, 12, 19),
  ),
];