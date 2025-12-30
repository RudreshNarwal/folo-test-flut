import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:folomoney/config/lottie.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/layout/device.dart';

/// A standalone page wrapper for the Work In Progress state.
/// Used when navigating to features that are under development.
class WorkInProgressPage extends StatelessWidget {
  final String featureName;

  const WorkInProgressPage({
    super.key,
    required this.featureName,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(featureName, style: textTheme.titleMedium),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(Device.margin(context)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Lottie animation
                Lottie.asset(
                  LottieLocal.workInProgress,
                  height: 280,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 32),

                // Title
                Text(
                  'Coming Soon',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),

                const SizedBox(height: 12),

                // Description
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    'We\'re building $featureName for you. Stay tuned for updates!',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 32),

                // Action button
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                  label: const Text('Go Back'),
                  style: FilledButton.styleFrom(
                    backgroundColor: kPrimaryLight,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                  ),
                ),

                const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
