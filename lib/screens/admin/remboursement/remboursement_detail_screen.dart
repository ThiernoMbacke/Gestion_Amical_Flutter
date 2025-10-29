import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/remboursement_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../widgets/status_badge.dart';
import 'remboursement_form_screen.dart';

class RemboursementDetailScreen extends StatefulWidget {
  final int remboursementId;

  const RemboursementDetailScreen({
    Key? key,
    required this.remboursementId,
  }) : super(key: key);

  @override
  State<RemboursementDetailScreen> createState() =>
      _RemboursementDetailScreenState();
}

class _RemboursementDetailScreenState extends State<RemboursementDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RemboursementProvider>(context, listen: false)
          .loadRemboursement(widget.remboursementId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du Remboursement'),
        actions: [
          Consumer<RemboursementProvider>(
            builder: (context, provider, child) {
              if (provider.selectedRemboursement == null) return const SizedBox();

              return PopupMenuButton(
                itemBuilder: (context) => [
                  if (!provider.selectedRemboursement!.isValide)
                    const PopupMenuItem(
                      value: 'validate',
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, size: 20, color: AppColors.success),
                          SizedBox(width: 8),
                          Text('Valider'),
                        ],
                      ),
                    ),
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
                        Text('Supprimer', style: TextStyle(color: AppColors.error)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) async {
                  if (value == 'validate') {
                    _showValidateDialog();
                  } else if (value == 'edit') {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RemboursementFormScreen(
                          remboursement: provider.selectedRemboursement,
                        ),
                      ),
                    );
                    if (result == true) {
                      provider.loadRemboursement(widget.remboursementId);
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
      body: Consumer<RemboursementProvider>(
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

          final remboursement = provider.selectedRemboursement;
          if (remboursement == null) {
            return const Center(child: Text('Remboursement non trouvé'));
          }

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
                            const Text(
                              'Montant total',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            StatusBadge(
                              status: remboursement.statut,
                              label: remboursement.statutLibelle,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          CurrencyFormatter.format(remboursement.montant),
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildMontantDetail(
                              'Capital',
                              remboursement.montantCapital,
                              AppColors.info,
                            ),
                            _buildMontantDetail(
                              'Intérêts',
                              remboursement.montantInterets,
                              AppColors.warning,
                            ),
                            if (remboursement.montantFrais > 0)
                              _buildMontantDetail(
                                'Frais',
                                remboursement.montantFrais,
                                AppColors.error,
                              ),
                          ],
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
                        _buildInfoRow('ID', '#${remboursement.id}'),
                        _buildInfoRow(
                          'Date',
                          DateFormatter.formatDate(remboursement.date),
                        ),
                        _buildInfoRow(
                          'Mode de paiement',
                          remboursement.modePaiementLibelle,
                        ),
                        if (remboursement.reference != null)
                          _buildInfoRow('Référence', remboursement.reference!),
                        if (remboursement.numeroCheque != null)
                          _buildInfoRow('N° Chèque', remboursement.numeroCheque!),
                        if (remboursement.banque != null)
                          _buildInfoRow('Banque', remboursement.banque!),
                        if (remboursement.dateValeur != null)
                          _buildInfoRow(
                            'Date de valeur',
                            DateFormatter.formatDate(remboursement.dateValeur!),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Période
                if (remboursement.periodeDebut != null ||
                    remboursement.periodeFin != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Période',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (remboursement.periodeDebut != null)
                            _buildInfoRow(
                              'Début',
                              DateFormatter.formatDate(
                                  remboursement.periodeDebut!),
                            ),
                          if (remboursement.periodeFin != null)
                            _buildInfoRow(
                              'Fin',
                              DateFormatter.formatDate(remboursement.periodeFin!),
                            ),
                        ],
                      ),
                    ),
                  ),

                // Validation
                if (remboursement.isValide)
                  Card(
                    color: AppColors.success.withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppColors.success,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Remboursement validé',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                          if (remboursement.dateValidation != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Le ${DateFormatter.formatDate(remboursement.dateValidation!)}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                // Observations
                if (remboursement.observations != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Observations',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            remboursement.observations!,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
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

  Widget _buildMontantDetail(String label, double montant, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          CurrencyFormatter.format(montant),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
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

  void _showValidateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Valider le remboursement'),
        content: const Text(
          'Êtes-vous sûr de vouloir valider ce remboursement ?',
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
                  Provider.of<RemboursementProvider>(context, listen: false);
              final success =
                  await provider.validerRemboursement(widget.remboursementId);

              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Remboursement validé avec succès'),
                    backgroundColor: AppColors.success,
                  ),
                );
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(provider.errorMessage ??
                        'Erreur lors de la validation'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le remboursement'),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer ce remboursement ? Cette action est irréversible.',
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
                  Provider.of<RemboursementProvider>(context, listen: false);
              final success =
                  await provider.deleteRemboursement(widget.remboursementId);

              if (success && mounted) {
                Navigator.pop(context, true);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Remboursement supprimé avec succès'),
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