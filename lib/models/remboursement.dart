class Remboursement {
  final int id;
  final int remboursableId;
  final String remboursableType;
  final double montant;
  final DateTime date;
  final String modePaiement;
  final String? reference;
  final String? numeroCheque;
  final String? banque;
  final DateTime? dateValeur;
  final String statut;
  final DateTime? periodeDebut;
  final DateTime? periodeFin;
  final double montantInterets;
  final double montantCapital;
  final double montantFrais;
  final String? observations;
  final String? pieceJustificative;
  final int? caisseId;
  final int? mouvementCaisseId;
  final int enregistrePar;
  final int? validePar;
  final DateTime? dateValidation;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Remboursement({
    required this.id,
    required this.remboursableId,
    required this.remboursableType,
    required this.montant,
    required this.date,
    required this.modePaiement,
    this.reference,
    this.numeroCheque,
    this.banque,
    this.dateValeur,
    required this.statut,
    this.periodeDebut,
    this.periodeFin,
    required this.montantInterets,
    required this.montantCapital,
    required this.montantFrais,
    this.observations,
    this.pieceJustificative,
    this.caisseId,
    this.mouvementCaisseId,
    required this.enregistrePar,
    this.validePar,
    this.dateValidation,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Remboursement.fromJson(Map<String, dynamic> json) {
    return Remboursement(
      id: json['id'],
      remboursableId: json['remboursable_id'],
      remboursableType: json['remboursable_type'],
      montant: double.parse(json['montant'].toString()),
      date: DateTime.parse(json['date']),
      modePaiement: json['mode_paiement'],
      reference: json['reference'],
      numeroCheque: json['numero_cheque'],
      banque: json['banque'],
      dateValeur: json['date_valeur'] != null ? DateTime.parse(json['date_valeur']) : null,
      statut: json['statut'] ?? 'effectue',
      periodeDebut: json['periode_debut'] != null ? DateTime.parse(json['periode_debut']) : null,
      periodeFin: json['periode_fin'] != null ? DateTime.parse(json['periode_fin']) : null,
      montantInterets: double.parse(json['montant_interets'].toString()),
      montantCapital: double.parse(json['montant_capital'].toString()),
      montantFrais: double.parse(json['montant_frais'].toString()),
      observations: json['observations'],
      pieceJustificative: json['piece_justificative'],
      caisseId: json['caisse_id'],
      mouvementCaisseId: json['mouvement_caisse_id'],
      enregistrePar: json['enregistre_par'],
      validePar: json['valide_par'],
      dateValidation: json['date_validation'] != null ? DateTime.parse(json['date_validation']) : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null ? DateTime.parse(json['deleted_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'remboursable_id': remboursableId,
      'remboursable_type': remboursableType,
      'montant': montant,
      'date': date.toIso8601String().split('T')[0],
      'mode_paiement': modePaiement,
      'reference': reference,
      'numero_cheque': numeroCheque,
      'banque': banque,
      'date_valeur': dateValeur?.toIso8601String().split('T')[0],
      'statut': statut,
      'periode_debut': periodeDebut?.toIso8601String().split('T')[0],
      'periode_fin': periodeFin?.toIso8601String().split('T')[0],
      'montant_interets': montantInterets,
      'montant_capital': montantCapital,
      'montant_frais': montantFrais,
      'observations': observations,
      'piece_justificative': pieceJustificative,
      'caisse_id': caisseId,
      'mouvement_caisse_id': mouvementCaisseId,
      'enregistre_par': enregistrePar,
      'valide_par': validePar,
      'date_validation': dateValidation?.toIso8601String(),
    };
  }

  String get statutLibelle {
    const statuts = {
      'effectue': 'Effectué',
      'attente': 'En attente',
      'annule': 'Annulé',
      'rejete': 'Rejeté',
      'encaisse': 'Encaissé',
    };
    return statuts[statut] ?? statut;
  }

  String get modePaiementLibelle {
    const modes = {
      'espece': 'Espèce',
      'virement_bancaire': 'Virement bancaire',
      'cheque': 'Chèque',
      'carte_bancaire': 'Carte bancaire',
      'mobile_money': 'Mobile Money',
      'prelevement_automatique': 'Prélèvement automatique',
      'compensation': 'Compensation',
    };
    return modes[modePaiement] ?? modePaiement;
  }

  bool get isEffectue => statut == 'effectue';
  bool get isAttente => statut == 'attente';
  bool get isValide => validePar != null;
}