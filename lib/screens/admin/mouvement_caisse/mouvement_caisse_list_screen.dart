import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/mouvement_caisse_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/mouvement_caisse_card.dart';
import 'mouvement_caisse_detail_screen.dart';
import 'mouvement_caisse_form_screen.dart';

class MouvementCaisseListScreen extends StatefulWidget {
  const MouvementCaisseListScreen({Key? key}) : super(key: key);

  @override
  State<MouvementCaisseListScreen> createState() => _MouvementCaisseListScreenState();
}

class _MouvementCaisseListScreenState extends State<MouvementCaisseListScreen> {
  String? _selectedType;
  DateTime? _dateDebut;
  DateTime? _dateFin;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMouvements();
    });
  }

  Future<void> _loadMouvements() async {
    await Provider.of<MouvementCaisseProvider>(context, listen: false)
        .loadMouvements(
      type: _selectedType,
      dateDebut: _dateDebut,
      dateFin: _dateFin,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mouvements de Caisse'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedType = value == 'all' ? null : value;
              });
              _loadMouvements();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('Tous'),
              ),
              const PopupMenuItem(
                value: 'entree',
                child: Text('Entrées'),
              ),
              const PopupMenuItem(
                value: 'sortie',
                child: Text('Sorties'),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _showDateRangePicker,
          ),
        ],
      ),
      body: Consumer<MouvementCaisseProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.mouvements.isEmpty) {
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
                    onPressed: _loadMouvements,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          if (provider.mouvements.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.swap_horiz,
                    size: 64,
                    color: AppColors.textLight,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Aucun mouvement trouvé',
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
            onRefresh: _loadMouvements,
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
                          provider.mouvements.length.toString(),
                          Icons.list,
                        ),
                        _buildStatItem(
                          'Entrées',
                          provider.mouvements
                              .where((m) => m.isEntree)
                              .length
                              .toString(),
                          Icons.arrow_downward,
                        ),
                        _buildStatItem(
                          'Sorties',
                          provider.mouvements
                              .where((m) => m.isSortie)
                              .length
                              .toString(),
                          Icons.arrow_upward,
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.mouvements.length,
                    itemBuilder: (context, index) {
                      final mouvement = provider.mouvements[index];
                      return MouvementCaisseCard(
                        mouvement: mouvement,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MouvementCaisseDetailScreen(
                                mouvementId: mouvement.id,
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
              builder: (_) => const MouvementCaisseFormScreen(),
            ),
          );
          if (result == true) {
            _loadMouvements();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouveau Mouvement'),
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

  Future<void> _showDateRangePicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateDebut != null && _dateFin != null
          ? DateTimeRange(start: _dateDebut!, end: _dateFin!)
          : null,
    );

    if (picked != null) {
      setState(() {
        _dateDebut = picked.start;
        _dateFin = picked.end;
      });
      _loadMouvements();
    }
  }
}