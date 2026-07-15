import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/haptic_service.dart';
import 'models.dart';

// ============================================================================
// MEMORY ENGINE STATE
// ============================================================================
class MemoryEngineState {
  final List<MemoryItem> memories;
  final List<MemoryConnection> connections;
  final List<GraphNode> nodes;
  final String searchQuery;
  final MemoryCategory? selectedCategory;
  final String? selectedTag;
  final bool showOnlyPinned;
  final bool showOnlyFavorites;

  const MemoryEngineState({
    required this.memories,
    required this.connections,
    required this.nodes,
    required this.searchQuery,
    this.selectedCategory,
    this.selectedTag,
    required this.showOnlyPinned,
    required this.showOnlyFavorites,
  });

  factory MemoryEngineState.initial() {
    // 1. Initial Mock memories dataset
    final mockMemories = [
      MemoryItem(
        id: 'm_proj_1',
        title: 'Project Savaan Mobile',
        description:
            'Creating the premium Glassmorphic ambient Flutter application shell.',
        category: MemoryCategory.project,
        timestamp: DateTime(2026, 7, 14, 15, 30),
        tags: const ['flutter', 'saui', 'premium'],
        isPinned: true,
        isFavorite: true,
      ),
      MemoryItem(
        id: 'm_proj_2',
        title: 'Holographic Projection UI',
        description:
            'Prototyping shaders and rendering overlays for lens viewport displays.',
        category: MemoryCategory.project,
        timestamp: DateTime(2026, 7, 13, 10, 15),
        tags: const ['shaders', 'lens', 'opengl'],
      ),
      MemoryItem(
        id: 'm_peop_1',
        title: 'Tony Stark',
        description:
            'Lead engineering consultant. Calibrates cognitive telemetry networks.',
        category: MemoryCategory.people,
        timestamp: DateTime(2026, 7, 14, 12, 0),
        tags: const ['stark', 'consultant'],
        isPinned: true,
      ),
      MemoryItem(
        id: 'm_peop_2',
        title: 'Jarvis (AI)',
        description:
            'System diagnostic daemon. Runs automated compiler scripts.',
        category: MemoryCategory.people,
        timestamp: DateTime(2026, 7, 14, 8, 45),
        tags: const ['daemon', 'assistant'],
        isFavorite: true,
      ),
      MemoryItem(
        id: 'm_plac_1',
        title: 'Malibu Command Center',
        description:
            'Primary deployment workspace overlooking the ocean coordinates.',
        category: MemoryCategory.place,
        timestamp: DateTime(2026, 7, 12, 18, 0),
        tags: const ['malibu', 'headquarters'],
        location: '34.0259° N, 118.7798° W',
      ),
      MemoryItem(
        id: 'm_conv_1',
        title: 'Discussion on Ambient Shaders',
        description:
            'Tony aligned on using customized orbital gradients rather than static backdrops.',
        category: MemoryCategory.conversation,
        timestamp: DateTime(2026, 7, 14, 14, 20),
        tags: const ['shaders', 'design', 'review'],
      ),
      MemoryItem(
        id: 'm_file_1',
        title: 'telemetry_calibrations.bin',
        description:
            'Secure flash binary containing coefficient matrices for visual edge detection.',
        category: MemoryCategory.file,
        timestamp: DateTime(2026, 7, 14, 11, 10),
        tags: const ['binary', 'calibration'],
        filePath: '/storage/secure/telemetry_calibrations.bin',
      ),
      MemoryItem(
        id: 'm_meet_1',
        title: 'Weekly Telemetry Review',
        description:
            'Aligning on Phase 4 Voice auto-stops and Phase 5 Camera scanning overlays.',
        category: MemoryCategory.meeting,
        timestamp: DateTime(2026, 7, 14, 16, 0),
        tags: const ['telemetry', 'weekly'],
        location: 'Malibu Conference Grid A',
      ),
      MemoryItem(
        id: 'm_task_1',
        title: 'Configure GoRouter Shell Routing',
        description:
            'Completed clean integration of sub-navigation tabs within RootScaffold.',
        category: MemoryCategory.task,
        timestamp: DateTime(2026, 7, 14, 9, 30),
        tags: const ['gorouter', 'routing'],
      ),
      MemoryItem(
        id: 'm_idea_1',
        title: 'Visual Edge Tracing Shaders',
        description:
            'Leverage custom vertex shaders for hardware-accelerated document quad cropping.',
        category: MemoryCategory.idea,
        timestamp: DateTime(2026, 7, 13, 21, 15),
        tags: const ['shaders', 'math'],
        isFavorite: true,
      ),
      MemoryItem(
        id: 'm_book_1',
        title: 'Apple Intelligence Architecture PDF',
        description:
            'A study on context indexes, always-on voice pipes, and security boundaries.',
        category: MemoryCategory.bookmark,
        timestamp: DateTime(2026, 7, 11, 11, 0),
        tags: const ['research', 'ai'],
        metadata:
            'https://developer.apple.com/machine-learning/architecture.pdf',
      ),
    ];

    // 2. Initial Mock connections dataset
    final mockConnections = [
      const MemoryConnection(
        fromId: 'm_proj_1',
        toId: 'm_meet_1',
        relationship: 'belongs_to',
      ),
      const MemoryConnection(
        fromId: 'm_peop_1',
        toId: 'm_conv_1',
        relationship: 'mentioned_in',
      ),
      const MemoryConnection(
        fromId: 'm_file_1',
        toId: 'm_proj_1',
        relationship: 'associated_with',
      ),
      const MemoryConnection(
        fromId: 'm_idea_1',
        toId: 'm_proj_2',
        relationship: 'implements',
      ),
      const MemoryConnection(
        fromId: 'm_peop_1',
        toId: 'm_proj_1',
        relationship: 'created_by',
      ),
    ];

    // 3. Generate static/initial node coordinates for layout graph
    final mockNodes = _generateGraphNodes(mockMemories);

    return MemoryEngineState(
      memories: mockMemories,
      connections: mockConnections,
      nodes: mockNodes,
      searchQuery: '',
      showOnlyPinned: false,
      showOnlyFavorites: false,
    );
  }

