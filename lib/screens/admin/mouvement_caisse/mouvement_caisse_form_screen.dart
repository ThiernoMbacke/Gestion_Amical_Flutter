import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/mouvement_caisse_provider.dart';
import '../../../models/mouvement_caisse.dart';
import '../../../core/constants/app_colors.dart';

class MouvementCaisseFormScreen extends StatefulWidget {
  final MouvementCaisse? mouvement;

  const MouvementCaisseFormScreen({
    Key? key,
    this.mouvement,
  }) : super(key: key);

  @override
  State<MouvementCaisseFormScreen> createState() =>
      _MouvementCaisseFormScreenState();
}

class _MouvementCaisseFormScreenState extends State<MouvementCaisseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montantController = TextEditingController();
  final _motifController = TextEditingController();
  final _beneficiaireController = TextEditingController();
  final _referenceController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _type = 'entree';
  String _modePaiement = 'espece';
  DateTime _date = DateTime.now();
  int _caisseId = 1; // TODO: Récupérer depuis une liste de caisses

  bool get isEditing => widget.mouvement != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _montantController.text = widget.mouvement!.montant.toString();
      _motifController.text = widget.mouvement!.motif;
      _beneficiaireController.text = widget.mouvement!.beneficiaire ?? '';
      _referenceController.text = widget.mouvement!.reference ?? '';
      _descriptionController.text = widget.mouvement!.description ?? '';
      _type = widget.mouvement!.type;
      _modePaiement = widget.mouvement!.modePaiement;
      _date = widget.mouvement!.date;
      _caisseId = widget.mouvement!.caisseId;
    }
  }

  @override
  void dispose() {
    _montantController.dispose();
    _motifController.dispose();
    _beneficiaireController.dispose();
    _referenceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'caisse_id': _caisseId,
      'type': _type,
      'motif': _motifController.text.trim(),
      'montant': double.parse(_montantController.text),
      'date': _date.toIso8601String().split('T')[0],
      'beneficiaire': _beneficiaireController.text.trim(),
      'reference': _referenceController.text.trim(),
      'mode_paiement': _modePaiement,
      'description': _descriptionController.text.trim(),
      'enregistre_par': 1, // TODO: Récupérer l'ID de l'utilisateur connecté
    };

    final provider =
        Provider.of<MouvementCaisseProvider>(context, listen: false);
    final success = isEditing
        ? await provider.updateMouvement(widget.mouvement!.id, data)
        : await provider.createMouvement(data);

    if (success && mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Mouvement modifié avec succès'
                : 'Mouvement créé avec succès',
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
            isEditing ? 'Modifier le Mouvement' : 'Nouveau Mouvement'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(
                labelText: 'Type *',
                prefixIcon: Icon(Icons.swap_vert),
              ),
              items: const [
                DropdownMenuItem(value: 'entree', child: Text('Entrée')),
                DropdownMenuItem(value: 'sortie', child: Text('Sortie')),
              ],
              onChanged: (value) {
                setState(() {
                  _type = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _motifController,
              decoration: const InputDecoration(
                labelText: 'Motif *',
                prefixIcon: Icon(Icons.description),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer le motif';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _montantController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Montant *',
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
                DropdownMenuItem(value: 'virement', child: Text('Virement')),
                DropdownMenuItem(value: 'cheque', child: Text('Chèque')),
                DropdownMenuItem(
                    value: 'prelevement', child: Text('Prélèvement')),
                DropdownMenuItem(
                    value: 'mobile_money', child: Text('Mobile Money')),
              ],
              onChanged: (value) {
                setState(() {
                  _modePaiement = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _beneficiaireController,
              decoration: const InputDecoration(
                labelText: 'Bénéficiaire',
                prefixIcon: Icon(Icons.person),
              ),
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
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(Icons.notes),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),
            Consumer<MouvementCaisseProvider>(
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