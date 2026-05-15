import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:animate_do/animate_do.dart';
import '../theme.dart';
import '../providers/pipeline_provider.dart';

class LogPanel extends StatefulWidget {
  const LogPanel({super.key});

  @override
  State<LogPanel> createState() => _LogPanelState();
}

class _LogPanelState extends State<LogPanel> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(LogPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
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
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              children: [
                const Icon(Icons.terminal, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 10),
                const Text("OPERATIONAL LOGS", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const Spacer(),
                if (provider.isLoading)
                  _buildStreamingIndicator(),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(15),
              itemCount: provider.logs.length,
              itemBuilder: (context, index) {
                final log = provider.logs[index];
                return _buildLogEntry(log);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreamingIndicator() {
    return Row(
      children: [
        FadeIn(
          duration: const Duration(milliseconds: 1000),
          infinite: true,
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Text("LIVE STREAMING", style: TextStyle(fontSize: 8, color: AppColors.success, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildLogEntry(AgentLog log) {
    Color statusColor = AppColors.textSecondary;
    if (log.status == 'error') statusColor = AppColors.error;
    if (log.status == 'warning') statusColor = AppColors.warning;
    if (log.status == 'success') statusColor = AppColors.success;
    if (log.status == 'info') statusColor = AppColors.accent1;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "[${log.agent.toUpperCase()}]",
                style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold, fontFamily: 'Courier'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  log.message,
                  style: const TextStyle(fontSize: 11, fontFamily: 'Courier'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            DateFormat('HH:mm:ss.SSS').format(DateTime.parse(log.timestamp)),
            style: const TextStyle(color: Colors.white10, fontSize: 9, fontFamily: 'Courier'),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.05), height: 10),
        ],
      ),
    );
  }
}
