import 'dart:math';
import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import '../models/optimization_models.dart';
import '../models/workshop_models.dart';
import '../services/workshop_api_service.dart';

class CuttingJobsPage extends StatefulWidget {
  final WorkshopApiService api;
  final List<MaterialModel> materials;
  final List<CuttingJobSummary> jobs;
  final VoidCallback onRefreshAll;
  final void Function({
    required String jobId,
    required String jobNumber,
    required String status,
    required OptimizeJobResponseModel result,
    required List<dynamic> rawLayouts,
  }) onOpenInCadStudio;
  final void Function(ReleaseJobReceiptModel receipt) onJobReleased;

  const CuttingJobsPage({
    super.key,
    required this.api,
    required this.materials,
    required this.jobs,
    required this.onRefreshAll,
    required this.onOpenInCadStudio,
    required this.onJobReleased,
  });

  @override
  State<CuttingJobsPage> createState() => _CuttingJobsPageState();
}

class _CuttingJobsPageState extends State<CuttingJobsPage> {
  final _jobNumberCtrl = TextEditingController(
    text: 'JOB-2026-${1000 + Random().nextInt(8999)}',
  );
  final _customerCtrl = TextEditingController(text: 'Skyline Facade Ltd.');
  final _operatorCtrl = TextEditingController(text: 'OP-07');

  String? _selectedMaterialId;
  double _kerfOverrideMm = 0.0;
  double _bMinOverrideMm = 15.0;
  String _statusFilter = 'ALL';
  bool _isBusy = false;

  List<JobPartInput> _parts = [
    JobPartInput(partCode: 'CURTAIN-L1', widthMm: 1180, heightMm: 1480, quantity: 4, rotatable: true),
    JobPartInput(partCode: 'DOOR-LOWE', widthMm: 820, heightMm: 2040, quantity: 3, rotatable: false),
    JobPartInput(partCode: 'TRANSOM-B', widthMm: 1180, heightMm: 460, quantity: 6, rotatable: true),
  ];

  String? _activeDraftJobId;
  String _activeDraftJobNumber = '';
  List<dynamic>? _pendingRawLayouts;
  OptimizeJobResponseModel? _lastOptSummary;

  @override
  void initState() {
    super.initState();
    _syncDefaultMaterial();
  }

