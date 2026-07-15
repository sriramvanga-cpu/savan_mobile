import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/intelligence/workflow_automation.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/services/sound_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/design_system/widget_library.dart';

class AutomationScreen extends ConsumerStatefulWidget {
  const AutomationScreen({super.key});

  @override
  ConsumerState<AutomationScreen> createState() => _AutomationScreenState();
}

class _AutomationScreenState extends ConsumerState<AutomationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Local builder states
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedTrigger = 'Time is 08:00 AM';
  final List<String> _selectedConditions = [];
  final List<String> _selectedActions = [];

  final List<String> _availableTriggers = [
    'Time is 08:00 AM',
    'Time is 09:00 PM',
    'Time is 10:00 PM',
    'Bluetooth connected to Car',
    'Enter Gym Geofence',
    'Exit Home Location',
    'Placed face down',
    'WiFi SSID connected',
    'Battery goes below 20%',
  ];

  final List<String> _availableConditions = [
    'Day is Weekday',
    'Day is Weekend',
    'Battery level > 50%',
    'SSID is "Office_Secure"',
    'Focus mode is active',
    'Charging status is active',
    'Roaming is active',
  ];

  final List<String> _availableActions = [
    'Fetch Daily Brief',
    'Read Calendar events',
    'Open Maps to Office',
    'Enable Driving Focus',
    'Launch Health app',
    'Play Gym Beats playlist',
    'Mute all socials',
    'Start pomodoro: 45m',
    'Sync Desktop repository',
    'Turn off bedroom lights',
    'Set phone to silent',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _resetBuilder() {
    _nameController.clear();
    _descController.clear();
    _selectedTrigger = 'Time is 08:00 AM';
    _selectedConditions.clear();
    _selectedActions.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final state = ref.watch(automationNotifierProvider);
    final notifier = ref.read(automationNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: theme.colorScheme.onSurface,
            size: 20,
          ),
          onPressed: () {
            ref.read(hapticServiceProvider).selection();
            context.pop();
          },
        ),
        title: Text(
          'Automation Engine',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.jarvisCyan,
          labelColor: AppColors.jarvisCyan,
          unselectedLabelColor: theme.colorScheme.onSurface.withValues(
            alpha: 0.5,
          ),
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
          tabs: const [
            Tab(text: 'Routines'),
            Tab(text: 'Templates'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const BouncingScrollPhysics(),
        children: [
          // 1. ROUTINES & CUSTOM BUILDER TABS
          _buildRoutinesTab(state, notifier, theme, isDark),
          // 2. TEMPLATES TAB
          _buildTemplatesTab(state, notifier, theme, isDark),
          // 3. HISTORY TAB
          _buildHistoryTab(state, theme, isDark),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBuilderDialog(context, notifier, theme, isDark),
        backgroundColor: AppColors.jarvisCyan,
        foregroundColor: Colors.black,
        elevation: 4,
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text(
          'Custom Rule',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────
  // 1. ROUTINES TAB
  // ──────────────────────────────────────────
  Widget _buildRoutinesTab(
    AutomationState state,
    AutomationNotifier notifier,
    ThemeData theme,
    bool isDark,
  ) {
    final rules = state.rules
        .where((r) => !r.isTemplate || r.isActive)
        .toList();

    if (rules.isEmpty) {
      return Center(
        child: Text(
          'No active rules. Instantiation required.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      physics: const BouncingScrollPhysics(),
      itemCount: rules.length,
      itemBuilder: (context, i) {
        final rule = rules[i];
        return FadeAnimation(
          delay: i * 0.05,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurface.withValues(alpha: 0.9)
                  : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: rule.isActive
                    ? AppColors.jarvisCyan.withValues(alpha: 0.3)
                    : isDark
                    ? AppColors.darkBorder
                    : AppColors.lightBorder,
              ),
              boxShadow: [
                BoxShadow(
                  color: rule.isActive
                      ? AppColors.jarvisCyan.withValues(alpha: 0.05)
                      : Colors.transparent,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Material(
                color: Colors.transparent,
                child: ExpansionTile(
                  collapsedBackgroundColor: Colors.transparent,
                  backgroundColor: Colors.transparent,
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  title: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: rule.isActive
                              ? AppColors.jarvisCyan
                              : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          rule.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      rule.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: rule.isActive,
                        activeTrackColor: AppColors.jarvisCyan,
                        onChanged: (val) {
                          ref.read(hapticServiceProvider).selection();
                          notifier.toggleRule(rule.id);
                        },
                      ),
                    ],
                  ),
                  children: [
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader(
                            theme,
                            'TRIGGER',
                            Icons.bolt_rounded,
                            AppColors.jarvisCyan,
                          ),
                          const SizedBox(height: 6),
                          _buildPillText(theme, rule.trigger, isDark),
                          const SizedBox(height: 16),
                          if (rule.conditions.isNotEmpty) ...[
                            _buildSectionHeader(
                              theme,
                              'CONDITIONS',
                              Icons.filter_alt_rounded,
                              Colors.purpleAccent,
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: rule.conditions
                                  .map((c) => _buildPillText(theme, c, isDark))
                                  .toList(),
                            ),
                            const SizedBox(height: 16),
                          ],
                          _buildSectionHeader(
                            theme,
                            'ACTIONS',
                            Icons.play_arrow_rounded,
                            Colors.orangeAccent,
                          ),
                          const SizedBox(height: 6),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: rule.actions.map((act) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 16,
                                      color: AppColors.jarvisCyan,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      act,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () {
                                  ref.read(hapticServiceProvider).warning();
                                  notifier.deleteRule(rule.id);
                                },
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  await ref
                                      .read(hapticServiceProvider)
                                      .success();
                                  await ref
                                      .read(soundServiceProvider)
                                      .playConfirmation();
                                  notifier.triggerRuleManually(rule.id);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Triggered "${rule.name}" manually.',
                                        ),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.jarvisCyan
                                      .withValues(alpha: 0.15),
                                  foregroundColor: AppColors.jarvisCyan,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: const BorderSide(
                                      color: AppColors.jarvisCyan,
                                      width: 0.5,
                                    ),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 16,
                                ),
                                label: const Text('Run Now'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(
    ThemeData theme,
    String title,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          title,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildPillText(ThemeData theme, String text, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
      ),
    );
  }

  // ──────────────────────────────────────────
  // 2. TEMPLATES TAB
  // ──────────────────────────────────────────
  Widget _buildTemplatesTab(
    AutomationState state,
    AutomationNotifier notifier,
    ThemeData theme,
    bool isDark,
  ) {
    final templates = state.rules.where((r) => r.isTemplate).toList();

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemCount: templates.length,
      itemBuilder: (context, i) {
        final tmpl = templates[i];
        return FadeAnimation(
          delay: i * 0.04,
          child: Container(
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurface.withValues(alpha: 0.9)
                  : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: tmpl.isActive
                    ? AppColors.jarvisCyan.withValues(alpha: 0.4)
                    : isDark
                    ? AppColors.darkBorder
                    : AppColors.lightBorder,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(
                        _getTemplateIcon(tmpl.name),
                        color: tmpl.isActive
                            ? AppColors.jarvisCyan
                            : Colors.grey,
                        size: 24,
                      ),
                      Switch(
                        value: tmpl.isActive,
                        activeTrackColor: AppColors.jarvisCyan,
                        onChanged: (val) {
                          ref.read(hapticServiceProvider).selection();
                          notifier.toggleRule(tmpl.id);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tmpl.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      tmpl.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                        height: 1.3,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Trigger: ${tmpl.trigger}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.jarvisCyan,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _getTemplateIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('morning')) return Icons.wb_sunny_outlined;
    if (lower.contains('driving')) return Icons.directions_car_filled_outlined;
    if (lower.contains('meeting')) return Icons.workspaces_outline;
    if (lower.contains('gym')) return Icons.fitness_center_rounded;
    if (lower.contains('study')) return Icons.menu_book_rounded;
    if (lower.contains('office')) return Icons.business_rounded;
    if (lower.contains('travel')) return Icons.flight_takeoff_rounded;
    if (lower.contains('night')) return Icons.nightlight_round;
    return Icons.settings_suggest_rounded;
  }

  // ──────────────────────────────────────────
  // 3. HISTORY TAB
  // ──────────────────────────────────────────
  Widget _buildHistoryTab(AutomationState state, ThemeData theme, bool isDark) {
    final logs = state.globalHistory;

    if (logs.isEmpty) {
      return Center(
        child: Text(
          'No execution logs available.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      physics: const BouncingScrollPhysics(),
      itemCount: logs.length,
      itemBuilder: (context, i) {
        final entry = logs[i];
        final timeStr =
            '${entry.executedAt.hour.toString().padLeft(2, '0')}:${entry.executedAt.minute.toString().padLeft(2, '0')}';
        return FadeAnimation(
          delay: i * 0.03,
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurface.withValues(alpha: 0.8)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  entry.status == 'Success'
                      ? Icons.check_circle_rounded
                      : Icons.error_rounded,
                  color: entry.status == 'Success'
                      ? AppColors.darkSuccess
                      : Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.logMessage,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Status: ${entry.status} • $timeStr',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ──────────────────────────────────────────
  // BUILDER DIALOG
  // ──────────────────────────────────────────
  void _showBuilderDialog(
    BuildContext context,
    AutomationNotifier notifier,
    ThemeData theme,
    bool isDark,
  ) {
    _resetBuilder();
    ref.read(hapticServiceProvider).selection();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: AlertDialog(
                backgroundColor: isDark
                    ? AppColors.darkSurface.withValues(alpha: 0.95)
                    : Colors.white.withValues(alpha: 0.95),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                  side: BorderSide(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                ),
                title: Text(
                  'Custom Automation',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: SizedBox(
                  width: double.maxFinite,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Name',
                              hintText: 'e.g., Study Focus',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(12),
                                ),
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return 'Enter a name';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _descController,
                            decoration: const InputDecoration(
                              labelText: 'Description',
                              hintText: 'e.g., Mutes all calls when studying',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // TRIGGER SELECTOR
                          _buildDialogSectionTitle(theme, 'Trigger'),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.grey.withValues(alpha: 0.5),
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedTrigger,
                                isExpanded: true,
                                dropdownColor: isDark
                                    ? AppColors.darkSurface
                                    : Colors.white,
                                items: _availableTriggers.map((t) {
                                  return DropdownMenuItem<String>(
                                    value: t,
                                    child: Text(t),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setDialogState(
                                      () => _selectedTrigger = val,
                                    );
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // CONDITIONS SELECTOR
                          _buildDialogSectionTitle(theme, 'Conditions'),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _availableConditions.map((cond) {
                              final isSelected = _selectedConditions.contains(
                                cond,
                              );
                              return ChoiceChip(
                                label: Text(
                                  cond,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                selected: isSelected,
                                selectedColor: AppColors.jarvisCyan.withValues(
                                  alpha: 0.3,
                                ),
                                onSelected: (selected) {
                                  setDialogState(() {
                                    if (selected) {
                                      _selectedConditions.add(cond);
                                    } else {
                                      _selectedConditions.remove(cond);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          // ACTIONS SELECTOR
                          _buildDialogSectionTitle(theme, 'Actions'),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _availableActions.map((act) {
                              final isSelected = _selectedActions.contains(act);
                              return FilterChip(
                                label: Text(
                                  act,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                selected: isSelected,
                                selectedColor: AppColors.jarvisCyan.withValues(
                                  alpha: 0.3,
                                ),
                                onSelected: (selected) {
                                  setDialogState(() {
                                    if (selected) {
                                      _selectedActions.add(act);
                                    } else {
                                      _selectedActions.remove(act);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      ref.read(hapticServiceProvider).selection();
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        if (_selectedActions.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Select at least one action'),
                            ),
                          );
                          return;
                        }
                        notifier.addCustomRule(
                          name: _nameController.text.trim(),
                          description: _descController.text.trim(),
                          trigger: _selectedTrigger,
                          conditions: List<String>.from(_selectedConditions),
                          actions: List<String>.from(_selectedActions),
                        );
                        ref.read(hapticServiceProvider).success();
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Created custom rule: ${_nameController.text}',
                            ),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.jarvisCyan,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Save'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDialogSectionTitle(ThemeData theme, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
