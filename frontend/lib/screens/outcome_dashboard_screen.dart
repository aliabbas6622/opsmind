import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:animate_do/animate_do.dart';
import '../theme.dart';
import '../providers/pipeline_provider.dart';

class OutcomeDashboardScreen extends StatelessWidget {
  const OutcomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PipelineProvider>();
    final before = provider.metricsBefore;
    final after = provider.metricsAfter;

    if (before == null || after == null) {
      return const Scaffold(body: Center(child: Text("Generating Final Report...")));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('EXECUTIVE MISSION REPORT', style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 2)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: Text(
                  "STATUS: CONTINUITY RESTORED",
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.success, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInDown(child: _buildSummaryHeader(context)),
            const SizedBox(height: 48),
            
            // 1. STATE COMPARISON
            Row(
              children: [
                Expanded(child: _buildStateCard(context, "BEFORE MISSION STATE", before, isBefore: true)),
                const SizedBox(width: 32),
                const Icon(LucideIcons.chevronsRight, color: AppColors.textSecondary, size: 32),
                const SizedBox(width: 32),
                Expanded(child: _buildStateCard(context, "AFTER MISSION STATE", after, isBefore: false)),
              ],
            ),
            const SizedBox(height: 48),

            // 2. MISSION METRICS & HEALTH
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      _buildMissionStatsRow(context, provider),
                      const SizedBox(height: 32),
                      _buildExecutionSummary(context, provider),
                    ],
                  ),
                ),
                const SizedBox(width: 32),
                Expanded(
                  child: Column(
                    children: [
                      _buildOperationalHealthCard(context, provider.healthScore),
                      const SizedBox(height: 32),
                      _buildCostSummaryCard(context, provider),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 64),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushReplacementNamed(context, '/'),
                icon: const Icon(LucideIcons.layoutDashboard),
                label: const Text('RETURN TO MISSION CONTROL'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'OPERATIONAL OUTCOME VISUALIZATION',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.accent2, letterSpacing: 4),
        ),
        const SizedBox(height: 8),
        Text(
          'Autonomous Recovery Sequence Complete',
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32),
        ),
      ],
    );
  }

  Widget _buildStateCard(BuildContext context, String title, MetricState metrics, {required bool isBefore}) {
    Color mainColor = isBefore ? AppColors.error : AppColors.success;
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: mainColor.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(color: mainColor.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: mainColor, letterSpacing: 2)),
          const SizedBox(height: 32),
          _buildStateItem(context, LucideIcons.alertTriangle, "STOCKOUT RISK", metrics.riskScore > 50 ? "HIGH" : "LOW", metrics.riskScore > 50 ? AppColors.error : AppColors.success),
          const SizedBox(height: 24),
          _buildStateItem(context, LucideIcons.truck, "DELIVERY DELAY", metrics.deliveryEta, metrics.riskScore > 50 ? AppColors.warning : AppColors.success),
          const SizedBox(height: 24),
          _buildStateItem(context, LucideIcons.shieldCheck, "SYSTEM CONFIDENCE", metrics.costEfficiency > 0.8 ? "OPTIMIZED" : "DEGRADED", metrics.costEfficiency > 0.8 ? AppColors.success : AppColors.warning),
        ],
      ),
    );
  }

  Widget _buildStateItem(BuildContext context, IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9)),
            const SizedBox(height: 4),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16, color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildMissionStatsRow(BuildContext context, PipelineProvider provider) {
    return Row(
      children: [
        _buildStatCard(context, "RISK MITIGATED", "${((provider.metricsBefore!.riskScore - provider.metricsAfter!.riskScore)).toInt().abs()}%", LucideIcons.shield, AppColors.success),
        const SizedBox(width: 24),
        _buildStatCard(context, "EXECUTION TIME", "4.2s", LucideIcons.zap, AppColors.accent1),
        const SizedBox(width: 24),
        _buildStatCard(context, "RECOVERY STEPS", "${provider.logs.where((l) => l.agent == "Recovery Agent").length}", LucideIcons.refreshCw, AppColors.accent2),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.surfaceVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 16),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 24, color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildExecutionSummary(BuildContext context, PipelineProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('REAL-TIME EXECUTION LOGS', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 14)),
          const SizedBox(height: 32),
          ...provider.logs.takeLast(6).map((log) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Text("[${log.timestamp.substring(11, 19)}]", style: Theme.of(context).textTheme.labelSmall?.copyWith(fontFamily: 'monospace')),
                const SizedBox(width: 16),
                Expanded(child: Text(log.message.toUpperCase(), style: Theme.of(context).textTheme.bodySmall?.copyWith(fontFamily: 'monospace', color: log.status == 'error' ? AppColors.error : AppColors.textPrimary))),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildOperationalHealthCard(BuildContext context, double score) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Column(
        children: [
          Text('OPERATIONAL HEALTH SCORE', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 32),
          SizedBox(
            height: 140,
            width: 140,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: score,
                  strokeWidth: 12,
                  backgroundColor: AppColors.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(score > 0.8 ? AppColors.success : AppColors.warning),
                ),
                Center(child: Text('${(score * 100).toInt()}%', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32))),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Text(score > 0.8 ? 'SYSTEM STABILIZED' : 'RECOVERING', style: TextStyle(color: score > 0.8 ? AppColors.success : AppColors.warning, fontWeight: FontWeight.bold, letterSpacing: 2)),
        ],
      ),
    );
  }

  Widget _buildCostSummaryCard(BuildContext context, PipelineProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('MISSION COST SUMMARY', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 24),
          ...provider.plan.take(3).map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(item.title, style: Theme.of(context).textTheme.bodySmall),
                Text(item.cost, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.accent2)),
              ],
            ),
          )),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("ESTIMATED TOTAL", style: TextStyle(fontWeight: FontWeight.bold)),
              Text("PKR 85.5K", style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.success)),
            ],
          ),
        ],
      ),
    );
  }
}

extension ListTakeLast<T> on List<T> {
  Iterable<T> takeLast(int n) {
    if (length <= n) return this;
    return skip(length - n);
  }
}
