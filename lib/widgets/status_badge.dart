import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final String label;

  const StatusBadge({
    Key? key,
    required this.status,
    required this.label,
  }) : super(key: key);

  Color _getColor() {
    switch (status.toLowerCase()) {
      case 'actif':
      case 'active':
      case 'effectue':
      case 'paye':
      case 'approuve':
      case 'encaisse':
        return AppColors.success;
      case 'inactif':
      case 'inactive':
      case 'suspendu':
      case 'en_attente':
      case 'attente':
      case 'en_etude':
        return AppColors.warning;
      case 'cloturee':
      case 'resilie':
      case 'annule':
      case 'refuse':
      case 'rejete':
      case 'decede':
        return AppColors.error;
      case 'en_cours':
      case 'demande':
        return AppColors.info;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getColor().withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: _getColor(),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}