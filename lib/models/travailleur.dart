import 'personne.dart';
import 'user.dart';

class Travailleur {
  final int id;
  final int personneId;
  final int? userId;
  final String matricule;
  final String? departement;
  final String? poste;
  final String? contrat;
  final DateTime? dateEmbauche;
  final DateTime? dateFin;
  final String? horaireTravail;
  final String statut;
  final bool membreAmicale;
  final String? observations;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  // Relations
  final Personne? personne;
  final User? user;

  Travailleur({
    required this.id,
    required this.personneId,
    this.userId,
    required this.matricule,
    this.departement,
    this.poste,
    this.contrat,
    this.dateEmbauche,
    this.dateFin,
    this.horaireTravail,
    required this.statut,
    required this.membreAmicale,
    this.observations,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.personne,
    this.user,
  });

  factory Travailleur.fromJson(Map<String, dynamic> json) {
    return Travailleur(
      id: json['id'],
      personneId: json['personne_id'],
      userId: json['user_id'],
      matricule: json['matricule'],
      departement: json['departement'],
      poste: json['poste'],
      contrat: json['contrat'],
      dateEmbauche: json['date_embauche'] != null
          ? DateTime.parse(json['date_embauche'])
          : null,
      dateFin: json['date_fin'] != null ? DateTime.parse(json['date_fin']) : null,
      horaireTravail: json['horaire_travail'],
      statut: json['statut'] ?? 'actif',
      membreAmicale: json['membre_amicale'] == 1 || json['membre_amicale'] == true,
      observations: json['observations'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null ? DateTime.parse(json['deleted_at']) : null,
      personne: json['personne'] != null ? Personne.fromJson(json['personne']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'personne_id': personneId,
      'user_id': userId,
      'matricule': matricule,
      'departement': departement,
      'poste': poste,
      'contrat': contrat,
      'date_embauche': dateEmbauche?.toIso8601String().split('T')[0],
      'date_fin': dateFin?.toIso8601String().split('T')[0],
      'horaire_travail': horaireTravail,
      'statut': statut,
      'membre_amicale': membreAmicale,
      'observations': observations,
    };
  }

  bool get isActif => statut == 'actif';
  bool get isInactif => statut == 'inactif';
  bool get isSuspendu => statut == 'suspendu';
  bool get isRetraite => statut == 'retraite';
  bool get isDemissionnaire => statut == 'demissionnaire';
  bool get isLicencie => statut == 'licencie';

  String get statutLibelle {
    const statuts = {
      'actif': 'Actif',
      'inactif': 'Inactif',
      'suspendu': 'Suspendu',
      'retraite': 'Retraité',
      'demissionnaire': 'Démissionnaire',
      'licencie': 'Licencié',
      'decede': 'Décédé',
    };
    return statuts[statut] ?? statut;
  }

  String get contratLibelle {
    const contrats = {
      'cdi': 'CDI',
      'cdd': 'CDD',
      'stage': 'Stage',
      'interim': 'Intérim',
      'apprentissage': 'Apprentissage',
      'freelance': 'Freelance',
    };
    return contrats[contrat] ?? contrat ?? 'N/A';
  }

  String get horaireTravailLibelle {
    const horaires = {
      'temps_plein': 'Temps plein',
      'temps_partiel': 'Temps partiel',
      'variable': 'Variable',
    };
    return horaires[horaireTravail] ?? horaireTravail ?? 'N/A';
  }

  String get nomComplet => personne?.nomComplet ?? 'N/A';
}