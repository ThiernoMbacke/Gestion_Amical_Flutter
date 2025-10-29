class Cotisation {
  final int id;
  final int membreAmicaleId;
  final DateTime date;
  final String periode;
  final double montant;
  final String methodePaiement;
  final String statut;

  Cotisation({
    required this.id,
    required this.membreAmicaleId,
    required this.date,
    required this.periode,
    required this.montant,
    required this.methodePaiement,
    required this.statut,
  });

  factory Cotisation.fromJson(Map<String, dynamic> json) {
    return Cotisation(
      id: json['id'],
      membreAmicaleId: json['membre_amicale_id'],
      date: DateTime.parse(json['date']),
      periode: json['periode'] ?? '',
      montant: double.parse(json['montant'].toString()),
      methodePaiement: json['methode_paiement'] ?? '',
      statut: json['statut'] ?? 'paye',
    );
  }

  bool get estPaye => statut == 'paye';
  bool get estEnAttente => statut == 'en_attente';
  bool get estEnRetard => statut == 'en_retard';
}