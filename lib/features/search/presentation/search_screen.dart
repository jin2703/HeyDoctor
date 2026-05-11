import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/app_symptom.dart';
import '../../auth/application/auth_controller.dart';
import '../../hospital/presentation/hospital_detail_sheet.dart';
import '../../symptoms/data/symptom_catalog.dart';
import '../application/search_controller.dart';
import '../models/hospital_result.dart';

enum SearchEntryMode { symptoms, departments }

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  SearchEntryMode _entryMode = SearchEntryMode.symptoms;
  String _activeDepartmentCode = departmentOptions.first.code;

  @override
  Widget build(BuildContext context) {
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
              _SearchModeSelector(
                mode: _entryMode,
                copy: copy,
                onChanged: (mode) {
                  setState(() => _entryMode = mode);
                  controller.clearSelection();
                },
              ),
              const SizedBox(height: 24),
              if (_entryMode == SearchEntryMode.symptoms)
                _SymptomPicker(
                  copy: copy,
                  language: language,
                  selectedSymptoms: state.selectedSymptoms,
                  activeDepartmentCode: _activeDepartmentCode,
                  onDepartmentChanged: (departmentCode) {
                    setState(() => _activeDepartmentCode = departmentCode);
                  },
                  onToggleSymptom: controller.toggleSymptom,
                )
              else
                _DepartmentPicker(
                  copy: copy,
                  language: language,
                  selectedCodes: state.selectedSymptoms,
                  onSelectDepartment: controller.selectSingle,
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
                    state.isLoading
                        ? copy.findingHospitals
                        : copy.findHospitals,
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

class _SearchModeSelector extends StatelessWidget {
  const _SearchModeSelector({
    required this.mode,
    required this.copy,
    required this.onChanged,
  });

  final SearchEntryMode mode;
  final _SearchCopy copy;
  final ValueChanged<SearchEntryMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: copy.searchMethod,
          trailing: copy.pickOne,
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<SearchEntryMode>(
            segments: [
              ButtonSegment(
                value: SearchEntryMode.symptoms,
                label: Text(copy.bySymptoms),
                icon: const Icon(Icons.checklist_outlined),
              ),
              ButtonSegment(
                value: SearchEntryMode.departments,
                label: Text(copy.byDepartments),
                icon: const Icon(Icons.grid_view_outlined),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (selection) => onChanged(selection.first),
          ),
        ),
      ],
    );
  }
}

class _SymptomPicker extends StatelessWidget {
  const _SymptomPicker({
    required this.copy,
    required this.language,
    required this.selectedSymptoms,
    required this.activeDepartmentCode,
    required this.onDepartmentChanged,
    required this.onToggleSymptom,
  });

  final _SearchCopy copy;
  final String language;
  final Set<String> selectedSymptoms;
  final String activeDepartmentCode;
  final ValueChanged<String> onDepartmentChanged;
  final ValueChanged<String> onToggleSymptom;

  @override
  Widget build(BuildContext context) {
    final symptoms = symptomsForDepartment(activeDepartmentCode);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: copy.symptoms,
          trailing: '${selectedSymptoms.length}/3',
        ),
        const SizedBox(height: 12),
        _DepartmentTabBar(
          language: language,
          selectedDepartmentCode: activeDepartmentCode,
          onChanged: onDepartmentChanged,
        ),
        const SizedBox(height: 14),
        _SymptomCardGrid(
          symptoms: symptoms,
          language: language,
          selectedSymptoms: selectedSymptoms,
          onToggle: onToggleSymptom,
        ),
      ],
    );
  }
}

class _DepartmentPicker extends StatelessWidget {
  const _DepartmentPicker({
    required this.copy,
    required this.language,
    required this.selectedCodes,
    required this.onSelectDepartment,
  });

  final _SearchCopy copy;
  final String language;
  final Set<String> selectedCodes;
  final ValueChanged<String> onSelectDepartment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: copy.careCategories,
          trailing: copy.pickOne,
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: departmentOptions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.8,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            final department = departmentOptions[index];
            return _DepartmentCard(
              label: department.labelFor(language),
              icon: department.icon,
              selected: selectedCodes.contains(department.searchCode),
              onTap: () => onSelectDepartment(department.searchCode),
            );
          },
        ),
      ],
    );
  }
}

class _DepartmentTabBar extends StatelessWidget {
  const _DepartmentTabBar({
    required this.language,
    required this.selectedDepartmentCode,
    required this.onChanged,
  });

