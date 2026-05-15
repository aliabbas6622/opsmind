import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'dart:convert';
import '../theme.dart';
import '../providers/pipeline_provider.dart';

class InputSelectionScreen extends StatefulWidget {
  const InputSelectionScreen({super.key});

  @override
  State<InputSelectionScreen> createState() => _InputSelectionScreenState();
}

class _InputSelectionScreenState extends State<InputSelectionScreen> {
  final List<Map<String, dynamic>> _sourceTypes = [
    {
      'id': 'TEXT',
      'label': 'Paste Text',
      'icon': LucideIcons.clipboardPaste,
      'description': 'Paste any unstructured text — reports, emails, updates.',
      'credibility': 'DIRECT',
      'freshness': 'MANUAL',
      'useDialog': true,
    },
    {
      'id': 'PDF',
      'label': 'PDF Reports',
      'icon': LucideIcons.fileText,
      'description': 'Unstructured logistics and supplier reports.',
      'credibility': 'HIGH',
      'freshness': 'LIVE',
    },
    {
      'id': 'CSV',
      'label': 'CSV Dashboards',
      'icon': LucideIcons.table,
      'description': 'Structured warehouse and inventory data.',
      'credibility': 'VETTING',
      'freshness': 'HOURLY',
    },
    {
      'id': 'NEWS',
      'label': 'News Articles',
      'icon': LucideIcons.newspaper,
      'description': 'Global transport and market disruptions.',
      'credibility': 'MEDIUM',
      'freshness': 'REAL-TIME',
      'useDialog': true,
    },
    {
      'id': 'API',
      'label': 'API Feeds',
      'icon': LucideIcons.activity,
      'description': 'Direct ERP and CRM data streams.',
      'credibility': 'SYSTEM',
      'freshness': 'LIVE',
      'useDialog': true,
    },
    {
      'id': 'JSON',
      'label': 'CRM JSON',
      'icon': LucideIcons.code,
      'description': 'Customer feedback and complaint payloads.',
      'credibility': 'DIRECT',
      'freshness': 'REAL-TIME',
    },
    {
      'id': 'NOTES',
      'label': 'Manual Notes',
      'icon': LucideIcons.penTool,
      'description': 'On-the-ground operational intelligence.',
      'credibility': 'FIELD',
      'freshness': 'MANUAL',
      'useDialog': true,
    },
  ];

  final Map<String, dynamic> _uploadStates = {}; // id -> {status: 'idle'|'uploading'|'parsed'|'extracted', progress: 0.0, name: ''}

