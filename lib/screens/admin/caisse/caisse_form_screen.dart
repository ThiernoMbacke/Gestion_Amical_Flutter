import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/caisse_provider.dart';
import '../../../models/caisse.dart';
import '../../../core/constants/app_colors.dart';

class CaisseFormScreen extends StatefulWidget {
  final Caisse? caisse;

  const CaisseFormScreen({
    Key? key,
    this.caisse,
  }) : super(key: key);

  @override
  State<CaisseFormScreen> createState() => _CaisseFormScreenState();
}

class _CaisseFormScreenState extends State<CaisseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _soldeController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _devise = 'XAF';
  String _statut = 'active';

  bool get isEditing => widget.caisse != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _soldeController.text = widget.caisse!.soldeActuel.toString();
      _descriptionController.text = widget.caisse!.description ?? '';
      _devise = widget.caisse!.devise;
      _statut = widget.caisse!.statut;
    }
  }

  @override
  void dispose() {
    _soldeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      'solde_actuel': double.parse(_soldeController.text),
      'devise': _devise,
      'description': _descriptionController.text.trim(),
      'statut': _statut,
    };

    final provider = Provider.of<CaisseProvider>(context, listen: false);
    final success = isEditing
        ? await provider.updateCaisse(widget.caisse!.id, data)
        : await provider.createCaisse(data);

    if (success && mounted) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Caisse modifiée avec succès'
                : 'Caisse créée avec succès',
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
        title: Text(isEditing ? 'Modifier la Caisse' : 'Nouvelle Caisse'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _soldeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Solde actuel *',
                prefixIcon: Icon(Icons.attach_money),
                suffixText: 'FCFA',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Veuillez entrer le solde';
                }
                if (double.tryParse(value) == null) {
                  return 'Montant invalide';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _devise,
              decoration: const InputDecoration(
                labelText: 'Devise *',
                prefixIcon: Icon(Icons.currency_exchange),
              ),
              items: const [
                DropdownMenuItem(value: 'XAF', child: Text('XAF (FCFA)')),
                DropdownMenuItem(value: 'EUR', child: Text('EUR (Euro)')),
                DropdownMenuItem(value: 'USD', child: Text('USD (Dollar)')),
              ],
              onChanged: (value) {
                setState(() {
                  _devise = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _statut,
              decoration: const InputDecoration(
                labelText: 'Statut *',
                prefixIcon: Icon(Icons.info_outline),
              ),
              items: const [
                DropdownMenuItem(value: 'active', child: Text('Active')),
                DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                DropdownMenuItem(value: 'cloturee', child: Text('Clôturée')),
              ],
              onChanged: (value) {
                setState(() {
                  _statut = value!;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(Icons.description),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),
            Consumer<CaisseProvider>(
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
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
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