import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';
import '../providers/pipeline_provider.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PipelineProvider>();
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Icon(LucideIcons.activity, color: AppColors.accent2),
            const SizedBox(width: 8),
            Text(
              'OPSMIND AI',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(letterSpacing: 2),
            ),
          ],
        ),
        actions: [
          Center(
            child: Text(
              "LOGGED IN AS: ${provider.username?.toUpperCase() ?? 'GUEST'}",
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
          const SizedBox(width: 20),
          IconButton(
            icon: Icon(LucideIcons.userCircle, color: AppColors.textPrimary),
            onPressed: () => Navigator.pushNamed(context, '/auth'),
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: Stack(
        children: [
          // Background Elements
          Positioned.fill(
            child: Container(
              color: AppColors.background, // Use solid background
            ),
          ),
          // Content
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Hero Section
                FadeInDown(
                  duration: const Duration(milliseconds: 800),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(LucideIcons.cpu, size: 64, color: AppColors.accent2),
                  ),
                ),
                const SizedBox(height: 40),
                FadeInUp(
                  duration: const Duration(milliseconds: 800),
                  child: Text(
                    'Transform Unstructured Information\nInto Autonomous Action',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                ),
                const SizedBox(height: 24),
                FadeInUp(
                  delay: const Duration(milliseconds: 200),
                  duration: const Duration(milliseconds: 800),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Text(
                      'Enterprise AI agents that analyze operational risk, generate decisions, simulate execution, and recover autonomously.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 64),
                
                // CTA Buttons
                FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  duration: const Duration(milliseconds: 800),
                  child: Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/input'),
                        icon: const Icon(LucideIcons.play),
                        label: const Text('START ANALYSIS'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/pipeline'),
                        icon: Icon(LucideIcons.gitMerge, color: AppColors.accent2),
                        label: Text('WATCH LIVE PIPELINE', style: TextStyle(color: AppColors.accent2)),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: AppColors.accent2),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/history'),
                        icon: Icon(LucideIcons.history, color: AppColors.textPrimary),
                        label: Text('VIEW PREVIOUS RUNS', style: TextStyle(color: AppColors.textPrimary)),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 100),
                
                // Features / How It Works
                FadeInUp(
                  delay: const Duration(milliseconds: 600),
                  duration: const Duration(milliseconds: 800),
                  child: Text(
                    'HOW IT WORKS',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 2),
                  ),
                ),
                const SizedBox(height: 40),
                FadeInUp(
                  delay: const Duration(milliseconds: 800),
                  duration: const Duration(milliseconds: 800),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildFeatureCard(context, '1. Ingest', 'Parse PDFs, CSVs, and API feeds.', LucideIcons.fileText),
                      const SizedBox(width: 24),
                      _buildFeatureCard(context, '2. Analyze', 'Extract insights & detect contradictions.', LucideIcons.brain),
                      const SizedBox(width: 24),
                      _buildFeatureCard(context, '3. Act', 'Simulate execution & recover from failures.', LucideIcons.zap),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(BuildContext context, String title, String description, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 32, color: AppColors.accent1),
              const SizedBox(height: 24),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Text(description, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
