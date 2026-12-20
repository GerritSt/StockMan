import 'package:stockman/src/providers/stock_data.dart';
import 'package:flutter/material.dart';
import 'package:stockman/src/Pages/Home/add_cattle_page.dart';
import 'package:stockman/src/Pages/Home/cattle_info_page.dart';
import 'package:stockman/src/config/constants.dart';
import 'package:stockman/src/config/text_theme.dart';
import 'package:stockman/src/herd/tag_lookup.dart';
import 'package:stockman/src/models/cattle_profile.dart';

class HomePage extends StatefulWidget {
  final String farmerId;
  final String farmId;
  final String campId;
  const HomePage({
    super.key,
    required this.farmerId,
    required this.farmId,
    required this.campId,
    required this.loadHerd,
  });

  final Future<Map<String, Cattle>> Function() loadHerd;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final StockData _data = context.stock;
  // _selectedCattle is a set of selected cattle entries
  final Set<Cattle> _selectedCattle = {};
  // if true selection mode is enabled
  bool _selectionMode = false;
  // Dedicated ScrollController for ListView and Scrollbar
  final ScrollController _scrollController = ScrollController();
  late Future<Map<String, Cattle>> _herd;

  @override
  void initState() {
    super.initState();
    _herd = widget.loadHerd();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final request = widget.loadHerd();
    setState(() {
      _selectedCattle.clear();
      _selectionMode = false;
      _herd = request;
    });
    try {
      await request;
    } catch (_) {
      // FutureBuilder shows the failure. RefreshIndicator only awaits completion.
    }
  }

  // Null closes the field. An empty query keeps the field and all rows.
  String? _query;

  void _setSearch(String? query) {
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    setState(() {
      _selectionMode = false;
      _selectedCattle.clear();
      _query = query;
    });
  }

  void _toggleSelection(Cattle cattleEntry) {
    setState(() {
      if (_selectedCattle.contains(cattleEntry)) {
        _selectedCattle.remove(cattleEntry);
        if (_selectedCattle.isEmpty) {
          _selectionMode = false;
        }
      } else {
        _selectedCattle.add(cattleEntry);
        _selectionMode = true;
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Delete selected cattle
  // Firstly show popup asking if user is sure
  void _deleteSelectedCattle() async {
    final selected = _selectedCattle.toList();
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Cattle'),
          content: Text(
            'Are you sure you want to delete ${_selectedCattle.length} selected cattle?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted || !_selectionMode) return;
    final service = _data;
    var failed = 0;
    for (final cattle in selected) {
      if (!mounted) return;
      try {
        await service.deleteCattle(
          cattleId: cattle.id,
          farmId: widget.farmId,
          campId: widget.campId,
        );
      } catch (_) {
        failed++;
      }
    }
    if (!mounted) return;
    if (failed > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete $failed animal(s). Check the herd.')),
      );
    }
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _query == null
            ? const Text('StockMan', style: TextColorTheme.heading)
            : TextField(
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(hintText: 'Find tag in camp'),
                textInputAction: TextInputAction.search,
                onChanged: _setSearch,
              ),
        actions: [
          if (_selectionMode)
            IconButton(
              onPressed: _deleteSelectedCattle,
              icon: const Icon(Icons.delete),
            ),
          IconButton(
            tooltip: _query == null ? 'Find cattle' : 'Close search',
            onPressed: () => _setSearch(_query == null ? '' : null),
            icon: Icon(_query == null ? Icons.search : Icons.close),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        // List of all the cattle
        child: FutureBuilder<Map<String, Cattle>>(
          future: _herd,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting ||
                snapshot.connectionState == ConnectionState.active) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('Could not load this herd.'),
                  TextButton(onPressed: _refresh, child: const Text('Retry')),
                ]),
              );
            }
            if (snapshot.connectionState == ConnectionState.done) {
              // dlog('Connection is done, get cattle from snapshot.data: ${snapshot.data}');
              final cattleMap = snapshot.data;
              // First check if data exists or is empty
              if (cattleMap == null || cattleMap.isEmpty) {
                dlog('cattleMap is null or empty: ${cattleMap.toString()}');
                return const Center(child: Text('No cattle found!'));
              }
              final result = findTags(cattleMap.values, _query ?? '');
              final cattleList = result.matches;
              final list = Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                trackVisibility: true,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  controller: _scrollController,
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: cattleList.length,
                  itemBuilder: (context, index) {
                    final listEntry = cattleList[index];
                    return ListEntryFormat(
                      key: ValueKey(listEntry.id),
                      cattleEntry: listEntry,
                      isSelected: _selectedCattle.contains(listEntry),
                      onSelected: _toggleSelection,
                      selectionMode: _selectionMode,
                      refreshCattleData: _refresh,
                    );
                  },
                ),
              );
              if (_query == null) return list;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      cattleList.isEmpty
                          ? 'No match in ${cattleMap.length} loaded cattle'
                          : '${cattleList.length} of ${cattleMap.length} loaded cattle',
                    ),
                  ),
                  if (result.exactCount > 1)
                    const Text('Same tag on multiple animals. Check details.'),
                  Expanded(child: list),
                ],
              );
            }
            return const Center(child: Text('An error occurred'));
          },
        ),
      ),
      // Add cattle button
      floatingActionButton: !_data.canManageHerd ? null : FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => AddCattlePage(
                    farmerId: widget.farmerId,
                    farmId: widget.farmId,
                    campId: widget.campId,
                    refreshCattleData: _refresh)),
          );
        },
        icon: Icon(Icons.add),
        tooltip: 'Add Cattle',
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        label: Text('Add cattle'),
      ),
    );
  }
}

// this is the format of each entry in the list(this is the card and everything in it)
class ListEntryFormat extends StatelessWidget {
  const ListEntryFormat({
    super.key,
    required this.cattleEntry,
    required this.isSelected,
    required this.onSelected,
    required this.selectionMode,
    required this.refreshCattleData,
  });

  // Format: { "name": "Cow 1", "breed": "Holstein", "age": 5 }
  final Cattle cattleEntry;
  final bool isSelected;
  final ValueChanged<Cattle> onSelected;
  final bool selectionMode;
  final VoidCallback refreshCattleData;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 7, right: 7, top: 5),
      child: ListTile(
        title: Row(
          children: [
            Flexible(child: Text(cattleEntry.tagNumber)),
            if (cattleEntry.tagColour != null) ...[
              SizedBox(width: 8),
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getColorFromString(cattleEntry.tagColour!),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
        subtitle: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Show status instead of sex
            Text(cattleEntry.status),
            // Show birth date or group name instead of weight
            Flexible(
              child: Text(
                cattleEntry.groupName ??
                    (cattleEntry.birthDate != null
                        ? 'Born: ${cattleEntry.birthDate!.year}'
                        : 'No info'),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        leading: Icon(Icons.pets),
        trailing: selectionMode
            ? (isSelected
                ? Icon(Icons.check_box)
                : Icon(Icons.check_box_outline_blank))
            : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        visualDensity: VisualDensity.comfortable,
        onTap: () {
          if (selectionMode) {
            onSelected(cattleEntry);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CattleInfoPage(
                  cattle: cattleEntry,
                  refreshCattleData: refreshCattleData,
                ),
              ),
            );
          }
        },
        onLongPress: context.stock.canManageHerd ? () => onSelected(cattleEntry) : null,
        selected: isSelected,
      ),
    );
  }

  // Helper method to convert color string to Color
  Color _getColorFromString(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'yellow':
        return Colors.yellow;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