  final String language;
  final String selectedDepartmentCode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final department in departmentOptions) ...[
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(
                  department.icon,
                  size: 18,
                  color: selectedDepartmentCode == department.code
                      ? const Color(0xFF003D36)
                      : const Color(0xFF64748B),
                ),
                label: Text(department.labelFor(language)),
                selected: selectedDepartmentCode == department.code,
                onSelected: (_) => onChanged(department.code),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SymptomCardGrid extends StatelessWidget {
  const _SymptomCardGrid({
    required this.symptoms,
    required this.language,
    required this.selectedSymptoms,
    required this.onToggle,
  });

  final List<AppSymptom> symptoms;
  final String language;
  final Set<String> selectedSymptoms;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: symptoms.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.86,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final symptom = symptoms[index];
        return _SymptomCard(
          symptom: symptom,
          label: symptom.labelFor(language),
          selected: selectedSymptoms.contains(symptom.code),
          onTap: () => onToggle(symptom.code),
        );
      },
    );
  }
}

class _SymptomCard extends StatelessWidget {
  const _SymptomCard({
    required this.symptom,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppSymptom symptom;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = _departmentAccent(symptom.departmentCode);
    final iconColor = selected ? Colors.white : accent;
    final iconBackground = selected ? accent : accent.withValues(alpha: 0.12);

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.12) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? accent : const Color(0xFFE2E8F0),
            width: selected ? 2 : 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A0F172A),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    symptom.icon,
                    color: iconColor,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF0F172A),
                    fontWeight: FontWeight.w900,
                    height: 1.18,
                  ),
                ),
              ],
            ),
            if (selected)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 15,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Color _departmentAccent(String departmentCode) {
  switch (departmentCode) {
    case 'dentistry':
      return const Color(0xFFFF6B35);
    case 'internal_medicine':
      return const Color(0xFF2563EB);
    case 'ophthalmology':
      return const Color(0xFF0F766E);
    case 'dermatology':
      return const Color(0xFFE11D48);
    case 'ent':
      return const Color(0xFF7C3AED);
    case 'orthopedics':
      return const Color(0xFFCA8A04);
    default:
      return const Color(0xFF00A896);
  }
}

