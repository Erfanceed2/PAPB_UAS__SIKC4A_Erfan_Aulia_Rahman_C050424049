import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/toilet_repository.dart';
import '../domain/toilet_model.dart';

class ToiletFilter {
  final String? building;
  final String? condition;
  final String? status;
  final String? type;

  ToiletFilter({this.building, this.condition, this.status, this.type});

  ToiletFilter copyWith({
    String? building,
    String? condition,
    String? status,
    String? type,
    bool clearBuilding = false,
    bool clearCondition = false,
    bool clearStatus = false,
    bool clearType = false,
  }) {
    return ToiletFilter(
      building: clearBuilding ? null : (building ?? this.building),
      condition: clearCondition ? null : (condition ?? this.condition),
      status: clearStatus ? null : (status ?? this.status),
      type: clearType ? null : (type ?? this.type),
    );
  }
}

class ToiletListState {
  final List<Toilet> toilets;
  final bool isLoading;
  final String searchQuery;
  final ToiletFilter filter;
  final String? errorMessage;

  ToiletListState({
    required this.toilets,
    this.isLoading = false,
    this.searchQuery = '',
    required this.filter,
    this.errorMessage,
  });

  factory ToiletListState.initial() => ToiletListState(
        toilets: [],
        filter: ToiletFilter(),
      );

  ToiletListState copyWith({
    List<Toilet>? toilets,
    bool? isLoading,
    String? searchQuery,
    ToiletFilter? filter,
    String? errorMessage,
  }) {
    return ToiletListState(
      toilets: toilets ?? this.toilets,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class ToiletListNotifier extends StateNotifier<ToiletListState> {
  final ToiletRepository _repository;

  ToiletListNotifier(this._repository) : super(ToiletListState.initial()) {
    fetchToilets();
  }

  Future<void> fetchToilets() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final toilets = await _repository.getToilets(
        search: state.searchQuery,
        building: state.filter.building,
        condition: state.filter.condition,
        status: state.filter.status,
        type: state.filter.type,
      );
      state = state.copyWith(toilets: toilets, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    fetchToilets();
  }

  void updateFilters(ToiletFilter newFilter) {
    state = state.copyWith(filter: newFilter);
    fetchToilets();
  }

  void resetFilters() {
    state = state.copyWith(filter: ToiletFilter());
    fetchToilets();
  }
}

// Providers
final toiletRepositoryProvider = Provider<ToiletRepository>((ref) {
  final client = ref.read(dioClientProvider);
  return ToiletRepository(client);
});

final toiletListProvider = StateNotifierProvider<ToiletListNotifier, ToiletListState>((ref) {
  final repository = ref.read(toiletRepositoryProvider);
  return ToiletListNotifier(repository);
});

final toiletDetailProvider = FutureProvider.family<Toilet, int>((ref, id) {
  return ref.read(toiletRepositoryProvider).getToiletDetail(id);
});

final toiletReportsProvider = FutureProvider.family<List, int>((ref, id) {
  return ref.read(toiletRepositoryProvider).getToiletReports(id);
});
