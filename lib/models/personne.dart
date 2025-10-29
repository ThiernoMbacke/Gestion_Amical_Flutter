class Personne {
  final int id;
  final String nom;
  final String prenom;
  final String email;
  final String? telephone;
  final String type;
  final DateTime? dateNaissance;
  final String? lieuNaissance;
  final String? adresse;
  final String? ville;
  final String pays;
  final String? cin;
  final String? sexe;
  final String nationalite;
  final String? profession;
  final String? situationFamiliale;
  final String? contactUrgenceNom;
  final String? contactUrgenceTelephone;
  final String? contactUrgenceLien;
  final String? photoProfil;
  final String statut;
  final DateTime? dateInactivation;
  final String? motifInactivation;
  final String? banque;
  final String? numeroCompte;
  final String? iban;
  final String? codeBic;
  final String? signature;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Personne({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    this.telephone,
    required this.type,
    this.dateNaissance,
    this.lieuNaissance,
    this.adresse,
    this.ville,
    required this.pays,
    this.cin,
    this.sexe,
    required this.nationalite,
    this.profession,
    this.situationFamiliale,
    this.contactUrgenceNom,
    this.contactUrgenceTelephone,
    this.contactUrgenceLien,
    this.photoProfil,
    required this.statut,
    this.dateInactivation,
    this.motifInactivation,
    this.banque,
    this.numeroCompte,
    this.iban,
    this.codeBic,
    this.signature,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Personne.fromJson(Map<String, dynamic> json) {
    return Personne(
      id: json['id'],
      nom: json['nom'],
      prenom: json['prenom'],
      email: json['email'],
      telephone: json['telephone'],
      type: json['type'] ?? 'interne',
      dateNaissance: json['date_naissance'] != null ? DateTime.parse(json['date_naissance']) : null,
      lieuNaissance: json['lieu_naissance'],
      adresse: json['adresse'],
      ville: json['ville'],
      pays: json['pays'] ?? 'Cameroun',
      cin: json['cin'],
      sexe: json['sexe'],
      nationalite: json['nationalite'] ?? 'Camerounaise',
      profession: json['profession'],
      situationFamiliale: json['situation_familiale'],
      contactUrgenceNom: json['contact_urgence_nom'],
      contactUrgenceTelephone: json['contact_urgence_telephone'],
      contactUrgenceLien: json['contact_urgence_lien'],
      photoProfil: json['photo_profil'],
      statut: json['statut'] ?? 'actif',
      dateInactivation: json['date_inactivation'] != null ? DateTime.parse(json['date_inactivation']) : null,
      motifInactivation: json['motif_inactivation'],
      banque: json['banque'],
      numeroCompte: json['numero_compte'],
      iban: json['iban'],
      codeBic: json['code_bic'],
      signature: json['signature'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null ? DateTime.parse(json['deleted_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
      'type': type,
      'date_naissance': dateNaissance?.toIso8601String().split('T')[0],
      'lieu_naissance': lieuNaissance,
      'adresse': adresse,
      'ville': ville,
      'pays': pays,
      'cin': cin,
      'sexe': sexe,
      'nationalite': nationalite,
      'profession': profession,
      'situation_familiale': situationFamiliale,
      'contact_urgence_nom': contactUrgenceNom,
      'contact_urgence_telephone': contactUrgenceTelephone,
      'contact_urgence_lien': contactUrgenceLien,
      'photo_profil': photoProfil,
      'statut': statut,
      'date_inactivation': dateInactivation?.toIso8601String().split('T')[0],
      'motif_inactivation': motifInactivation,
      'banque': banque,
      'numero_compte': numeroCompte,
      'iban': iban,
      'code_bic': codeBic,
      'signature': signature,
    };
  }

  String get nomComplet => '$prenom $nom';

  String get typeLibelle {
    const types = {
      'interne': 'Interne',
      'externe': 'Externe',
      'membre': 'Membre',
      'beneficiaire': 'Bénéficiaire',
    };
    return types[type] ?? type;
  }

  String get statutLibelle {
    const statuts = {
      'actif': 'Actif',
      'inactif': 'Inactif',
      'suspendu': 'Suspendu',
      'decede': 'Décédé',
    };
    return statuts[statut] ?? statut;
  }

  bool get isActif => statut == 'actif';
  bool get isMembre => type == 'membre';
}