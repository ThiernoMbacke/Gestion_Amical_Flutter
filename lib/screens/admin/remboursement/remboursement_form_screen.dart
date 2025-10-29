import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/remboursement_provider.dart';
import '../../../models/remboursement.dart';
import '../../../core/constants/app_colors.dart';

class RemboursementFormScreen extends StatefulWidget {
  final Remboursement? remboursement;

  const RemboursementFormScreen({
    Key? key,
    this.remboursement,
  }) : super(key: key);

  @override
  State<RemboursementFormScreen> createState() =>
      _RemboursementFormScreenState();
}

class _RemboursementFormScreenState extends State<RemboursementFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montantController = TextEditingController();
  final _montantCapitalController = TextEditingController();
  final _montantInteretsController = TextEditingController();
  final _montantFraisController = TextEditingController();
  final _referenceController = TextEditingController();
  final _numeroChequeController = TextEditingController();
  final _banqueController = TextEditingController();
  final _observationsController = TextEditingController();

  String _modePaiement = 'espece';
  String _statut = 'effectue';
  DateTime _date = DateTime.now();
  int _remboursableId = 1; // TODO: Sélectionner depuis une liste
  String _remboursableType = 'App\\Models\\Pret';

  bool get isEditing => widget.remboursement != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _montantController.text = widget.remboursement!.montant.toString();
      _montantCapitalController.text =
          widget.remboursement!.montantCapital.toString();
      _montantInteretsController.text =
          widget.remboursement!.montantInterets.toString();
      _montantFraisController.text =
          widget.remboursement!.montantFrais.toString();
      _referenceController.text = widget.remboursement!.reference ?? '';
      _numeroChequeController.text = widget.remboursement!.numeroCheque ?? '';
      _banqueController.text = widget.remboursement!.banque ?? '';
      _observationsController.text = widget.remboursement!.observations ?? '';
      _modePaiement = widget.remboursement!.modePaiement;
      _statut = widget.remboursement!.statut;
      _date = widget.remboursement!.date;
      _remboursableId = widget.remboursement!.remboursableId;
      _remboursableType = widget.remboursement!.remboursableType;
    }
  }

  @override
  void dispose() {
    _montantController.dispose();
    _montantCapitalController.dispose();
    _montantInteretsController.dispose();
    _montantFraisController.dispose();
    _referenceController.dispose();
    _numeroChequeController.dispose();
    _banqueController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'remboursable_id': _remboursableId,
      'remboursable_type': _remboursableType,
      'montant': double.parse(_montantController.text),
      'date': _date.toIso8601String().split('T')[0],
      'mode_paiement': _modePaiement,
      'reference': _referenceController.text.trim(),
      'numero_cheque': _numeroChequeController.text.trim(),
      'banque': _banqueController.text.trim(),
      'statut': _statut,
      'montant_interets': double.parse(_montantInteretsController.text),
      'montant_capital': double.parse(_montantCapitalController.text),
      'montant_frais': _montantFraisController.text.isEmpty
          ? 0
          : double.parse(_montantFraisController.text),
      'observations': _observationsController.text.trim(),
      'enregistre_par': 1, // TODO: Récupérer l'ID de l'utilisateur connecté
    };

    final provider =
        Provider.of<RemboursementProvider>(context, listen: false);
    final success = isEditing
        ? await provider.updateRemboursement(widget.remboursement!.id, data)
        : await provider.createRemboursement(data);

    if (success && mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Remboursement modifié avec succès'
                : 'Remboursement créé avec succès',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Une erreur est survenue'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            isEditing ? 'Modifier le Remboursement' : 'Nouveau Remboursement'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Montants
            const Text(
              'Montants',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _montantController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Montant total *',
                prefixIcon: Icon(Icons.attach_money),
                suffixText: 'FCFA',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer le montant';
                }
                if (double.tryParse(value) == null) {
                  return 'Montant invalide';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _montantCapitalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Montant capital *',
                prefixIcon: Icon(Icons.account_balance),
                suffixText: 'FCFA',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer le montant capital';
                }
                if (double.tryParse(value) == null) {
                  return 'Montant invalide';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _montantInteretsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Montant intérêts *',
                prefixIcon: Icon(Icons.trending_up),
                suffixText: 'FCFA',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer le montant des intérêts';
                }
                if (double.tryParse(value) == null) {
                  return 'Montant invalide';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _montantFraisController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Montant frais',
                prefixIcon: Icon(Icons.receipt),
                suffixText: 'FCFA',
              ),
            ),
            const SizedBox(height: 24),

            // Informations de paiement
            const Text(
              'Informations de paiement',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date'),
              subtitle: Text(
                '${_date.day}/${_date.month}/${_date.year}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.edit),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() {
                    _date = picked;
                  });
                }
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _modePaiement,
              decoration: const InputDecoration(
                labelText: 'Mode de paiement *',
                prefixIcon: Icon(Icons.payment),
              ),
              items: const [
                DropdownMenuItem(value: 'espece', child: Text('Espèce')),
                DropdownMenuItem(
                    value: 'virement_bancaire', child: Text('Virement bancaire')),
                DropdownMenuItem(value: 'cheque', child: Text('Chèque')),
                DropdownMenuItem(
                    value: 'carte_bancaire', child: Text('Carte bancaire')),
                DropdownMenuItem(
                    value: 'mobile_money', child: Text('Mobile Money')),
                DropdownMenuItem(
                    value: 'prelevement_automatique',
                    child: Text('Prélèvement automatique')),
                DropdownMenuItem(
                    value: 'compensation', child: Text('Compensation')),
              ],
              onChanged: (value) {
                setState(() {
                  _modePaiement = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _referenceController,
              decoration: const InputDecoration(
                labelText: 'Référence',
                prefixIcon: Icon(Icons.tag),
              ),
            ),
            const SizedBox(height: 16),
            if (_modePaiement == 'cheque') ...[
              TextFormField(
                controller: _numeroChequeController,
                decoration: const InputDecoration(
                  labelText: 'Numéro de chèque',
                  prefixIcon: Icon(Icons.confirmation_number),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _banqueController,
                decoration: const InputDecoration(
                  labelText: 'Banque',
                  prefixIcon: Icon(Icons.account_balance),
                ),
              ),
              const SizedBox(height: 16),
            ],
            DropdownButtonFormField<String>(
              value: _statut,
              decoration: const InputDecoration(
                labelText: 'Statut *',
                prefixIcon: Icon(Icons.info_outline),
              ),
              items: const [
                DropdownMenuItem(value: 'effectue', child: Text('Effectué')),
                DropdownMenuItem(value: 'attente', child: Text('En attente')),
                DropdownMenuItem(value: 'annule', child: Text('Annulé')),
                DropdownMenuItem(value: 'rejete', child: Text('Rejeté')),
                DropdownMenuItem(value: 'encaisse', child: Text('Encaissé')),
              ],
              onChanged: (value) {
                setState(() {
                  _statut = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _observationsController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Observations',
                prefixIcon: Icon(Icons.notes),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),
            Consumer<RemboursementProvider>(
              builder: (context, provider, child) {
                return ElevatedButton(
                  onPressed: provider.isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: provider.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          isEditing ? 'Modifier' : 'Créer',
                          style: const TextStyle(fontSize: 16),
                        ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}