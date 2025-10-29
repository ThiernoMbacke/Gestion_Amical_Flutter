import 'personne.dart';

class CooperativeHabitat {
  final int id;
  final int personneId;
  final double fraisAdhesion;
  final DateTime dateAdhesion;
  final String statut;
  final String? numeroAdhesion;
  final String? observations;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  
  // Relation
  final Personne? personne;

  CooperativeHabitat({
    required this.id,
    required this.personneId,
    required this.fraisAdhesion,
    required this.dateAdhesion,
    required this.statut,
    this.numeroAdhesion,
    this.observations,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.personne,
  });

  factory CooperativeHabitat.fromJson(Map<String, dynamic> json) {
    return CooperativeHabitat(
      id: json['id'],
      personneId: json['personne_id'],
      fraisAdhesion: double.parse(json['frais_adhesion'].toString()),
      dateAdhesion: DateTime.parse(json['date_adhesion']),
      statut: json['statut'] ?? 'actif',
      numeroAdhesion: json['numero_adhesion'],
      observations: json['observations'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null ? DateTime.parse(json['deleted_at']) : null,
      personne: json['personne'] != null ? Personne.fromJson(json['personne']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'personne_id': personneId,
      'frais_adhesion': fraisAdhesion,
      'date_adhesion': dateAdhesion.toIso8601String().split('T')[0],
      'statut': statut,
      'numero_adhesion': numeroAdhesion,
      'observations': observations,
    };
  }

  String get statutLibelle {
    const statuts = {
      'actif': 'Actif',
      'inactif': 'Inactif',
      'suspendu': 'Suspendu',
      'resilie': 'Résilié',
    };
    return statuts[statut] ?? statut;
  }

  bool get isActif => statut == 'actif';
  bool get isResilie => statut == 'resilie';
}