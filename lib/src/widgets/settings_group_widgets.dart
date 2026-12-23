import 'package:flutter/material.dart';
import 'package:flutter_core_ui/src/core_ui_theme.dart';

/// Uppercase section header used above grouped settings & menu sections.
class SettingsSectionHeader extends StatelessWidget {
  final String title;
  final bool grouped;

  const SettingsSectionHeader({
    super.key,
    required this.title,
    this.grouped = true,
  });

  @override
  Widget build(BuildContext context) {
    final ResolvedCoreUiTheme ui = CoreUiTheme.resolve(context);

    return Padding(
      padding: EdgeInsets.only(
        left: grouped ? 6 : 16,
        right: grouped ? 6 : 16,
        bottom: 8,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: ui.onSurfaceColor.withValues(alpha: 0.58),
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
          fontSize: 11,
        ),
      ),
    );
  }
}

/// Rounded translucent card grouping related menu/settings rows with indented dividers.
class SettingsSectionGroup extends StatelessWidget {
  final List<Widget> items;
  final bool grouped;
  final bool showLeadingIcon;
  final double borderRadius;

  const SettingsSectionGroup({
    super.key,
    required this.items,
    this.grouped = true,
    this.showLeadingIcon = true,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    if (!grouped) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: items,
      );
    }

    final ResolvedCoreUiTheme ui = CoreUiTheme.resolve(context);
    final List<Widget> separated = [];
    for (int i = 0; i < items.length; i++) {
      separated.add(items[i]);
      if (i < items.length - 1) {
        separated.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: showLeadingIcon ? 58 : 16,
            endIndent: 14,
            color: ui.dividerColor,
          ),
        );
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: ui.cardSurfaceColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: ui.cardBorderColor),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Material(
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: separated,
          ),
        ),
      ),
    );
  }
}

/// Leading icon container used inside [SettingsNavigationRow] and [SettingsToggleRow].
class SettingsRowIcon extends StatelessWidget {
  final IconData icon;
  final bool grouped;
  final IconThemeData? iconThemeData;

  const SettingsRowIcon({
    super.key,
    required this.icon,
    this.grouped = true,
    this.iconThemeData,
  });

  @override
  Widget build(BuildContext context) {
    final ResolvedCoreUiTheme ui = CoreUiTheme.resolve(context);

    if (!grouped) {
      return Icon(
        icon,
        size: iconThemeData?.size ?? 22,
        color: iconThemeData?.color ?? ui.onSurfaceColor,
      );
    }

    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: ui.iconContainerColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        icon,
        size: iconThemeData?.size ?? 19,
        color: iconThemeData?.color ?? ui.onSurfaceColor.withValues(alpha: 0.9),
      ),
    );
  }
}

/// Reusable tappable row with icon, title, optional trailing value, and chevron.
class SettingsNavigationRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? trailingValue;
  final Widget? trailingLeading;
  final VoidCallback onTap;
  final bool grouped;
  final bool showLeadingIcon;
  final bool showTrailingIcon;
  final IconThemeData? iconThemeData;

  const SettingsNavigationRow({
    super.key,
    required this.title,
    required this.icon,
    this.trailingValue,
    this.trailingLeading,
    required this.onTap,
    this.grouped = true,
    this.showLeadingIcon = true,
    this.showTrailingIcon = true,
    this.iconThemeData,
  });

  @override
  Widget build(BuildContext context) {
    final ResolvedCoreUiTheme ui = CoreUiTheme.resolve(context);

    if (!grouped) {
      return Material(
        type: MaterialType.transparency,
        child: ListTile(
          dense: true,
          leading: showLeadingIcon
              ? SettingsRowIcon(icon: icon, grouped: false, iconThemeData: iconThemeData)
              : null,
          title: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
          ),
          trailing: trailingValue != null
              ? Text(
                  trailingValue!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: ui.onSurfaceColor.withValues(alpha: 0.65),
                  ),
                )
              : (showTrailingIcon
                  ? Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: ui.onSurfaceColor.withValues(alpha: 0.45),
                    )
                  : null),
          onTap: onTap,
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            if (showLeadingIcon) ...[
              SettingsRowIcon(icon: icon, grouped: true, iconThemeData: iconThemeData),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (trailingLeading != null || trailingValue != null) ...[
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (trailingLeading != null) ...[
                    trailingLeading!,
                    if (trailingValue != null) const SizedBox(width: 6),
                  ],
                  if (trailingValue != null)
                    Text(
                      trailingValue!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: ui.onSurfaceColor.withValues(alpha: 0.62),
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            ],
            if (showTrailingIcon) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: ui.onSurfaceColor.withValues(alpha: 0.42),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Reusable toggle switch row matching [SettingsNavigationRow].
class SettingsToggleRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool grouped;
  final bool showLeadingIcon;
  final IconThemeData? iconThemeData;
  final Color? activeTrackColor;

  const SettingsToggleRow({
    super.key,
    required this.title,
    required this.icon,
    required this.value,
    required this.onChanged,
    this.grouped = true,
    this.showLeadingIcon = true,
    this.iconThemeData,
    this.activeTrackColor,
  });

  @override
  Widget build(BuildContext context) {
    final ResolvedCoreUiTheme ui = CoreUiTheme.resolve(context);
    final Color trackColor = activeTrackColor ?? ui.accentColor;

    if (!grouped) {
      return Material(
        type: MaterialType.transparency,
        child: ListTile(
          dense: true,
          leading: showLeadingIcon
              ? SettingsRowIcon(icon: icon, grouped: false, iconThemeData: iconThemeData)
              : null,
          title: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
          ),
          trailing: Switch.adaptive(
            value: value,
            activeTrackColor: trackColor,
            onChanged: onChanged,
          ),
          onTap: () => onChanged(!value),
        ),
      );
    }

    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        child: Row(
          children: [
            if (showLeadingIcon) ...[
              SettingsRowIcon(icon: icon, grouped: true, iconThemeData: iconThemeData),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Switch.adaptive(
              value: value,
              activeTrackColor: trackColor,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
