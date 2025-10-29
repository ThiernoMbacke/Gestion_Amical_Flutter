import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/travailleur_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../widgets/status_badge.dart';
import 'travailleur_form_screen.dart';

class TravailleurDetailScreen extends StatefulWidget {
  final int travailleurId;

  const TravailleurDetailScreen({
    Key? key,
    required this.travailleurId,
  }) : super(key: key);

  @override
  State<TravailleurDetailScreen> createState() =>
      _TravailleurDetailScreenState();
}

class _TravailleurDetailScreenState extends State<TravailleurDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TravailleurProvider>(context, listen: false)
          .loadTravailleur(widget.travailleurId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du Travailleur'),
        actions: [
          Consumer<TravailleurProvider>(
            builder: (context, provider, child) {
              if (provider.selectedTravailleur == null) return const SizedBox();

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
                        builder: (_) => TravailleurFormScreen(
                          travailleur: provider.selectedTravailleur,
                          isEditing: true,
                        ),
                      ),
                    );
                    if (result == true) {
                      provider.loadTravailleur(widget.travailleurId);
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
      body: Consumer<TravailleurProvider>(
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
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      provider.loadTravailleur(widget.travailleurId);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                    ),
                    child: const Text('Réessayer', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            );
          }

          final travailleur = provider.selectedTravailleur;
          if (travailleur == null) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off, size: 64, color: AppColors.textSecondary),
                  SizedBox(height: 16),
                  Text(
                    'Travailleur non trouvé',
                    style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          child: Text(
                            travailleur.personne != null
                                ? '${_getInitials(travailleur.personne!.prenom, travailleur.personne!.nom)}'
                                : 'T',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          travailleur.nomComplet,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Matricule: ${travailleur.matricule}',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        StatusBadge(
                          status: travailleur.statut,
                          label: travailleur.statutLibelle,
                        ),
                        if (travailleur.membreAmicale) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.success.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.group,
                                  size: 16,
                                  color: AppColors.success,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Membre de l\'amicale',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.success,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Informations personnelles
                if (travailleur.personne != null)
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Informations personnelles',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow('Nom complet', travailleur.personne!.nomComplet),
                          _buildInfoRow('Email', travailleur.personne!.email),
                          if (travailleur.personne!.telephone != null && travailleur.personne!.telephone!.isNotEmpty)
                            _buildInfoRow('Téléphone', travailleur.personne!.telephone!),
                          if (travailleur.personne!.dateNaissance != null)
                            _buildInfoRow(
                              'Date de naissance',
                              _formatDate(travailleur.personne!.dateNaissance!),
                            ),
                          if (travailleur.personne!.lieuNaissance != null && travailleur.personne!.lieuNaissance!.isNotEmpty)
                            _buildInfoRow('Lieu de naissance', travailleur.personne!.lieuNaissance!),
                          if (travailleur.personne!.nationalite != null && travailleur.personne!.nationalite!.isNotEmpty)
                            _buildInfoRow('Nationalité', travailleur.personne!.nationalite!),
                          if (travailleur.personne!.adresse != null && travailleur.personne!.adresse!.isNotEmpty)
                            _buildInfoRow('Adresse', travailleur.personne!.adresse!),
                          if (travailleur.personne!.cin != null && travailleur.personne!.cin!.isNotEmpty)
                            _buildInfoRow('CIN', travailleur.personne!.cin!),
                          if (travailleur.personne!.sexe != null && travailleur.personne!.sexe!.isNotEmpty)
                            _buildInfoRow('Sexe', travailleur.personne!.sexe!),
                          if (travailleur.personne!.situationFamiliale != null && travailleur.personne!.situationFamiliale!.isNotEmpty)
                            _buildInfoRow('Situation familiale', travailleur.personne!.situationFamiliale!),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Informations professionnelles
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informations professionnelles',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow('Matricule', travailleur.matricule),
                        if (travailleur.departement != null && travailleur.departement!.isNotEmpty)
                          _buildInfoRow('Département', travailleur.departement!),
                        if (travailleur.poste != null && travailleur.poste!.isNotEmpty)
                          _buildInfoRow('Poste', travailleur.poste!),
                        if (travailleur.contrat != null && travailleur.contrat!.isNotEmpty)
                          _buildInfoRow('Type de contrat', travailleur.contratLibelle),
                        if (travailleur.dateEmbauche != null)
                          _buildInfoRow(
                            'Date d\'embauche',
                            _formatDate(travailleur.dateEmbauche!),
                          ),
                        if (travailleur.dateFin != null)
                          _buildInfoRow(
                            'Date de fin',
                            _formatDate(travailleur.dateFin!),
                          ),
                        if (travailleur.horaireTravail != null && travailleur.horaireTravail!.isNotEmpty)
                          _buildInfoRow('Horaire', travailleur.horaireTravailLibelle),
                        _buildInfoRow('Statut', travailleur.statutLibelle),
                        _buildInfoRow('Membre amicale', travailleur.membreAmicale ? 'Oui' : 'Non'),
                      ],
                    ),
                  ),
                ),

                // Observations
                if (travailleur.observations != null && travailleur.observations!.isNotEmpty)
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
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
                            travailleur.observations!,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Compte utilisateur
                if (travailleur.user != null)
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Compte utilisateur',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow('Nom d\'utilisateur', travailleur.user!.name),
                          _buildInfoRow('Email', travailleur.user!.email),
                          _buildInfoRow('Rôle', _formatRole(travailleur.user!.role)),
                        ],
                      ),
                    ),
                  ),

                // Informations bancaires
                if (travailleur.personne != null && 
                    _hasBankingInfo(travailleur.personne!))
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Informations bancaires',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (travailleur.personne!.banque != null && travailleur.personne!.banque!.isNotEmpty)
                            _buildInfoRow('Banque', travailleur.personne!.banque!),
                          if (travailleur.personne!.numeroCompte != null && travailleur.personne!.numeroCompte!.isNotEmpty)
                            _buildInfoRow('Numéro de compte', travailleur.personne!.numeroCompte!),
                          if (travailleur.personne!.iban != null && travailleur.personne!.iban!.isNotEmpty)
                            _buildInfoRow('IBAN', travailleur.personne!.iban!),
                          if (travailleur.personne!.codeBic != null && travailleur.personne!.codeBic!.isNotEmpty)
                            _buildInfoRow('Code BIC', travailleur.personne!.codeBic!),
                        ],
                      ),
                    ),
                  ),

                // Contact d'urgence
                if (travailleur.personne != null && 
                    _hasEmergencyContact(travailleur.personne!))
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Contact d\'urgence',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (travailleur.personne!.contactUrgenceNom != null && travailleur.personne!.contactUrgenceNom!.isNotEmpty)
                            _buildInfoRow('Nom', travailleur.personne!.contactUrgenceNom!),
                          if (travailleur.personne!.contactUrgenceTelephone != null && travailleur.personne!.contactUrgenceTelephone!.isNotEmpty)
                            _buildInfoRow('Téléphone', travailleur.personne!.contactUrgenceTelephone!),
                          if (travailleur.personne!.contactUrgenceLien != null && travailleur.personne!.contactUrgenceLien!.isNotEmpty)
                            _buildInfoRow('Lien', travailleur.personne!.contactUrgenceLien!),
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

  String _getInitials(String prenom, String nom) {
    return '${prenom.isNotEmpty ? prenom[0] : ''}${nom.isNotEmpty ? nom[0] : ''}'.toUpperCase();
  }

  String _formatDate(DateTime date) {
    try {
      // Utilise DateFormatter s'il existe, sinon format basique
      return DateFormatter.formatDate(date);
    } catch (e) {
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }
  }

  String _formatRole(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Administrateur';
      case 'travailleur':
        return 'Travailleur';
      default:
        return role;
    }
  }

  bool _hasBankingInfo(dynamic personne) {
    return (personne.banque != null && personne.banque!.isNotEmpty) ||
           (personne.numeroCompte != null && personne.numeroCompte!.isNotEmpty) ||
           (personne.iban != null && personne.iban!.isNotEmpty) ||
           (personne.codeBic != null && personne.codeBic!.isNotEmpty);
  }

  bool _hasEmergencyContact(dynamic personne) {
    return (personne.contactUrgenceNom != null && personne.contactUrgenceNom!.isNotEmpty) ||
           (personne.contactUrgenceTelephone != null && personne.contactUrgenceTelephone!.isNotEmpty) ||
           (personne.contactUrgenceLien != null && personne.contactUrgenceLien!.isNotEmpty);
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
                fontWeight: FontWeight.w500,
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
        title: const Text('Supprimer le travailleur'),
        content: const Text(
          'Êtes-vous sûr de vouloir supprimer ce travailleur ? Cette action supprimera également les données associées (personne et compte utilisateur). Cette action est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final provider = Provider.of<TravailleurProvider>(context, listen: false);
              
              try {
                final success = await provider.deleteTravailleur(widget.travailleurId);

                if (success && mounted) {
                  Navigator.pop(context, true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Travailleur supprimé avec succès'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                } else if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(provider.errorMessage ?? 'Erreur lors de la suppression'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Erreur: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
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