import 'package:flutter/material.dart';
import '../models/optimization_models.dart';
import '../models/workshop_models.dart';
import '../services/workshop_api_service.dart';
import 'cut_layout_cad_page.dart';
import 'cutting_jobs_page.dart';
import 'material_workflow_page.dart';
import 'remnant_inventory_page.dart';

class WorkshopShellPage extends StatefulWidget {
  final String apiBaseUrl;
  const WorkshopShellPage({super.key, this.apiBaseUrl = 'http://localhost:8080'});

  @override
  State<WorkshopShellPage> createState() => _WorkshopShellPageState();
}

class _WorkshopShellPageState extends State<WorkshopShellPage> {
  late final WorkshopApiService _api;
  int _navIndex = 0;
  bool _apiHealthy = false;
  bool _isSyncing = false;

  List<MaterialModel> _materials = [];
  List<StockItemModel> _stockItems = [];
  List<CuttingJobSummary> _jobs = [];
  List<RegisteredRemnantModel> _newlyMintedRemnants = [];

  String? _activeCadJobId;
  String _activeCadJobNumber = 'NONE';
  String _activeCadStatus = 'DRAFT';
  OptimizeJobResponseModel? _activeCadResult;
  List<dynamic> _activeCadRawLayouts = [];

  @override
  void initState() {
    super.initState();
    _api = WorkshopApiService(baseUrl: widget.apiBaseUrl);
    _refreshAllData();
  }

  Future<void> _refreshAllData() async {
    setState(() => _isSyncing = true);
    try {
      final healthy = await _api.checkHealth();
      final results = await Future.wait([
        _api.listMaterials(),
        _api.listStock(),
        _api.listJobs(),
      ]);
      if (!mounted) return;
      setState(() {
        _apiHealthy = healthy;
        _materials = results[0] as List<MaterialModel>;
        _stockItems = results[1] as List<StockItemModel>;
        _jobs = results[2] as List<CuttingJobSummary>;
      });
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  void _handleOpenInCadStudio({
    required String jobId,
    required String jobNumber,
    required String status,
    required OptimizeJobResponseModel result,
    required List<dynamic> rawLayouts,
  }) {
    setState(() {
      _activeCadJobId = jobId;
      _activeCadJobNumber = jobNumber;
      _activeCadStatus = status;
      _activeCadResult = result;
      _activeCadRawLayouts = rawLayouts;
      _navIndex = 1;
    });
  }

  Future<void> _releaseActiveCadJob() async {
    if (_activeCadJobId == null || _activeCadRawLayouts.isEmpty) return;
    final receipt = await _api.releaseJob(
      jobId: _activeCadJobId!,
      operatorId: 'OP-07',
      approvedRawLayouts: _activeCadRawLayouts,
    );
    setState(() {
      _activeCadStatus = receipt.status;
      _newlyMintedRemnants = receipt.registeredRemnants;
    });
    await _refreshAllData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Released $_activeCadJobNumber! Minted ${receipt.registeredRemnants.length} QR remnant(s).',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final remnantCount = _stockItems.where((s) => s.isRemnant).length;
    final isWide = MediaQuery.of(context).size.width >= 900;

    final pages = [
      CuttingJobsPage(
        api: _api,
        materials: _materials,
        jobs: _jobs,
        onRefreshAll: _refreshAllData,
        onOpenInCadStudio: _handleOpenInCadStudio,
        onJobReleased: (receipt) {
          setState(() => _newlyMintedRemnants = receipt.registeredRemnants);
        },
      ),
      _activeCadJobId == null
          ? const Center(
              child: Text(
                'Create or select a job in "Cutting Jobs" to launch the CAD Cut-Map Studio.',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
            )
          : Column(
              children: [
                if (_activeCadStatus == 'DRAFT')
                  Container(
                    width: double.infinity,
                    color: const Color.fromARGB(255, 108, 144, 235),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Text(
                          'DRAFT LAYOUT READY: $_activeCadJobNumber',
                          style:  TextStyle(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontFamily: 'monospace',
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            foregroundColor: Theme.of(context).colorScheme.onPrimary,
                          ),
                          onPressed: _releaseActiveCadJob,
                          icon: const Icon(Icons.send, size: 16),
                          label: const Text('Approve & Release to Cutting Floor'),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: CutLayoutCadPage(
                    key: ValueKey('cad-$_activeCadJobId-${_activeCadResult?.elapsedMs}'),
                    apiBaseUrl: widget.apiBaseUrl,
                    jobId: _activeCadJobId!,
                    jobNumber: _activeCadJobNumber,
                    initialResult: _activeCadResult,
                  ),
                ),
              ],
            ),
      RemnantInventoryPage(
        api: _api,
        materials: _materials,
        stockItems: _stockItems,
        newlyMintedRemnants: _newlyMintedRemnants,
        isSyncing: _isSyncing,
        onSyncStock: _refreshAllData,
      ),
      MaterialWorkflowPage(
        api: _api,
        materials: _materials,
        stockItems: _stockItems,
        onCatalogMutated: _refreshAllData,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: Theme.of(context).appBarTheme.foregroundColor,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.precision_manufacturing, color: Color(0xFF38BDF8)),
            SizedBox(width: 10),
            Text(
              'GLASS & ALU MES • 3-STAGE GUILLOTINE SUITE',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: const [
          // Padding(
          //   padding: const EdgeInsets.only(right: 16),
          //   child: StatusPill(
          //     label: _apiHealthy ? 'ENGINE ONLINE' : 'ENGINE OFFLINE',
          //     color: _apiHealthy
          //         ? Theme.of(context).badgeTheme.backgroundColor
          //         : Theme.of(context).colorScheme.errorContainer,
          //   ),
          // ),
        ],
      ),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: _navIndex,
              onDestinationSelected: (i) => setState(() => _navIndex = i),
              labelType: NavigationRailLabelType.all,
              backgroundColor: Theme.of(context).navigationRailTheme.backgroundColor,
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.assignment_outlined),
                  selectedIcon: Icon(Icons.assignment),
                  label: Text('Cutting Jobs'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.grid_on_outlined),
                  selectedIcon: Icon(Icons.grid_on),
                  label: Text('CAD Studio'),
                ),
                NavigationRailDestination(
                  icon: Badge(
                    label: Text('$remnantCount'),
                    child: const Icon(Icons.qr_code_2_outlined),
                  ),
                  selectedIcon: Badge(
                    label: Text('$remnantCount'),
                    child: const Icon(Icons.qr_code_2),
                  ),
                  label: const Text('Remnants'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.layers_outlined),
                  selectedIcon: Icon(Icons.layers),
                  label: Text('Materials CRUD'),
                ),
              ],
            ),
          if (isWide) const VerticalDivider(width: 1),
          Expanded(child: pages[_navIndex]),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _navIndex,
              onDestinationSelected: (i) => setState(() => _navIndex = i),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.assignment_outlined),
                  label: 'Jobs',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.grid_on_outlined),
                  label: 'CAD Map',
                ),
                NavigationDestination(
                  icon: Badge(
                    label: Text('$remnantCount'),
                    child: const Icon(Icons.qr_code_2),
                  ),
                  label: 'Remnants',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.layers_outlined),
                  label: 'Materials',
                ),
              ],
            ),
    );
  }
}
