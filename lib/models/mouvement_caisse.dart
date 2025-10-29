class MouvementCaisse {
  final int id;
  final int caisseId;
  final String type;
  final String motif;
  final double montant;
  final DateTime date;
  final String? beneficiaire;
  final String? reference;
  final String modePaiement;
  final String? description;
  final int? operationId;
  final int? pretId;
  final int? dotationId;
  final int? aideSocialeId;
  final int enregistrePar;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  MouvementCaisse({
    required this.id,
    required this.caisseId,
    required this.type,
    required this.motif,
    required this.montant,
    required this.date,
    this.beneficiaire,
    this.reference,
    required this.modePaiement,
    this.description,
    this.operationId,
    this.pretId,
    this.dotationId,
    this.aideSocialeId,
    required this.enregistrePar,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory MouvementCaisse.fromJson(Map<String, dynamic> json) {
    return MouvementCaisse(
      id: json['id'],
      caisseId: json['caisse_id'],
      type: json['type'],
      motif: json['motif'],
      montant: double.parse(json['montant'].toString()),
      date: DateTime.parse(json['date']),
      beneficiaire: json['beneficiaire'],
      reference: json['reference'],
      modePaiement: json['mode_paiement'],
      description: json['description'],
      operationId: json['operation_id'],
      pretId: json['pret_id'],
      dotationId: json['dotation_id'],
      aideSocialeId: json['aide_sociale_id'],
      enregistrePar: json['enregistre_par'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null ? DateTime.parse(json['deleted_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'caisse_id': caisseId,
      'type': type,
      'motif': motif,
      'montant': montant,
      'date': date.toIso8601String().split('T')[0],
      'beneficiaire': beneficiaire,
      'reference': reference,
      'mode_paiement': modePaiement,
      'description': description,
      'operation_id': operationId,
      'pret_id': pretId,
      'dotation_id': dotationId,
      'aide_sociale_id': aideSocialeId,
      'enregistre_par': enregistrePar,
    };
  }

  bool get isEntree => type == 'entree';
  bool get isSortie => type == 'sortie';

  String get typeLibelle {
    const types = {
      'entree': 'Entrée',
      'sortie': 'Sortie',
    };
    return types[type] ?? type;
  }

  String get modePaiementLibelle {
    const modes = {
      'espece': 'Espèce',
      'virement': 'Virement',
      'cheque': 'Chèque',
      'prelevement': 'Prélèvement',
      'mobile_money': 'Mobile Money',
    };
    return modes[modePaiement] ?? modePaiement;
  }
}