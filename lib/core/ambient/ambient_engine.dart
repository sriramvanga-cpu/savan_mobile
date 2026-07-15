import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../intelligence/context_engine.dart';
import 'models.dart';
import 'context_analyzer.dart';
import 'suggestion_engine.dart';
import 'routine_engine.dart';
import 'behavior_engine.dart';
import 'recommendation_engine.dart';
import 'timeline_engine.dart';
import 'insight_engine.dart';

/// Immutable state container for the entire Ambient Intelligence Layer.
class AmbientState {
  final AnalyzedContext context;
  final List<SuggestionItem> suggestions;
  final List<InsightCard> insights;
  final List<Map<String, dynamic>> recommendations;
  final List<Map<String, dynamic>> timeline;
  final Map<String, dynamic> habits;
  final RoutinePhase routinePhase;
  final String routineStatus;
  final bool isLoading;

  const AmbientState({
    required this.context,
    required this.suggestions,
    required this.insights,
    required this.recommendations,
    required this.timeline,
    required this.habits,
    required this.routinePhase,
    required this.routineStatus,
    required this.isLoading,
  });

  factory AmbientState.initial() {
    return AmbientState(
      context: AnalyzedContext.empty(),
      suggestions: [],
      insights: [],
      recommendations: [],
      timeline: [],
      habits: {},
      routinePhase: RoutinePhase.sleep,
      routineStatus: 'Initializing system...',
      isLoading: true,
    );
  }

  AmbientState copyWith({
    AnalyzedContext? context,
    List<SuggestionItem>? suggestions,
    List<InsightCard>? insights,
    List<Map<String, dynamic>>? recommendations,
    List<Map<String, dynamic>>? timeline,
    Map<String, dynamic>? habits,
    RoutinePhase? routinePhase,
    String? routineStatus,
    bool? isLoading,
  }) {
    return AmbientState(
      context: context ?? this.context,
      suggestions: suggestions ?? this.suggestions,
      insights: insights ?? this.insights,
      recommendations: recommendations ?? this.recommendations,
      timeline: timeline ?? this.timeline,
      habits: habits ?? this.habits,
      routinePhase: routinePhase ?? this.routinePhase,
      routineStatus: routineStatus ?? this.routineStatus,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Central orchestrator coordinating all Ambient Intelligence sub-modules.
class AmbientEngine extends StateNotifier<AmbientState> {
  final Ref _ref;
  Timer? _refreshTimer;

  AmbientEngine(this._ref, {bool enableTimer = true})
    : super(AmbientState.initial()) {
    // 1. Initial analysis run
    refreshEngine();

    // 2. Reactively refresh when the underlying ContextEngine context changes
    _ref.listen(contextEngineProvider, (previous, next) {
      refreshEngine();
    });

    // 3. Periodically run analysis every 10 seconds for live environmental updates
    if (enableTimer) {
      _refreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
        refreshEngine();
      });
    }
  }

  /// Refreshes all engines based on the latest analyzed context.
  Future<void> refreshEngine() async {
    try {
      final analyzer = _ref.read(contextAnalyzerProvider);
      final suggestionEng = _ref.read(suggestionEngineProvider);
      final insightEng = _ref.read(insightEngineProvider);

      final routineEng = RoutineEngine();
      final behaviorEng = BehaviorEngine();
      final recommendationEng = RecommendationEngine();
      final timelineEng = TimelineEngine();

      // Analyze raw context
      final analyzedContext = await analyzer.analyzeCurrentContext();

      // Generate suggestions and insights
      final suggestions = suggestionEng.generateSuggestions(analyzedContext);
      final insights = insightEng.generateInsights(analyzedContext);

      // Generate additional details
      final recommendations = recommendationEng.getRecommendations(
        analyzedContext,
      );
      final timeline = timelineEng.buildTimeline(analyzedContext);
      final habits = behaviorEng.analyzeBehaviorHabits(analyzedContext);
      final routinePhase = routineEng.getRoutinePhase(
        analyzedContext.currentTime,
      );
      final routineStatus = routineEng.getRoutineStatusMessage(analyzedContext);

      state = AmbientState(
        context: analyzedContext,
        suggestions: suggestions,
        insights: insights,
        recommendations: recommendations,
        timeline: timeline,
        habits: habits,
        routinePhase: routinePhase,
        routineStatus: routineStatus,
        isLoading: false,
      );
    } catch (e) {
      // Fallback state on error to prevent application crashes
      state = state.copyWith(isLoading: false);
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }
}

/// Provider to access the [AmbientEngine] state globally.
final ambientEngineProvider =
    StateNotifierProvider<AmbientEngine, AmbientState>((ref) {
      return AmbientEngine(ref);
    });
