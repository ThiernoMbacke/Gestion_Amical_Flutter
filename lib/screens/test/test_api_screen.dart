import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class TestApiScreen extends StatefulWidget {
  const TestApiScreen({Key? key}) : super(key: key);

  @override
  State<TestApiScreen> createState() => _TestApiScreenState();
}

class _TestApiScreenState extends State<TestApiScreen> {
  // ✅ CORRECTION: Créer une instance d'ApiService
  final ApiService _apiService = ApiService();
  
  bool _isLoading = false;
  String _status = 'Prêt à tester';
  List<dynamic> _travailleurs = [];

  Future<void> _testGetTravailleurs() async {
    setState(() {
      _isLoading = true;
      _status = 'Chargement...';
    });

    try {
      // ✅ CORRECTION: Utiliser l'instance au lieu de la classe statique
      final travailleurs = await _apiService.getTravailleurs();
      setState(() {
        _travailleurs = travailleurs;
        _status = 'Succès ! ${travailleurs.length} travailleur(s) trouvé(s)';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _status = 'Erreur: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test API Laravel'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Card
            Card(
              color: _status.contains('Erreur') 
                  ? Colors.red.shade50 
                  : _status.contains('Succès') 
                      ? Colors.green.shade50 
                      : Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Status:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_status),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Test Button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testGetTravailleurs,
              icon: _isLoading 
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(_isLoading ? 'Chargement...' : 'Tester GET /travailleurs'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),

            // Liste des travailleurs
            if (_travailleurs.isNotEmpty) ...[
              const Text(
                'Travailleurs récupérés:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: _travailleurs.length,
                  itemBuilder: (context, index) {
                    final travailleur = _travailleurs[index];
                    
                    // ✅ PROTECTION: Vérifier si 'personne' existe
                    final personne = travailleur['personne'] ?? {};
                    final prenom = personne['prenom'] ?? 'N/A';
                    final nom = personne['nom'] ?? 'N/A';
                    final email = personne['email'] ?? 'N/A';
                    final matricule = travailleur['matricule'] ?? 'N/A';
                    final poste = travailleur['poste'] ?? 'N/A';
                    final statut = travailleur['statut'] ?? 'inconnu';
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue,
                          child: Text(
                            prenom.isNotEmpty ? prenom[0].toUpperCase() : '?',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          '$prenom $nom',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Matricule: $matricule'),
                            Text('Poste: $poste'),
                            Text('Email: $email'),
                          ],
                        ),
                        trailing: Chip(
                          label: Text(
                            statut,
                            style: const TextStyle(fontSize: 12),
                          ),
                          backgroundColor: statut == 'actif' 
                              ? Colors.green.shade100 
                              : Colors.grey.shade300,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}