  MemoryEngineState copyWith({
    List<MemoryItem>? memories,
    List<MemoryConnection>? connections,
    List<GraphNode>? nodes,
    String? searchQuery,
    MemoryCategory? selectedCategory,
    String? selectedTag,
    bool? showOnlyPinned,
    bool? showOnlyFavorites,
  }) {
    return MemoryEngineState(
      memories: memories ?? this.memories,
      connections: connections ?? this.connections,
      nodes: nodes ?? this.nodes,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory:
          selectedCategory == null && this.selectedCategory != null
          ? this.selectedCategory
          : selectedCategory, // Note: supports passing null to reset
      selectedTag: selectedTag,
      showOnlyPinned: showOnlyPinned ?? this.showOnlyPinned,
      showOnlyFavorites: showOnlyFavorites ?? this.showOnlyFavorites,
    );
  }

  /// Helper to generate GraphNode placements
  static List<GraphNode> _generateGraphNodes(List<MemoryItem> items) {
    final random = Random(42); // Stable seed
    return items.map((item) {
      // Coordinates normalized within 0.1 - 0.9 boundaries
      final x = 0.1 + random.nextDouble() * 0.8;
      final y = 0.1 + random.nextDouble() * 0.8;
      return GraphNode(
        id: item.id,
        label: item.title,
        category: item.category,
        position: Offset(x, y),
      );
    }).toList();
  }
}

// ============================================================================
// MEMORY ENGINE NOTIFIER
// ============================================================================
class MemoryEngine extends StateNotifier<MemoryEngineState> {
  final Ref _ref;

  MemoryEngine(this._ref) : super(MemoryEngineState.initial());

  // ============================================================================
  // SEARCH & FILTER INTERFACES
  // ============================================================================

