enum ItemStatus { enStock, vendu }

class ArtItem {
  final String id;
  final String title;
  final String category; // ex: Tableau, Mobilier, Céramique, Objet ancien
  final double purchasePrice;
  final double estimatedValue;
  final double? salePrice;
  final ItemStatus status;
  final DateTime dateAdded;
  final DateTime? dateSold;

  // Champs détaillés
  final List<String> photoPaths; // Chemins locaux ou relatifs des photos
  final String dimensions;       // ex: "60 x 45 x 4 cm"
  final double? weightKg;        // Poids en kg
  final int? year;               // Année ou époque (ex: 1890, 1965)
  final String comment;          // Provenance, état, notes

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
    this.photoPaths = const [],
    this.dimensions = '',
    this.weightKg,
    this.year,
    this.comment = '',
  });

  double get margin => (salePrice ?? 0) - purchasePrice;

  ArtItem copyWith({
    String? title,
    String? category,
    double? purchasePrice,
    double? estimatedValue,
    double? salePrice,
    ItemStatus? status,
    DateTime? dateSold,
    List<String>? photoPaths,
    String? dimensions,
    double? weightKg,
    int? year,
    String? comment,
  }) {
    return ArtItem(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      estimatedValue: estimatedValue ?? this.estimatedValue,
      salePrice: salePrice ?? this.salePrice,
      status: status ?? this.status,
      dateAdded: dateAdded,
      dateSold: dateSold ?? this.dateSold,
      photoPaths: photoPaths ?? this.photoPaths,
      dimensions: dimensions ?? this.dimensions,
      weightKg: weightKg ?? this.weightKg,
      year: year ?? this.year,
      comment: comment ?? this.comment,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'purchasePrice': purchasePrice,
        'estimatedValue': estimatedValue,
        'salePrice': salePrice,
        'status': status.name,
        'dateAdded': dateAdded.toIso8601String(),
        'dateSold': dateSold?.toIso8601String(),
        'photoPaths': photoPaths,
        'dimensions': dimensions,
        'weightKg': weightKg,
        'year': year,
        'comment': comment,
      };

  factory ArtItem.fromJson(Map<String, dynamic> json) => ArtItem(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        purchasePrice: (json['purchasePrice'] as num).toDouble(),
        estimatedValue: (json['estimatedValue'] as num).toDouble(),
        salePrice: json['salePrice'] != null
            ? (json['salePrice'] as num).toDouble()
            : null,
        status: json['status'] == 'vendu'
            ? ItemStatus.vendu
            : ItemStatus.enStock,
        dateAdded: DateTime.parse(json['dateAdded'] as String),
        dateSold: json['dateSold'] != null
            ? DateTime.parse(json['dateSold'] as String)
            : null,
        photoPaths: List<String>.from(json['photoPaths'] ?? []),
        dimensions: (json['dimensions'] as String?) ?? '',
        weightKg: json['weightKg'] != null
            ? (json['weightKg'] as num).toDouble()
            : null,
        year: json['year'] as int?,
        comment: (json['comment'] as String?) ?? '',
      );
}

const List<String> kCategories = [
  'Tableau',
  'Mobilier',
  'Céramique',
  'Objet ancien',
  'Sculpture',
  'Luminaires',
  'Autre',
];

/// Données de démonstration utilisées uniquement tant que GitHub n'est pas configuré
List<ArtItem> initialMockInventory = [
  ArtItem(
    id: '1',
    title: 'Huile sur toile - Paysage provençal',
    category: 'Tableau',
    purchasePrice: 120,
    estimatedValue: 350,
    status: ItemStatus.enStock,
    dateAdded: DateTime(2026, 12, 10),
    dimensions: '65 x 50 x 3 cm',
    weightKg: 2.4,
    year: 1952,
    comment: 'Signé en bas à droite. Cadre en bois doré en bon état.',
  ),
  ArtItem(
    id: '2',
    title: 'Vase en grès émaillé années 60',
    category: 'Céramique',
    purchasePrice: 45,
    estimatedValue: 130,
    status: ItemStatus.enStock,
    dateAdded: DateTime(2026, 12, 14),
    dimensions: '28 x 14 cm',
    weightKg: 1.6,
    year: 1965,
    comment: 'Acheté en brocante à Aix. Aucun fêle.',
  ),
  ArtItem(
    id: '3',
    title: 'Miroir doré ancien (XIXe)',
    category: 'Objet ancien',
    purchasePrice: 180,
    estimatedValue: 420,
    status: ItemStatus.enStock,
    dateAdded: DateTime(2026, 12, 18),
    dimensions: '110 x 75 x 5 cm',
    weightKg: 8.5,
    year: 1885,
    comment: 'Glace au mercure légèrement piquée d\'époque.',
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
    dimensions: '40 x 30 cm',
    weightKg: 1.1,
    year: 1920,
    comment: 'Vendu à un collectionneur local.',
  ),
];