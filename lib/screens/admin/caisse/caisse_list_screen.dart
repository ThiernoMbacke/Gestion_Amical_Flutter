import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/caisse_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/caisse_card.dart';
import 'caisse_detail_screen.dart';
import 'caisse_form_screen.dart';

class CaisseListScreen extends StatefulWidget {
  const CaisseListScreen({Key? key}) : super(key: key);

  @override
  State<CaisseListScreen> createState() => _CaisseListScreenState();
}

class _CaisseListScreenState extends State<CaisseListScreen> {
  String? _selectedStatut;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCaisses();
    });
  }

  Future<void> _loadCaisses() async {
    await Provider.of<CaisseProvider>(context, listen: false)
        .loadCaisses(statut: _selectedStatut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Caisses'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedStatut = value == 'all' ? null : value;
              });
              _loadCaisses();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('Toutes'),
              ),
              const PopupMenuItem(
                value: 'active',
                child: Text('Actives'),
              ),
              const PopupMenuItem(
                value: 'inactive',
                child: Text('Inactives'),
              ),
              const PopupMenuItem(
                value: 'cloturee',
                child: Text('Clôturées'),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<CaisseProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.caisses.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadCaisses,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          if (provider.caisses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 64,
                    color: AppColors.textLight,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Aucune caisse trouvée',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadCaisses,
            child: Column(
              children: [
                if (provider.stats.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: AppColors.surfaceVariant,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          'Total',
                          provider.caisses.length.toString(),
                          Icons.account_balance_wallet,
                        ),
                        _buildStatItem(
                          'Actives',
                          provider.caisses
                              .where((c) => c.isActive)
                              .length
                              .toString(),
                          Icons.check_circle,
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.caisses.length,
                    itemBuilder: (context, index) {
                      final caisse = provider.caisses[index];
                      return CaisseCard(
                        caisse: caisse,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CaisseDetailScreen(
                                caisseId: caisse.id,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CaisseFormScreen(),
            ),
          );
          if (result == true) {
            _loadCaisses();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle Caisse'),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}