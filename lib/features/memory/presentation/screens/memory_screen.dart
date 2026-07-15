import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/memory/memory_engine.dart';
import '../../../../core/memory/models.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../shared/widgets/design_system/widget_library.dart';

class MemoryScreen extends ConsumerStatefulWidget {
  const MemoryScreen({super.key});

  @override
  ConsumerState<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends ConsumerState<MemoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _viewTabController;
  final TextEditingController _searchController = TextEditingController();

  String? _selectedNodeId;
  bool _showAddMemorySheet = false;

  @override
  void initState() {
    super.initState();
    _viewTabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _viewTabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  IconData _getCategoryIcon(MemoryCategory category) {
    switch (category) {
      case MemoryCategory.project:
        return Icons.workspaces_outlined;
      case MemoryCategory.people:
        return Icons.people_outline;
      case MemoryCategory.place:
        return Icons.place_outlined;
      case MemoryCategory.conversation:
        return Icons.forum_outlined;
      case MemoryCategory.file:
        return Icons.insert_drive_file_outlined;
      case MemoryCategory.meeting:
        return Icons.calendar_today_outlined;
      case MemoryCategory.task:
        return Icons.task_alt;
      case MemoryCategory.idea:
        return Icons.lightbulb_outline;
      case MemoryCategory.bookmark:
        return Icons.bookmark_border;
    }
  }

  Color _getCategoryColor(MemoryCategory category) {
    switch (category) {
      case MemoryCategory.project:
        return AppColors.jarvisCyan;
      case MemoryCategory.people:
        return Colors.blue;
      case MemoryCategory.place:
        return Colors.teal;
      case MemoryCategory.conversation:
        return Colors.green;
      case MemoryCategory.file:
        return Colors.indigo;
      case MemoryCategory.meeting:
        return Colors.amber;
      case MemoryCategory.task:
        return Colors.purple;
      case MemoryCategory.idea:
        return Colors.pink;
      case MemoryCategory.bookmark:
        return Colors.deepOrange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final engineState = ref.watch(memoryEngineProvider);
    final engine = ref.read(memoryEngineProvider.notifier);
    final filteredItems = engine.filteredMemories;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: PremiumAppBar(
        title: Text(
          'MEMORY VAULT',
          style: AppTypography.telemetry(
            color: theme.colorScheme.onSurface,
            fontSize: 14,
          ),
        ),
        actions: [
          // Clear filters button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => engine.clearFilters(),
          ),
          // Add new mock memory button
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => setState(() => _showAddMemorySheet = true),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ─── 1. SEARCH BAR & FILTERS HUD ───
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: GlassContainer(
                borderRadius: 20.0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                opacity: 0.1,
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search people, projects, files...',
                        hintStyle: TextStyle(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.4,
                          ),
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        prefixIcon: Icon(
                          Icons.search,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.5,
                          ),
                        ),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  engine.updateSearchQuery('');
                                },
                              )
                            : null,
                      ),
                      onChanged: (val) => engine.updateSearchQuery(val),
                    ),
                    const Divider(height: 1, color: Colors.white12),
                    const SizedBox(height: 8),

