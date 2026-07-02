import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/report_repository.dart';
import '../domain/report_model.dart';

class ReportFilter {
  final String? status;
  final String? priority;
  final int? toiletId;
  final int? categoryId;

  ReportFilter({this.status, this.priority, this.toiletId, this.categoryId});

  ReportFilter copyWith({
    String? status,
    String? priority,
    int? toiletId,
    int? categoryId,
    bool clearStatus = false,
    bool clearPriority = false,
    bool clearToiletId = false,
    bool clearCategoryId = false,
  }) {
    return ReportFilter(
      status: clearStatus ? null : (status ?? this.status),
      priority: clearPriority ? null : (priority ?? this.priority),
      toiletId: clearToiletId ? null : (toiletId ?? this.toiletId),
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
    );
  }
}

class ReportListState {
  final List<Report> reports;
  final bool isLoading;
  final String searchQuery;
  final ReportFilter filter;
  final String? errorMessage;

  ReportListState({
    required this.reports,
    this.isLoading = false,
    this.searchQuery = '',
    required this.filter,
    this.errorMessage,
  });

  factory ReportListState.initial() => ReportListState(
        reports: [],
        filter: ReportFilter(),
      );

  ReportListState copyWith({
    List<Report>? reports,
    bool? isLoading,
    String? searchQuery,
    ReportFilter? filter,
    String? errorMessage,
  }) {
    return ReportListState(
      reports: reports ?? this.reports,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ReportListNotifier extends StateNotifier<ReportListState> {
  final ReportRepository _repository;

  ReportListNotifier(this._repository) : super(ReportListState.initial()) {
    fetchReports();
  }

  Future<void> fetchReports() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final reports = await _repository.getReports(
        status: state.filter.status,
        priority: state.filter.priority,
        toiletId: state.filter.toiletId,
        categoryId: state.filter.categoryId,
        search: state.searchQuery,
      );
      state = state.copyWith(reports: reports, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    fetchReports();
  }

  void updateFilters(ReportFilter newFilter) {
    state = state.copyWith(filter: newFilter);
    fetchReports();
  }

  void resetFilters() {
    state = state.copyWith(filter: ReportFilter());
    fetchReports();
  }
}

// Providers
final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  final client = ref.read(dioClientProvider);
  return ReportRepository(client);
});

final reportListProvider = StateNotifierProvider<ReportListNotifier, ReportListState>((ref) {
  final repository = ref.read(reportRepositoryProvider);
  return ReportListNotifier(repository);
});

final myReportsProvider = FutureProvider<List<Report>>((ref) async {
  return ref.read(reportRepositoryProvider).getMyReports();
});

final reportHistoryProvider = FutureProvider<List<Report>>((ref) async {
  return ref.read(reportRepositoryProvider).getReportHistory();
});

final reportDetailProvider = FutureProvider.family<Report, int>((ref, id) async {
  return ref.read(reportRepositoryProvider).getReportDetail(id);
});

final categoriesProvider = FutureProvider<List<DamageCategory>>((ref) async {
  return ref.read(reportRepositoryProvider).getCategories();
});