  Future<void> _handleSourceAction(Map<String, dynamic> source) async {
    final id = source['id'];
    debugPrint("OPSMIND: SOURCE CLICKED: $id");

    // Handle input via dialog
    if (source['useDialog'] == true) {
      debugPrint("OPSMIND: OPENING DIALOG FOR: $id");
      final isUrl = id == 'NEWS' || id == 'API';
      final isNotes = id == 'NOTES';
      final controller = TextEditingController();
      final submitted = await showDialog<String>(
        context: context,
        barrierDismissible: true,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: Row(children: [
            Icon(isUrl ? LucideIcons.link : (isNotes ? LucideIcons.penTool : LucideIcons.clipboardPaste), color: AppColors.accent2, size: 20),
            const SizedBox(width: 12),
            Text(isUrl ? 'Connect External Feed' : (isNotes ? 'Enter Field Intelligence' : 'Paste Operational Text'), style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontSize: 16)),
          ]),
          content: SizedBox(
            width: 560,
            child: TextField(
              controller: controller,
              autofocus: true,
              maxLines: isUrl ? 1 : 12,
              style: Theme.of(ctx).textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: isUrl ? 'Enter URL (e.g. https://www.arabnews.pk/node/2643617)' : 'Enter operational data here...',
                hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.6)),
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.surfaceVariant)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.surfaceVariant)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppColors.accent1)),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('INJECT INTO PIPELINE'),
            ),
          ],
        ),
      );
      if (submitted != null && submitted.trim().isNotEmpty) {
        debugPrint("OPSMIND: DATA SUBMITTED FOR $id: ${submitted.length} chars");
        if (!mounted) return;
        context.read<PipelineProvider>().setInputData(id, submitted.trim());
        setState(() {
          _uploadStates[id] = {'status': 'extracted', 'progress': 1.0, 'name': isUrl ? submitted.trim() : '${submitted.length} chars ingested'};
        });
      }
      return;
    }

    setState(() {
      _uploadStates[id] = {
        'status': 'uploading',
        'progress': 0.1,
        'name': 'Initializing connection...'
      };
    });

    // Simulate connection/upload
    await Future.delayed(const Duration(milliseconds: 800));
    
    if (id == 'PDF' || id == 'CSV' || id == 'JSON') {
       FilePickerResult? result = await FilePicker.platform.pickFiles();
       if (!mounted) return;
       if (result != null) {
         final file = result.files.first;
         setState(() {
           _uploadStates[id] = {
             'status': 'uploading',
             'progress': 0.4,
             'name': file.name
           };
         });
         
         final bytes = file.bytes;
         if (bytes != null) {
           String content;
           try {
             content = utf8.decode(bytes);
           } catch (e) {
             content = base64Encode(bytes);
           }
           context.read<PipelineProvider>().setInputData(id, content);
           
           // Simulate parsing
           await Future.delayed(const Duration(milliseconds: 1000));
           setState(() => _uploadStates[id]['status'] = 'parsed');
           setState(() => _uploadStates[id]['progress'] = 0.7);
           
           // Simulate extraction
           await Future.delayed(const Duration(milliseconds: 1200));
           setState(() => _uploadStates[id]['status'] = 'extracted');
           setState(() => _uploadStates[id]['progress'] = 1.0);
         }
       } else {
         setState(() => _uploadStates.remove(id));
       }
    } else {
       // Catch-all for any other source types to ensure they are handled or ignored
       setState(() => _uploadStates.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    bool hasData = _uploadStates.values.any((s) => s['status'] == 'extracted');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('INPUT CONTROL CENTER', style: Theme.of(context).textTheme.labelLarge),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInDown(
                    child: Text(
                      'Operational Ingestion Hub',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeInDown(
                    delay: const Duration(milliseconds: 100),
                    child: Text(
                      'Select and initialize data sources to populate the mission context.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  const SizedBox(height: 48),
                  Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    children: _sourceTypes.map((source) {
                      return FadeInUp(
                        delay: Duration(milliseconds: 200 + (_sourceTypes.indexOf(source) * 50)),
                        child: _SourceCard(
                          source: source,
                          state: _uploadStates[source['id']],
                          onTap: () => _handleSourceAction(source),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          
          // Bottom Footer
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.surfaceVariant)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PIPELINE STATUS',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasData ? 'SOURCES CONSOLIDATED. READY FOR MISSION INITIALIZATION.' : 'AWAITING OPERATIONAL INPUTS...',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: hasData ? AppColors.success : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Pulse(
                  infinite: hasData,
                  animate: hasData,
                  child: ElevatedButton(
                    onPressed: hasData ? () {
                      context.read<PipelineProvider>().runPipeline();
                      Navigator.pushNamed(context, '/pipeline');
                    } : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
                      backgroundColor: hasData ? AppColors.accent2 : AppColors.surfaceVariant,
                    ),
                    child: const Text('INITIALIZE AUTONOMOUS PIPELINE'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceCard extends StatefulWidget {
  final Map<String, dynamic> source;
  final Map<String, dynamic>? state;
  final VoidCallback onTap;

  const _SourceCard({required this.source, this.state, required this.onTap});

  @override
  State<_SourceCard> createState() => _SourceCardState();
}

class _SourceCardState extends State<_SourceCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final status = widget.state?['status'] ?? 'idle';
    final progress = widget.state?['progress'] ?? 0.0;
    final isDone = status == 'extracted';

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 320,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDone ? AppColors.accent2.withValues(alpha: 0.05) : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDone 
                ? AppColors.accent2 
                : (_isHovered ? AppColors.accent1 : AppColors.surfaceVariant),
              width: _isHovered || isDone ? 2 : 1,
            ),
            boxShadow: _isHovered || isDone ? [
              BoxShadow(
                color: (isDone ? AppColors.accent2 : AppColors.accent1).withValues(alpha: 0.2),
                blurRadius: 20,
                spreadRadius: 2,
              )
            ] : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(widget.source['icon'], size: 28, color: isDone ? AppColors.accent2 : AppColors.accent1),
                  if (isDone)
                    Icon(LucideIcons.checkCircle2, color: AppColors.success, size: 20)
                  else if (status == 'uploading')
                    const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  else
                    Icon(LucideIcons.plus, color: AppColors.textSecondary, size: 20),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                widget.source['label'],
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                widget.source['description'],
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  _buildMetaTag(context, 'SCORE', widget.source['credibility']),
                  const SizedBox(width: 8),
                  _buildMetaTag(context, 'SYNC', widget.source['freshness']),
                ],
              ),
              const SizedBox(height: 20),
              if (status != 'idle') ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: AppColors.surfaceVariant,
                    valueColor: AlwaysStoppedAnimation<Color>(isDone ? AppColors.success : AppColors.accent1),
                    minHeight: 4,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.state?['name'] ?? '',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  status.toUpperCase(),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 10,
                    color: isDone ? AppColors.success : AppColors.accent1,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetaTag(BuildContext context, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 8)),
          const SizedBox(width: 4),
          Text(value, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 8)),
        ],
      ),
    );
  }
}
