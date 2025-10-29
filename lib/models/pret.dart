class Pret {
  final int id;
  final int membreAmicaleId;
  final double montant;
  final double tauxInteret;
  final DateTime dateDebut;
  final DateTime dateFinPrevue;
  final String statut;
  final double? montantRembourse;
  final double? resteARembourser;

  Pret({
    required this.id,
    required this.membreAmicaleId,
    required this.montant,
    required this.tauxInteret,
    required this.dateDebut,
    required this.dateFinPrevue,
    required this.statut,
    this.montantRembourse,
    this.resteARembourser,
  });

  factory Pret.fromJson(Map<String, dynamic> json) {
    return Pret(
      id: json['id'],
      membreAmicaleId: json['membre_amicale_id'],
      montant: double.parse(json['montant'].toString()),
      tauxInteret: double.parse(json['tauxInteret'].toString()),
      dateDebut: DateTime.parse(json['date_debut']),
      dateFinPrevue: DateTime.parse(json['date_fin_prevue']),
      statut: json['statut'] ?? 'en_cours',
      montantRembourse: json['montant_rembourse'] != null
          ? double.parse(json['montant_rembourse'].toString())
          : null,
      resteARembourser: json['reste_a_rembourser'] != null
          ? double.parse(json['reste_a_rembourser'].toString())
          : null,
    );
  }

  bool get estEnCours => statut == 'en_cours';
  bool get estRembourse => statut == 'rembourse';
  bool get estEnRetard => statut == 'en_retard';
}