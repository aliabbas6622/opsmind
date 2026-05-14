import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';
import '../providers/pipeline_provider.dart';

class SystemStateDashboard extends StatelessWidget {
  const SystemStateDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PipelineProvider>();
    final before = provider.metricsBefore;
    final after = provider.metricsAfter;

    if (before == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "OPERATIONAL STATE TRANSITION",
                style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 2, color: AppColors.accent2),
              ),
              Icon(LucideIcons.arrowRightLeft, size: 16, color: AppColors.accent1),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              _buildMetricTile(context, "RISK SCORE", before.riskScore, after?.riskScore, LucideIcons.shieldAlert, isInverse: true),
              _buildMetricTile(context, "DELIVERY ETA", _parseEta(before.deliveryEta), after != null ? _parseEta(after.deliveryEta) : null, LucideIcons.truck, suffix: 'h'),
              _buildMetricTile(context, "INVENTORY", before.inventoryLevel.toDouble(), after?.inventoryLevel.toDouble(), LucideIcons.package),
              _buildMetricTile(context, "EFFICIENCY", before.costEfficiency, after?.costEfficiency, LucideIcons.barChart, suffix: '%'),
            ],
          ),
        ],
      ),
    );
  }

  double _parseEta(String eta) => double.tryParse(eta.replaceAll('h', '')) ?? 0.0;

  Widget _buildMetricTile(BuildContext context, String label, double beforeVal, double? afterVal, IconData icon, {bool isInverse = false, String suffix = ''}) {
    bool isImproved = false;
    if (afterVal != null) {
      isImproved = isInverse ? afterVal < beforeVal : afterVal > beforeVal;
    }

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(label, style: Theme.of(context).textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                beforeVal.toStringAsFixed(beforeVal == beforeVal.toInt() ? 0 : 1) + suffix,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textSecondary.withValues(alpha: 0.5),
                  fontSize: 18,
                ),
              ),
              if (afterVal != null) ...[
                const SizedBox(width: 12),
                Icon(LucideIcons.chevronRight, size: 14, color: AppColors.textSecondary.withValues(alpha: 0.3)),
                const SizedBox(width: 12),
                Text(
                  afterVal.toStringAsFixed(afterVal == afterVal.toInt() ? 0 : 1) + suffix,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontSize: 24,
                    color: isImproved ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
