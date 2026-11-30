import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/optimization_models.dart';
import '../widgets/cad_cut_map_canvas.dart';

/// Full Flutter Workshop Page consuming `POST /api/jobs/{job_id}/optimize`
/// and rendering the CAD Cut-Map, CNC Stage Playback, and Guillotine Tree.
///
/// The 2D sheet bed visualization into a full-featured, interactive CAD canvas with smooth pan, zoom, coordinate HUD, layer toggles, and CAD-grade inspection tools.
class CutLayoutCadPage extends StatefulWidget {
  final String apiBaseUrl;
  final String jobId;
  final String jobNumber;
  final OptimizeJobResponseModel? initialResult;

  const CutLayoutCadPage({
    super.key,
    this.apiBaseUrl = 'http://localhost:8080',
    required this.jobId,
    required this.jobNumber,
    this.initialResult,
  });

  @override
  State<CutLayoutCadPage> createState() => _CutLayoutCadPageState();
}

class _CutLayoutCadPageState extends State<CutLayoutCadPage> {
  OptimizeJobResponseModel? _result;
  bool _isLoading = false;
  String? _error;
  String _solverMode = 'production';

  int _selectedSheetIndex = 0;
  int _visibleCutCount = 0;
  bool _isPlaying = false;
  Timer? _playbackTimer;
  CutStage? _stageFilter;

  PlacedPartModel? _selectedPart;
  ReusableOffcutModel? _selectedOffcut;
  int? _highlightedStripIdx;
  int? _highlightedBlockIdx;

  @override
  void initState() {
    super.initState();
    if (widget.initialResult != null) {
      _result = widget.initialResult;
      _visibleCutCount = widget.initialResult!.layouts.isNotEmpty
          ? widget.initialResult!.layouts.first.orderedCutLines.length
          : 0;
    } else {
      _runOptimization();
    }
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    super.dispose();
  }

