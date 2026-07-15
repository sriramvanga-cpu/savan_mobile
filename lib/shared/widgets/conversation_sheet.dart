import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/voice/voice_engine.dart';
import '../../core/voice/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/services/haptic_service.dart';
import 'design_system/widget_library.dart';

class ConversationSheet extends ConsumerStatefulWidget {
  const ConversationSheet({super.key});

  @override
  ConsumerState<ConversationSheet> createState() => _ConversationSheetState();
}

class _ConversationSheetState extends ConsumerState<ConversationSheet> {
  final List<String> _suggestedActions = [
    'Open Calendar',
    'Start recording',
    'Continue project Savaan Mobile',
    'Read notifications',
  ];

  // Track expanded reasoning paths by message ID
  final Set<String> _expandedReasoningIds = {};

  // Track playing audio attachments by message ID
  String? _playingAudioId;

  AIOrbState _mapVoiceStateToOrbState(VoiceState voiceState) {
    switch (voiceState) {
      case VoiceState.idle:
        return AIOrbState.idle;
      case VoiceState.listening:
        return AIOrbState.listening;
      case VoiceState.thinking:
        return AIOrbState.thinking;
      case VoiceState.speaking:
        return AIOrbState.speaking;
      case VoiceState.searching:
        return AIOrbState.generating;
      case VoiceState.paused:
        return AIOrbState.breathing;
      case VoiceState.offline:
        return AIOrbState.offline;
      case VoiceState.error:
        return AIOrbState.error;
    }
  }

  void _triggerAction(String action) {
    final engine = ref.read(voiceEngineProvider.notifier);
    engine.handleUserUtterance(action);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Watch global voice state
    final voiceState = ref.watch(voiceEngineProvider);
    final currentOrbState = _mapVoiceStateToOrbState(voiceState.voiceState);

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBackground.withValues(alpha: 0.96)
            : Colors.white.withValues(alpha: 0.96),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Sheet Drag Handle
            Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // Top Status Panel (Context Chips)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SAVAAN SYSTEM HUD',
                    style: AppTypography.telemetry(
                      color: theme.colorScheme.primary,
                      fontSize: 10,
                    ),
                  ),
                  Row(
                    children: [
                      _buildHeaderContextChip('ONLINE', Colors.green),
                      const SizedBox(width: 8),
                      _buildHeaderContextChip(
                        'MALIBU',
                        theme.colorScheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),

            // Immersive Orb Visualizer (Compact layout)
            SizedBox(
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Orb background glow ring
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _getOrbColor(
                            currentOrbState,
                            theme,
                          ).withValues(alpha: 0.12),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      final engine = ref.read(voiceEngineProvider.notifier);
                      if (voiceState.voiceState == VoiceState.listening) {
                        engine.stopListening();
                      } else if (voiceState.voiceState == VoiceState.speaking) {
                        engine.interruptSpeech();
                      } else {
                        engine.startListening();
                      }
                    },
                    child: AIOrbComponent(state: currentOrbState, size: 90),
                  ),

                  // Audio waveform visualizer overlay
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 24,
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: voiceState.waveform.map((ht) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2.0),
                            width: 2.5,
                            height: ht / 2,
                            decoration: BoxDecoration(
                              color: _getOrbColor(
                                currentOrbState,
                                theme,
                              ).withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(1.25),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // ─── 1. TIMELINE STREAM FEED (No bubbles) ───
            Expanded(
              child: Container(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.15)
                    : Colors.grey.shade50.withValues(alpha: 0.2),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  itemCount: voiceState.messages.length,
                  itemBuilder: (context, index) {
                    final msg = voiceState.messages[index];
                    return _buildTimelineItem(msg);
                  },
                ),
              ),
            ),

