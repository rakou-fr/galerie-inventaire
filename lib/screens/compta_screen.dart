import 'package:flutter/material.dart';
import '../models/item_model.dart';

class ComptaScreen extends StatelessWidget {
  final List<ArtItem> items;

  const ComptaScreen({super.key, required this.items});

  String _euro(double value) => '${value.toStringAsFixed(0)} €';

  @override
  Widget build(BuildContext context) {
    final inStock =
        items.where((i) => i.status == ItemStatus.enStock).toList();
    final sold = items.where((i) => i.status == ItemStatus.vendu).toList()
      ..sort((a, b) =>
          (b.dateSold ?? b.dateAdded).compareTo(a.dateSold ?? a.dateAdded));

    // KPI Stock
    final stockCost =
        inStock.fold<double>(0, (sum, i) => sum + i.purchasePrice);
    final stockEstimated =
        inStock.fold<double>(0, (sum, i) => sum + i.estimatedValue);
    final stockPotentialMargin = stockEstimated - stockCost;

    // KPI Ventes
    final salesRevenue =
        sold.fold<double>(0, (sum, i) => sum + (i.salePrice ?? 0));
    final salesCost = sold.fold<double>(0, (sum, i) => sum + i.purchasePrice);
    final salesProfit = salesRevenue - salesCost;
    final avgSalePrice = sold.isEmpty ? 0.0 : salesRevenue / sold.length;
    final avgMarginPercent =
        salesCost == 0 ? 0.0 : (salesProfit / salesCost) * 100;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 800;

        return SingleChildScrollView(
          padding: EdgeInsets.all(isDesktop ? 24 : 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Comptabilité',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Suivi simple de la valeur du stock et des ventes réalisées',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 24),

                  // --- SECTION 1 : KPI STOCK ---
                  _SectionTitle(
                    title: 'Valeur du stock',
                    icon: Icons.inventory_2_outlined,
                    color: const Color(0xFF6D4C41),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: isDesktop ? 4 : 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: isDesktop ? 1.6 : 1.25,
                    children: [
                      _SimpleKpiCard(
                        label: 'Coût d\'achat du stock',
                        value: _euro(stockCost),
                        hint: 'Argent immobilisé',
                        color: const Color(0xFF6D4C41),
                      ),
                      _SimpleKpiCard(
                        label: 'Valeur estimée',
                        value: _euro(stockEstimated),
                        hint: 'Prix de revente visé',
                        color: const Color(0xFF8D6E63),
                      ),
                      _SimpleKpiCard(
                        label: 'Marge potentielle',
                        value: _euro(stockPotentialMargin),
                        hint: 'Si tout est vendu',
                        color: const Color(0xFFB28704),
                      ),
                      _SimpleKpiCard(
                        label: 'Pièces en stock',
                        value: '${inStock.length}',
                        hint: 'Objets disponibles',
                        color: const Color(0xFF5D4037),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // --- SECTION 2 : KPI VENTES ---
                  _SectionTitle(
                    title: 'Ventes réalisées',
                    icon: Icons.point_of_sale_outlined,
                    color: const Color(0xFF2E7D32),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: isDesktop ? 4 : 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: isDesktop ? 1.6 : 1.25,
                    children: [
                      _SimpleKpiCard(
                        label: 'Chiffre d\'affaires',
                        value: _euro(salesRevenue),
                        hint: '${sold.length} vente(s)',
                        color: const Color(0xFF2E7D32),
                      ),
                      _SimpleKpiCard(
                        label: 'Bénéfice net',
                        value: _euro(salesProfit),
                        hint: 'Ventes - prix d\'achat',
                        color: const Color(0xFF1B5E20),
                      ),
                      _SimpleKpiCard(
                        label: 'Panier moyen',
                        value: _euro(avgSalePrice),
                        hint: 'Par objet vendu',
                        color: const Color(0xFF388E3C),
                      ),
                      _SimpleKpiCard(
                        label: 'Marge moyenne',
                        value: '${avgMarginPercent.toStringAsFixed(0)} %',
                        hint: 'Sur le coût d\'achat',
                        color: const Color(0xFF43A047),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // --- SECTION 3 : DÉTAIL DES VENTES ---
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.grey.shade200),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Détail des ventes',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Divider(height: 20),
                          if (sold.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Text('Aucune vente enregistrée pour le moment.'),
                            )
                          else
                            ...sold.map((item) {
                              final date = item.dateSold ?? item.dateAdded;
                              final dateStr =
                                  '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: Text(
                                  '$dateStr • ${item.category} • Achat ${_euro(item.purchasePrice)}',
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      _euro(item.salePrice ?? 0),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2E7D32),
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      '+${_euro(item.margin)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const _SectionTitle({
    required this.title,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _SimpleKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String hint;
  final Color color;

  const _SimpleKpiCard({
    required this.label,
    required this.value,
    required this.hint,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.grey[800],
              ),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              hint,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}