  Future<void> _runOptimization() async {
    _stopPlayback();
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final uri = Uri.parse(
        '${widget.apiBaseUrl}/api/jobs/${widget.jobId}/optimize',
      );
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'mode': _solverMode}),
      );

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 400) {
        final msg = decoded['error']?['message'] ?? 'Optimization failed';
        throw Exception(msg);
      }

      final parsed = OptimizeJobResponseModel.fromJson(decoded);
      setState(() {
        _result = parsed;
        _selectedSheetIndex = 0;
        _selectedPart = null;
        _selectedOffcut = null;
        _highlightedStripIdx = null;
        _highlightedBlockIdx = null;
        _visibleCutCount = parsed.layouts.isNotEmpty
            ? parsed.layouts.first.orderedCutLines.length
            : 0;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  SheetPlanModel? get _activeSheet {
    if (_result == null || _result!.layouts.isEmpty) return null;
    return _result!.layouts[_selectedSheetIndex];
  }

  void _selectSheet(int index) {
    _stopPlayback();
    final sheet = _result!.layouts[index];
    setState(() {
      _selectedSheetIndex = index;
      _visibleCutCount = sheet.orderedCutLines.length;
      _selectedPart = null;
      _selectedOffcut = null;
      _highlightedStripIdx = null;
      _highlightedBlockIdx = null;
    });
  }

  void _togglePlayback() {
    final sheet = _activeSheet;
    if (sheet == null) return;

    if (_isPlaying) {
      _stopPlayback();
      return;
    }

    if (_visibleCutCount >= sheet.orderedCutLines.length) {
      setState(() => _visibleCutCount = 0);
    }

    setState(() => _isPlaying = true);
    _playbackTimer = Timer.periodic(const Duration(milliseconds: 550), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_visibleCutCount >= sheet.orderedCutLines.length) {
        _stopPlayback();
      } else {
        setState(() => _visibleCutCount++);
      }
    });
  }

  void _stopPlayback() {
    _playbackTimer?.cancel();
    _playbackTimer = null;
    if (_isPlaying) {
      setState(() => _isPlaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sheet = _activeSheet;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CAD Cut-Map Studio — ${widget.jobNumber}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (_result != null)
              Text(
                'Cost: \$${_result!.totalSheetCost.toStringAsFixed(2)} • '
                'Yield: ${_result!.overallUtilizationPct.toStringAsFixed(2)}% • '
                'Offcuts: ${_result!.totalReusableAreaM2.toStringAsFixed(3)} m² • '
                'Solved in ${_result!.elapsedMs} ms',
                style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
              ),
          ],
        ),
        actions: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'quote', label: Text('Quote (50ms)')),
              ButtonSegment(value: 'production', label: Text('Batch (1s)')),
            ],
            selected: {_solverMode},
            onSelectionChanged: (s) {
              setState(() => _solverMode = s.first);
              _runOptimization();
            },
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                  ),
                )
              : sheet == null
                  ? const Center(child: Text('No layouts generated.'))
                  : Column(
                      children: [
                        _buildSheetTabs(),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final bool isWide = constraints.maxWidth > 900;
                                if (isWide) {
                                  return Row(
                                    children: [
                                      Expanded(
                                        flex: 7,
                                        child: _buildCadArea(sheet),
                                      ),
                                      const SizedBox(width: 12),
                                      SizedBox(
                                        width: 340,
                                        child: _buildInspectorSidebar(sheet),
                                      ),
                                    ],
                                  );
                                }
                                return Column(
                                  children: [
                                    Expanded(flex: 6, child: _buildCadArea(sheet)),
                                    const SizedBox(height: 8),
                                    Expanded(
                                      flex: 4,
                                      child: _buildInspectorSidebar(sheet),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }

  Widget _buildSheetTabs() {
    return Container(
      height: 48,
      color: Theme.of(context).highlightColor,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _result!.layouts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, idx) {
          final lay = _result!.layouts[idx];
          final selected = idx == _selectedSheetIndex;
          return Center(
            child: ChoiceChip(
              selected: selected,
              label: Text(
                'Sheet #${lay.sequenceNum}: ${lay.sheetSku} '
                '(${lay.utilizationPct.toStringAsFixed(1)}%)',
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
              onSelected: (_) => _selectSheet(idx),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCadArea(SheetPlanModel sheet) {
    final int totalCuts = sheet.orderedCutLines.length;
    final CutLineModel? activeCut =
        (_visibleCutCount > 0 && _visibleCutCount <= totalCuts)
            ? sheet.orderedCutLines[_visibleCutCount - 1]
            : null;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              IconButton(
                icon: const Icon(Icons.skip_previous, size: 20),
                onPressed: _visibleCutCount > 0
                    ? () {
                        _stopPlayback();
                        setState(() => _visibleCutCount--);
                      }
                    : null,
              ),
              FilledButton.icon(
                onPressed: _togglePlayback,
                icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, size: 18),
                label: Text(_isPlaying ? 'Pause' : 'Play Cuts'),
              ),
              IconButton(
                icon: const Icon(Icons.skip_next, size: 20),
                onPressed: _visibleCutCount < totalCuts
                    ? () {
                        _stopPlayback();
                        setState(() => _visibleCutCount++);
                      }
                    : null,
              ),
              SizedBox(
                width: 150,
                child: Slider(
                  value: _visibleCutCount.toDouble(),
                  min: 0,
                  max: totalCuts.toDouble(),
                  divisions: totalCuts > 0 ? totalCuts : 1,
                  onChanged: (v) {
                    _stopPlayback();
                    setState(() => _visibleCutCount = v.round());
                  },
                ),
              ),
              Text(
                'Cut $_visibleCutCount / $totalCuts',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              DropdownButton<CutStage?>(
                value: _stageFilter,
                underline: const SizedBox.shrink(),
                hint: const Text('All Stages', style: TextStyle(fontSize: 12)),
                items: [
                  const DropdownMenuItem<CutStage?>(
                    value: null,
                    child: Text('All Stages', style: TextStyle(fontSize: 12)),
                  ),
                  ...CutStage.values.map(
                    (st) => DropdownMenuItem<CutStage?>(
                      value: st,
                      child: Text(st.label, style: const TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
                onChanged: (val) => setState(() => _stageFilter = val),
              ),
            ],
          ),
        ),
        if (activeCut != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Color(activeCut.stage.argbColor),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'CUT #$_visibleCutCount • ${activeCut.stage.label} • '
              '(${activeCut.x1Mm.toStringAsFixed(1)}, ${activeCut.y1Mm.toStringAsFixed(1)}) → '
              '(${activeCut.x2Mm.toStringAsFixed(1)}, ${activeCut.y2Mm.toStringAsFixed(1)}) mm',
              style: const TextStyle(
                color: Colors.white,
                fontFamily: 'monospace',
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        const SizedBox(height: 8),
        Expanded(
          child: CadCutMapCanvas(
            layout: sheet,
            visibleCutCount: _visibleCutCount,
            stageFilter: _stageFilter,
            selectedPartId: _selectedPart?.partId,
            highlightedStripIdx: _highlightedStripIdx,
            highlightedBlockIdx: _highlightedBlockIdx,
            onPartSelected: (p) => setState(() => _selectedPart = p),
            onOffcutSelected: (o) => setState(() => _selectedOffcut = o),
          ),
        ),
      ],
    );
  }

  Widget _buildInspectorSidebar(SheetPlanModel sheet) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CAD ENTITY INSPECTOR',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodySmall?.color,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          if (_selectedPart != null)
            _buildPartDetailsCard(_selectedPart!)
          else if (_selectedOffcut != null)
            _buildOffcutDetailsCard(_selectedOffcut!)
          else
             Text(
              'Tap any glass pane or green remnant zone on the CAD canvas to inspect exact coordinates & dimensions.',
              style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
            ),
          const Divider(height: 24),
          Text(
            'GUILLOTINE CUT TREE (STAGE 1 → 2 → 3)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodySmall?.color,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.builder(
              itemCount: sheet.guillotineTree.length,
              itemBuilder: (context, idx) {
                final strip = sheet.guillotineTree[idx];
                final isStripSelected =
                    _highlightedStripIdx == strip.stripIndex &&
                        _highlightedBlockIdx == null;

                return ExpansionTile(
                  initiallyExpanded: true,
                  tilePadding: const EdgeInsets.symmetric(horizontal: 6),
                  title: GestureDetector(
                    onTap: () => setState(() {
                      _highlightedStripIdx =
                          isStripSelected ? null : strip.stripIndex;
                      _highlightedBlockIdx = null;
                    }),
                    child: Text(
                      'Stage 1 Rip Strip #${strip.stripIndex + 1} (${strip.blocks.length} blocks)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isStripSelected
                            ? Theme.of(context).colorScheme.primary
                            :  Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ),
                  children: strip.blocks.map((block) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 14, bottom: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () => setState(() {
                              _highlightedStripIdx = strip.stripIndex;
                              _highlightedBlockIdx = block.blockIndex;
                            }),
                            child: Text(
                              '└─ Stage 2 Crosscut Block #${block.blockIndex + 1}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFEA580C),
                              ),
                            ),
                          ),
                          ...block.items.map(
                            (it) => Padding(
                              padding: const EdgeInsets.only(left: 16, top: 2),
                              child: Text(
                                '• ${it.partId} (${it.widthMm.toStringAsFixed(0)}×${it.heightMm.toStringAsFixed(0)} mm)',
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartDetailsCard(PlacedPartModel p) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            p.partId,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF0369A1),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Dimensions: ${p.widthMm.toStringAsFixed(2)} × ${p.heightMm.toStringAsFixed(2)} mm\n'
            'Origin (X, Y): (${p.xMm.toStringAsFixed(2)}, ${p.yMm.toStringAsFixed(2)}) mm\n'
            'Orientation: ${p.rotated ? "Rotated 90°" : "0° Grain"}\n'
            'Hierarchy: Strip #${p.stage1StripIdx + 1} → Block #${p.stage2BlockIdx + 1}',
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildOffcutDetailsCard(ReusableOffcutModel o) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'REUSABLE OFFCUT (QR CANDIDATE)',
            style: TextStyle(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Color(0xFF047857),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Dimensions: ${o.widthMm.toStringAsFixed(2)} × ${o.heightMm.toStringAsFixed(2)} mm\n'
            'Area: ${o.areaM2.toStringAsFixed(3)} m²\n'
            'Origin (X, Y): (${o.xMm.toStringAsFixed(2)}, ${o.yMm.toStringAsFixed(2)}) mm',
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
          ),
        ],
      ),
    );
  }
}