            // ─── 2. SUGGESTED ACTIONS ROW ───
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: theme.dividerColor, width: 0.5),
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: _suggestedActions.map((action) {
                    final isStreaming =
                        voiceState.voiceState == VoiceState.speaking ||
                        voiceState.voiceState == VoiceState.thinking;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ActionChip(
                        label: Text(
                          action,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                            fontSize: 11,
                          ),
                        ),
                        backgroundColor: theme.colorScheme.primary.withValues(
                          alpha: 0.08,
                        ),
                        side: BorderSide(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.2,
                          ),
                        ),
                        onPressed: isStreaming
                            ? null
                            : () => _triggerAction(action),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderContextChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: AppTypography.telemetry(color: color, fontSize: 9),
      ),
    );
  }

  // ============================================================================
  // TIMELINE STREAM ITEM (NO BUBBLES EXPERIENCE)
  // ============================================================================
  Widget _buildTimelineItem(VoiceMessage msg) {
    final theme = Theme.of(context);
    final isUser = msg.sender == 'user';
    final accentColor = isUser ? AppColors.jarvisCyan : Colors.purple;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline Indicator Node
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: accentColor, width: 1.5),
                ),
                child: Icon(
                  isUser ? Icons.person_outline : Icons.smart_toy_outlined,
                  size: 12,
                  color: accentColor,
                ),
              ),
              Expanded(
                child: Container(
                  width: 1.5,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),

          // Message Content Box
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sender name + Timestamp Row
                  Row(
                    children: [
                      Text(
                        isUser ? 'TONY STARK' : 'SAVAAN INTELLIGENCE',
                        style: AppTypography.telemetry(
                          color: accentColor,
                          fontSize: 9,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        msg.timestamp != null
                            ? '${msg.timestamp!.hour.toString().padLeft(2, '0')}:${msg.timestamp!.minute.toString().padLeft(2, '0')}'
                            : 'LIVE',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.4,
                          ),
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Context Chips Row
                  if (msg.contextChips != null &&
                      msg.contextChips!.isNotEmpty) ...[
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: msg.contextChips!.map((chip) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Text(
                            '#$chip',
                            style: AppTypography.telemetry(
                              color: isUser
                                  ? AppColors.jarvisCyan
                                  : Colors.purpleAccent,
                              fontSize: 8,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                  ],

                  // ─── OPTIONAL: EXPANDABLE REASONING PATH ───
                  if (msg.reasoning != null) ...[
                    _buildReasoningCollapsePanel(msg),
                    const SizedBox(height: 8),
                  ],

                  // ─── OPTIONAL: CONVERSATION CARD LAYOUT (or raw text) ───
                  if (msg.isCard) ...[
                    _buildConversationCard(msg),
                  ] else ...[
                    Text(
                      msg.text.isEmpty && msg.isStreaming
                          ? 'Thinking...'
                          : msg.text,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontSize: 14.5,
                        height: 1.4,
                      ),
                    ),
                  ],

                  // ─── OPTIONAL: ATTACHMENTS ───
                  if (msg.attachments != null &&
                      msg.attachments!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: msg.attachments!.map((attachment) {
                        return _buildAttachmentWidget(msg.id, attachment);
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Collapsible Reasoning Pathway Widget
  Widget _buildReasoningCollapsePanel(VoiceMessage msg) {
    final theme = Theme.of(context);
    final isExpanded = _expandedReasoningIds.contains(msg.id);

    return GestureDetector(
      onTap: () {
        ref.read(hapticServiceProvider).light();
        setState(() {
          if (isExpanded) {
            _expandedReasoningIds.remove(msg.id);
          } else {
            _expandedReasoningIds.add(msg.id);
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.psychology_outlined,
                    size: 14,
                    color: Colors.purpleAccent,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'THINKING PATHWAY',
                    style: AppTypography.telemetry(
                      color: Colors.purpleAccent,
                      fontSize: 8,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 14,
                    color: Colors.white60,
                  ),
                ],
              ),
            ),
            if (isExpanded)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Text(
                  msg.reasoning!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                    fontSize: 10,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Conversation Dashboard Card
  Widget _buildConversationCard(VoiceMessage msg) {
    final theme = Theme.of(context);

    return GlassContainer(
      borderRadius: 16.0,
      padding: const EdgeInsets.all(16),
      opacity: 0.15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.event_note,
                color: AppColors.jarvisCyan,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'SYSTEM ACTIONS DETECTED',
                style: AppTypography.telemetry(
                  color: AppColors.jarvisCyan,
                  fontSize: 9,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            msg.text.isNotEmpty
                ? msg.text
                : 'Integrating schedule databases...',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          const Divider(color: Colors.white12),
          const SizedBox(height: 6),
          // Sub-elements list
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 14,
              ),
              const SizedBox(width: 8),
              Text(
                'Weekly Telemetry Review (16:00) - Connected',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Rich Attachments Widget Renderer (Images, Files, Audio)
  Widget _buildAttachmentWidget(String messageId, String attachmentString) {
    final theme = Theme.of(context);
    final parts = attachmentString.split(':');
    if (parts.length < 2) return const SizedBox.shrink();

    final type = parts[0];
    final path = parts[1];

    if (type == 'image') {
      return Container(
        width: 160,
        height: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
          image: const DecorationImage(
            image: AssetImage(
              'assets/images/ambient_mesh.png',
            ), // placeholder or fallback asset
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          alignment: Alignment.bottomLeft,
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
            gradient: LinearGradient(
              colors: [Colors.black87, Colors.transparent],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.image, size: 12, color: Colors.white),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  path,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else if (type == 'file') {
      return Container(
        width: 200,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black38,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.insert_drive_file,
              color: AppColors.jarvisCyan,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    path,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    '18.4 KB • JSON',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white54,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (type == 'audio') {
      final isPlaying = _playingAudioId == messageId;

      return Container(
        width: 240,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black45,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                ref.read(hapticServiceProvider).light();
                setState(() {
                  if (isPlaying) {
                    _playingAudioId = null;
                  } else {
                    _playingAudioId = messageId;
                  }
                });
              },
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Colors.white12,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPlaying ? Icons.pause : Icons.play_arrow,
                  color: AppColors.jarvisCyan,
                  size: 16,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    path,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Animated or static waveform visualizer representation
                  Row(
                    children: List.generate(14, (idx) {
                      final h = isPlaying ? (6.0 + 8.0 * (idx % 3)) : 4.0;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1.0),
                        width: 2.0,
                        height: h,
                        color: isPlaying
                            ? AppColors.jarvisCyan
                            : Colors.white30,
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Color _getOrbColor(AIOrbState state, ThemeData theme) {
    switch (state) {
      case AIOrbState.idle:
        return theme.colorScheme.primary;
      case AIOrbState.breathing:
        return Colors.blue;
      case AIOrbState.thinking:
        return Colors.indigo;
      case AIOrbState.listening:
        return Colors.teal;
      case AIOrbState.speaking:
        return Colors.cyan;
      case AIOrbState.loading:
        return Colors.purple;
      case AIOrbState.error:
        return Colors.red;
      case AIOrbState.connected:
        return Colors.green;
      case AIOrbState.offline:
        return Colors.grey;
      case AIOrbState.generating:
        return Colors.amber;
      case AIOrbState.voiceWave:
        return Colors.orange;
    }
  }
}
