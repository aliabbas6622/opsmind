import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';
import '../providers/pipeline_provider.dart';

class ActiveSourcesSidebar extends StatefulWidget {
  final bool initiallyExpanded;

  const ActiveSourcesSidebar({super.key, this.initiallyExpanded = true});

  @override
  State<ActiveSourcesSidebar> createState() => _ActiveSourcesSidebarState();
}

class _ActiveSourcesSidebarState extends State<ActiveSourcesSidebar> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  IconData _getIconForSource(String id) {
    switch (id) {
      case 'TEXT': return LucideIcons.clipboardPaste;
      case 'PDF': return LucideIcons.fileText;
      case 'CSV': return LucideIcons.table;
      case 'NEWS': return LucideIcons.newspaper;
      case 'API': return LucideIcons.activity;
      case 'JSON': return LucideIcons.code;
      case 'NOTES': return LucideIcons.penTool;
      default: return LucideIcons.file;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PipelineProvider>();
    final sources = provider.rawInputData;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: _isExpanded ? 300 : 60,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(left: BorderSide(color: AppColors.surfaceVariant)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Row(
                mainAxisAlignment: _isExpanded ? MainAxisAlignment.spaceBetween : MainAxisAlignment.center,
                children: [
                  if (_isExpanded)
                    Row(
                      children: [
                        Icon(LucideIcons.database, size: 16, color: AppColors.accent2),
                        const SizedBox(width: 8),
                        Text('ACTIVE SOURCES', style: Theme.of(context).textTheme.labelLarge),
                      ],
                    ),
                  Icon(
                    _isExpanded ? LucideIcons.chevronRight : LucideIcons.database,
                    size: 20,
                    color: _isExpanded ? AppColors.textSecondary : AppColors.accent2,
                  ),
                ],
              ),
            ),
          ),
          
          if (_isExpanded) ...[
            const Divider(height: 1),
            // Grounded Badge
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accent2.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.accent2.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.lock, size: 14, color: AppColors.accent2),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'AI decisions are grounded exclusively in these operational sources.',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.accent2),
                    ),
                  ),
                ],
              ),
            ),
            
            // Source List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: sources.length,
                itemBuilder: (context, index) {
                  final id = sources.keys.elementAt(index);
                  final content = sources[id]!;
                  
                  // Clean up content for display (remove newlines, truncate)
                  String snippet = content.replaceAll('\n', ' ').trim();
                  if (snippet.length > 100) {
                    snippet = '${snippet.substring(0, 100)}...';
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.surfaceVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(_getIconForSource(id), size: 16, color: AppColors.accent1),
                            const SizedBox(width: 8),
                            Text(id, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.textPrimary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          snippet,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
