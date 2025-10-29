import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/mouvement_caisse_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../widgets/status_badge.dart';
import 'mouvement_caisse_form_screen.dart';

class MouvementCaisseDetailScreen extends StatefulWidget {
  final int mouvementId;

  const MouvementCaisseDetailScreen({
    Key? key,
    required this.mouvementId,
  }) : super(key: key);

  @override
  State<MouvementCaisseDetailScreen> createState() =>
      _MouvementCaisseDetailScreenState();
}

class _MouvementCaisseDetailScreenState
    extends State<MouvementCaisseDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MouvementCaisseProvider>(context, listen: false)
          .loadMouvement(widget.mouvementId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du Mouvement'),
        actions: [
          Consumer<MouvementCaisseProvider>(
            builder: (context, provider, child) {
              if (provider.selectedMouvement == null) return const SizedBox();

              return PopupMenuButton(
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 20),
                        SizedBox(width: 8),
                        Text('Modifier'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 20, color: AppColors.error),
                        SizedBox(width: 8),
                        Text('Supprimer',
                            style: TextStyle(color: AppColors.error)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) async {
                  if (value == 'edit') {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MouvementCaisseFormScreen(
                          mouvement: provider.selectedMouvement,
                        ),
                      ),
                    );
                    if (result == true) {
                      provider.loadMouvement(widget.mouvementId);
                    }
                  } else if (value == 'delete') {
                    _showDeleteDialog();
                  }
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<MouvementCaisseProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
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
                ],
              ),
            );
          }

          final mouvement = provider.selectedMouvement;
          if (mouvement == null) {
            return const Center(child: Text('Mouvement non trouvé'));
          }

          final isEntree = mouvement.isEntree;
          final color = isEntree ? AppColors.success : AppColors.error;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Montant Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              mouvement.typeLibelle,
                              style: TextStyle(
                                fontSize: 16,
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    isEntree
                                        ? Icons.arrow_downward
                                        : Icons.arrow_upward,
                                    color: color,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    mouvement.typeLibelle,
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${isEntree ? '+' : '-'} ${CurrencyFormatter.format(mouvement.montant)}',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Informations générales
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informations générales',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow('ID', '#${mouvement.id}'),
                        _buildInfoRow('Motif', mouvement.motif),
                        _buildInfoRow(
                          'Date',
                          DateFormatter.formatDate(mouvement.date),
                        ),
                        _buildInfoRow(
                          'Mode de paiement',
                          mouvement.modePaiementLibelle,
                        ),
                        if (mouvement.beneficiaire != null)
                          _buildInfoRow('Bénéficiaire', mouvement.beneficiaire!),
                        if (mouvement.reference != null)
                          _buildInfoRow('Référence', mouvement.reference!),
                        if (mouvement.description != null)
                          _buildInfoRow('Description', mouvement.description!),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le mouvement'),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer ce mouvement ? Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final provider =
                  Provider.of<MouvementCaisseProvider>(context, listen: false);
              final success = await provider.deleteMouvement(widget.mouvementId);

              if (success && mounted) {
                Navigator.pop(context, true);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Mouvement supprimé avec succès'),
                    backgroundColor: AppColors.success,
                  ),
                );
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(provider.errorMessage ??
                        'Erreur lors de la suppression'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            child: const Text(
              'Supprimer',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}