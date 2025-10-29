import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/remboursement_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/remboursement_card.dart';
import 'remboursement_detail_screen.dart';
import 'remboursement_form_screen.dart';

class RemboursementListScreen extends StatefulWidget {
  const RemboursementListScreen({Key? key}) : super(key: key);

  @override
  State<RemboursementListScreen> createState() => _RemboursementListScreenState();
}

class _RemboursementListScreenState extends State<RemboursementListScreen> {
  String? _selectedStatut;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRemboursements();
    });
  }

  Future<void> _loadRemboursements() async {
    await Provider.of<RemboursementProvider>(context, listen: false)
        .loadRemboursements(statut: _selectedStatut);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Remboursements'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedStatut = value == 'all' ? null : value;
              });
              _loadRemboursements();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('Tous'),
              ),
              const PopupMenuItem(
                value: 'effectue',
                child: Text('Effectués'),
              ),
              const PopupMenuItem(
                value: 'attente',
                child: Text('En attente'),
              ),
              const PopupMenuItem(
                value: 'annule',
                child: Text('Annulés'),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<RemboursementProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.remboursements.isEmpty) {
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
                    onPressed: _loadRemboursements,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          if (provider.remboursements.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.payment,
                    size: 64,
                    color: AppColors.textLight,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Aucun remboursement trouvé',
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
            onRefresh: _loadRemboursements,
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
                          provider.remboursements.length.toString(),
                          Icons.list,
                        ),
                        _buildStatItem(
                          'Effectués',
                          provider.remboursements
                              .where((r) => r.isEffectue)
                              .length
                              .toString(),
                          Icons.check_circle,
                        ),
                        _buildStatItem(
                          'En attente',
                          provider.remboursements
                              .where((r) => r.isAttente)
                              .length
                              .toString(),
                          Icons.pending,
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.remboursements.length,
                    itemBuilder: (context, index) {
                      final remboursement = provider.remboursements[index];
                      return RemboursementCard(
                        remboursement: remboursement,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RemboursementDetailScreen(
                                remboursementId: remboursement.id,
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
              builder: (_) => const RemboursementFormScreen(),
            ),
          );
          if (result == true) {
            _loadRemboursements();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouveau Remboursement'),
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