/// Base class for all exception states raised by the Savaan Core Intelligence Engine.
abstract class SavaanException implements Exception {
  final String message;
  final String code;
  final dynamic originalError;

  SavaanException(this.message, this.code, [this.originalError]);

  @override
  String toString() => '[$code] $message';
}

/// Raised when LLM calls or model routers fail.
class AIException extends SavaanException {
  AIException(
    super.message, [
    super.code = 'AI_ENGINE_FAILURE',
    super.originalError,
  ]);
}

/// Raised when a capability is executed without proper haptic or security permissions.
class PermissionException extends SavaanException {
  PermissionException(
    super.message, [
    super.code = 'SECURITY_PERMISSION_DENIED',
  ]);
}

/// Raised when FastAPI or network endpoints return non-200 responses.
class APIException extends SavaanException {
  APIException(
    super.message, [
    super.code = 'INTEGRATION_API_ERROR',
    super.originalError,
  ]);
}

/// Raised when connectivity states interrupt sync requests.
class NetworkException extends SavaanException {
  NetworkException(
    super.message, [
    super.code = 'CONNECTIVITY_TIMEOUT',
    super.originalError,
  ]);
}

/// Raised when voice capture, mic hardware, or streaming transcribers error out.
class VoiceException extends SavaanException {
  VoiceException(
    super.message, [
    super.code = 'VOICE_TRANSCRIBER_FAULT',
    super.originalError,
  ]);
}

/// Raised when optical shutters, camera lenses, or QR scanners fail.
class CameraException extends SavaanException {
  CameraException(
    super.message, [
    super.code = 'CAMERA_HARDWARE_FAULT',
    super.originalError,
  ]);
}

/// Raised when local encrypted databases (Hive/Secure Storage) throw errors.
class StorageException extends SavaanException {
  StorageException(
    super.message, [
    super.code = 'SECURE_STORAGE_FAULT',
    super.originalError,
  ]);
}
