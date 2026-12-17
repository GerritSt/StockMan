import 'package:flutter/material.dart';

import '../Pages/Home/home_page.dart';
import 'herd_repository.dart';

/// Each signed-in user and farm selection owns its own widget state.
class HerdWorkspace extends StatefulWidget {
  const HerdWorkspace({
    super.key,
    required this.userId,
    required this.repository,
    required this.openProfile,
  });

  final String userId;
  final HerdRepository repository;
  final VoidCallback openProfile;

  @override
  State<HerdWorkspace> createState() => _HerdWorkspaceState();
}

class _HerdWorkspaceState extends State<HerdWorkspace>
    with AutomaticKeepAliveClientMixin {
  late Future<List<HerdLocation>> _locations;
  HerdScope? _selected;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _selected = null;
    _locations = widget.repository.locations(widget.userId);
  }

  @override
  void didUpdateWidget(HerdWorkspace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId ||
        oldWidget.repository != widget.repository) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<List<HerdLocation>>(
      future: _locations,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _message('Could not load farms and camps.');
        }
        final places = snapshot.requireData;
        if (places.isEmpty) {
          return _message(
              'Create a farm and camp in Profile to start adding cattle.',
              setup: true);
        }
        final active = places.length == 1 ? places.single.scope : _selected;
        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: places.length == 1
                          ? Text(places.single.label,
                              overflow: TextOverflow.ellipsis)
                          : DropdownButton<HerdScope>(
                              isExpanded: true,
                              value: active,
                              hint: const Text('Choose farm and camp'),
                              items: [
                                for (final place in places)
                                  DropdownMenuItem(
                                    value: place.scope,
                                    child: Text(place.label,
                                        overflow: TextOverflow.ellipsis),
                                  ),
                              ],
                              onChanged: (scope) =>
                                  setState(() => _selected = scope),
                            ),
                    ),
                    IconButton(
                      tooltip: 'Reload farms and camps',
                      onPressed: () => setState(_load),
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
              ),
              if (active != null)
                Expanded(
                  child: HomePage(
                    key: ValueKey(active),
                    farmerId: active.userId,
                    farmId: active.farmId,
                    campId: active.campId,
                    loadHerd: () => widget.repository.herd(active),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _message(String text, {bool setup = false}) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(text, textAlign: TextAlign.center),
            if (setup)
              FilledButton(
                  onPressed: widget.openProfile,
                  child: const Text('Go to Profile')),
            TextButton(
                onPressed: () => setState(_load), child: const Text('Retry')),
          ]),
        ),
      );
}
