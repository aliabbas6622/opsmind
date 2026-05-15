import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:animate_do/animate_do.dart';
import '../theme.dart';
import '../providers/pipeline_provider.dart';
import '../widgets/agent_graph.dart';
import '../widgets/reasoning_panel.dart';
import '../widgets/trace_panel.dart';
import '../widgets/chat_panel.dart';
import '../widgets/active_sources_sidebar.dart';

class PipelineScreen extends StatefulWidget {
  const PipelineScreen({super.key});

  @override
  State<PipelineScreen> createState() => _PipelineScreenState();
}
class _PipelineScreenState extends State<PipelineScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PipelineProvider>();
    final bool isFailure = provider.logs.any((l) => l.status == 'error') && provider.currentStep < 8;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          // LEFT PANEL: Agent Workflow Graph
          Container(
            width: 120,
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(right: BorderSide(color: AppColors.surfaceVariant)),
            ),
            child: const AgentGraph(),
          ),
          
          // MAIN CONTENT AREA
          Expanded(
            child: Column(
              children: [
                // Global Mission Header
                _buildMissionHeader(context, provider, isFailure),
                
                // CENTER & RIGHT PANELS
                Expanded(
                  child: Row(
                    children: [
                      // CENTER: Reasoning Feed
                      const Expanded(
                        flex: 3,
                        child: Padding(
                          padding: EdgeInsets.all(32.0),
                          child: ReasoningPanel(),
                        ),
                      ),
                      
                      // RIGHT: Execution Terminal
                      Container(
                        width: 400,
                        margin: const EdgeInsets.only(top: 32, bottom: 32, right: 32),
                        child: const OpsMindTracePanel(),
                      ),
                      
                      // FAR RIGHT: Persistent Active Sources
                      const ActiveSourcesSidebar(initiallyExpanded: false),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const Center(child: ChatPanel()),
          );
        },
        backgroundColor: AppColors.accent2,
        child: const Icon(LucideIcons.messageSquare, color: Colors.white),
      ),
    );
  }

  Widget _buildMissionHeader(BuildContext context, PipelineProvider provider, bool isFailure) {
    final bool isDone = provider.currentStep >= 9;
    final double riskPct = (provider.metricsBefore?.riskScore ?? 0) * 100;
    final int healthPct = (provider.healthScore * 100).toInt();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.surfaceVariant)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Icon(LucideIcons.activity, color: AppColors.accent2, size: 24),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MISSION CONTROL // ACTIVE SESSION',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 2),
                ),
                Text(
                  'OpsMind Autonomous Intelligence Core',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(width: 32),
            if (isDone || provider.currentStep >= 8)
              FadeInRight(
                child: Padding(
                  padding: const EdgeInsets.only(right: 24),
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/outcome'),
                    icon: const Icon(LucideIcons.barChart3, size: 16),
                    label: const Text('VIEW FINAL OUTCOME'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                  ),
                ),
              ),
            _buildStatusIndicator(provider, isFailure),
            const SizedBox(width: 24),
            _buildMetricBadge(context, 'RISK', '${riskPct.toStringAsFixed(0)}%', riskPct > 50 ? AppColors.error : AppColors.warning),
            const SizedBox(width: 12),
            _buildMetricBadge(context, 'HEALTH', '$healthPct%', AppColors.success),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(PipelineProvider provider, bool isFailure) {
    Color color = AppColors.accent1;
    String label = "PROCESSING";
    
    if (provider.currentStep >= 9) {
      color = AppColors.success;
      label = "COMPLETE";
    } else if (isFailure) {
      color = AppColors.error;
      label = "FAILOVER ACTIVE";
    } else if (provider.currentStep == 8) {
      color = AppColors.warning;
      label = "RECOVERY";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (provider.isLoading)
            const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2))
          else
            Icon(LucideIcons.shieldCheck, size: 14, color: color),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBadge(BuildContext context, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(width: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
