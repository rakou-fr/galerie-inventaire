import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../models/item_model.dart';
import '../services/updater_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _version = '...';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() => _version = info.version);
    }
  }

  String _formatEuro(double amount) {
    return '${amount.toStringAsFixed(0)} €';
  }

  @override
  Widget build(BuildContext context) {
    // Calculs automatiques à partir des données
    final inStock =
        mockInventory.where((i) => i.status == ItemStatus.enStock).toList();
    final sold =
        mockInventory.where((i) => i.status == ItemStatus.vendu).toList();

    final stockPurchaseValue =
        inStock.fold<double>(0, (sum, i) => sum + i.purchasePrice);
    final stockEstimatedValue =
        inStock.fold<double>(0, (sum, i) => sum + i.estimatedValue);
    final totalSalesRevenue =
        sold.fold<double>(0, (sum, i) => sum + (i.salePrice ?? 0));
    final totalProfit = sold.fold<double>(0, (sum, i) => sum + i.margin);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Galerie Inventaire',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: () => UpdaterService.checkForUpdate(context),
              icon: const Icon(Icons.system_update, size: 18),
              label: Text('v$_version'),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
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
                    // En-tête
                    Text(
                      'Tableau de bord',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Vue d\'ensemble des stocks, estimations et ventes',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[700],
                          ),
                    ),
                    const SizedBox(height: 20),

                    // Grille des 4 cartes KPI (2 cols mobile, 4 cols PC)
                    GridView.count(
                      crossAxisCount: isDesktop ? 4 : 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: isDesktop ? 1.45 : 1.15,
                      children: [
                        _KpiCard(
                          title: 'En stock',
                          value: '${inStock.length} pièces',
                          subtitle:
                              'Coût d\'achat : ${_formatEuro(stockPurchaseValue)}',
                          icon: Icons.inventory_2_outlined,
                          color: const Color(0xFF6D4C41),
                        ),
                        _KpiCard(
                          title: 'Valeur du stock',
                          value: _formatEuro(stockEstimatedValue),
                          subtitle: 'Estimation revente',
                          icon: Icons.account_balance_wallet_outlined,
                          color: const Color(0xFF8D6E63),
                        ),
                        _KpiCard(
                          title: 'Ventes réalisées',
                          value: _formatEuro(totalSalesRevenue),
                          subtitle: '${sold.length} pièce(s) vendue(s)',
                          icon: Icons.sell_outlined,
                          color: const Color(0xFF2E7D32),
                        ),
                        _KpiCard(
                          title: 'Bénéfice net',
                          value: _formatEuro(totalProfit),
                          subtitle: 'Marge cumulée',
                          icon: Icons.trending_up,
                          color: const Color(0xFFB28704),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Section listes (côte à côte sur PC, empilées sur mobile)
                    if (isDesktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildStockSection(inStock)),
                          const SizedBox(width: 20),
                          Expanded(child: _buildSalesSection(sold)),
                        ],
                      )
                    else ...[
                      _buildStockSection(inStock),
                      const SizedBox(height: 20),
                      _buildSalesSection(sold),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStockSection(List<ArtItem> items) {
    return _SectionCard(
      title: 'Derniers objets en stock',
      icon: Icons.palette_outlined,
      children: items
          .map(
            (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                item.title,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                '${item.category} • Achat ${_formatEuro(item.purchasePrice)}',
              ),
              trailing: Text(
                _formatEuro(item.estimatedValue),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6D4C41),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildSalesSection(List<ArtItem> items) {
    return _SectionCard(
      title: 'Ventes enregistrées',
      icon: Icons.receipt_long_outlined,
      children: items
          .map(
            (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                item.title,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                '${item.category} • Marge +${_formatEuro(item.margin)}',
              ),
              trailing: Text(
                _formatEuro(item.salePrice ?? 0),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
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
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: const Color(0xFF6D4C41)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}