import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/pipeline_provider.dart';

class BeforeAfterWidget extends StatelessWidget {
  final MetricState metricsBefore;
  final MetricState metricsAfter;
  final Map<String, dynamic>? stateChangeRecord;
  final List<ActionItem> plan;

  const BeforeAfterWidget({
    super.key,
    required this.metricsBefore,
    required this.metricsAfter,
    this.stateChangeRecord,
    required this.plan,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Metrics Comparison",
              style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 16),
            _buildComparisonCard(
              title: "Risk Score",
              beforeVal: "${(metricsBefore.riskScore * 100).toStringAsFixed(1)}%",
              afterVal: "${(metricsAfter.riskScore * 100).toStringAsFixed(1)}%",
              delta: metricsAfter.riskScore - metricsBefore.riskScore,
              isGoodIfLower: true,
              valueFormatter: (v) {
                if (v is double) return "${(v * 100).toStringAsFixed(1)}%";
                return v.toString();
              },
              colorLogic: (v) {
                if (v > 0.5) return Colors.redAccent;
                if (v < 0.3) return Colors.greenAccent;
                return Colors.orangeAccent;
              },
              beforeRaw: metricsBefore.riskScore,
              afterRaw: metricsAfter.riskScore,
            ),
            const SizedBox(height: 12),
            _buildComparisonCard(
              title: "Delivery ETA",
              beforeVal: metricsBefore.deliveryEta,
              afterVal: metricsAfter.deliveryEta,
              delta: 0.0, // Not applicable
              isGoodIfLower: true,
              beforeRaw: metricsBefore.deliveryEta,
              afterRaw: metricsAfter.deliveryEta,
            ),
            const SizedBox(height: 12),
            _buildComparisonCard(
              title: "Inventory Level",
              beforeVal: metricsBefore.inventoryLevel.toString(),
              afterVal: metricsAfter.inventoryLevel.toString(),
              delta: (metricsAfter.inventoryLevel - metricsBefore.inventoryLevel).toDouble(),
              isGoodIfLower: false,
              beforeRaw: metricsBefore.inventoryLevel.toDouble(),
              afterRaw: metricsAfter.inventoryLevel.toDouble(),
            ),
            const SizedBox(height: 12),
            _buildComparisonCard(
              title: "Cost Efficiency",
              beforeVal: "${(metricsBefore.costEfficiency * 100).toStringAsFixed(1)}%",
              afterVal: "${(metricsAfter.costEfficiency * 100).toStringAsFixed(1)}%",
              delta: metricsAfter.costEfficiency - metricsBefore.costEfficiency,
              isGoodIfLower: false,
              colorLogic: (v) {
                if (v > 0.8) return Colors.greenAccent;
                return Colors.orangeAccent;
              },
              beforeRaw: metricsBefore.costEfficiency,
              afterRaw: metricsAfter.costEfficiency,
            ),
            const SizedBox(height: 24),
            _buildExecutedActionsCard(),
            const SizedBox(height: 24),
            if (stateChangeRecord != null) _buildStateChangeCard(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonCard({
    required String title,
    required String beforeVal,
    required String afterVal,
    required double delta,
    required bool isGoodIfLower,
    Color Function(double)? colorLogic,
    String Function(dynamic)? valueFormatter,
    dynamic beforeRaw,
    dynamic afterRaw,
  }) {
    Color deltaColor = Colors.grey;
    IconData deltaIcon = Icons.remove;

    if (delta != 0.0) {
      bool isImprovement = isGoodIfLower ? delta < 0 : delta > 0;
      deltaColor = isImprovement ? Colors.greenAccent : Colors.redAccent;
      deltaIcon = delta < 0 ? Icons.arrow_downward : Icons.arrow_upward;
    }

    Color afterColor = Colors.white;
    if (colorLogic != null && afterRaw is double) {
      afterColor = colorLogic(afterRaw);
    }

    return Card(
      color: const Color(0xFF1E1E2C),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.inter(color: Colors.grey[400], fontSize: 14)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Before", style: GoogleFonts.inter(color: Colors.grey[600], fontSize: 12)),
                    Text(beforeVal, style: GoogleFonts.inter(color: Colors.grey[300], fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                if (delta != 0.0 || title == "Delivery ETA")
                  Column(
                    children: [
                      Icon(deltaIcon, color: deltaColor, size: 24),
                      if (delta != 0.0 && valueFormatter != null)
                        Text(valueFormatter(delta.abs()), style: GoogleFonts.inter(color: deltaColor, fontSize: 12, fontWeight: FontWeight.bold))
                      else if (delta != 0.0)
                        Text(delta.abs().toString(), style: GoogleFonts.inter(color: deltaColor, fontSize: 12, fontWeight: FontWeight.bold))
                    ],
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text("After", style: GoogleFonts.inter(color: Colors.grey[600], fontSize: 12)),
                    Text(afterVal, style: GoogleFonts.inter(color: afterColor, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExecutedActionsCard() {
    final executedActions = plan.where((a) => a.status == "Executed" || a.status == "Executed (Recovered)").toList();

    if (executedActions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Plan Execution",
          style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 12),
        ...executedActions.map((action) => Card(
              color: const Color(0xFF2A2A3D),
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.greenAccent),
                title: Text(action.title, style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.greenAccent.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text("EXECUTED", style: GoogleFonts.inter(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
            )),
      ],
    );
  }

  Widget _buildStateChangeCard() {
    final String verdict = stateChangeRecord!['system_verdict'] ?? "UNKNOWN";
    final double improvement = (stateChangeRecord!['delta']?['improvement_percentage'] ?? 0.0).toDouble();
    final List<dynamic> executedActionsList = stateChangeRecord!['actions_executed'] ?? [];

    Color verdictColor;
    switch (verdict) {
      case "RECOVERED":
        verdictColor = Colors.greenAccent;
        break;
      case "PARTIAL":
        verdictColor = Colors.orangeAccent;
        break;
      case "FAILED":
      default:
        verdictColor = Colors.redAccent;
        break;
    }

    return Card(
      color: const Color(0xFF1A1A24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: verdictColor.withValues(alpha: 0.5), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              "System State Verdict",
              style: GoogleFonts.inter(color: Colors.grey[400], fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              decoration: BoxDecoration(
                color: verdictColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: verdictColor),
              ),
              child: Text(
                verdict,
                style: GoogleFonts.inter(color: verdictColor, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2),
              ),
            ),
            const SizedBox(height: 32),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    value: improvement / 100.0,
                    backgroundColor: Colors.grey[800],
                    color: verdictColor,
                    strokeWidth: 8,
                  ),
                ),
                Column(
                  children: [
                    Text(
                      "${improvement.toStringAsFixed(1)}%",
                      style: GoogleFonts.inter(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "Improved",
                      style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
            if (executedActionsList.isNotEmpty) ...[
              const SizedBox(height: 32),
              const Divider(color: Colors.white10),
              const SizedBox(height: 16),
              Text(
                "Receipt: Executed Action Titles",
                style: GoogleFonts.inter(color: Colors.grey[400], fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              ...executedActionsList.map((action) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    child: Row(
                      children: [
                        const Icon(Icons.arrow_right, color: Colors.grey, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            action['title']?.toString() ?? "Unknown Action",
                            style: GoogleFonts.inter(color: Colors.grey[300], fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  )),
            ]
          ],
        ),
      ),
    );
  }
}
