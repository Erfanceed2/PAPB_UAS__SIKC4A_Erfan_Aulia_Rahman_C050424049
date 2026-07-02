import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/toilet_card.dart';
import '../../../core/widgets/skeleton_loader.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/error_state_widget.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/toilet_provider.dart';

class ToiletListScreen extends ConsumerStatefulWidget {
  const ToiletListScreen({super.key});

  @override
  ConsumerState<ToiletListScreen> createState() => _ToiletListScreenState();
}

class _ToiletListScreenState extends ConsumerState<ToiletListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const ToiletFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final toiletState = ref.watch(toiletListProvider);
    final user = ref.watch(authProvider).user;
    final isAdmin = user?.role.toLowerCase() == 'admin';

    // Count active filters
    int activeFilterCount = 0;
    if (toiletState.filter.building != null) activeFilterCount++;
    if (toiletState.filter.condition != null) activeFilterCount++;
    if (toiletState.filter.type != null) activeFilterCount++;
    if (toiletState.filter.status != null) activeFilterCount++;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Toilet'),
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: () => context.push('/toilets/add'),
              child: const Icon(Icons.add_location_alt_outlined),
            )
          : null,
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari toilet, gedung, lantai...',
                        hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 14),
                        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  ref.read(toiletListProvider.notifier).updateSearchQuery('');
                                },
                              )
                            : null,
                      ),
                      onChanged: (val) {
                        setState(() {});
                        ref.read(toiletListProvider.notifier).updateSearchQuery(val.trim());
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Stack(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.filter_list_rounded, color: AppColors.primary),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.all(12),
                      ),
                      onPressed: _showFilterBottomSheet,
                    ),
                    if (activeFilterCount > 0)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          child: Text(
                            activeFilterCount.toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                  ],
                ),
              ],
            ),
          ),

          // Active filter tags row
          if (activeFilterCount > 0)
            Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              margin: const EdgeInsets.only(bottom: 12),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ActionChip(
                    label: const Text('Reset Semua'),
                    avatar: const Icon(Icons.refresh, size: 14),
                    onPressed: () {
                      ref.read(toiletListProvider.notifier).resetFilters();
                    },
                  ),
                  const SizedBox(width: 8),
                  if (toiletState.filter.building != null) ...[
                    Chip(
                      label: Text(toiletState.filter.building!),
                      onDeleted: () => ref.read(toiletListProvider.notifier).updateFilters(
                            toiletState.filter.copyWith(clearBuilding: true),
                          ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (toiletState.filter.condition != null) ...[
                    Chip(
                      label: Text('Kondisi: ${toiletState.filter.condition}'),
                      onDeleted: () => ref.read(toiletListProvider.notifier).updateFilters(
                            toiletState.filter.copyWith(clearCondition: true),
                          ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (toiletState.filter.type != null) ...[
                    Chip(
                      label: Text('Tipe: ${toiletState.filter.type}'),
                      onDeleted: () => ref.read(toiletListProvider.notifier).updateFilters(
                            toiletState.filter.copyWith(clearType: true),
                          ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),

          // Toilets list content
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(toiletListProvider.notifier).fetchToilets(),
              child: toiletState.isLoading
                  ? ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: 4,
                      itemBuilder: (context, idx) => const Padding(
                        padding: EdgeInsets.only(bottom: 12.0),
                        child: SkeletonLoader(height: 110, borderRadius: 12),
                      ),
                    )
                  : toiletState.errorMessage != null
                      ? ErrorStateWidget(
                          errorMessage: toiletState.errorMessage!,
                          onRetry: () => ref.read(toiletListProvider.notifier).fetchToilets(),
                        )
                      : toiletState.toilets.isEmpty
                          ? const EmptyStateWidget(
                              icon: Icons.wc_outlined,
                              title: 'Toilet Tidak Ditemukan',
                              description: 'Tidak ada data toilet yang cocok dengan pencarian atau filter Anda.',
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: toiletState.toilets.length,
                              itemBuilder: (context, idx) => ToiletCard(toilet: toiletState.toilets[idx]),
                            ),
            ),
          ),
        ],
      ),
    );
  }
}

class ToiletFilterSheet extends ConsumerWidget {
  const ToiletFilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toiletState = ref.watch(toiletListProvider);
    final activeFilter = toiletState.filter;

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Filter Toilet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () {
                  ref.read(toiletListProvider.notifier).resetFilters();
                  Navigator.of(context).pop();
                },
                child: const Text('Reset'),
              )
            ],
          ),
          const SizedBox(height: 16),
          
          // Building Selection
          const Text('Gedung', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          Row(
            children: ['Gedung A', 'Gedung B', 'Gedung C'].map((building) {
              final isSelected = activeFilter.building == building;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(building),
                  selected: isSelected,
                  onSelected: (val) {
                    ref.read(toiletListProvider.notifier).updateFilters(
                          activeFilter.copyWith(
                            building: val ? building : null,
                            clearBuilding: !val,
                          ),
                        );
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Condition Selection
          const Text('Kondisi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          Row(
            children: [
              {'val': 'baik', 'lbl': 'Baik'},
              {'val': 'rusak_ringan', 'lbl': 'Rusak Ringan'},
              {'val': 'rusak_berat', 'lbl': 'Rusak Berat'},
            ].map((cond) {
              final isSelected = activeFilter.condition == cond['val'];
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(cond['lbl']!),
                  selected: isSelected,
                  onSelected: (val) {
                    ref.read(toiletListProvider.notifier).updateFilters(
                          activeFilter.copyWith(
                            condition: val ? cond['val'] : null,
                            clearCondition: !val,
                          ),
                        );
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Type Selection
          const Text('Tipe Gender', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),
          Row(
            children: [
              {'val': 'pria', 'lbl': 'Pria'},
              {'val': 'wanita', 'lbl': 'Wanita'},
              {'val': 'umum', 'lbl': 'Umum'},
            ].map((typeObj) {
              final isSelected = activeFilter.type == typeObj['val'];
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(typeObj['lbl']!),
                  selected: isSelected,
                  onSelected: (val) {
                    ref.read(toiletListProvider.notifier).updateFilters(
                          activeFilter.copyWith(
                            type: val ? typeObj['val'] : null,
                            clearType: !val,
                          ),
                        );
                  },
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Terapkan Filter', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
