class DashboardStats {
  final int totalMembers;
  final int recentMembers;
  final double soldeCaisse;
  final int pretsTotal;
  final int pretsEnCours;
  final int pretsRembourses;
  final int pretsEnRetard;

  DashboardStats({
    required this.totalMembers,
    required this.recentMembers,
    required this.soldeCaisse,
    required this.pretsTotal,
    required this.pretsEnCours,
    required this.pretsRembourses,
    required this.pretsEnRetard,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalMembers: json['total_members'] ?? 0,
      recentMembers: json['recent_members'] ?? 0,
      soldeCaisse: double.parse((json['solde_caisse'] ?? 0).toString()),
      pretsTotal: json['prets_total'] ?? 0,
      pretsEnCours: json['prets_en_cours'] ?? 0,
      pretsRembourses: json['prets_rembourses'] ?? 0,
      pretsEnRetard: json['prets_en_retard'] ?? 0,
    );
  }
}