class _DepartmentCard extends StatelessWidget {
  const _DepartmentCard({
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
        _SectionHeader(
            title: copy.nearbyHospitals, trailing: copy.tapForDetail),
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

  String _pick({
    required String en,
    required String ko,
    required String zh,
    required String ja,
  }) {
    switch (language) {
      case 'ko':
        return ko;
      case 'zh':
        return zh;
      case 'ja':
        return ja;
      default:
        return en;
    }
  }

  String get careCategories => _pick(
        en: 'Care categories',
        ko: '\uC9C4\uB8CC\uACFC',
        zh: '\u5C31\u8BCA\u79D1\u5BA4',
        ja: '\u8A3A\u7642\u79D1',
      );

  String get searchMethod => _pick(
        en: 'Search by',
        ko: '\uAC80\uC0C9 \uBC29\uC2DD',
        zh: '\u641C\u7D22\u65B9\u5F0F',
        ja: '\u691C\u7D22\u65B9\u6CD5',
      );

  String get pickOne => _pick(
        en: 'Pick one',
        ko: '\uD558\uB098 \uC120\uD0DD',
        zh: '\u9009\u62E9\u4E00\u9879',
        ja: '\u3072\u3068\u3064\u9078\u629E',
      );

  String get bySymptoms => _pick(
        en: 'Symptoms',
        ko: '\uC99D\uC0C1',
        zh: '\u75C7\u72B6',
        ja: '\u75C7\u72B6',
      );

  String get byDepartments => _pick(
        en: 'Departments',
        ko: '\uC9C4\uB8CC\uACFC',
        zh: '\u79D1\u5BA4',
        ja: '\u8A3A\u7642\u79D1',
      );

  String get symptoms => _pick(
        en: 'Symptoms',
        ko: '\uC99D\uC0C1',
        zh: '\u75C7\u72B6',
        ja: '\u75C7\u72B6',
      );

  String get maxThree => _pick(
        en: 'Max 3',
        ko: '\uCD5C\uB300 3\uAC1C',
        zh: '\u6700\u591A 3 \u4E2A',
        ja: '\u6700\u59273\u3064',
      );

  String get distance => _pick(
        en: 'Distance',
        ko: '\uAC70\uB9AC\uC21C',
        zh: '\u6309\u8DDD\u79BB',
        ja: '\u8DDD\u96E2\u9806',
      );

  String get price => _pick(
        en: 'Price',
        ko: '\uAC00\uACA9\uC21C',
        zh: '\u6309\u4EF7\u683C',
        ja: '\u4FA1\u683C\u9806',
      );

  String get findHospitals => _pick(
        en: 'Find hospitals',
        ko: '\uBCD1\uC6D0 \uCC3E\uAE30',
        zh: '\u67E5\u627E\u533B\u9662',
        ja: '\u75C5\u9662\u3092\u63A2\u3059',
      );

  String get findingHospitals => _pick(
        en: 'Finding hospitals',
        ko: '\uBCD1\uC6D0 \uCC3E\uB294 \uC911',
        zh: '\u6B63\u5728\u67E5\u627E\u533B\u9662',
        ja: '\u75C5\u9662\u3092\u691C\u7D22\u4E2D',
      );

  String get nearbyHospitals => _pick(
        en: 'Nearby hospitals',
        ko: '\uC8FC\uBCC0 \uBCD1\uC6D0',
        zh: '\u9644\u8FD1\u533B\u9662',
        ja: '\u8FD1\u304F\u306E\u75C5\u9662',
      );

  String get tapForDetail => _pick(
        en: 'Tap for detail',
        ko: '\uC0C1\uC138 \uBCF4\uAE30',
        zh: '\u70B9\u51FB\u67E5\u770B\u8BE6\u60C5',
        ja: '\u8A73\u7D30\u3092\u8868\u793A',
      );

  String get selectSymptoms => _pick(
        en: 'Select symptoms or a department to see nearby hospitals.',
        ko: '\uC99D\uC0C1\uC774\uB098 \uC9C4\uB8CC\uACFC\uB97C \uC120\uD0DD\uD558\uBA74 \uC8FC\uBCC0 \uBCD1\uC6D0\uC774 \uD45C\uC2DC\uB429\uB2C8\uB2E4.',
        zh: '\u9009\u62E9\u75C7\u72B6\u6216\u79D1\u5BA4\u540E\u5C06\u663E\u793A\u9644\u8FD1\u533B\u9662\u3002',
        ja: '\u75C7\u72B6\u307E\u305F\u306F\u8A3A\u7642\u79D1\u3092\u9078\u3076\u3068\u8FD1\u304F\u306E\u75C5\u9662\u304C\u8868\u793A\u3055\u308C\u307E\u3059\u3002',
      );

  String get noHospitals => _pick(
        en: 'No hospitals found for the selected symptoms.',
        ko: '\uC120\uD0DD\uD55C \uC99D\uC0C1\uC5D0 \uB9DE\uB294 \uBCD1\uC6D0\uC744 \uCC3E\uC9C0 \uBABB\uD588\uC2B5\uB2C8\uB2E4.',
        zh: '\u672A\u627E\u5230\u4E0E\u6240\u9009\u75C7\u72B6\u76F8\u7B26\u7684\u533B\u9662\u3002',
        ja: '\u9078\u629E\u3057\u305F\u75C7\u72B6\u306B\u5408\u3046\u75C5\u9662\u304C\u898B\u3064\u304B\u308A\u307E\u305B\u3093\u3002',
      );

  String get couldNotLoad => _pick(
        en: 'Could not load hospitals',
        ko: '\uBCD1\uC6D0\uC744 \uBD88\uB7EC\uC624\uC9C0 \uBABB\uD588\uC2B5\uB2C8\uB2E4',
        zh: '\u65E0\u6CD5\u52A0\u8F7D\u533B\u9662',
        ja: '\u75C5\u9662\u60C5\u5831\u3092\u8AAD\u307F\u8FBC\u3081\u307E\u305B\u3093',
      );

  String get tryAgain => _pick(
        en: 'Try again',
        ko: '\uB2E4\uC2DC \uC2DC\uB3C4',
        zh: '\u91CD\u8BD5',
        ja: '\u518D\u8A66\u884C',
      );

  String get bannerTitle => _pick(
        en: 'Clinic finder for Korea',
        ko: '\uD55C\uAD6D \uBCD1\uC6D0 \uCC3E\uAE30',
        zh: '\u97E9\u56FD\u533B\u9662\u641C\u7D22',
        ja: '\u97D3\u56FD\u306E\u75C5\u9662\u63A2\u3057',
      );

  String get bannerSubtitle => _pick(
        en: 'Nearby care, mapped by symptom and price guide.',
        ko: '\uC99D\uC0C1\uACFC \uC608\uC0C1 \uC9C4\uB8CC\uBE44 \uAE30\uC900\uC73C\uB85C \uAC00\uAE4C\uC6B4 \uBCD1\uC6D0\uC744 \uCC3E\uC2B5\uB2C8\uB2E4.',
        zh: '\u6839\u636E\u75C7\u72B6\u548C\u9884\u4F30\u8D39\u7528\u67E5\u627E\u9644\u8FD1\u533B\u9662\u3002',
        ja: '\u75C7\u72B6\u3068\u8CBB\u7528\u76EE\u5B89\u3067\u8FD1\u304F\u306E\u75C5\u9662\u3092\u63A2\u3057\u307E\u3059\u3002',
      );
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