  @override
  void didUpdateWidget(covariant CuttingJobsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedMaterialId == null && widget.materials.isNotEmpty) {
      _syncDefaultMaterial();
    }
  }

  void _syncDefaultMaterial() {
    if (widget.materials.isEmpty) return;
    final m = widget.materials.first;
    _selectedMaterialId = m.id;
    _kerfOverrideMm = m.defaultKerfMm;
    _bMinOverrideMm = m.defaultBMinMm;
  }

  MaterialModel? get _selectedMaterial {
    if (_selectedMaterialId == null) return null;
    for (final m in widget.materials) {
      if (m.id == _selectedMaterialId) return m;
    }
    return null;
  }

  void _onMaterialChanged(String newId) {
    final mat = widget.materials.firstWhere((m) => m.id == newId);
    setState(() {
      _selectedMaterialId = newId;
      _kerfOverrideMm = mat.defaultKerfMm;
      _bMinOverrideMm = mat.defaultBMinMm;
      _activeDraftJobId = null;
      _pendingRawLayouts = null;
      _lastOptSummary = null;
      if (mat.isDirectional) {
        for (final p in _parts) {
          p.rotatable = false;
        }
      }
    });
  }

  Future<void> _createAndOptimize(String mode, {bool jumpToCad = true}) async {
    if (_selectedMaterialId == null || _parts.isEmpty) return;
    setState(() => _isBusy = true);
    try {
      final jobNum = _jobNumberCtrl.text.trim();
      final jobId = await widget.api.createJob(
        jobNumber: jobNum,
        customerName: _customerCtrl.text.trim(),
        materialId: _selectedMaterialId!,
        parts: _parts,
        kerfMm: _kerfOverrideMm,
        bMinMm: _bMinOverrideMm,
      );

      final opt = await widget.api.optimizeJob(jobId, mode: mode);
      setState(() {
        _activeDraftJobId = jobId;
        _activeDraftJobNumber = jobNum;
        _pendingRawLayouts = opt.rawLayouts;
        _lastOptSummary = opt.parsed;
        _jobNumberCtrl.text = 'JOB-2026-${1000 + Random().nextInt(8999)}';
      });
      widget.onRefreshAll();

      if (jumpToCad && mounted) {
        widget.onOpenInCadStudio(
          jobId: jobId,
          jobNumber: jobNum,
          status: 'DRAFT',
          result: opt.parsed,
          rawLayouts: opt.rawLayouts,
        );
      }
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _releaseJob(
    String jobId,
    String jobNumber,
    List<dynamic> rawLayouts,
  ) async {
    setState(() => _isBusy = true);
    try {
      final receipt = await widget.api.releaseJob(
        jobId: jobId,
        operatorId: _operatorCtrl.text.trim().isEmpty
            ? 'OP-01'
            : _operatorCtrl.text.trim(),
        approvedRawLayouts: rawLayouts,
      );
      setState(() {
        if (_activeDraftJobId == jobId) {
          _pendingRawLayouts = null;
        }
      });
      widget.onJobReleased(receipt);
      widget.onRefreshAll();
      _showSnack(
        'Released $jobNumber: ${receipt.consumedSheetCount} sheet(s) cut, '
        '${receipt.registeredRemnants.length} remnant QR(s) registered.',
      );
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _promptCancelJob(CuttingJobSummary job) async {
    final reasonCtrl = TextEditingController(text: 'Customer specification revision');
    bool forceOverride = false;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Cancel & Rollback ${job.jobNumber}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                job.status == 'RELEASED'
                    ? 'This job is RELEASED. Cancelling will atomically restore consumed stock sheets and void unconsumed child remnants.'
                    : 'Transition ${job.jobNumber} (${job.status}) to CANCELLED?',
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reasonCtrl,
                decoration: const InputDecoration(labelText: 'Cancellation Reason'),
              ),
              if (job.status == 'RELEASED') ...[
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: forceOverride,
                  onChanged: (v) => setDialogState(() => forceOverride = v ?? false),
                  title: const Text(
                    'Supervisor Force Override (if pieces marked CUT)',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep Job'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppPalette.statusInfo,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm Cancel & Rollback'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;
    setState(() => _isBusy = true);
    try {
      final receipt = await widget.api.cancelJob(
        jobId: job.id,
        operatorId: _operatorCtrl.text.trim(),
        reason: reasonCtrl.text.trim(),
        forceOverride: forceOverride,
      );
      widget.onRefreshAll();
      final restored = (receipt['restored_stock'] as List?)?.length ?? 0;
      final voided = (receipt['voided_remnants'] as List?)?.length ?? 0;
      _showSnack(
        'Cancelled ${job.jobNumber} (${receipt['previous_status']} → CANCELLED). '
        'Restored $restored stock SKU(s), voided $voided remnant(s).',
      );
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _reopenJobInCad(CuttingJobSummary job) async {
    setState(() => _isBusy = true);
    try {
      final opt = await widget.api.optimizeJob(job.id, mode: 'production');
      if (!mounted) return;
      widget.onOpenInCadStudio(
        jobId: job.id,
        jobNumber: job.jobNumber,
        status: job.status,
        result: opt.parsed,
        rawLayouts: opt.rawLayouts,
      );
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? AppPalette.statusCritical : AppPalette.scrollbarTrack,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPieces = _parts.fold<int>(0, (sum, p) => sum + p.quantity);
    final totalNetM2 = _parts.fold<double>(0.0, (sum, p) => sum + p.totalAreaM2);

    final filteredJobs = _statusFilter == 'ALL'
        ? widget.jobs
        : widget.jobs.where((j) => j.status == _statusFilter).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 1100;
        final builderCard = _buildJobAndPartsCard(totalPieces, totalNetM2);
        final lifecycleCard = _buildJobsLifecycleCard(filteredJobs);

        if (isWide) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: SingleChildScrollView(child: builderCard)),
                const SizedBox(width: 20),
                Expanded(flex: 5, child: lifecycleCard),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            builderCard,
            const SizedBox(height: 16),
            SizedBox(height: 540, child: lifecycleCard),
          ],
        );
      },
    );
  }

  Widget _buildJobAndPartsCard(int totalPieces, double totalNetM2) {
    final mat = _selectedMaterial;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppPalette.primaryFixedDim.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.architecture,
                    color: AppPalette.primaryFixedDim,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cutting Job & Material Specification',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Select material bucket, tune kerf & breakout margin, and build rectangular cut list',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 28),

            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 190,
                  child: TextField(
                    controller: _jobNumberCtrl,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(labelText: 'Job Number'),
                  ),
                ),
                SizedBox(
                  width: 230,
                  child: TextField(
                    controller: _customerCtrl,
                    decoration: const InputDecoration(labelText: 'Customer / Project'),
                  ),
                ),
                SizedBox(
                  width: 120,
                  child: TextField(
                    controller: _operatorCtrl,
                    style: const TextStyle(fontFamily: 'monospace'),
                    decoration: const InputDecoration(labelText: 'Operator ID'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).inputDecorationTheme.fillColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _selectedMaterialId,
                    decoration: InputDecoration(
                      labelText: 'Material & Coating Bucket',
                      fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                    ),
                    items: widget.materials
                        .map(
                          (m) => DropdownMenuItem(
                            value: m.id,
                            child: Text(
                              '${m.code} — ${m.name} (${m.thicknessMm.toStringAsFixed(1)} mm • \$${m.unitCostPerM2.toStringAsFixed(2)}/m²)',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) _onMaterialChanged(v);
                    },
                  ),
                  if (mat != null) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 130,
                          child: TextFormField(
                            key: ValueKey('kerf-${mat.id}'),
                            initialValue: _kerfOverrideMm.toStringAsFixed(2),
                            keyboardType: TextInputType.number,
                            decoration:  InputDecoration(
                              labelText: 'Saw Kerf (mm)',
                              fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                            ),
                            onChanged: (v) =>
                                _kerfOverrideMm = double.tryParse(v) ?? _kerfOverrideMm,
                          ),
                        ),
                        SizedBox(
                          width: 150,
                          child: TextFormField(
                            key: ValueKey('bmin-${mat.id}'),
                            initialValue: _bMinOverrideMm.toStringAsFixed(1),
                            keyboardType: TextInputType.number,
                            decoration:  InputDecoration(
                              labelText: 'Breakout b_min (mm)',
                              fillColor: Theme.of(context).inputDecorationTheme.fillColor,
                            ),
                            onChanged: (v) =>
                                _bMinOverrideMm = double.tryParse(v) ?? _bMinOverrideMm,
                          ),
                        ),
                        Chip(
                          avatar: Icon(
                            mat.isDirectional ? Icons.lock : Icons.rotate_90_degrees_ccw,
                            size: 16,
                            // color: mat.isDirectional
                            //     ? WorkshopTheme.accentAmber
                            //     : WorkshopTheme.accentEmerald,
                          ),
                          label: Text(
                            mat.isDirectional
                                ? 'Grain / Coating Locked'
                                : '90° Rotation Allowed',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'JOB PARTS SCHEDULE ($totalPieces pcs • ${totalNetM2.toStringAsFixed(2)} m²)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () {
                    setState(() {
                      _parts.add(
                        JobPartInput(
                          partCode: 'PANE-${_parts.length + 1}',
                          widthMm: 950,
                          heightMm: 1250,
                          quantity: 2,
                          rotatable: !(_selectedMaterial?.isDirectional ?? false),
                        ),
                      );
                    });
                  },
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Part Row'),
                ),
              ],
            ),
            const SizedBox(height: 10),

            ...List.generate(_parts.length, (idx) {
              final part = _parts[idx];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding:  EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).inputDecorationTheme.fillColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        initialValue: part.partCode,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        decoration: const InputDecoration(labelText: 'Part Code'),
                        onChanged: (v) => part.partCode = v,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: part.widthMm.toStringAsFixed(0),
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                        decoration: const InputDecoration(labelText: 'W (mm)'),
                        onChanged: (v) => setState(
                          () => part.widthMm = double.tryParse(v) ?? part.widthMm,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: part.heightMm.toStringAsFixed(0),
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                        decoration: const InputDecoration(labelText: 'H (mm)'),
                        onChanged: (v) => setState(
                          () => part.heightMm = double.tryParse(v) ?? part.heightMm,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 68,
                      child: TextFormField(
                        initialValue: part.quantity.toString(),
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                        decoration: const InputDecoration(labelText: 'Qty'),
                        onChanged: (v) => setState(
                          () => part.quantity = max(1, int.tryParse(v) ?? part.quantity),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Tooltip(
                      message: 'Allow 90° Rotation',
                      child: IconButton(
                        icon: Icon(
                          part.rotatable ? Icons.rotate_90_degrees_ccw : Icons.lock_outline,
                          size: 18,
                          // color: part.rotatable
                          //     ? WorkshopTheme.accentCyan
                          //     : WorkshopTheme.accentAmber,
                        ),
                        onPressed: () =>
                            setState(() => part.rotatable = !part.rotatable),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFF94A3B8)),
                      onPressed: _parts.length > 1
                          ? () => setState(() => _parts.removeAt(idx))
                          : null,
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isBusy ? null : () => _createAndOptimize('quote'),
                    icon:  Icon(Icons.bolt, color: Theme.of(context).colorScheme.primary),
                    label: const Text('Live Quote (50ms)'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: _isBusy ? null : () => _createAndOptimize('production'),
                    icon: _isBusy
                        ?  SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.precision_manufacturing),
                    label: const Text('Optimize & Open CAD Studio'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),

            if (_activeDraftJobId != null &&
                _pendingRawLayouts != null &&
                _lastOptSummary != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  // color: WorkshopTheme.accentEmerald.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    // color: WorkshopTheme.accentEmerald.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Ready: $_activeDraftJobNumber • Yield ${_lastOptSummary!.overallUtilizationPct.toStringAsFixed(1)}% • \$${_lastOptSummary!.totalSheetCost.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        // backgroundColor: WorkshopTheme.accentEmerald,
                      ),
                      onPressed: _isBusy
                          ? null
                          : () => _releaseJob(
                                _activeDraftJobId!,
                                _activeDraftJobNumber,
                                _pendingRawLayouts!,
                              ),
                      icon: const Icon(Icons.send, size: 16),
                      label: const Text('Release to Floor'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildJobsLifecycleCard(List<CuttingJobSummary> filteredJobs) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jobs Lifecycle Management',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                IconButton(
                  tooltip: 'Refresh Jobs',
                  onPressed: widget.onRefreshAll,
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['ALL', 'DRAFT', 'RELEASED', 'CANCELLED'].map((st) {
                  final selected = _statusFilter == st;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      selected: selected,
                      label: Text(st, style: const TextStyle(fontSize: 11)),
                      onSelected: (_) => setState(() => _statusFilter = st),
                    ),
                  );
                }).toList(),
              ),
            ),
            const Divider(height: 20),

            Expanded(
              child: filteredJobs.isEmpty
                  ? const Center(
                      child: Text(
                        'No cutting jobs match the selected lifecycle filter.',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                      ),
                    )
                  : ListView.separated(
                      itemCount: filteredJobs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final job = filteredJobs[index];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).inputDecorationTheme.fillColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Theme.of(context).dividerColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      job.jobNumber,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  // StatusPill(label: job.status),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${job.customerName ?? "Walk-in"} • ${job.materialCode} • ${job.totalPieceCount} pcs',
                                style:  TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context).inputDecorationTheme.hintStyle?.color  ,
                                ),
                              ),
                              if (job.totalSheetCost > 0) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Cost: \$${job.totalSheetCost.toStringAsFixed(2)} • '
                                  'Offcuts: ${job.totalReusableAreaM2.toStringAsFixed(3)} m²',
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    // color: WorkshopTheme.accentEmerald,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: _isBusy
                                        ? null
                                        : () => _reopenJobInCad(job),
                                    icon: const Icon(Icons.grid_on, size: 15),
                                    label: const Text(
                                      'Inspect CAD',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  if (job.status == 'DRAFT' ||
                                      job.status == 'RESERVED' ||
                                      job.status == 'RELEASED')
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        // foregroundColor: WorkshopTheme.accentRose,
                                        side: const BorderSide(
                                          // color: WorkshopTheme.accentRose,
                                        ),
                                      ),
                                      onPressed: _isBusy
                                          ? null
                                          : () => _promptCancelJob(job),
                                      icon: const Icon(Icons.undo, size: 15),
                                      label: Text(
                                        job.status == 'RELEASED'
                                            ? 'Cancel & Rollback'
                                            : 'Cancel Job',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