  /// Updates natural language text search query.
  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    _ref.read(hapticServiceProvider).light();
  }

  /// Filters by category. Passes null to reset.
  void selectCategory(MemoryCategory? category) {
    // We override copyWith behavior here to allow clearing selectedCategory
    state = MemoryEngineState(
      memories: state.memories,
      connections: state.connections,
      nodes: state.nodes,
      searchQuery: state.searchQuery,
      selectedCategory: category,
      selectedTag: state.selectedTag,
      showOnlyPinned: state.showOnlyPinned,
      showOnlyFavorites: state.showOnlyFavorites,
    );
    _ref.read(hapticServiceProvider).light();
  }

  /// Filters by tag selection. Passes null to reset.
  void selectTag(String? tag) {
    state = state.copyWith(selectedTag: tag);
    _ref.read(hapticServiceProvider).light();
  }

  /// Toggle pinned items filter constraint.
  void toggleShowOnlyPinned() {
    state = state.copyWith(showOnlyPinned: !state.showOnlyPinned);
    _ref.read(hapticServiceProvider).light();
  }

  /// Toggle favorite items filter constraint.
  void toggleShowOnlyFavorites() {
    state = state.copyWith(showOnlyFavorites: !state.showOnlyFavorites);
    _ref.read(hapticServiceProvider).light();
  }

  /// Clears all filters back to raw database queries.
  void clearFilters() {
    state = MemoryEngineState(
      memories: state.memories,
      connections: state.connections,
      nodes: state.nodes,
      searchQuery: '',
      selectedCategory: null,
      selectedTag: null,
      showOnlyPinned: false,
      showOnlyFavorites: false,
    );
    _ref.read(hapticServiceProvider).light();
  }

  // ============================================================================
  // MEMORY MANAGEMENT
  // ============================================================================

  /// Adds a new Memory item into the local cache.
  void addMemory(MemoryItem item) {
    final updatedMemories = List<MemoryItem>.from(state.memories)
      ..insert(0, item);
    final updatedNodes = MemoryEngineState._generateGraphNodes(updatedMemories);

    state = state.copyWith(memories: updatedMemories, nodes: updatedNodes);
    _ref.read(hapticServiceProvider).success();
  }

  /// Links two memories together with a relationship connection.
  void addConnection(String fromId, String toId, String relationship) {
    final connection = MemoryConnection(
      fromId: fromId,
      toId: toId,
      relationship: relationship,
    );
    state = state.copyWith(
      connections: List<MemoryConnection>.from(state.connections)
        ..add(connection),
    );
    _ref.read(hapticServiceProvider).light();
  }

  /// Toggle pinned item status.
  void togglePinStatus(String id) {
    state = state.copyWith(
      memories: state.memories.map((m) {
        if (m.id == id) {
          return m.copyWith(isPinned: !m.isPinned);
        }
        return m;
      }).toList(),
    );
    _ref.read(hapticServiceProvider).selection();
  }

  /// Toggle favorite item status.
  void toggleFavoriteStatus(String id) {
    state = state.copyWith(
      memories: state.memories.map((m) {
        if (m.id == id) {
          return m.copyWith(isFavorite: !m.isFavorite);
        }
        return m;
      }).toList(),
    );
    _ref.read(hapticServiceProvider).selection();
  }

  // ============================================================================
  // QUERIED GETTER RESULTS
  // ============================================================================

  /// Returns the current list of memory items filtered by all constraints.
  List<MemoryItem> get filteredMemories {
    return state.memories.where((item) {
      // 1. Text Search matching title, description, or tags
      if (state.searchQuery.isNotEmpty) {
        final query = state.searchQuery.toLowerCase();
        final matchesTitle = item.title.toLowerCase().contains(query);
        final matchesDesc = item.description.toLowerCase().contains(query);
        final matchesTags = item.tags.any(
          (t) => t.toLowerCase().contains(query),
        );
        if (!matchesTitle && !matchesDesc && !matchesTags) return false;
      }

      // 2. Category selection matching
      if (state.selectedCategory != null &&
          item.category != state.selectedCategory) {
        return false;
      }

      // 3. Tag selection matching
      if (state.selectedTag != null && !item.tags.contains(state.selectedTag)) {
        return false;
      }

      // 4. Pinned filter matching
      if (state.showOnlyPinned && !item.isPinned) {
        return false;
      }

      // 5. Favorite filter matching
      if (state.showOnlyFavorites && !item.isFavorite) {
        return false;
      }

      return true;
    }).toList();
  }

  /// Extracted list of all unique tags in the memory vault.
  List<String> get allUniqueTags {
    final tags = <String>{};
    for (final m in state.memories) {
      tags.addAll(m.tags);
    }
    return tags.toList()..sort();
  }
}

/// Provider to access the [MemoryEngine] globally.
final memoryEngineProvider =
    StateNotifierProvider<MemoryEngine, MemoryEngineState>((ref) {
      return MemoryEngine(ref);
    });
