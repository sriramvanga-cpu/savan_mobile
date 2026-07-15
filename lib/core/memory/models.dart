import 'package:flutter/material.dart';

// ============================================================================
// MEMORY CATEGORIES
// ============================================================================
enum MemoryCategory {
  project,
  people,
  place,
  conversation,
  file,
  meeting,
  task,
  idea,
  bookmark,
}

// ============================================================================
// MEMORY ITEM MODEL
// ============================================================================
class MemoryItem {
  final String id;
  final String title;
  final String description;
  final MemoryCategory category;
  final DateTime timestamp;
  final List<String> tags;
  final bool isPinned;
  final bool isFavorite;
  final String? location; // Places/Meetings
  final String? filePath; // Files
  final String? metadata; // Dynamic info

  const MemoryItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.timestamp,
    required this.tags,
    this.isPinned = false,
    this.isFavorite = false,
    this.location,
    this.filePath,
    this.metadata,
  });

  MemoryItem copyWith({
    String? id,
    String? title,
    String? description,
    MemoryCategory? category,
    DateTime? timestamp,
    List<String>? tags,
    bool? isPinned,
    bool? isFavorite,
    String? location,
    String? filePath,
    String? metadata,
  }) {
    return MemoryItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      timestamp: timestamp ?? this.timestamp,
      tags: tags ?? this.tags,
      isPinned: isPinned ?? this.isPinned,
      isFavorite: isFavorite ?? this.isFavorite,
      location: location ?? this.location,
      filePath: filePath ?? this.filePath,
      metadata: metadata ?? this.metadata,
    );
  }
}

// ============================================================================
// MEMORY CONNECTION MODEL (Graph Node Links)
// ============================================================================
class MemoryConnection {
  final String fromId;
  final String toId;
  final String relationship; // e.g. "belongs_to", "mentioned_in", "created_by"

  const MemoryConnection({
    required this.fromId,
    required this.toId,
    required this.relationship,
  });
}

// ============================================================================
// GRAPH NODE VISUAL DATA
// ============================================================================
class GraphNode {
  final String id;
  final String label;
  final MemoryCategory category;
  final Offset
  position; // Normalized position coordinates for UI graph rendering

  const GraphNode({
    required this.id,
    required this.label,
    required this.category,
    required this.position,
  });
}
