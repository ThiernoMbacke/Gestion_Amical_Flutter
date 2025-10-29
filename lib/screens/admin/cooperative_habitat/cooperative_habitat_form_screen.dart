import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/cooperative_habitat_provider.dart';
import '../../../models/cooperative_habitat.dart';
import '../../../core/constants/app_colors.dart';

class CooperativeHabitatFormScreen extends StatefulWidget {
  final CooperativeHabitat? adhesion;

  const CooperativeHabitatFormScreen({
    Key? key,
    this.adhesion,
  }) : super(key: key);

  @override
  State<CooperativeHabitatFormScreen> createState() =>
      _CooperativeHabitatFormScreenState();
}

class _CooperativeHabitatFormScreenState
    extends State<CooperativeHabitatFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fraisAdhesionController = TextEditingController();
  final _numeroAdhesionController = TextEditingController();
  final _observationsController = TextEditingController();

  String _statut = 'actif';
  DateTime _dateAdhesion = DateTime.now();
  int? _selectedPersonneId;

  bool get isEditing => widget.adhesion != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _fraisAdhesionController.text =
          widget.adhesion!.fraisAdhesion.toString();
      _numeroAdhesionController.text = widget.adhesion!.numeroAdhesion ?? '';
      _observationsController.text = widget.adhesion!.observations ?? '';
      _statut = widget.adhesion!.statut;
      _dateAdhesion = widget.adhesion!.dateAdhesion;
      _selectedPersonneId = widget.adhesion!.personneId;
    }
  }

  @override
  void dispose() {
    _fraisAdhesionController.dispose();
    _numeroAdhesionController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedPersonneId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une personne'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final data = {
      'personne_id': _selectedPersonneId,
      'frais_adhesion': double.parse(_fraisAdhesionController.text),
      'date_adhesion': _dateAdhesion.toIso8601String().split('T')[0],
      'statut': _statut,
      'numero_adhesion': _numeroAdhesionController.text.trim(),
      'observations': _observationsController.text.trim(),
    };

    final provider =
        Provider.of<CooperativeHabitatProvider>(context, listen: false);
    
    try {
      final success = isEditing
          ? await provider.updateAdhesion(widget.adhesion!.id, data)
          : await provider.createAdhesion(data);

      if (success && mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Adhésion modifiée avec succès'
                  : 'Adhésion créée avec succès',
            ),
            backgroundColor: AppColors.success,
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
  }

  void _selectPersonne() {
    // TODO: Implémenter la sélection de personne
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sélectionner une personne'),
        content: const Text('Fonctionnalité à implémenter'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            Text(isEditing ? 'Modifier l\'Adhésion' : 'Nouvelle Adhésion'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Sélecteur de personne
            Card(
              color: _selectedPersonneId == null 
                  ? AppColors.warning.withOpacity(0.1)
                  : AppColors.success.withOpacity(0.1),
              child: ListTile(
                leading: Icon(
                  _selectedPersonneId == null ? Icons.warning : Icons.person,
                  color: _selectedPersonneId == null ? AppColors.warning : AppColors.success,
                ),
                title: Text(
                  _selectedPersonneId == null 
                      ? 'Sélectionner une personne *'
                      : 'Personne sélectionnée',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _selectedPersonneId == null ? AppColors.warning : AppColors.success,
                  ),
                ),
                subtitle: _selectedPersonneId == null 
                    ? const Text('Cliquez pour choisir une personne')
                    : Text('ID: $_selectedPersonneId'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: _selectPersonne,
              ),
            ),
            const SizedBox(height: 24),

            TextFormField(
              controller: _numeroAdhesionController,
              decoration: const InputDecoration(
                labelText: 'Numéro d\'adhésion',
                prefixIcon: Icon(Icons.confirmation_number),
                helperText: 'Laissez vide pour génération automatique',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _fraisAdhesionController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Frais d\'adhésion *',
                prefixIcon: Icon(Icons.attach_money),
                suffixText: 'FCFA',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer les frais d\'adhésion';
                }
                if (double.tryParse(value) == null) {
                  return 'Montant invalide';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Date d'adhésion
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _dateAdhesion,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() {
                    _dateAdhesion = picked;
                  });
                }
              },
              child: AbsorbPointer(
                child: TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Date d\'adhésion *',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                  controller: TextEditingController(
                    text: '${_dateAdhesion.day}/${_dateAdhesion.month}/${_dateAdhesion.year}',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _statut,
              decoration: const InputDecoration(
                labelText: 'Statut *',
                prefixIcon: Icon(Icons.info_outline),
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'actif', child: Text('Actif')),
                DropdownMenuItem(value: 'inactif', child: Text('Inactif')),
                DropdownMenuItem(value: 'suspendu', child: Text('Suspendu')),
                DropdownMenuItem(value: 'resilie', child: Text('Résilié')),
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
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 32),

            Consumer<CooperativeHabitatProvider>(
              builder: (context, provider, child) {
                return ElevatedButton(
                  onPressed: provider.isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.primary,
                  ),
                  child: provider.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          isEditing ? 'MODIFIER' : 'CRÉER',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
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