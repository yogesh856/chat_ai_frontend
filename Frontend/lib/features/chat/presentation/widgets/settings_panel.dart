import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/nexus_input.dart';
import '../../../../shared/widgets/nexus_slider.dart';
import '../../../../shared/widgets/nexus_toggle.dart';
import '../../providers/chat_provider.dart';

class SettingsPanel extends ConsumerWidget {
  const SettingsPanel({super.key});

  static const _models = [
    'anthropic/claude-3.5-sonnet',
    'anthropic/claude-3-haiku',
    'openai/gpt-4o',
    'openai/gpt-4o-mini',
    'google/gemini-pro-1.5',
    'google/gemini-flash-1.5',
    'meta-llama/llama-3.1-70b-instruct',
    'mistralai/mixtral-8x7b-instruct',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(modelConfigProvider);
    final notifier = ref.read(modelConfigProvider.notifier);

    return Container(
      width: 320,
      color: AppColors.surfaceContainerLow,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.tune,
                  size: 18,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  'MODEL CONFIGURATION',
                  style: AppTypography.label.copyWith(
                    color: AppColors.onSurface,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          // Settings
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Model selector
                  Text(
                    'MODEL',
                    style: AppTypography.label.copyWith(
                      color: AppColors.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.elevation0,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: config.model,
                        isExpanded: true,
                        dropdownColor: AppColors.elevation2,
                        style: AppTypography.monoSm.copyWith(
                          color: AppColors.onSurface,
                        ),
                        icon: const Icon(
                          Icons.expand_more,
                          color: AppColors.onSurfaceVariant,
                          size: 18,
                        ),
                        items: _models
                            .map((m) => DropdownMenuItem(
                                  value: m,
                                  child: Text(m),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) notifier.updateModel(v);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // API Key
                  NexusInput(
                    label: 'API Access Key',
                    hint: 'sk-or-...',
                    controller:
                        TextEditingController(text: config.apiKey),
                    obscureText: true,
                    prefixIcon: Icons.key,
                    onChanged: (v) => notifier.updateApiKey(v),
                  ),
                  const SizedBox(height: 24),
                  // Temperature
                  NexusSlider(
                    label: 'Temperature',
                    value: config.temperature,
                    min: 0,
                    max: 2,
                    divisions: 40,
                    onChanged: notifier.updateTemperature,
                  ),
                  const SizedBox(height: 20),
                  // Max tokens
                  NexusSlider(
                    label: 'Max Tokens',
                    value: config.maxTokens.toDouble(),
                    min: 1,
                    max: 8192,
                    divisions: 81,
                    onChanged: (v) => notifier.updateMaxTokens(v.toInt()),
                    valueFormatter: (v) => v.toInt().toString(),
                  ),
                  const SizedBox(height: 20),
                  // Top-p
                  NexusSlider(
                    label: 'Top-p',
                    value: config.topP,
                    min: 0,
                    max: 1,
                    divisions: 20,
                    onChanged: notifier.updateTopP,
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  // Toggles
                  NexusToggle(
                    label: 'Stream responses',
                    value: config.streamResponses,
                    onChanged: (_) => notifier.toggleStream(),
                  ),
                  const SizedBox(height: 16),
                  NexusToggle(
                    label: 'Debug Mode',
                    value: config.debugMode,
                    onChanged: (_) => notifier.toggleDebug(),
                  ),
                  const SizedBox(height: 24),
                  // Reset
                  Center(
                    child: TextButton(
                      onPressed: notifier.resetDefaults,
                      child: Text(
                        'Reset defaults',
                        style: AppTypography.monoSm.copyWith(
                          color: AppColors.onSurfaceVariant,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
