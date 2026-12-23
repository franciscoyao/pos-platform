import 'package:material_ui/material_ui.dart';

import '../theme/pos_tokens.dart';

@immutable
class PosDropdownItem<T> {
  const PosDropdownItem({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  final T value;
  final String label;
  final IconData? icon;
  final bool enabled;
}

/// Select control styled like [PosTextField].
///
/// Pass [value] to keep the selection controlled; the field re-syncs whenever
/// [value] changes. Leave it null to let the widget manage its own selection.
class PosDropdown<T> extends StatelessWidget {
  const PosDropdown({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.expand = true,
  });

  final List<PosDropdownItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final T? value;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      // Rebuilds the field state when the controlled value changes.
      key: ValueKey<Object?>(value),
      initialValue: value,
      isExpanded: expand,
      hint: hint == null ? null : Text(hint!),
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        errorText: errorText,
        enabled: enabled,
      ),
      items: [
        for (final item in items)
          DropdownMenuItem<T>(
            value: item.value,
            enabled: item.enabled,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (item.icon != null) ...[
                  Icon(item.icon, size: 18),
                  const SizedBox(width: PosSpacing.sm),
                ],
                Flexible(
                  child: Text(item.label, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
      ],
      onChanged: enabled ? onChanged : null,
    );
  }
}
