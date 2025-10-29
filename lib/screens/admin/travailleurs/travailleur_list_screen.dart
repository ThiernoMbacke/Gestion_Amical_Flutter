import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/travailleur_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/travailleur_card.dart';
import 'travailleur_detail_screen.dart';
import 'travailleur_form_screen.dart';

class TravailleurListScreen extends StatefulWidget {
  const TravailleurListScreen({Key? key}) : super(key: key);

  @override
  State<TravailleurListScreen> createState() => _TravailleurListScreenState();
}

class _TravailleurListScreenState extends State<TravailleurListScreen> {
  String? _selectedStatut;
  String? _selectedDepartement;
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTravailleurs();
    });
    
    // Écouter les changements de texte pour la recherche en temps réel
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    // Délai pour éviter trop de requêtes
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _loadTravailleurs();
      }
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadTravailleurs() async {
    try {
      await Provider.of<TravailleurProvider>(context, listen: false)
          .loadTravailleurs(
        statut: _selectedStatut,
        departement: _selectedDepartement,
        search: _searchController.text.isEmpty ? null : _searchController.text,
      );
    } catch (e) {
      // L'erreur sera gérée par le Consumer
      print('Erreur chargement travailleurs: $e');
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedStatut = null;
      _selectedDepartement = null;
      _searchController.clear();
    });
    _loadTravailleurs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Travailleurs'),
        actions: [
          // Bouton de filtres
          if (_selectedStatut != null || _selectedDepartement != null || _searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.filter_alt_off),
              onPressed: _clearFilters,
              tooltip: 'Effacer les filtres',
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtrer',
            onSelected: (value) {
              setState(() {
                if (value.startsWith('statut_')) {
                  _selectedStatut = value.replaceFirst('statut_', '') == 'all'
                      ? null
                      : value.replaceFirst('statut_', '');
                } else if (value.startsWith('dept_')) {
                  _selectedDepartement = value.replaceFirst('dept_', '') == 'all'
                      ? null
                      : value.replaceFirst('dept_', '');
                }
              });
              _loadTravailleurs();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'statut_all',
                child: Row(
                  children: [
                    Icon(Icons.people, size: 20),
                    SizedBox(width: 8),
                    Text('Tous les statuts'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'statut_actif',
                child: Row(
                  children: [
                    Icon(Icons.check_circle, size: 20, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Actif'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'statut_inactif',
                child: Row(
                  children: [
                    Icon(Icons.pause_circle, size: 20, color: Colors.orange),
                    SizedBox(width: 8),
                    Text('Inactif'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'statut_suspendu',
                child: Row(
                  children: [
                    Icon(Icons.do_not_disturb, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Suspendu'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'statut_retraite',
                child: Row(
                  children: [
                    Icon(Icons.emoji_people, size: 20, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Retraité'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'dept_all',
                child: Row(
                  children: [
                    Icon(Icons.business, size: 20),
                    SizedBox(width: 8),
                    Text('Tous les départements'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'dept_RH',
                child: Row(
                  children: [
                    Icon(Icons.people_alt, size: 20),
                    SizedBox(width: 8),
                    Text('Ressources Humaines'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'dept_Finance',
                child: Row(
                  children: [
                    Icon(Icons.attach_money, size: 20),
                    SizedBox(width: 8),
                    Text('Finance'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'dept_IT',
                child: Row(
                  children: [
                    Icon(Icons.computer, size: 20),
                    SizedBox(width: 8),
                    Text('Informatique'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'dept_Commercial',
                child: Row(
                  children: [
                    Icon(Icons.shopping_cart, size: 20),
                    SizedBox(width: 8),
                    Text('Commercial'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<TravailleurProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.travailleurs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Chargement des travailleurs...',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          }

          if (provider.errorMessage != null && provider.travailleurs.isEmpty) {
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
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadTravailleurs,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }

          final filteredTravailleurs = provider.travailleurs;
          final actifsCount = filteredTravailleurs.where((t) => t.isActif).length;
          final membresCount = filteredTravailleurs.where((t) => t.membreAmicale).length;

          return RefreshIndicator(
            onRefresh: _loadTravailleurs,
            color: AppColors.primary,
            child: Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    decoration: InputDecoration(
                      hintText: 'Rechercher un travailleur...',
                      prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                              onPressed: () {
                                _searchController.clear();
                                _loadTravailleurs();
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.primary),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onSubmitted: (_) {
                      _searchFocusNode.unfocus();
                      _loadTravailleurs();
                    },
                  ),
                ),

                // Indicateurs de filtres actifs
                if (_selectedStatut != null || _selectedDepartement != null || _searchController.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (_selectedStatut != null)
                                Chip(
                                  label: Text('Statut: ${_getStatutLabel(_selectedStatut!)}'),
                                  onDeleted: () {
                                    setState(() {
                                      _selectedStatut = null;
                                    });
                                    _loadTravailleurs();
                                  },
                                  backgroundColor: AppColors.primary.withOpacity(0.1),
                                ),
                              if (_selectedDepartement != null)
                                Chip(
                                  label: Text('Dépt: $_selectedDepartement'),
                                  onDeleted: () {
                                    setState(() {
                                      _selectedDepartement = null;
                                    });
                                    _loadTravailleurs();
                                  },
                                  backgroundColor: AppColors.info.withOpacity(0.1),
                                ),
                              if (_searchController.text.isNotEmpty)
                                Chip(
                                  label: Text('Recherche: "${_searchController.text}"'),
                                  onDeleted: () {
                                    _searchController.clear();
                                    _loadTravailleurs();
                                  },
                                  backgroundColor: AppColors.success.withOpacity(0.1),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                // Stats
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatChip(
                        'Total: ${filteredTravailleurs.length}',
                        AppColors.primary,
                        Icons.people,
                      ),
                      _buildStatChip(
                        'Actifs: $actifsCount',
                        AppColors.success,
                        Icons.check_circle,
                      ),
                      _buildStatChip(
                        'Membres: $membresCount',
                        AppColors.info,
                        Icons.group,
                      ),
                    ],
                  ),
                ),

                // Liste
                Expanded(
                  child: filteredTravailleurs.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 80,
                                color: AppColors.textLight,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Aucun travailleur trouvé',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _searchController.text.isNotEmpty || _selectedStatut != null || _selectedDepartement != null
                                    ? 'Essayez de modifier vos critères de recherche'
                                    : 'Ajoutez votre premier travailleur',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (_searchController.text.isNotEmpty || _selectedStatut != null || _selectedDepartement != null)
                                ElevatedButton(
                                  onPressed: _clearFilters,
                                  child: const Text('Effacer les filtres'),
                                ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: filteredTravailleurs.length,
                          itemBuilder: (context, index) {
                            final travailleur = filteredTravailleurs[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: TravailleurCard(
                                travailleur: travailleur,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TravailleurDetailScreen(
                                        travailleurId: travailleur.id,
                                      ),
                                    ),
                                  );
                                },
                              ),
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
              builder: (_) => const TravailleurFormScreen(),
            ),
          );
          if (result == true && mounted) {
            await _loadTravailleurs();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Travailleur ajouté avec succès'),
                backgroundColor: AppColors.success,
              ),
            );
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouveau Travailleur'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildStatChip(String label, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _getStatutLabel(String statut) {
    switch (statut) {
      case 'actif':
        return 'Actif';
      case 'inactif':
        return 'Inactif';
      case 'suspendu':
        return 'Suspendu';
      case 'retraite':
        return 'Retraité';
      default:
        return statut;
    }
  }
}