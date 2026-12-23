import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';

enum YenkoBrandLayout { horizontal, stacked }

class YenkoLogoMark extends StatelessWidget {
  const YenkoLogoMark({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Yenko Mobility and Logistics logo',
      image: true,
      child: Image.asset(
        'assets/brand/yenko-icon.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    );
  }
}

class YenkoBrandLockup extends StatelessWidget {
  const YenkoBrandLockup({
    super.key,
    this.layout = YenkoBrandLayout.horizontal,
    this.showSlogan = true,
    this.showTagline = true,
    this.logoSize = 48,
  });

  final YenkoBrandLayout layout;
  final bool showSlogan;
  final bool showTagline;
  final double logoSize;

  @override
  Widget build(BuildContext context) {
    final isStacked = layout == YenkoBrandLayout.stacked;
    final theme = Theme.of(context);
    final logo = YenkoLogoMark(size: logoSize);
    final copy = Column(
      crossAxisAlignment: isStacked
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          AppConstants.appName.replaceFirst(' and ', '\nand '),
          textAlign: isStacked ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.titleLarge?.copyWith(
            color: AppTheme.charcoal,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        if (showSlogan) ...[
          const SizedBox(height: 8),
          Text(
            "LET'S GO!",
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppTheme.orange,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
            ),
          ),
        ],
        if (showTagline) ...[
          const SizedBox(height: 4),
          Text(
            'Your Journey. Your Comfort. Your Convenience.',
            textAlign: isStacked ? TextAlign.center : TextAlign.start,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTheme.charcoal,
            ),
          ),
        ],
      ],
    );

    return Flex(
      direction: isStacked ? Axis.vertical : Axis.horizontal,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        logo,
        SizedBox(width: isStacked ? 0 : 12, height: isStacked ? 12 : 0),
        if (isStacked) copy else Flexible(child: copy),
      ],
    );
  }
}

class YenkoPrimaryButton extends StatelessWidget {
  const YenkoPrimaryButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[Icon(icon), const SizedBox(width: 8)],
                Text(label),
              ],
            ),
    );
  }
}

class YenkoLoadingState extends StatelessWidget {
  const YenkoLoadingState({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: message ?? 'Loading',
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (message != null) ...[
              const SizedBox(height: 12),
              Text(message!),
            ],
          ],
        ),
      ),
    );
  }
}

class YenkoEmptyState extends StatelessWidget {
  const YenkoEmptyState({
    required this.title,
    required this.message,
    this.icon = AppIcons.route,
    this.action,
    super.key,
  });

  final String title;
  final String message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppTheme.darkOrange),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

class YenkoStatusBadge extends StatelessWidget {
  const YenkoStatusBadge({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isNegative = const {
      'failed',
      'rejected',
      'cancelled',
      'canceled',
    }.contains(label.toLowerCase());
    final background = isNegative ? AppTheme.darkOrange : AppTheme.softOrange;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: isNegative ? AppTheme.white : AppTheme.darkOrange,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class YenkoNotice extends StatelessWidget {
  const YenkoNotice({required this.message, this.isError = false, super.key});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.softOrange,
          border: Border(
            left: BorderSide(
              color: isError ? AppTheme.darkOrange : AppTheme.orange,
              width: 4,
            ),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          message,
          style: TextStyle(
            color: isError ? AppTheme.darkOrange : AppTheme.charcoal,
          ),
        ),
      ),
    );
  }
}

class YenkoMobileNavigation extends StatelessWidget {
  const YenkoMobileNavigation({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationDestination> destinations;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: destinations,
    );
  }
}

class YenkoConfirmationDialog {
  const YenkoConfirmationDialog._();

  static Future<bool> show({
    required BuildContext context,
    required String title,
    required String message,
    String confirmLabel = 'Confirm',
    String cancelLabel = 'Cancel',
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );

    return confirmed ?? false;
  }
}
