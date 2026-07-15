import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Semantic category labels for memories.
enum MemoryCategory { project, preference, interaction, fact, temporal }

/// A representation of a single structured memory item.
class MemoryItem {
  final String id;
  final String content;
  final MemoryCategory category;
  final double importanceScore; // 0.0 to 1.0 ranking
  final DateTime timestamp;

  const MemoryItem({
    required this.id,
    required this.content,
    required this.category,
    required this.importanceScore,
    required this.timestamp,
  });
}

/// Abstract contract governing memory persistence, ranking, and vector search.
abstract class MemoryManager {
  /// Store a new memory item.
  Future<void> store(
    String content, {
    required MemoryCategory category,
    double importance = 0.5,
  });

  /// Retrieve all memories matching a category.
  Future<List<MemoryItem>> retrieveByCategory(MemoryCategory category);

  /// Search memories using semantic keywords.
  Future<List<MemoryItem>> search(String query);

  /// Delete a memory item by ID.
  Future<void> delete(String id);

  /// Rank memories by relevance and score.
  List<MemoryItem> rank(List<MemoryItem> memories);
}

/// Mock memory manager to satisfy DI rules.
class SavaanMemoryManager implements MemoryManager {
  final List<MemoryItem> _memories = [];

  @override
  Future<void> store(
    String content, {
    required MemoryCategory category,
    double importance = 0.5,
  }) async {
    _memories.add(
      MemoryItem(
        id: 'mem_${DateTime.now().millisecondsSinceEpoch}',
        content: content,
        category: category,
        importanceScore: importance,
        timestamp: DateTime.now(),
      ),
    );
  }

  @override
  Future<List<MemoryItem>> retrieveByCategory(MemoryCategory category) async {
    return _memories.where((m) => m.category == category).toList();
  }

  @override
  Future<List<MemoryItem>> search(String query) async {
    return _memories
        .where((m) => m.content.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  @override
  Future<void> delete(String id) async {
    _memories.removeWhere((m) => m.id == id);
  }

  @override
  List<MemoryItem> rank(List<MemoryItem> memories) {
    // Sort descending by importance score
    memories.sort((a, b) => b.importanceScore.compareTo(a.importanceScore));
    return memories;
  }
}

/// Provider to access the [MemoryManager].
final memoryManagerProvider = Provider<MemoryManager>((ref) {
  return SavaanMemoryManager();
});
