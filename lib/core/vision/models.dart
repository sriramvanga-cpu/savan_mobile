import 'package:flutter/material.dart';

// ============================================================================
// VISION MODES
// ============================================================================
enum VisionMode {
  explain,
  translate,
  read,
  scan,
  analyze,
  search,
  extract,
  summarize,
}

// ============================================================================
// CAPTURED MEDIA
// ============================================================================
enum MediaType { photo, video }

class CapturedMedia {
  final String id;
  final String path; // Local mock file path or asset URI
  final MediaType type;
  final DateTime timestamp;
  final Duration? duration; // For video
  final String? recognizedText; // Mock OCR results
  final List<String>? detectedObjects;

  const CapturedMedia({
    required this.id,
    required this.path,
    required this.type,
    required this.timestamp,
    this.duration,
    this.recognizedText,
    this.detectedObjects,
  });
}

// ============================================================================
// DETECTED TELEMETRY TARGETS
// ============================================================================
class DetectedObject {
  final String label;
  final double confidence;
  final Rect boundingBox; // Normalized bounding box coordinates [0.0 - 1.0]

  const DetectedObject({
    required this.label,
    required this.confidence,
    required this.boundingBox,
  });
}

// ============================================================================
// SCAN RESULTS (QR, Barcode, Document)
// ============================================================================
enum ScanType { qr, barcode, document }

class ScanResult {
  final String data;
  final ScanType type;
  final DateTime timestamp;
  final List<Offset>? documentCorners; // Normalized coordinate offsets

  const ScanResult({
    required this.data,
    required this.type,
    required this.timestamp,
    this.documentCorners,
  });
}
