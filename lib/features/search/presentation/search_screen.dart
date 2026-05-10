import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/application/auth_controller.dart';
import '../../hospital/presentation/hospital_detail_sheet.dart';
import '../../symptoms/data/symptom_catalog.dart';
import '../application/search_controller.dart';
import '../models/hospital_result.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(searchControllerProvider);
    final language = ref.watch(authControllerProvider).language;
    final copy = _SearchCopy(language);
    final controller = ref.read(searchControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hey Doctor'),
        actions: [
          IconButton(
            tooltip: 'Account',
            onPressed: () => context.go('/auth'),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HomeBanner(theme: theme, copy: copy),
              const SizedBox(height: 24),
              _SectionHeader(
                title: copy.careCategories,
                trailing: '${state.selectedSymptoms.length}/3',
              ),
              const SizedBox(height: 12),
              _DepartmentGrid(
                selectedSymptoms: state.selectedSymptoms,
                language: language,
                onToggle: controller.toggleSymptom,
              ),
              const SizedBox(height: 24),
              _SectionHeader(
                title: copy.symptoms,
                trailing: copy.maxThree,
              ),
              const SizedBox(height: 8),
              ...availableSymptoms.map(
                (symptom) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _SymptomCheckboxTile(
                    displayLabel: symptom.labelFor(language),
                    department: symptom.departmentFor(language),
                    icon: symptom.icon,
                    selected: state.selectedSymptoms.contains(symptom.code),
                    onChanged: (_) => controller.toggleSymptom(symptom.code),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SegmentedButton<SearchSort>(
                segments: [
                  ButtonSegment(
                    value: SearchSort.distance,
                    label: Text(copy.distance),
                    icon: const Icon(Icons.near_me_outlined),
                  ),
                  ButtonSegment(
                    value: SearchSort.price,
                    label: Text(copy.price),
                    icon: const Icon(Icons.payments_outlined),
                  ),
                ],
                selected: {state.sort},
                onSelectionChanged: state.isLoading
                    ? null
                    : (selection) => controller.setSort(selection.first),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: state.isLoading ? null : controller.findHospitals,
                  icon: state.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.local_hospital_outlined),
                  label: Text(
                    state.isLoading ? copy.findingHospitals : copy.findHospitals,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                state.locationLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              _ResultsSection(
                state: state,
                copy: copy,
                onRetry: controller.findHospitals,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeBanner extends StatelessWidget {
  const _HomeBanner({
    required this.theme,
    required this.copy,
  });

  final ThemeData theme;
  final _SearchCopy copy;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF003D36),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFF00A896),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.medical_services_outlined,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  copy.bannerTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  copy.bannerSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFD5F5EF),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.trailing,
  });

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Text(
          trailing,
          style: theme.textTheme.labelLarge?.copyWith(
            color: const Color(0xFF00A896),
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _DepartmentGrid extends StatelessWidget {
  const _DepartmentGrid({
    required this.selectedSymptoms,
    required this.language,
    required this.onToggle,
  });

  final Set<String> selectedSymptoms;
  final String language;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final coreSymptoms = availableSymptoms.take(5).toList();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: coreSymptoms.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.75,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final symptom = coreSymptoms[index];
        return _DepartmentTile(
          label: symptom.departmentFor(language),
          icon: symptom.icon,
          selected: selectedSymptoms.contains(symptom.code),
          onTap: () => onToggle(symptom.code),
        );
      },
    );
  }
}

class _DepartmentTile extends StatelessWidget {
  const _DepartmentTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected ? const Color(0xFF00A896) : const Color(0xFF0F172A);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE2FAF5) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? const Color(0xFF00A896) : const Color(0xFFE2E8F0),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SymptomCheckboxTile extends StatelessWidget {
  const _SymptomCheckboxTile({
    required this.displayLabel,
    required this.department,
    required this.icon,
    required this.selected,
    required this.onChanged,
  });

  final String displayLabel;
  final String department;
  final IconData icon;
  final bool selected;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: CheckboxListTile(
        value: selected,
        onChanged: onChanged,
        secondary: Icon(icon, color: const Color(0xFF00A896)),
        title: Text(
          displayLabel,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        subtitle: Text(department),
        controlAffinity: ListTileControlAffinity.trailing,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class _ResultsSection extends StatelessWidget {
  const _ResultsSection({
    required this.state,
    required this.copy,
    required this.onRetry,
  });

  final SearchState state;
  final _SearchCopy copy;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (state.errorMessage != null) {
      return _ErrorCard(
        message: state.errorMessage!,
        title: copy.couldNotLoad,
        retryLabel: copy.tryAgain,
        onRetry: onRetry,
      );
    }

    if (!state.hasSearched) {
      return _IdleCard(message: copy.selectSymptoms);
    }

    if (state.results.isEmpty && !state.isLoading) {
      return _EmptyCard(message: copy.noHospitals);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(title: copy.nearbyHospitals, trailing: copy.tapForDetail),
        const SizedBox(height: 12),
        ...state.results.map(
          (hospital) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _HospitalCard(
              hospital: hospital,
              onTap: () => _showHospitalDetail(context, hospital),
            ),
          ),
        ),
      ],
    );
  }

  void _showHospitalDetail(BuildContext context, HospitalResult hospital) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HospitalDetailSheet(hospital: hospital),
    );
  }
}

class _IdleCard extends StatelessWidget {
  const _IdleCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Text(message),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({
    required this.message,
    required this.title,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String title;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Text(message),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(retryLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Text(message),
      ),
    );
  }
}

class _SearchCopy {
  const _SearchCopy(this.language);

  final String language;

  bool get isKo => language == 'ko';

  String get careCategories => isKo ? '진료과' : 'Care categories';
  String get symptoms => isKo ? '증상' : 'Symptoms';
  String get maxThree => isKo ? '최대 3개' : 'Max 3';
  String get distance => isKo ? '거리순' : 'Distance';
  String get price => isKo ? '가격순' : 'Price';
  String get findHospitals => isKo ? '병원 찾기' : 'Find hospitals';
  String get findingHospitals => isKo ? '병원 찾는 중' : 'Finding hospitals';
  String get nearbyHospitals => isKo ? '주변 병원' : 'Nearby hospitals';
  String get tapForDetail => isKo ? '상세 보기' : 'Tap for detail';
  String get selectSymptoms =>
      isKo ? '증상을 선택하면 주변 병원이 표시됩니다.' : 'Select symptoms to see nearby hospitals.';
  String get noHospitals =>
      isKo ? '선택한 증상에 맞는 병원을 찾지 못했습니다.' : 'No hospitals found for the selected symptoms.';
  String get couldNotLoad => isKo ? '병원을 불러오지 못했습니다' : 'Could not load hospitals';
  String get tryAgain => isKo ? '다시 시도' : 'Try again';
  String get bannerTitle => isKo ? '한국 병원 찾기' : 'Clinic finder for Korea';
  String get bannerSubtitle =>
      isKo ? '증상과 예상 진료비 기준으로 가까운 병원을 찾습니다.' : 'Nearby care, mapped by symptom and price guide.';
}

class _HospitalCard extends StatelessWidget {
  const _HospitalCard({
    required this.hospital,
    required this.onTap,
  });

  final HospitalResult hospital;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      hospital.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${hospital.distanceKm.toStringAsFixed(1)} km',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: const Color(0xFFFF6B35),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.local_hospital_outlined, size: 18),
                  const SizedBox(width: 6),
                  Text(hospital.department),
                  const Spacer(),
                  Text(
                    hospital.dataSourceLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                hospital.formattedPrice,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                hospital.address,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF64748B),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
