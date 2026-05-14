import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../providers/pipeline_provider.dart';

class OpsMindTracePanel extends StatefulWidget {
  const OpsMindTracePanel({super.key});

  @override
  State<OpsMindTracePanel> createState() => _OpsMindTracePanelState();
}

class _OpsMindTracePanelState extends State<OpsMindTracePanel> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(covariant OpsMindTracePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Auto-scroll to bottom on new logs
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PipelineProvider>();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1917), // Deep terminal dark
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Terminal Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.terminal, size: 14, color: AppColors.accent1),
                const SizedBox(width: 12),
                Text(
                  'LIVE EXECUTION TERMINAL',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.accent1,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                _buildStatusDot(provider.isLoading),
              ],
            ),
          ),
          // Terminal Content
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: provider.logs.length + provider.traces.length,
              itemBuilder: (context, index) {
                // Combine logs and traces for a unified timeline
                if (index < provider.logs.length) {
                  return _buildLogEntry(context, provider.logs[index]);
                } else {
                  return _buildTraceEntry(context, provider.traces[index - provider.logs.length]);
                }
              },
            ),
          ),
          // Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.02),
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
            ),
            child: Text(
              'SESSION: OPS_0042 // KERNEL: STABLE // AUTH: VERIFIED',
              style: GoogleFonts.manrope(
                fontSize: 8,
                color: Colors.white.withValues(alpha: 0.3),
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogEntry(BuildContext context, AgentLog log) {
    final timestamp = log.timestamp.split('T').last.split('.').first;
    Color statusColor = Colors.white70;
    if (log.status == 'error') statusColor = AppColors.error;
    if (log.status == 'success') statusColor = AppColors.success;
    if (log.status == 'warning') statusColor = AppColors.warning;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '[$timestamp]',
            style: GoogleFonts.manrope(fontSize: 10, color: Colors.white24),
          ),
          const SizedBox(width: 12),
          Text(
            '${log.agent.toUpperCase()}:',
            style: GoogleFonts.manrope(
              fontSize: 10,
              color: AppColors.accent1,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              log.message,
              style: GoogleFonts.manrope(
                fontSize: 10,
                color: statusColor,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTraceEntry(BuildContext context, AgentTrace trace) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12, top: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.brainCircuit, size: 12, color: AppColors.accent1),
              const SizedBox(width: 8),
              Text(
                '${trace.agent.toUpperCase()} REASONING',
                style: GoogleFonts.manrope(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accent1,
                ),
              ),
              const Spacer(),
              Text(
                'CONF: ${(trace.confidence * 100).toInt()}%',
                style: GoogleFonts.manrope(
                  fontSize: 8,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'THOUGHT: ${trace.thought}',
            style: GoogleFonts.manrope(fontSize: 9, color: Colors.white60, fontStyle: FontStyle.italic),
          ),
          if (trace.evidence.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'EVIDENCE: ${trace.evidence.join(", ")}',
              style: GoogleFonts.manrope(fontSize: 8, color: Colors.white30),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusDot(bool active) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppColors.success : AppColors.textSecondary,
            boxShadow: active ? [
              BoxShadow(color: AppColors.success.withValues(alpha: 0.5), blurRadius: 4, spreadRadius: 1)
            ] : [],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          active ? 'RUNNING' : 'IDLE',
          style: GoogleFonts.manrope(
            fontSize: 8,
            fontWeight: FontWeight.bold,
            color: active ? AppColors.success : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
