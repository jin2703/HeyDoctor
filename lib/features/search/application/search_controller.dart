import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hospital_api_client.dart';
import '../data/location_service.dart';
import '../models/hospital_result.dart';

enum SearchSort { distance, price }

class SearchState {
  const SearchState({
    required this.selectedSymptoms,
    required this.sort,
    required this.results,
    required this.isLoading,
    required this.hasSearched,
    this.locationLabel = 'Location pending',
    this.errorMessage,
  });

  factory SearchState.initial() {
    return const SearchState(
      selectedSymptoms: <String>{},
      sort: SearchSort.distance,
      results: <HospitalResult>[],
      isLoading: false,
      hasSearched: false,
    );
  }

  final Set<String> selectedSymptoms;
  final SearchSort sort;
  final List<HospitalResult> results;
  final bool isLoading;
  final bool hasSearched;
  final String locationLabel;
  final String? errorMessage;

  SearchState copyWith({
    Set<String>? selectedSymptoms,
    SearchSort? sort,
    List<HospitalResult>? results,
    bool? isLoading,
    bool? hasSearched,
    String? locationLabel,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SearchState(
      selectedSymptoms: selectedSymptoms ?? this.selectedSymptoms,
      sort: sort ?? this.sort,
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      hasSearched: hasSearched ?? this.hasSearched,
      locationLabel: locationLabel ?? this.locationLabel,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

final searchControllerProvider =
    StateNotifierProvider<SearchController, SearchState>((ref) {
  return SearchController(
    apiClient: HospitalApiClient(),
    locationService: LocationService(),
  );
});

class SearchController extends StateNotifier<SearchState> {
  SearchController({
    required HospitalApiClient apiClient,
    required LocationService locationService,
  })  : _apiClient = apiClient,
        _locationService = locationService,
        super(SearchState.initial());

  final HospitalApiClient _apiClient;
  final LocationService _locationService;

  void toggleSymptom(String symptomCode) {
    final nextSymptoms = {...state.selectedSymptoms};
    if (nextSymptoms.contains(symptomCode)) {
      nextSymptoms.remove(symptomCode);
    } else if (nextSymptoms.length < 3) {
      nextSymptoms.add(symptomCode);
    }
    state = state.copyWith(selectedSymptoms: nextSymptoms, clearError: true);
  }

  void selectSingle(String code) {
    final nextSelection =
        state.selectedSymptoms.contains(code) ? <String>{} : <String>{code};
    state = state.copyWith(selectedSymptoms: nextSelection, clearError: true);
  }

  void clearSelection() {
    state = state.copyWith(selectedSymptoms: <String>{}, clearError: true);
  }

  Future<void> setSort(SearchSort sort) async {
    state = state.copyWith(sort: sort);
    if (state.hasSearched && state.selectedSymptoms.isNotEmpty) {
      await findHospitals();
    }
  }

  Future<void> findHospitals() async {
    if (state.selectedSymptoms.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Select at least one symptom or department.',
        hasSearched: true,
      );
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final location = await _locationService.resolveCurrentLocation();
      final hospitals = await _apiClient.fetchHospitals(
        lat: location.lat,
        lng: location.lng,
        symptoms: state.selectedSymptoms.toList(),
        sort: state.sort.name,
      );
      state = state.copyWith(
        results: hospitals,
        isLoading: false,
        hasSearched: true,
        locationLabel: location.label,
        clearError: true,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        hasSearched: true,
        errorMessage: error.toString(),
      );
    }
  }
}
