import 'package:flutter/material.dart';

import '../../search/data/hospital_api_client.dart';
import '../../search/models/hospital_result.dart';

class HospitalDetailSheet extends StatefulWidget {
  const HospitalDetailSheet({
    super.key,
    required this.hospital,
  });

  final HospitalResult hospital;

  @override
  State<HospitalDetailSheet> createState() => _HospitalDetailSheetState();
}

class _HospitalDetailSheetState extends State<HospitalDetailSheet> {
  late final Future<HospitalResult> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = HospitalApiClient().fetchHospitalDetail(widget.hospital.id);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<HospitalResult>(
      future: _detailFuture,
      builder: (context, snapshot) {
        final hospital = snapshot.data ?? widget.hospital;
        return _HospitalDetailContent(
          hospital: hospital,
          isLoading: snapshot.connectionState == ConnectionState.waiting,
          errorMessage: snapshot.hasError ? snapshot.error.toString() : null,
        );
      },
    );
  }
}

class _HospitalDetailContent extends StatelessWidget {
  const _HospitalDetailContent({
    required this.hospital,
    required this.isLoading,
    required this.errorMessage,
  });

  final HospitalResult hospital;
  final bool isLoading;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.82,
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      hospital.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (isLoading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _DetailRow(
                icon: Icons.local_hospital_outlined,
                label: hospital.department,
              ),
              _DetailRow(
                icon: Icons.payments_outlined,
                label: hospital.priceRange ?? hospital.formattedPrice,
              ),
              _DetailRow(
                icon: Icons.dataset_outlined,
                label:
                    '${hospital.dataSourceLabel} / ${hospital.priceSourceLabel}',
              ),
              if (hospital.feeItems.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Treatment item prices (${hospital.feeItems.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                ...hospital.feeItems.map(
                  (item) => _FeeItemRow(item: item),
                ),
                const SizedBox(height: 8),
              ],
              _DetailRow(
                icon: Icons.place_outlined,
                label: hospital.address,
              ),
              _DetailRow(
                icon: Icons.call_outlined,
                label: hospital.phone,
              ),
              _DetailRow(
                icon: Icons.schedule_outlined,
                label: hospital.openingHours,
              ),
              if (hospital.languages.isNotEmpty)
                _DetailRow(
                  icon: Icons.translate_outlined,
                  label: hospital.languages.join(', ').toUpperCase(),
                ),
              if (errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  errorMessage!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color(0xFFB42318),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FeeItemRow extends StatelessWidget {
  const _FeeItemRow({required this.item});

  final TreatmentFeeItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitle = item.hospitalItemName.isEmpty
        ? item.sourceLabel
        : '${item.hospitalItemName} / ${item.sourceLabel}';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 20,
            color: Color(0xFF00A896),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF64748B),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 132),
            child: Text(
              item.formattedPrice,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: theme.textTheme.labelLarge?.copyWith(
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF00A896)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
