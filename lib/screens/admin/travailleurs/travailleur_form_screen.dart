// lib/screens/admin/travailleurs/travailleur_form_screen.dart
import 'package:flutter/material.dart';
import '../../../models/travailleur.dart';
import '../../../services/travailleur_service.dart';

class TravailleurFormScreen extends StatefulWidget {
  final Travailleur? travailleur;
  final bool isEditing;

  const TravailleurFormScreen({
    Key? key,
    this.travailleur,
    this.isEditing = false,
  }) : super(key: key);

  @override
  _TravailleurFormScreenState createState() => _TravailleurFormScreenState();
}

class _TravailleurFormScreenState extends State<TravailleurFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TravailleurService _travailleurService = TravailleurService();
  
  // Contrôleurs principaux
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _matriculeController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmationController = TextEditingController();

  // Variables pour les sélecteurs
  String? _selectedSexe;
  String? _selectedRoleUser = 'travailleur';
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    if (widget.isEditing && widget.travailleur != null) {
      final t = widget.travailleur!;
      final p = t.personne;
      
      if (p != null) {
        _nomController.text = p.nom;
        _prenomController.text = p.prenom;
        _emailController.text = p.email;
        _telephoneController.text = p.telephone ?? '';
        _selectedSexe = p.sexe;
      }

      _matriculeController.text = t.matricule;

      if (t.user != null) {
        _usernameController.text = t.user!.name;
        _selectedRoleUser = t.user!.role;
      }
    }
  }

  // Widget pour les champs de texte
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool isRequired = false,
    TextInputType? keyboardType,
    bool obscureText = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label + (isRequired ? ' *' : ''),
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      validator: isRequired ? (value) {
        if (value == null || value.isEmpty) {
          return 'Ce champ est obligatoire';
        }
        return null;
      } : null,
    );
  }

  // Widget pour les sections
  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 20),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue[700],
          ),
        ),
        SizedBox(height: 16),
        ...children,
      ],
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!widget.isEditing && _passwordController.text != _passwordConfirmationController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Les mots de passe ne correspondent pas')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final requestData = {
        'personne': {
          'nom': _nomController.text.trim(),
          'prenom': _prenomController.text.trim(),
          'email': _emailController.text.trim(),
          'telephone': _telephoneController.text.trim(),
          'sexe': _selectedSexe,
          'type': 'interne',
          'pays': 'Cameroun',
          'nationalite': 'Camerounaise',
          'statut': 'actif',
        },
        'travailleur': {
          'matricule': _matriculeController.text.trim(),
          'statut': 'actif',
          'membre_amicale': true,
        },
        'user': {
          'name': _usernameController.text.trim(),
          'email': _emailController.text.trim(),
          'role': _selectedRoleUser,
          'password': _passwordController.text,
          'password_confirmation': _passwordConfirmationController.text,
        },
      };

      if (widget.isEditing && widget.travailleur != null) {
        await _travailleurService.update(widget.travailleur!.id, requestData);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Travailleur modifié avec succès')),
        );
      } else {
        await _travailleurService.create(requestData);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Travailleur créé avec succès')),
        );
      }

      Navigator.of(context).pop(true);
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Modifier le travailleur' : 'Ajouter un travailleur'),
        actions: [
          if (widget.isEditing && widget.travailleur != null)
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: _deleteTravailleur,
            ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SECTION INFORMATIONS PERSONNELLES
                    _buildSection(
                      title: 'Informations Personnelles',
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _nomController,
                                label: 'Nom',
                                isRequired: true,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: _buildTextField(
                                controller: _prenomController,
                                label: 'Prénom',
                                isRequired: true,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedSexe,
                          decoration: InputDecoration(
                            labelText: 'Sexe *',
                            border: OutlineInputBorder(),
                          ),
                          items: ['Homme', 'Femme']
                              .map((sexe) => DropdownMenuItem(
                                    value: sexe,
                                    child: Text(sexe),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedSexe = value;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Le sexe est obligatoire';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),

                    // SECTION COORDONNÉES
                    _buildSection(
                      title: 'Coordonnées',
                      children: [
                        _buildTextField(
                          controller: _emailController,
                          label: 'Email',
                          isRequired: true,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _telephoneController,
                          label: 'Téléphone',
                          keyboardType: TextInputType.phone,
                        ),
                      ],
                    ),

                    // SECTION PROFESSIONNELLE
                    _buildSection(
                      title: 'Informations Professionnelles',
                      children: [
                        _buildTextField(
                          controller: _matriculeController,
                          label: 'Matricule',
                          isRequired: true,
                        ),
                      ],
                    ),

                    // SECTION COMPTE UTILISATEUR
                    _buildSection(
                      title: 'Compte Utilisateur',
                      children: [
                        _buildTextField(
                          controller: _usernameController,
                          label: 'Nom d\'utilisateur',
                          isRequired: true,
                        ),
                        SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedRoleUser,
                          decoration: InputDecoration(
                            labelText: 'Rôle *',
                            border: OutlineInputBorder(),
                          ),
                          items: ['travailleur', 'admin']
                              .map((role) => DropdownMenuItem(
                                    value: role,
                                    child: Text(role == 'admin' ? 'Administrateur' : 'Travailleur'),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedRoleUser = value;
                            });
                          },
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _passwordController,
                          label: widget.isEditing ? 'Nouveau mot de passe' : 'Mot de passe',
                          obscureText: true,
                          isRequired: !widget.isEditing,
                        ),
                        SizedBox(height: 16),
                        _buildTextField(
                          controller: _passwordConfirmationController,
                          label: widget.isEditing ? 'Confirmation mot de passe' : 'Confirmation mot de passe',
                          obscureText: true,
                          isRequired: !widget.isEditing,
                        ),
                      ],
                    ),

                    SizedBox(height: 32),

                    // BOUTON SOUMISSION
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitForm,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Theme.of(context).primaryColor,
                        ),
                        child: _isLoading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Text(
                                widget.isEditing ? 'MODIFIER' : 'AJOUTER',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _deleteTravailleur() async {
    final confirmed = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmer la suppression'),
        content: Text('Êtes-vous sûr de vouloir supprimer ce travailleur ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _travailleurService.delete(widget.travailleur!.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Travailleur supprimé avec succès')),
        );
        Navigator.of(context).pop(true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la suppression: ${e.toString()}')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    _matriculeController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();
    super.dispose();
  }
}