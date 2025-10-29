class Caisse {
  final int id;
  final double soldeActuel;
  final String devise;
  final String? description;
  final String statut;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Caisse({
    required this.id,
    required this.soldeActuel,
    required this.devise,
    this.description,
    required this.statut,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  factory Caisse.fromJson(Map<String, dynamic> json) {
    return Caisse(
      id: json['id'],
      soldeActuel: double.parse(json['solde_actuel'].toString()),
      devise: json['devise'] ?? 'XAF',
      description: json['description'],
      statut: json['statut'] ?? 'active',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      deletedAt: json['deleted_at'] != null ? DateTime.parse(json['deleted_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'solde_actuel': soldeActuel,
      'devise': devise,
      'description': description,
      'statut': statut,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
    };
  }

  bool get isActive => statut == 'active';
  bool get isInactive => statut == 'inactive';
  bool get isCloturee => statut == 'cloturee';

  String get statutLibelle {
    const statuts = {
      'active': 'Active',
      'inactive': 'Inactive',
      'cloturee': 'Clôturée',
    };
    return statuts[statut] ?? statut;
  }
}