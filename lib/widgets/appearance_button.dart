import 'package:material_ui/material_ui.dart';

import '../utils/app_sizes.dart';
import '../utils/app_strings.dart';

class AppearanceButton extends StatelessWidget {
  const AppearanceButton({super.key, required this.onChanged});
  final Future<bool> Function(ThemeMode) onChanged;

  Future<void> _select(BuildContext context, ThemeMode mode) async {
    if (!await onChanged(mode) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.couldNotSaveAppearance)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Tooltip(
      message: AppStrings.appearance,
      child: RoundAction(
        tooltip: dark ? AppStrings.switchToLight : AppStrings.switchToDark,
        icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        onPressed: () =>
            _select(context, dark ? ThemeMode.light : ThemeMode.dark),
        onLongPress: () => _select(context, ThemeMode.system),
      ),
    );
  }
}

class RoundAction extends StatelessWidget {
  const RoundAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.onLongPress,
    this.selected = false,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      onLongPress: onLongPress,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(AppSizes.roundActionSize),
        minimumSize: const Size.square(AppSizes.roundActionSize),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: colors.surfaceContainerLowest,
        foregroundColor: selected ? colors.primary : colors.onSurface,
      ),
      icon: Icon(icon, size: AppSizes.roundActionIcon),
    );
  }
}
