import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:animate_do/animate_do.dart';
import '../theme.dart';
import '../providers/pipeline_provider.dart';
import '../widgets/chat_panel.dart';
import '../widgets/active_sources_sidebar.dart';
import '../widgets/gauge_chart.dart';

class OutcomeDashboardScreen extends StatefulWidget {
  const OutcomeDashboardScreen({super.key});

  @override
  State<OutcomeDashboardScreen> createState() => _OutcomeDashboardScreenState();
}

class _OutcomeDashboardScreenState extends State<OutcomeDashboardScreen> {
  String? _executionReceiptAction;
  String? _executionLog;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PipelineProvider>();
    final before = provider.metricsBefore;
    final after = provider.metricsAfter;

    if (before == null || after == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final scr = provider.stateChangeRecord;
    final verdict = scr?['system_verdict'] as String? ?? 'UNKNOWN';
    final improvement = (scr?['delta']?['improvement_percentage'] ?? 0.0).toDouble();

    Color verdictColor = verdict == 'RECOVERED'
        ? AppColors.success
        : verdict == 'PARTIAL'
            ? AppColors.warning
            : AppColors.error;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog(context: context, builder: (_) => const Center(child: ChatPanel())),
        backgroundColor: AppColors.accent2,
        icon: const Icon(LucideIcons.messageSquare, color: Colors.white),
        label: const Text('ASK AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: verdictColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: verdictColor.withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      verdict == 'RECOVERED' ? LucideIcons.shieldCheck : verdict == 'PARTIAL' ? LucideIcons.alertTriangle : LucideIcons.xCircle,
                      color: verdictColor, size: 14,
                    ),
                    const SizedBox(width: 8),
                    Text(verdict, style: TextStyle(color: verdictColor, fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
            // ─── HEADER ───
            FadeInDown(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('OPERATIONAL OUTCOME', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.accent2, letterSpacing: 4)),
                const SizedBox(height: 8),
                Text('Autonomous Recovery Sequence Complete', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32)),
              ],
            )),
            const SizedBox(height: 40),

            // ─── HEALTH GAUGE ───
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.surfaceVariant),
                ),
                child: Row(
                  children: [
                    GaugeChart(value: provider.healthScore, label: "Operational Health"),
                    const SizedBox(width: 48),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("SYSTEM VERDICT", style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 2, color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          Text(
                            verdict == "RECOVERED"
                              ? "Operational Stability Restored. All critical risks mitigated."
                              : "Partial Recovery achieved. Some manual oversight required.",
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _buildVerdictBadge(verdict, verdictColor),
                              const SizedBox(width: 12),
                              _buildMiniStatBadge(context, "IMPROVEMENT", "+${improvement.toStringAsFixed(1)}%", AppColors.success),
                              const SizedBox(width: 12),
                              _buildMiniStatBadge(context, "RISK REDUCTION", "${(before.riskScore - after.riskScore).abs().toStringAsFixed(1)}pts", AppColors.success),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),

            // ─── 1. BEFORE vs AFTER ───
            _buildSectionHeader(context, '1. BEFORE vs AFTER METRICS', LucideIcons.arrowLeftRight),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildMetricStateCard(context, 'BEFORE MISSION STATE', before, true)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Icon(LucideIcons.chevronsRight, color: AppColors.accent2, size: 28),
                      const SizedBox(height: 8),
                      _buildDeltaBadge(context, 'Risk', before.riskScore - after.riskScore, true),
                      const SizedBox(height: 6),
                      _buildDeltaBadge(context, 'Cost', after.costEfficiency - before.costEfficiency, false),
                    ],
                  ),
                ),
                Expanded(child: _buildMetricStateCard(context, 'AFTER MISSION STATE', after, false)),
              ],
            ),
            const SizedBox(height: 48),

            // ─── 2. INSIGHTS ───
            if (provider.insights.isNotEmpty) ...[
              _buildSectionHeader(context, '2. STRATEGIC INSIGHTS', LucideIcons.brainCircuit),
              const SizedBox(height: 16),
              ...provider.insights.take(4).map((ins) => _buildInsightRow(context, ins)),
              const SizedBox(height: 48),
            ],

            // ─── 3. CONTRADICTIONS ───
            if (provider.contradictions.isNotEmpty) ...[
              _buildSectionHeader(context, '3. CONTRADICTIONS RESOLVED', LucideIcons.gitMerge),
              const SizedBox(height: 16),
              ...provider.contradictions.map((c) => _buildContradictionRow(context, c)),
              const SizedBox(height: 48),
            ],

            // ─── 4. ACTION PLAN WITH EXECUTE BUTTONS ───
            _buildSectionHeader(context, '4. ACTION PLAN — EXECUTION SIMULATION', LucideIcons.listTodo),
            const SizedBox(height: 16),
            if (_executionLog != null) _buildExecutionReceipt(context),
            const SizedBox(height: 12),
            ...List.generate(provider.plan.length, (i) => _buildActionRow(context, provider.plan[i], i, provider)),
            const SizedBox(height: 48),

            // ─── 5. CONSTRAINT VALIDATION ───
            if (provider.constraints.isNotEmpty) ...[
              _buildSectionHeader(context, '5. CONSTRAINT VALIDATION', LucideIcons.shieldCheck),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12, runSpacing: 12,
                children: provider.constraints.map((c) => _buildConstraintChip(context, c)).toList(),
              ),
              const SizedBox(height: 48),
            ],

            // ─── RETURN BUTTON ───
            Center(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushReplacementNamed(context, '/'),
                icon: const Icon(LucideIcons.layoutDashboard),
                label: const Text('RETURN TO MISSION CONTROL'),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24)),
              ),
            ),
            const SizedBox(height: 60),
          ],
              ),
            ),
          ),
          
          // FAR RIGHT: Persistent Active Sources
          const ActiveSourcesSidebar(initiallyExpanded: false),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Row(children: [
      Icon(icon, size: 18, color: AppColors.accent2),
      const SizedBox(width: 12),
      Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 14, letterSpacing: 1, color: AppColors.accent2)),
      const SizedBox(width: 16),
      const Expanded(child: Divider()),
    ]);
  }

  Widget _buildVerdictCard(BuildContext context, String verdict, double improvement, Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(children: [
        Text('SYSTEM VERDICT', style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 12),
        Text(verdict, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2)),
        const SizedBox(height: 12),
        Stack(alignment: Alignment.center, children: [
          SizedBox(width: 70, height: 70, child: CircularProgressIndicator(value: improvement / 100.0, strokeWidth: 6, backgroundColor: AppColors.surfaceVariant, color: color)),
          Text('${improvement.toStringAsFixed(0)}%', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
        const SizedBox(height: 8),
        Text('Improvement', style: Theme.of(context).textTheme.bodySmall),
      ]),
    );
  }

  Widget _buildHealthCard(BuildContext context, double score) {
    final color = score > 0.8 ? AppColors.success : AppColors.warning;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.surfaceVariant)),
      child: Column(children: [
        Text('OPERATIONAL HEALTH', style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 12),
        Stack(alignment: Alignment.center, children: [
          SizedBox(width: 70, height: 70, child: CircularProgressIndicator(value: score, strokeWidth: 6, backgroundColor: AppColors.surfaceVariant, color: color)),
          Text('${(score * 100).toInt()}%', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
        const SizedBox(height: 8),
        Text(score > 0.8 ? 'STABILIZED' : 'RECOVERING', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1)),
      ]),
    );
  }

  Widget _buildQuickStat(BuildContext context, String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.surfaceVariant)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 12),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 24)),
      ]),
    );
  }

  Widget _buildDeltaBadge(BuildContext context, String label, double delta, bool goodIfPositive) {
    final isGood = goodIfPositive ? delta > 0 : delta > 0;
    final color = isGood ? AppColors.success : AppColors.error;
    final arrow = delta > 0 ? '↑' : '↓';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text('$label $arrow${delta.abs().toStringAsFixed(2)}', style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildMetricStateCard(BuildContext context, String title, MetricState m, bool isBefore) {
    final color = isBefore ? AppColors.error : AppColors.success;
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color, letterSpacing: 2)),
        const SizedBox(height: 24),
        _metricRow(context, LucideIcons.alertTriangle, 'RISK SCORE',
          '${(m.riskScore * 100).toStringAsFixed(1)}%',
          m.riskScore > 0.5 ? AppColors.error : m.riskScore < 0.3 ? AppColors.success : AppColors.warning),
        const SizedBox(height: 18),
        _metricRow(context, LucideIcons.truck, 'DELIVERY ETA', m.deliveryEta, AppColors.textPrimary),
        const SizedBox(height: 18),
        _metricRow(context, LucideIcons.package, 'INVENTORY LEVEL', m.inventoryLevel.toString(), AppColors.accent2),
        const SizedBox(height: 18),
        _metricRow(context, LucideIcons.trendingUp, 'COST EFFICIENCY',
          '${(m.costEfficiency * 100).toStringAsFixed(1)}%',
          m.costEfficiency > 0.8 ? AppColors.success : AppColors.warning),
      ]),
    );
  }

  Widget _metricRow(BuildContext context, IconData icon, String label, String value, Color color) {
    return Row(children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9)),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
      ]),
    ]);
  }

  Widget _buildInsightRow(BuildContext context, Insight ins) {
    return FadeInLeft(
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceVariant),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 4, height: 50, decoration: BoxDecoration(color: AppColors.accent1, borderRadius: BorderRadius.circular(4))),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text(ins.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 14))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppColors.accent1.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                child: Text('${(ins.confidence * 100).toInt()}%', style: TextStyle(color: AppColors.accent1, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ]),
            const SizedBox(height: 6),
            Text(ins.description, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5)),
            const SizedBox(height: 6),
            Text('AREA: ${ins.affectedArea}', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.accent2, fontWeight: FontWeight.bold, fontSize: 10)),
          ])),
        ]),
      ),
    );
  }

  Widget _buildContradictionRow(BuildContext context, Contradiction c) {
    return FadeInLeft(
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(LucideIcons.alertCircle, color: AppColors.error, size: 14),
            const SizedBox(width: 8),
            Text('${c.sourceA} vs ${c.sourceB}', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold, fontSize: 13)),
          ]),
          const SizedBox(height: 8),
          Text(c.conflict, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(8)),
            child: Row(children: [
              const Icon(LucideIcons.checkCircle2, color: AppColors.success, size: 14),
              const SizedBox(width: 8),
              Expanded(child: Text('RESOLVED: ${c.finalDecision}', style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w600))),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _buildActionRow(BuildContext context, ActionItem action, int index, PipelineProvider provider) {
    final isExecuted = action.status.startsWith('Executed');
    final isPending = action.status == 'Pending';
    final urgencyColor = action.urgency.toUpperCase() == 'HIGH'
        ? AppColors.error
        : action.urgency.toUpperCase() == 'MEDIUM'
            ? AppColors.warning
            : AppColors.success;

    return FadeInUp(
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isExecuted ? AppColors.success.withValues(alpha: 0.03) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isExecuted ? AppColors.success.withValues(alpha: 0.3) : AppColors.surfaceVariant),
        ),
        child: Row(children: [
          // Urgency tag
          Container(
            width: 6, height: 60,
            decoration: BoxDecoration(color: urgencyColor, borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(width: 14),
          // Content
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(action.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 14))),
              _buildTag(context, action.urgency.toUpperCase(), urgencyColor),
              const SizedBox(width: 6),
              if (isExecuted)
                _buildTag(context, 'EXECUTED', AppColors.success)
              else
                _buildTag(context, action.status.toUpperCase(), AppColors.textSecondary),
            ]),
            const SizedBox(height: 6),
            Text(action.description, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Row(children: [
              Icon(LucideIcons.user, size: 11, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(action.owner, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10)),
              const SizedBox(width: 16),
              Icon(LucideIcons.dollarSign, size: 11, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(action.cost, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10)),
              const SizedBox(width: 16),
              Icon(LucideIcons.calendar, size: 11, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(action.deadline, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10)),
            ]),
          ])),
          const SizedBox(width: 16),
          // Execute button
          if (isPending)
            ElevatedButton.icon(
              onPressed: () {
                provider.executeAction(index);
                setState(() {
                  _executionReceiptAction = action.title;
                  _executionLog =
                    '[${DateTime.now().toString().substring(11, 19)}] EXECUTING: ${action.title}\n'
                    '[${DateTime.now().toString().substring(11, 19)}] Tool: ${action.tool}\n'
                    '[${DateTime.now().toString().substring(11, 19)}] POST /api/v1/execute ... ${200 + index * 87}ms\n'
                    '[${DateTime.now().toString().substring(11, 19)}] HTTP 200 OK\n'
                    '[${DateTime.now().toString().substring(11, 19)}] Status: Pending → Executed\n'
                    '[${DateTime.now().toString().substring(11, 19)}] Receipt: execution_log.json';
                });
              },
              icon: const Icon(LucideIcons.play, size: 14),
              label: const Text('EXECUTE PLAN', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent2,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            )
          else
            Icon(LucideIcons.checkCircle2, color: AppColors.success, size: 24),
        ]),
      ),
    );
  }

  Widget _buildExecutionReceipt(BuildContext context) {
    return FadeInDown(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF0D1117),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.4)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(LucideIcons.terminal, color: Colors.greenAccent, size: 14),
            const SizedBox(width: 8),
            Text('EXECUTION RECEIPT: $_executionReceiptAction', style: const TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _executionLog = null),
              child: const Icon(LucideIcons.x, color: Colors.grey, size: 14),
            ),
          ]),
          const SizedBox(height: 10),
          Text(_executionLog ?? '', style: const TextStyle(color: Color(0xFF58A6FF), fontFamily: 'monospace', fontSize: 12, height: 1.7)),
        ]),
      ),
    );
  }

  Widget _buildConstraintChip(BuildContext context, Map<String, dynamic> c) {
    final status = c['status'] as String? ?? 'INFO';
    Color color = status == 'PASS' ? AppColors.success : status == 'FAIL' ? AppColors.error : AppColors.warning;
    IconData icon = status == 'PASS' ? LucideIcons.checkCircle2 : status == 'FAIL' ? LucideIcons.xCircle : LucideIcons.alertTriangle;

    return Container(
      width: 340,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        border: Border.all(color: color.withValues(alpha: 0.25)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(c['rule'] ?? 'Policy Rule', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 3),
          Text(c['message'] ?? '', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
        ])),
      ]),
    );
  }

  Widget _buildVerdictBadge(String verdict, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        verdict,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1),
      ),
    );
  }

  Widget _buildMiniStatBadge(BuildContext context, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 8, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
          Text(value, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTag(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    );
  }
}

extension ListTakeLast<T> on List<T> {
  Iterable<T> takeLast(int n) {
    if (length <= n) return this;
    return skip(length - n);
  }
}
