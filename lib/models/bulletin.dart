class Bulletin {
  final int id;
  final int travailleurId;
  final String mois;
  final String annee;
  final String fichierNomOriginal;
  final String fichierChemin;
  final DateTime dateUpload;
  final int nombreTelechargements;
  final DateTime? derniereConsultation;

  Bulletin({
    required this.id,
    required this.travailleurId,
    required this.mois,
    required this.annee,
    required this.fichierNomOriginal,
    required this.fichierChemin,
    required this.dateUpload,
    this.nombreTelechargements = 0,
    this.derniereConsultation,
  });

  factory Bulletin.fromJson(Map<String, dynamic> json) {
    return Bulletin(
      id: json['id'],
      travailleurId: json['travailleur_id'],
      mois: json['mois'] ?? '',
      annee: json['annee'] ?? '',
      fichierNomOriginal: json['fichier_nom_original'] ?? '',
      fichierChemin: json['fichier_chemin'] ?? '',
      dateUpload: DateTime.parse(json['date_upload']),
      nombreTelechargements: json['nombre_telechargements'] ?? 0,
      derniereConsultation: json['derniere_consultation'] != null
          ? DateTime.parse(json['derniere_consultation'])
          : null,
    );
  }

  String get periode => '$mois/$annee';
  
  String get moisLibelle {
    const mois = {
      '01': 'Janvier', '02': 'Février', '03': 'Mars', '04': 'Avril',
      '05': 'Mai', '06': 'Juin', '07': 'Juillet', '08': 'Août',
      '09': 'Septembre', '10': 'Octobre', '11': 'Novembre', '12': 'Décembre'
    };
    return mois[this.mois] ?? this.mois;
  }
}