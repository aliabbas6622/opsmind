import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';
import '../providers/pipeline_provider.dart';

class AgentGraph extends StatefulWidget {
  const AgentGraph({super.key});

  @override
  State<AgentGraph> createState() => _AgentGraphState();
}

class _AgentGraphState extends State<AgentGraph> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PipelineProvider>();
    final currentStep = provider.currentStep;

    final nodes = [
      {'label': 'INPUT',      'icon': LucideIcons.box,          'step': 1},
      {'label': 'CONFLICT',   'icon': LucideIcons.alertTriangle, 'step': 2},
      {'label': 'INSIGHT',    'icon': LucideIcons.brainCircuit,  'step': 3},
      {'label': 'IMPACT',     'icon': LucideIcons.trendingUp,    'step': 4},
      {'label': 'PLANNING',   'icon': LucideIcons.map,           'step': 5},
      {'label': 'CONSTRAINT', 'icon': LucideIcons.shieldAlert,   'step': 6},
      {'label': 'EXECUTION',  'icon': LucideIcons.playCircle,    'step': 7},
      {'label': 'RECOVERY',   'icon': LucideIcons.rotateCcw,     'step': 8},
      {'label': 'OUTCOME',    'icon': LucideIcons.checkCircle,   'step': 9},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Stack(
          children: [
            // Connection Lines
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _WorkflowLinePainter(
                      progress: _animationController.value,
                      nodeCount: nodes.length,
                      currentStep: currentStep,
                    ),
                  );
                },
              ),
            ),
            // Nodes
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: nodes.map((node) {
                final step = node['step'] as int;
                
                final bool isComplete   = currentStep > step;
                final bool isProcessing = currentStep == step;
                final bool isError      = step == 7 && provider.logs.any((l) => l.status == 'error');
                final bool isRecovery   = step == 8 && currentStep == 8;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: _buildNode(
                    context,
                    node['label'] as String,
                    node['icon'] as IconData,
                    isComplete,
                    isProcessing,
                    isError,
                    isRecovery,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNode(BuildContext context, String label, IconData icon, bool isComplete, bool isProcessing, bool isError, bool isRecovery) {
    Color baseColor;
    if (isError) {
      baseColor = AppColors.error;
    } else if (isRecovery) {
      baseColor = AppColors.warning;
    } else if (isProcessing) {
      baseColor = AppColors.accent1;
    } else if (isComplete) {
      baseColor = AppColors.success;
    } else {
      baseColor = AppColors.surfaceVariant;
    }

    return Column(
      children: [
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            final scaleValue = isProcessing ? (1.0 + 0.1 * (0.5 - (0.5 - _animationController.value).abs() * 2)) : 1.0;

            return Transform.scale(
              scale: scaleValue,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isProcessing
                      ? baseColor.withValues(alpha: 0.15)
                      : isComplete
                          ? baseColor.withValues(alpha: 0.08)
                          : AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: baseColor,
                    width: isProcessing ? 3 : 2,
                  ),
                  boxShadow: (isProcessing || isRecovery || isError) ? [
                    BoxShadow(
                      color: baseColor.withValues(alpha: 0.4),
                      blurRadius: 10 + 10 * _animationController.value,
                      spreadRadius: 1 + 2 * _animationController.value,
                    )
                  ] : [],
                ),
                child: isComplete && !isProcessing
                    ? Icon(LucideIcons.check, color: baseColor, size: 20)
                    : Icon(icon, color: baseColor, size: 20),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontSize: 9,
            color: baseColor,
            fontWeight: isProcessing ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

class _WorkflowLinePainter extends CustomPainter {
  final double progress;
  final int nodeCount;
  final int currentStep;

  _WorkflowLinePainter({required this.progress, required this.nodeCount, required this.currentStep});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.surfaceVariant
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final double nodeSpacing = size.height / nodeCount;
    final double centerX = size.width / 2;

    for (int i = 0; i < nodeCount - 1; i++) {
      final startY = (i * nodeSpacing) + 40; // Offset for node size
      final endY = ((i + 1) * nodeSpacing) + 10;

      // Draw base line
      canvas.drawLine(Offset(centerX, startY), Offset(centerX, endY), paint);

      // Draw animated flow if active
      if (currentStep > i) {
        // Animated dash effect
        final dashOffset = progress * 40;
        final dashPaint = Paint()
          ..color = AppColors.accent1
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

        // Draw multiple moving segments
        for (double d = 0; d < (endY - startY); d += 20) {
          double pos = (d + dashOffset) % (endY - startY);
          canvas.drawCircle(Offset(centerX, startY + pos), 2, dashPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WorkflowLinePainter oldDelegate) => true;
}
