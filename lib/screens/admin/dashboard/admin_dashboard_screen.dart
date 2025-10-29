import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../auth/login_screen.dart';
import '../caisse/caisse_list_screen.dart';
import '../mouvement_caisse/mouvement_caisse_list_screen.dart';
import '../remboursement/remboursement_list_screen.dart';
import '../cooperative_habitat/cooperative_habitat_list_screen.dart';
// Import des écrans manquants - à créer plus tard
// import '../pret/pret_list_screen.dart';
// import '../aide_sociale/aide_sociale_list_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DashboardProvider>(context, listen: false)
          .loadAdminDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Administrateur'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Text(
                    _getUserInitial(user?.name),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Admin',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      user?.email ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () async {
                    await authProvider.logout();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: Consumer<DashboardProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => provider.loadAdminDashboard(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          final data = provider.dashboardData;
          final stats = data['stats'] ?? {};
          final finances = data['finances'] ?? {};
          final statsPrets = data['stats_prets'] ?? {};
          final recentMouvements = data['recent_mouvements'] ?? [];
          final recentMembers = data['recent_members'] ?? [];

          return RefreshIndicator(
            onRefresh: () => provider.loadAdminDashboard(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Cards
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.5,
                    children: [
                      _buildStatCard(
                        'Total Membres',
                        stats['total_members']?.toString() ?? '0',
                        Icons.group,
                        AppColors.primary,
                      ),
                      _buildStatCard(
                        'Solde Caisse',
                        _formatCurrency(finances['solde_actuel'] ?? 0),
                        Icons.account_balance_wallet,
                        AppColors.success,
                      ),
                      _buildStatCard(
                        'Prêts en cours',
                        statsPrets['en_cours']?.toString() ?? '0',
                        Icons.access_time,
                        AppColors.warning,
                      ),
                      _buildStatCard(
                        'Nouveaux (30j)',
                        stats['recent_members']?.toString() ?? '0',
                        Icons.person_add,
                        AppColors.info,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Statistiques des prêts
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Statistiques des prêts',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildPretStat(
                                'Total',
                                statsPrets['total']?.toString() ?? '0',
                                AppColors.primary,
                              ),
                              _buildPretStat(
                                'Remboursés',
                                statsPrets['rembourses']?.toString() ?? '0',
                                AppColors.success,
                              ),
                              _buildPretStat(
                                'En cours',
                                statsPrets['en_cours']?.toString() ?? '0',
                                AppColors.warning,
                              ),
                              _buildPretStat(
                                'En retard',
                                statsPrets['en_retard']?.toString() ?? '0',
                                AppColors.error,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Derniers mouvements
                  const Text(
                    'Derniers mouvements',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: recentMouvements.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(
                              child: Text('Aucun mouvement récent'),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: recentMouvements.length > 5 ? 5 : recentMouvements.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, index) {
                              final mouvement = recentMouvements[index];
                              final isEntree = mouvement['type'] == 'entree';
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isEntree
                                      ? AppColors.success.withOpacity(0.1)
                                      : AppColors.error.withOpacity(0.1),
                                  child: Icon(
                                    isEntree ? Icons.arrow_downward : Icons.arrow_upward,
                                    color: isEntree ? AppColors.success : AppColors.error,
                                  ),
                                ),
                                title: Text(mouvement['motif']?.toString() ?? ''),
                                subtitle: Text(
                                  mouvement['date'] != null
                                      ? _formatDate(DateTime.parse(mouvement['date'].toString()))
                                      : '',
                                ),
                                trailing: Text(
                                  '${isEntree ? '+' : '-'} ${_formatCurrency(mouvement['montant'] ?? 0)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isEntree ? AppColors.success : AppColors.error,
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppColors.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.admin_panel_settings,
                  size: 48,
                  color: Colors.white,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Amicale FSP',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Administration',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            selected: _selectedIndex == 0,
            onTap: () {
              setState(() => _selectedIndex = 0);
              Navigator.pop(context);
            },
          ),
          const Divider(),
          
          // Section Finances
          _buildDrawerSection('FINANCES'),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: const Text('Caisses'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CaisseListScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz),
            title: const Text('Mouvements de Caisse'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MouvementCaisseListScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.payment),
            title: const Text('Remboursements'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RemboursementListScreen(),
                ),
              );
            },
          ),
          const Divider(),
          
          // Section Membres
          _buildDrawerSection('MEMBRES'),
          // PersonneListScreen supprimé - commenté
          /*
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Personnes'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PersonneListScreen(),
                ),
              );
            },
          ),
          */
          ListTile(
            leading: const Icon(Icons.home_work),
            title: const Text('Coopérative Habitat'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CooperativeHabitatListScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.credit_card),
            title: const Text('Prêts'),
            onTap: () {
              Navigator.pop(context);
              // TODO: Navigation vers PretListScreen (à créer)
              _showComingSoonDialog(context, 'Gestion des prêts');
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('Aides Sociales'),
            onTap: () {
              Navigator.pop(context);
              // TODO: Navigation vers AideSocialeListScreen (à créer)
              _showComingSoonDialog(context, 'Aides sociales');
            },
          ),
          const Divider(),
          
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Paramètres'),
            onTap: () {
              Navigator.pop(context);
              _showComingSoonDialog(context, 'Paramètres');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerSection(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPretStat(String label, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // Méthodes utilitaires pour gérer les erreurs
  String _getUserInitial(String? userName) {
    if (userName == null || userName.isEmpty) return 'A';
    return userName.substring(0, 1).toUpperCase();
  }

  String _formatCurrency(dynamic amount) {
    try {
      if (amount is num) {
        return CurrencyFormatter.format(amount.toDouble());
      }
      return CurrencyFormatter.format(0);
    } catch (e) {
      return '0 FCFA';
    }
  }

  String _formatDate(DateTime date) {
    try {
      return DateFormatter.formatDate(date);
    } catch (e) {
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }
  }

  void _showComingSoonDialog(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fonctionnalité à venir'),
        content: Text('La fonctionnalité "$feature" sera disponible prochainement.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}