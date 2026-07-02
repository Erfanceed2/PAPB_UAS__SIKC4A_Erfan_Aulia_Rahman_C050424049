import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;

    switch (status.toLowerCase()) {
      case 'pending':
        bg = AppColors.statusPending.withOpacity(0.12);
        fg = AppColors.statusPending;
        label = 'Menunggu';
        break;
      case 'diproses':
      case 'processing':
        bg = AppColors.statusProcessing.withOpacity(0.12);
        fg = AppColors.statusProcessing;
        label = 'Diproses';
        break;
      case 'selesai':
      case 'completed':
        bg = AppColors.statusCompleted.withOpacity(0.12);
        fg = AppColors.statusCompleted;
        label = 'Selesai';
        break;
      case 'ditolak':
      case 'rejected':
        bg = AppColors.statusRejected.withOpacity(0.12);
        fg = AppColors.statusRejected;
        label = 'Ditolak';
        break;
      default:
        bg = Colors.grey.withOpacity(0.12);
        fg = Colors.grey;
        label = status;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
