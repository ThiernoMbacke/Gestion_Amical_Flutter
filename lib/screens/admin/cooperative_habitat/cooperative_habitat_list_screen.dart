import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/cooperative_habitat_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../widgets/cooperative_habitat_card.dart';
import 'cooperative_habitat_detail_screen.dart';
import 'cooperative_habitat_form_screen.dart';

class CooperativeHabitatListScreen extends StatefulWidget {
  const CooperativeHabitatListScreen({Key? key}) : super(key: key);

  @override
  State<CooperativeHabitatListScreen> createState() =>
      _CooperativeHabitatListScreenState();
}

class _CooperativeHabitatListScreenState
    extends State<CooperativeHabitatListScreen> {
  String? _selectedStatut;
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAdhesions();
    });
    
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _loadAdhesions();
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

  Future<void> _loadAdhesions() async {
    try {
      await Provider.of<CooperativeHabitatProvider>(context, listen: false)
          .loadAdhesions(
        statut: _selectedStatut,
        // SUPPRIMEZ cette ligne si votre provider ne supporte pas le paramètre search
        // search: _searchController.text.isEmpty ? null : _searchController.text,
      );
    } catch (e) {
      print('Erreur chargement adhésions: $e');
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedStatut = null;
      _searchController.clear();
    });
    _loadAdhesions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coopérative Habitat'),
        actions: [
          if (_selectedStatut != null || _searchController.text.isNotEmpty)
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
                _selectedStatut = value == 'all' ? null : value;
              });
              _loadAdhesions();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Row(
                  children: [
                    Icon(Icons.all_inclusive, size: 20),
                    SizedBox(width: 8),
                    Text('Tous les statuts'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'actif',
                child: Row(
                  children: [
                    Icon(Icons.check_circle, size: 20, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Actifs'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'inactif',
                child: Row(
                  children: [
                    Icon(Icons.pause_circle, size: 20, color: Colors.orange),
                    SizedBox(width: 8),
                    Text('Inactifs'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'resilie',
                child: Row(
                  children: [
                    Icon(Icons.cancel, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Résiliés'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<CooperativeHabitatProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.adhesions.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Chargement des adhésions...',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          }

          if (provider.errorMessage != null && provider.adhesions.isEmpty) {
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
                    onPressed: _loadAdhesions,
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

          final filteredAdhesions = provider.adhesions;
          final actifsCount = filteredAdhesions.where((a) => a.statut == 'actif').length;
          final resiliesCount = filteredAdhesions.where((a) => a.statut == 'resilie').length;

          return RefreshIndicator(
            onRefresh: _loadAdhesions,
            color: AppColors.primary,
            child: Column(
              children: [
                // Search bar (TEMPORAIREMENT DÉSACTIVÉE)
                /*
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    decoration: InputDecoration(
                      hintText: 'Rechercher une adhésion...',
                      prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                              onPressed: () {
                                _searchController.clear();
                                _loadAdhesions();
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: AppColors.primary),
                      ),
                    ),
                    onSubmitted: (_) {
                      _searchFocusNode.unfocus();
                      _loadAdhesions();
                    },
                  ),
                ),
                */

                // Indicateurs de filtres actifs
                if (_selectedStatut != null) // || _searchController.text.isNotEmpty)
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
                                    _loadAdhesions();
                                  },
                                  backgroundColor: AppColors.primary.withOpacity(0.1),
                                ),
                              /*
                              if (_searchController.text.isNotEmpty)
                                Chip(
                                  label: Text('Recherche: "${_searchController.text}"'),
                                  onDeleted: () {
                                    _searchController.clear();
                                    _loadAdhesions();
                                  },
                                  backgroundColor: AppColors.success.withOpacity(0.1),
                                ),
                              */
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
                        'Total: ${filteredAdhesions.length}',
                        AppColors.primary,
                        Icons.list,
                      ),
                      _buildStatChip(
                        'Actifs: $actifsCount',
                        AppColors.success,
                        Icons.check_circle,
                      ),
                      _buildStatChip(
                        'Résiliés: $resiliesCount',
                        AppColors.error,
                        Icons.cancel,
                      ),
                    ],
                  ),
                ),

                // Liste
                Expanded(
                  child: filteredAdhesions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.home_work,
                                size: 80,
                                color: AppColors.textLight,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Aucune adhésion trouvée',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _selectedStatut != null // || _searchController.text.isNotEmpty
                                    ? 'Essayez de modifier vos critères de recherche'
                                    : 'Ajoutez votre première adhésion',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (_selectedStatut != null) // || _searchController.text.isNotEmpty)
                                ElevatedButton(
                                  onPressed: _clearFilters,
                                  child: const Text('Effacer les filtres'),
                                ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: filteredAdhesions.length,
                          itemBuilder: (context, index) {
                            final adhesion = filteredAdhesions[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: CooperativeHabitatCard(
                                adhesion: adhesion,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CooperativeHabitatDetailScreen(
                                        adhesionId: adhesion.id,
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
              builder: (_) => const CooperativeHabitatFormScreen(),
            ),
          );
          if (result == true && mounted) {
            await _loadAdhesions();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Adhésion ajoutée avec succès'),
                backgroundColor: AppColors.success,
              ),
            );
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle Adhésion'),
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
      case 'resilie':
        return 'Résilié';
      default:
        return statut;
    }
  }
}