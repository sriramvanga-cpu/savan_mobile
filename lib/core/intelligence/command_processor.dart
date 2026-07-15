import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/logging_service.dart';
import '../services/permission_service.dart';
import '../services/sound_service.dart';
import 'action_dispatcher.dart';
import 'capability_registry.dart';
import 'intelligence_errors.dart';
import 'intent_parser.dart';

/// Processor handling user text/voice prompt inputs.
abstract class CommandProcessor {
  /// Evaluates and routes a raw prompt to the appropriate hardware or software capability.
  Future<void> process(String prompt);
}

/// Concrete implementation of the core intelligence pipeline.
class SavaanCommandProcessor implements CommandProcessor {
  final Ref _ref;
  final LoggingService _logger;

  SavaanCommandProcessor(this._ref, this._logger);

  @override
  Future<void> process(String prompt) async {
    _logger.info('COMMAND_PROCESSOR: Received prompt input: "$prompt"');

    // 1. Intent Parser
    final intent = _ref.read(intentParserProvider).parse(prompt);
    _logger.info('COMMAND_PROCESSOR: Intent resolved: ${intent.runtimeType}');

    if (intent is UnknownIntent) {
      await _ref.read(soundServiceProvider).playError();
      throw AIException(
        'Ambiguous command. Intelligence engine cannot map action.',
      );
    }

    // 2. Map Intent to required permissions and capabilities
    final reqs = _getIntentRequirements(intent);
    final capability = reqs['capability'] as AppCapability;
    final permission = reqs['permission'] as AppPermission?;

    // 3. Permission Engine validation
    if (permission != null) {
      final isGranted = await _ref
          .read(permissionServiceProvider)
          .isGranted(permission);
      if (!isGranted) {
        await _ref.read(soundServiceProvider).playWarning();
        throw PermissionException(
          'Missing authorization for required permission: ${permission.name}',
        );
      }
    }

    // 4. Capability Registry check
    final isSupported = _ref
        .read(capabilityRegistryProvider)
        .isSupported(capability);
    if (!isSupported) {
      await _ref.read(soundServiceProvider).playError();
      throw PermissionException(
        'Device profile does not support target capability: ${capability.name}',
      );
    }

    // 5. Action Dispatcher execution
    _logger.info(
      'COMMAND_PROCESSOR: Pre-flight checks passed. Dispatching action.',
    );
    await _ref.read(soundServiceProvider).playConfirmation();
    await _dispatchIntent(intent);
  }

  Map<String, dynamic> _getIntentRequirements(UserIntent intent) {
    if (intent is CallIntent) {
      return {
        'capability': AppCapability.canCall,
        'permission': AppPermission.contacts,
      };
    } else if (intent is OpenCalendarIntent) {
      return {
        'capability': AppCapability.canReadCalendar,
        'permission': AppPermission.calendar,
      };
    } else if (intent is NavigateIntent) {
      return {
        'capability': AppCapability.canNavigate,
        'permission': AppPermission.location,
      };
    } else if (intent is StartRecordingIntent) {
      return {
        'capability': AppCapability.canRecordAudio,
        'permission': AppPermission.microphone,
      };
    } else if (intent is ResumeProjectIntent) {
      return {'capability': AppCapability.canCreateNotes, 'permission': null};
    } else if (intent is ReadNotificationsIntent) {
      return {
        'capability': AppCapability.canReadCalendar,
        'permission': AppPermission.notifications,
      };
    }
    return {'capability': AppCapability.canCreateNotes, 'permission': null};
  }

  Future<void> _dispatchIntent(UserIntent intent) async {
    final dispatcher = _ref.read(actionDispatcherProvider);

    if (intent is CallIntent) {
      await dispatcher.dispatchEmail(); // mockup
    } else if (intent is OpenCalendarIntent) {
      await dispatcher.dispatchCalendar();
    } else if (intent is NavigateIntent) {
      await dispatcher.dispatchMaps(intent.destination);
    } else if (intent is StartRecordingIntent) {
      await dispatcher.dispatchVoice();
    } else if (intent is ResumeProjectIntent) {
      await dispatcher.dispatchProjects();
    } else if (intent is ReadNotificationsIntent) {
      await dispatcher.dispatchNotifications();
    }
  }
}

/// Provider to access the [CommandProcessor].
final commandProcessorProvider = Provider<CommandProcessor>((ref) {
  final logger = ref.watch(loggingServiceProvider);
  return SavaanCommandProcessor(ref, logger);
});