                    // Filter toggles: Pinned, Favorites
                    Row(
                      children: [
                        _buildFilterToggleChip(
                          label: 'PINNED',
                          active: engineState.showOnlyPinned,
                          onTap: () => engine.toggleShowOnlyPinned(),
                        ),
                        const SizedBox(width: 8),
                        _buildFilterToggleChip(
                          label: 'FAVORITES',
                          active: engineState.showOnlyFavorites,
                          onTap: () => engine.toggleShowOnlyFavorites(),
                        ),
                        const Spacer(),
                        if (engineState.selectedTag != null)
                          GestureDetector(
                            onTap: () => engine.selectTag(null),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.jarvisCyan.withValues(
                                  alpha: 0.2,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    '#${engineState.selectedTag}',
                                    style: AppTypography.telemetry(
                                      color: AppColors.jarvisCyan,
                                      fontSize: 9,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.close,
                                    color: AppColors.jarvisCyan,
                                    size: 10,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ─── 2. CATEGORY HORIZONTAL SEPARATOR SWITCHER ───
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _buildCategoryChip(
                    null,
                    'ALL MEMORIES',
                    engineState.selectedCategory == null,
                  ),
                  ...MemoryCategory.values.map((category) {
                    final isSelected = engineState.selectedCategory == category;
                    return _buildCategoryChip(
                      category,
                      category.name.toUpperCase(),
                      isSelected,
                    );
                  }),
                ],
              ),
            ),

            // ─── 3. VIEW TAB SELECTOR (Timeline, Collections, Graph) ───
            Container(
              height: 48,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _viewTabController,
                indicator: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.primary.withValues(alpha: 0.4),
                  ),
                ),
                labelStyle: AppTypography.telemetry(
                  color: theme.colorScheme.primary,
                  fontSize: 10,
                ),
                labelColor: theme.colorScheme.primary,
                unselectedLabelColor: theme.colorScheme.onSurface.withValues(
                  alpha: 0.6,
                ),
                tabs: const [
                  Tab(text: 'TIMELINE'),
                  Tab(text: 'COLLECTIONS'),
                  Tab(text: 'GRAPH'),
                ],
              ),
            ),

            // ─── 4. DISPLAY VIEWS ───
            Expanded(
              child: TabBarView(
                controller: _viewTabController,
                physics:
                    const NeverScrollableScrollPhysics(), // Prevent drag confusion with graph
                children: [
                  // VIEW 1: TIMELINE VIEW
                  _buildTimelineView(filteredItems),

                  // VIEW 2: COLLECTIONS VIEW
                  _buildCollectionsView(filteredItems),

                  // VIEW 3: GRAPH VIEW
                  _buildGraphView(engineState),
                ],
              ),
            ),
          ],
        ),
      ),

      // ─── 5. MOCK NEW MEMORY SHEET FORM ───
      bottomSheet: _showAddMemorySheet ? _buildAddMemorySheet(engine) : null,
    );
  }

  // Filter Toggle Chip Widget
  Widget _buildFilterToggleChip({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
              : Colors.black.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active
                ? Theme.of(context).colorScheme.primary
                : Colors.white12,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.telemetry(
            color: active
                ? Theme.of(context).colorScheme.primary
                : Colors.white60,
            fontSize: 9,
          ),
        ),
      ),
    );
  }

  // Category Selector Chip Widget
  Widget _buildCategoryChip(
    MemoryCategory? category,
    String label,
    bool active,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: () =>
            ref.read(memoryEngineProvider.notifier).selectCategory(category),
        child: Chip(
          label: Text(
            label,
            style: AppTypography.telemetry(
              color: active
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
              fontSize: 9,
            ),
          ),
          backgroundColor: active
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.surface.withValues(alpha: 0.2),
          side: BorderSide(
            color: active
                ? Theme.of(context).colorScheme.primary
                : Colors.white12,
          ),
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }

  // ============================================================================
  // TIMELINE VIEW
  // ============================================================================
  Widget _buildTimelineView(List<MemoryItem> items) {
    final theme = Theme.of(context);
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No memories resolved matching active query.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isLast = index == items.length - 1;
        final modeColor = _getCategoryColor(item.category);

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Chronological Connector Bar
              Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: modeColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: modeColor, width: 1.5),
                    ),
                    child: Icon(
                      _getCategoryIcon(item.category),
                      size: 16,
                      color: modeColor,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isLast
                          ? Colors.transparent
                          : theme.colorScheme.onSurface.withValues(alpha: 0.1),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),

              // Memory Card Info
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: GlassContainer(
                    borderRadius: 16.0,
                    padding: const EdgeInsets.all(16),
                    opacity: 0.1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.category.name.toUpperCase(),
                              style: AppTypography.telemetry(
                                color: modeColor,
                                fontSize: 8,
                              ),
                            ),
                            Text(
                              '${item.timestamp.hour.toString().padLeft(2, '0')}:${item.timestamp.minute.toString().padLeft(2, '0')}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.5,
                                ),
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.7,
                            ),
                            fontSize: 12,
                          ),
                        ),

                        // Render dynamic elements (place/location)
                        if (item.location != null) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.place_outlined,
                                size: 12,
                                color: Colors.white60,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                item.location!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 10,
                                  color: Colors.white60,
                                ),
                              ),
                            ],
                          ),
                        ],

                        // Render tags row
                        if (item.tags.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: item.tags.map((tag) {
                              return GestureDetector(
                                onTap: () => ref
                                    .read(memoryEngineProvider.notifier)
                                    .selectTag(tag),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: Colors.white10),
                                  ),
                                  child: Text(
                                    '#$tag',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 9,
                                      color: AppColors.jarvisCyan,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],

                        // Actions Row (favorite, pin)
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: Icon(
                                item.isPinned
                                    ? Icons.push_pin
                                    : Icons.push_pin_outlined,
                                size: 16,
                                color: item.isPinned
                                    ? AppColors.jarvisCyan
                                    : Colors.white54,
                              ),
                              onPressed: () => ref
                                  .read(memoryEngineProvider.notifier)
                                  .togglePinStatus(item.id),
                            ),
                            IconButton(
                              icon: Icon(
                                item.isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 16,
                                color: item.isFavorite
                                    ? Colors.red
                                    : Colors.white54,
                              ),
                              onPressed: () => ref
                                  .read(memoryEngineProvider.notifier)
                                  .toggleFavoriteStatus(item.id),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================================
  // COLLECTIONS VIEW
  // ============================================================================
  Widget _buildCollectionsView(List<MemoryItem> items) {
    final theme = Theme.of(context);
    final collections = {
      'Active Projects': items
          .where((m) => m.category == MemoryCategory.project)
          .toList(),
      'Stark Core Team': items
          .where((m) => m.category == MemoryCategory.people)
          .toList(),
      'Telemetry Assets': items
          .where(
            (m) =>
                m.category == MemoryCategory.file ||
                m.category == MemoryCategory.idea,
          )
          .toList(),
      'Recent Chats': items
          .where((m) => m.category == MemoryCategory.conversation)
          .toList(),
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: collections.entries.map((entry) {
        final title = entry.key;
        final list = entry.value;

        if (list.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                title.toUpperCase(),
                style: AppTypography.telemetry(
                  color: theme.colorScheme.primary,
                  fontSize: 10,
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: list.map((item) {
                  final color = _getCategoryColor(item.category);
                  return Container(
                    width: 180,
                    margin: const EdgeInsets.only(right: 12, bottom: 20),
                    child: GlassContainer(
                      borderRadius: 16.0,
                      padding: const EdgeInsets.all(12),
                      opacity: 0.1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            _getCategoryIcon(item.category),
                            color: color,
                            size: 20,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  // ============================================================================
  // INTERACTIVE MEMORY GRAPH VIEW
  // ============================================================================
  Widget _buildGraphView(MemoryEngineState state) {
    final currentSelectedNode = state.memories.firstWhere(
      (m) => m.id == _selectedNodeId,
      orElse: () => state.memories.first,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        return Stack(
          children: [
            // Graph Connections Canvas Drawing
            CustomPaint(
              size: Size(w, h),
              painter: _MemoryGraphPainter(
                nodes: state.nodes,
                connections: state.connections,
                width: w,
                height: h,
                selectedNodeId: _selectedNodeId,
              ),
            ),

            // Node widgets stacked on canvas positions
            ...state.nodes.map((node) {
              final left = node.position.dx * w - 24;
              final top = node.position.dy * h - 24;
              final color = _getCategoryColor(node.category);
              final isSelected = _selectedNodeId == node.id;

              return Positioned(
                left: left,
                top: top,
                child: GestureDetector(
                  onTap: () {
                    ref.read(hapticServiceProvider).light();
                    setState(() => _selectedNodeId = node.id);
                  },
                  child: Tooltip(
                    message: node.label,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color
                            : color.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? Colors.white : color,
                          width: isSelected ? 2.5 : 1.5,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.6),
                                  blurRadius: 16,
                                  spreadRadius: 2,
                                ),
                              ]
                            : null,
                      ),
                      child: Icon(
                        _getCategoryIcon(node.category),
                        color: isSelected ? Colors.black : Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              );
            }),

            // Top diagnostic overlay note
            Positioned(
              top: 10,
              left: 20,
              child: GlassContainer(
                borderRadius: 8.0,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                opacity: 0.2,
                child: Text(
                  'INTERACTIVE COGNITIVE NETWORK MAP',
                  style: AppTypography.telemetry(
                    color: Colors.white54,
                    fontSize: 8,
                  ),
                ),
              ),
            ),

            // Selected Node Details Glass Overlay (bottom drawer anchor)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: _buildNodeDetailPanel(currentSelectedNode),
            ),
          ],
        );
      },
    );
  }

  // Floating detail view for the focused node
  Widget _buildNodeDetailPanel(MemoryItem item) {
    final theme = Theme.of(context);
    final color = _getCategoryColor(item.category);

    return GlassContainer(
      borderRadius: 20.0,
      padding: const EdgeInsets.all(16),
      opacity: 0.2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(_getCategoryIcon(item.category), color: color, size: 16),
              const SizedBox(width: 8),
              Text(
                item.category.name.toUpperCase(),
                style: AppTypography.telemetry(color: color, fontSize: 8),
              ),
              const Spacer(),
              Text(
                '${item.timestamp.month}/${item.timestamp.day}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white54,
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            item.title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // FORM SHEET FOR ADDING A MOCK MEMORY
  // ============================================================================
  Widget _buildAddMemorySheet(MemoryEngine engine) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    String newTitle = '';
    String newDesc = '';
    MemoryCategory newCategory = MemoryCategory.project;

    return StatefulBuilder(
      builder: (context, setSheetState) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkBackground : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 20)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'COMMIT NEW TELEMETRY MEMORY',
                style: AppTypography.telemetry(
                  color: theme.colorScheme.primary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<MemoryCategory>(
                initialValue: newCategory,
                decoration: const InputDecoration(
                  labelText: 'Memory Category',
                  labelStyle: TextStyle(fontSize: 12),
                ),
                dropdownColor: isDark ? AppColors.darkBackground : Colors.white,
                items: MemoryCategory.values.map((cat) {
                  return DropdownMenuItem(
                    value: cat,
                    child: Text(
                      cat.name.toUpperCase(),
                      style: TextStyle(
                        color: theme.colorScheme.onSurface,
                        fontSize: 13,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (cat) {
                  if (cat != null) {
                    setSheetState(() => newCategory = cat);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Title / Subject',
                  labelStyle: TextStyle(fontSize: 12),
                ),
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 13,
                ),
                onChanged: (val) => newTitle = val,
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Summary Description',
                  labelStyle: TextStyle(fontSize: 12),
                ),
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 13,
                ),
                onChanged: (val) => newDesc = val,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    child: const Text('CANCEL'),
                    onPressed: () =>
                        setState(() => _showAddMemorySheet = false),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    child: const Text('COMMIT'),
                    onPressed: () {
                      if (newTitle.isNotEmpty && newDesc.isNotEmpty) {
                        engine.addMemory(
                          MemoryItem(
                            id: 'm_user_${DateTime.now().millisecondsSinceEpoch}',
                            title: newTitle,
                            description: newDesc,
                            category: newCategory,
                            timestamp: DateTime.now(),
                            tags: const ['user-logged'],
                          ),
                        );
                      }
                      setState(() => _showAddMemorySheet = false);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================================
// GRAPH CANVAS PAINTER
// ============================================================================
class _MemoryGraphPainter extends CustomPainter {
  final List<GraphNode> nodes;
  final List<MemoryConnection> connections;
  final double width;
  final double height;
  final String? selectedNodeId;

  _MemoryGraphPainter({
    required this.nodes,
    required this.connections,
    required this.width,
    required this.height,
    this.selectedNodeId,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..strokeWidth = 1.0;

    final highlightPaint = Paint()
      ..color = AppColors.jarvisCyan.withValues(alpha: 0.4)
      ..strokeWidth = 2.0;

    // Draw connection links
    for (final conn in connections) {
      final fromNode = nodes.firstWhere(
        (n) => n.id == conn.fromId,
        orElse: () => nodes.first,
      );
      final toNode = nodes.firstWhere(
        (n) => n.id == conn.toId,
        orElse: () => nodes.first,
      );

      final fromOffset = Offset(
        fromNode.position.dx * width,
        fromNode.position.dy * height,
      );
      final toOffset = Offset(
        toNode.position.dx * width,
        toNode.position.dy * height,
      );

      final isHighlight =
          selectedNodeId == conn.fromId || selectedNodeId == conn.toId;

      canvas.drawLine(
        fromOffset,
        toOffset,
        isHighlight ? highlightPaint : linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MemoryGraphPainter oldDelegate) => true;
}
