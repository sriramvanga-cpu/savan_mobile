import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:savaan_mobile/core/memory/memory_engine.dart';
import 'package:savaan_mobile/core/memory/models.dart';
import 'package:savaan_mobile/core/services/logging_service.dart';
import 'package:savaan_mobile/core/services/haptic_service.dart';

// Mock Haptic Service to avoid native MethodChannel platform calls
class MockHapticServiceForMemoryTest extends HapticService {
  MockHapticServiceForMemoryTest() : super(AppLoggingService());

  @override
  Future<void> selection() async {}

  @override
  Future<void> light() async {}

  @override
  Future<void> success() async {}
}

void main() {
  group('MemoryEngine Unit Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          hapticServiceProvider.overrideWithValue(
            MockHapticServiceForMemoryTest(),
          ),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('Initializes with default mock memories and connections', () {
      final state = container.read(memoryEngineProvider);

      expect(state.memories.isNotEmpty, isTrue);
      expect(state.connections.isNotEmpty, isTrue);
      expect(state.nodes.length, equals(state.memories.length));
      expect(state.searchQuery, isEmpty);
      expect(state.selectedCategory, isNull);
      expect(state.selectedTag, isNull);
      expect(state.showOnlyPinned, isFalse);
      expect(state.showOnlyFavorites, isFalse);
    });

    test('Filters memories by text search query correctly', () {
      final notifier = container.read(memoryEngineProvider.notifier);

      notifier.updateSearchQuery('Stark');
      var filtered = notifier.filteredMemories;
      expect(
        filtered.every(
          (item) =>
              item.title.contains('Stark') ||
              item.description.contains('Stark'),
        ),
        isTrue,
      );
      expect(filtered.length, equals(1)); // Only Tony Stark

      notifier.updateSearchQuery('shaders');
      filtered = notifier.filteredMemories;
      expect(
        filtered.length,
        equals(3),
      ); // Holographic Projection UI, Discussion on Ambient Shaders, Visual Edge Tracing Shaders
    });

    test('Filters memories by category correctly', () {
      final notifier = container.read(memoryEngineProvider.notifier);

      notifier.selectCategory(MemoryCategory.people);
      var filtered = notifier.filteredMemories;
      expect(
        filtered.every((item) => item.category == MemoryCategory.people),
        isTrue,
      );
      expect(filtered.length, equals(2)); // Tony Stark, Jarvis

      notifier.selectCategory(MemoryCategory.project);
      filtered = notifier.filteredMemories;
      expect(
        filtered.every((item) => item.category == MemoryCategory.project),
        isTrue,
      );
      expect(
        filtered.length,
        equals(2),
      ); // Project Savaan Mobile, Holographic Projection UI
    });

    test('Filters memories by tag correctly', () {
      final notifier = container.read(memoryEngineProvider.notifier);

      notifier.selectTag('shaders');
      final filtered = notifier.filteredMemories;
      expect(filtered.every((item) => item.tags.contains('shaders')), isTrue);
    });

    test('Filters by pinned and favorite flags correctly', () {
      final notifier = container.read(memoryEngineProvider.notifier);

      notifier.toggleShowOnlyPinned();
      var filtered = notifier.filteredMemories;
      expect(filtered.every((item) => item.isPinned), isTrue);

      notifier.clearFilters();
      notifier.toggleShowOnlyFavorites();
      filtered = notifier.filteredMemories;
      expect(filtered.every((item) => item.isFavorite), isTrue);
    });

    test('Adds a new Memory item and updates graph nodes', () {
      final notifier = container.read(memoryEngineProvider.notifier);

      final originalCount = container
          .read(memoryEngineProvider)
          .memories
          .length;

      final newItem = MemoryItem(
        id: 'user_logged_1',
        title: 'New Telemetry Log',
        description: 'Test summary detail description.',
        category: MemoryCategory.idea,
        timestamp: DateTime.now(),
        tags: const ['test-tag'],
      );

      notifier.addMemory(newItem);

      final state = container.read(memoryEngineProvider);
      expect(state.memories.length, equals(originalCount + 1));
      expect(state.memories.first.id, equals('user_logged_1'));
      expect(state.nodes.length, equals(state.memories.length));
    });

    test('Toggles pin and favorite properties on a specific memory item', () {
      final notifier = container.read(memoryEngineProvider.notifier);

      final item = container.read(memoryEngineProvider).memories.first;
      final originalPinned = item.isPinned;

      notifier.togglePinStatus(item.id);
      expect(
        container.read(memoryEngineProvider).memories.first.isPinned,
        equals(!originalPinned),
      );
    });
  });
}
