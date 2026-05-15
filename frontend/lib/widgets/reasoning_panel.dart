import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:animate_do/animate_do.dart';
import '../theme.dart';
import '../providers/pipeline_provider.dart';
import 'system_state_dashboard.dart';
import 'typing_text.dart';
import 'action_table.dart';

class ReasoningPanel extends StatelessWidget {
  const ReasoningPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PipelineProvider>();

    if (provider.currentStep < 1) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 80),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accent1.withValues(alpha: 0.2), width: 2),
                ),
                child: Icon(LucideIcons.loader2, size: 48, color: AppColors.accent1),
              ),
              const SizedBox(height: 32),
              Text(
                "ESTABLISHING MISSION CONTROL LINK...",
                style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              if (provider.logs.isNotEmpty)
                FadeInUp(
                  child: Container(
                    width: 500,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.surfaceVariant),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ...provider.logs.take(8).map((log) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Icon(LucideIcons.terminal, size: 12, color: AppColors.accent2),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  log.message,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: log.status == 'error' ? AppColors.error : AppColors.textPrimary,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 32),
          const SystemStateDashboard(),
          const SizedBox(height: 48),
          
          // 1. INPUT SUMMARY
          _buildSectionHeader(context, 'INPUT SUMMARY', LucideIcons.database),
          const SizedBox(height: 16),
          _buildInputSummary(context, provider),
          const SizedBox(height: 48),

          // 2. CONTRADICTION DETECTION
          if (provider.contradictions.isNotEmpty) ...[
            _buildSectionHeader(context, 'CONTRADICTION DETECTION', LucideIcons.alertTriangle),
            const SizedBox(height: 16),
            ...provider.contradictions.map((c) => _buildContradictionCard(context, c)),
            const SizedBox(height: 48),
          ],

          // 3. CONSTRAINTS VALIDATION
          if (provider.currentStep >= 6) ...[
            _buildSectionHeader(context, 'POLICY CONSTRAINT VALIDATION', LucideIcons.shieldCheck),
            const SizedBox(height: 16),
            _buildConstraintSection(context, provider.constraints),
            const SizedBox(height: 48),
          ],

          // 3. INSIGHT EXTRACTION
          _buildSectionHeader(context, 'INSIGHT EXTRACTION', LucideIcons.brainCircuit),
          const SizedBox(height: 16),
          if (provider.insights.isEmpty) 
            _buildProcessingPlaceholder(context, "Analyzing signal clusters...")
          else
            ...provider.insights.map((insight) => _buildInsightCard(context, insight)),
          const SizedBox(height: 48),

          // 4. IMPACT ANALYSIS
          if (provider.currentStep >= 4) ...[
            _buildSectionHeader(context, 'IMPACT ANALYSIS', LucideIcons.trendingUp),
            const SizedBox(height: 16),
            _buildImpactCard(context, provider.impactAnalysis),
            const SizedBox(height: 48),
          ],

          // 5. ACTION GENERATION
          if (provider.currentStep >= 5) ...[
            _buildSectionHeader(context, 'ACTION CHAIN GENERATION', LucideIcons.listTodo),
            const SizedBox(height: 16),
            const ActionDecisionTable(),
            const SizedBox(height: 48),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'OPERATIONAL INTELLIGENCE REPORT',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 2),
        ),
        const SizedBox(height: 8),
        Text(
          'Autonomous Decision Support System',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 24),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.accent2),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontSize: 14,
            letterSpacing: 1,
            color: AppColors.accent2,
          ),
        ),
        const SizedBox(width: 16),
        const Expanded(child: Divider()),
      ],
    );
  }

  Widget _buildInputSummary(BuildContext context, PipelineProvider provider) {
    if (provider.rawInputData.isEmpty) return const SizedBox();
    
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: provider.rawInputData.entries.map((entry) {
        return Container(
          width: 300,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.surfaceVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SOURCE: ${entry.key.toUpperCase()}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const Icon(LucideIcons.checkCircle2, size: 14, color: AppColors.success),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                entry.value.length > 100 ? '${entry.value.substring(0, 100)}...' : entry.value,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildMiniBadge(context, 'CREDIBILITY', 'HIGH', AppColors.success),
                  const SizedBox(width: 8),
                  _buildMiniBadge(context, 'SYNC', 'LIVE', AppColors.accent1),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildContradictionCard(BuildContext context, Contradiction c) {
    return FadeInLeft(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.02),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.alertCircle, color: AppColors.error, size: 18),
                const SizedBox(width: 12),
                Text(
                  "CONFLICT DETECTED: ${c.sourceA} vs ${c.sourceB}",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 14, color: AppColors.error),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TypingText(text: c.conflict, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            Text(
              "RESOLUTION LOGIC:",
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(c.resolutionLogic, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.checkCircle2, color: AppColors.success, size: 16),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "FINAL DECISION: ${c.finalDecision}",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightCard(BuildContext context, Insight insight) {
    return FadeInUp(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceVariant),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 4,
                decoration: const BoxDecoration(
                  color: AppColors.accent1,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            insight.title,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.accent1.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              "${(insight.confidence * 100).toInt()}% CONFIDENCE",
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.accent1, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TypingText(text: insight.description, style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("OPERATIONAL MEANING", style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 8, color: AppColors.textSecondary)),
                                const SizedBox(height: 4),
                                Text(insight.operationalMeaning, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("AFFECTED AREA", style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 8, color: AppColors.textSecondary)),
                                const SizedBox(height: 4),
                                Text(insight.affectedArea, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.accent2, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImpactCard(BuildContext context, String analysis) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.accent2.withValues(alpha: 0.05),
        border: Border.all(color: AppColors.accent2.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.barChart3, color: AppColors.accent2, size: 20),
              const SizedBox(width: 12),
              Text(
                "PROJECTED BUSINESS IMPACT",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 14, color: AppColors.accent2),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TypingText(
            text: analysis,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingPlaceholder(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceVariant, style: BorderStyle.none),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 16),
          Text(text, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildConstraintSection(BuildContext context, List<Map<String, dynamic>> constraints) {
    if (constraints.isEmpty) return _buildProcessingPlaceholder(context, "Validating organizational policies...");

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: constraints.map((c) {
        Color color = c['status'] == 'PASS' ? AppColors.success : (c['status'] == 'FAIL' ? AppColors.error : AppColors.warning);
        IconData icon = c['status'] == 'PASS' ? LucideIcons.checkCircle2 : (c['status'] == 'FAIL' ? LucideIcons.xCircle : LucideIcons.alertTriangle);
        
        return Container(
          width: 380,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.05),
            border: Border.all(color: color.withValues(alpha: 0.2)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c['rule'] ?? "Policy Rule", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 13, color: color)),
                    const SizedBox(height: 4),
                    Text(c['message'] ?? "", style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMiniBadge(BuildContext context, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 8)),
          const SizedBox(width: 4),
          Text(value, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 8, color: color)),
        ],
      ),
    );
  }
}
