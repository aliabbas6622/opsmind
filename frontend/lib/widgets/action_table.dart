import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';
import '../providers/pipeline_provider.dart';

class ActionDecisionTable extends StatelessWidget {
  const ActionDecisionTable({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PipelineProvider>();
    final plan = provider.plan;

    if (plan.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "RANKED OPERATIONAL ACTIONS",
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 2, color: AppColors.accent2),
                ),
                Icon(LucideIcons.listOrdered, size: 16, color: AppColors.accent1),
              ],
            ),
          ),
          const Divider(height: 1),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(3),
              1: FlexColumnWidth(1.2),
              2: FlexColumnWidth(1.2),
              3: FlexColumnWidth(1.2),
              4: FlexColumnWidth(1.5),
              5: FlexColumnWidth(1.5),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(color: AppColors.background.withValues(alpha: 0.5)),
                children: [
                  _buildHeaderCell(context, "ACTION CHAIN"),
                  _buildHeaderCell(context, "OWNER"),
                  _buildHeaderCell(context, "DEADLINE"),
                  _buildHeaderCell(context, "SUCCESS %"),
                  _buildHeaderCell(context, "URGENCY"),
                  _buildHeaderCell(context, "STATUS"),
                ],
              ),
              ...plan.map((item) => TableRow(
                children: [
                  _buildActionCell(context, item),
                  _buildTextCell(context, item.owner),
                  _buildTextCell(context, item.deadline),
                  _buildProbabilityCell(context, item.successProbability),
                  _buildUrgencyCell(context, item.urgency),
                  _buildStatusCell(context, item.status),
                ],
              )),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 9),
      ),
    );
  }

  Widget _buildActionCell(BuildContext context, ActionItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 13)),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(LucideIcons.terminal, size: 10, color: AppColors.accent1),
              const SizedBox(width: 6),
              Text(item.tool, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.accent1, fontSize: 9)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUrgencyCell(BuildContext context, String urgency) {
    Color color = urgency == "Critical" ? AppColors.error : AppColors.warning;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Row(
        children: [
          Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
          const SizedBox(width: 8),
          Text(urgency, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }



  Widget _buildStatusCell(BuildContext context, String status) {
    bool isDone = status.contains("Executed");
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isDone ? AppColors.success.withValues(alpha: 0.1) : AppColors.surfaceVariant.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: isDone ? AppColors.success.withValues(alpha: 0.3) : AppColors.surfaceVariant.withValues(alpha: 0.5)),
        ),
        child: Text(
          status.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: isDone ? AppColors.success : AppColors.textSecondary,
            fontSize: 8,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildTextCell(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
      ),
    );
  }

  Widget _buildProbabilityCell(BuildContext context, double prob) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Text(
        "${(prob * 100).toInt()}%",
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: prob > 0.8 ? AppColors.success : AppColors.warning,
        ),
      ),
    );
  }
}
