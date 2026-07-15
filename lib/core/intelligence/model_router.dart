import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Available swappable AI providers.
enum ModelProvider {
  gemini,
  openai,
  claude,
  deepseek,
  groq,
  ollama,
  openrouter,
  local,
}

/// LLM invocation configuration parameters.
class ModelConfig {
  final ModelProvider provider;
  final String modelName;
  final double temperature;
  final int maxTokens;

  const ModelConfig({
    required this.provider,
    required this.modelName,
    this.temperature = 0.2,
    this.maxTokens = 2048,
  });
}

/// Architecture for provider-independent model routing.
abstract class ModelRouter {
  /// Routes a prompt to the specified [ModelConfig] provider.
  Future<Map<String, dynamic>> route(
    ModelConfig config,
    String systemInstruction,
    String userPrompt,
  );
}

/// A placeholder implementation of the ModelRouter to satisfy tests.
class SavaanModelRouter implements ModelRouter {
  @override
  Future<Map<String, dynamic>> route(
    ModelConfig config,
    String systemInstruction,
    String userPrompt,
  ) async {
    // Model routing is mocked during Phase 2.8.
    return {
      'text':
          'Model response routed via ${config.provider.name} (${config.modelName}).',
      'provider': config.provider.name,
      'model': config.modelName,
    };
  }
}

/// Provider to access the [ModelRouter].
final modelRouterProvider = Provider<ModelRouter>((ref) {
  return SavaanModelRouter();
});
