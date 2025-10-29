class AideSociale {
  final int id;
  final int membreAmicaleId;
  final String typeAide;
  final double montantFixe;
  final DateTime date;
  final String description;
  final String motifDemande;
  final String statut;
  final String urgence;
  final String? beneficiaireNom;
  final String? beneficiaireLien;
  final double? montantAccorde;
  final DateTime? dateApprobation;

  AideSociale({
    required this.id,
    required this.membreAmicaleId,
    required this.typeAide,
    required this.montantFixe,
    required this.date,
    required this.description,
    required this.motifDemande,
    required this.statut,
    this.urgence = 'normale',
    this.beneficiaireNom,
    this.beneficiaireLien,
    this.montantAccorde,
    this.dateApprobation,
  });

  factory AideSociale.fromJson(Map<String, dynamic> json) {
    return AideSociale(
      id: json['id'],
      membreAmicaleId: json['membre_amicale_id'],
      typeAide: json['type_aide'] ?? '',
      montantFixe: double.parse(json['montant_fixe'].toString()),
      date: DateTime.parse(json['date']),
      description: json['description'] ?? '',
      motifDemande: json['motif_demande'] ?? '',
      statut: json['statut'] ?? 'demande',
      urgence: json['urgence'] ?? 'normale',
      beneficiaireNom: json['beneficiaire_nom'],
      beneficiaireLien: json['beneficiaire_lien'],
      montantAccorde: json['montant_accorde'] != null
          ? double.parse(json['montant_accorde'].toString())
          : null,
      dateApprobation: json['date_approbation'] != null
          ? DateTime.parse(json['date_approbation'])
          : null,
    );
  }

  String get typeAideLibelle {
    const types = {
      'medicale': 'Aide Médicale',
      'scolaire': 'Aide Scolaire',
      'familiale': 'Aide Familiale',
      'maternite': 'Aide Maternité',
      'deces': 'Aide Décès',
      'autre': 'Autre',
    };
    return types[typeAide] ?? typeAide;
  }

  String get statutLibelle {
    const statuts = {
      'demande': 'En demande',
      'en_etude': 'En étude',
      'approuve': 'Approuvé',
      'refuse': 'Refusé',
      'paye': 'Payé',
    };
    return statuts[statut] ?? statut;
  }
}