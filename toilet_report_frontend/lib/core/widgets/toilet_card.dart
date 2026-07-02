import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../features/toilet/domain/toilet_model.dart';
import '../constants/app_colors.dart';

class ToiletCard extends StatelessWidget {
  final Toilet toilet;

  const ToiletCard({super.key, required this.toilet});

  @override
  Widget build(BuildContext context) {
    // Determine condition tag styling
    Color conditionColor;
    String conditionLabel;
    switch (toilet.condition.toLowerCase()) {
      case 'rusak_ringan':
        conditionColor = AppColors.warning;
        conditionLabel = 'Rusak Ringan';
        break;
      case 'rusak_berat':
        conditionColor = AppColors.danger;
        conditionLabel = 'Rusak Berat';
        break;
      case 'baik':
      default:
        conditionColor = AppColors.success;
        conditionLabel = 'Baik';
        break;
    }

    // Determine gender type icon and color
    IconData typeIcon;
    Color typeColor;
    String typeLabel;
    switch (toilet.type.toLowerCase()) {
      case 'pria':
        typeIcon = Icons.male;
        typeColor = Colors.blue;
        typeLabel = 'Pria';
        break;
      case 'wanita':
        typeIcon = Icons.female;
        typeColor = Colors.pink;
        typeLabel = 'Wanita';
        break;
      case 'umum':
      default:
        typeIcon = Icons.wc;
        typeColor = Colors.teal;
        typeLabel = 'Umum';
        break;
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      child: InkWell(
        onTap: () => context.push('/toilets/${toilet.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Toilet Photo or Placeholder
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 90,
                  height: 90,
                  child: toilet.photo != null && toilet.photo!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: toilet.photo!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: Colors.grey[200],
                            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey[200],
                            child: const Icon(Icons.broken_image, color: Colors.grey),
                          ),
                        )
                      : Container(
                          color: AppColors.primaryLight.withOpacity(0.4),
                          child: const Icon(Icons.wc, color: AppColors.primary, size: 36),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              // Toilet details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Type Tag
                        Row(
                          children: [
                            Icon(typeIcon, color: typeColor, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              typeLabel,
                              style: TextStyle(
                                color: typeColor,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        // Condition Tag
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: conditionColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            conditionLabel,
                            style: TextStyle(
                              color: conditionColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      toilet.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${toilet.building}, Lantai ${toilet.floor}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Show warning if in repair status
                    if (toilet.status == 'dalam_perbaikan')
                      Row(
                        children: [
                          Icon(Icons.build_circle, color: AppColors.warning, size: 14),
                          const SizedBox(width: 4),
                          const Text(
                            'Dalam Perbaikan',
                            style: TextStyle(
                              color: AppColors.warning,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
