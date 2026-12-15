import 'package:material_ui/material_ui.dart';
import 'package:v_meeting/l10n/app_localizations.dart';
import 'package:v_meeting/meeting/annotation/annotation_board.dart';

/// Pen, eraser, colours and clearing; for the sharer also letting the
/// others draw. Lays itself out in a row.
class AnnotationTools extends StatelessWidget {
  const AnnotationTools({
    super.key,
    required this.controller,
    this.onDone,
    this.pen = true,
  });

  final AnnotationController controller;

  /// Whether to offer the pen, eraser and colours; without them only the
  /// sharer's choices are left.
  final bool pen;

  /// Puts the pen away; null hides the button.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final tool = controller.tool;
        final sharer = controller.isSharer;
        return Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            if (pen && controller.canDraw) ...[
              _ToolButton(
                key: const ValueKey('annotation-pen'),
                icon: Icons.edit_rounded,
                tooltip: l10n.annotationPen,
                selected: tool == AnnotationTool.pen,
                onPressed: () => controller.setTool(
                  tool == AnnotationTool.pen
                      ? AnnotationTool.none
                      : AnnotationTool.pen,
                ),
              ),
              _ToolButton(
                key: const ValueKey('annotation-eraser'),
                icon: Icons.auto_fix_normal_rounded,
                tooltip: l10n.annotationEraser,
                selected: tool == AnnotationTool.eraser,
                onPressed: () => controller.setTool(
                  tool == AnnotationTool.eraser
                      ? AnnotationTool.none
                      : AnnotationTool.eraser,
                ),
              ),
              for (var i = 0; i < annotationColors.length; i++)
                _ColorDot(
                  key: ValueKey('annotation-color-$i'),
                  color: annotationColors[i],
                  label: l10n.annotationColor,
                  selected:
                      tool == AnnotationTool.pen && controller.colorIndex == i,
                  onPressed: () => controller.setColor(i),
                ),
              _ToolButton(
                key: const ValueKey('annotation-width'),
                icon: Icons.line_weight_rounded,
                tooltip: l10n.annotationLineWidth,
                selected: false,
                badge: '${controller.widthIndex + 1}',
                onPressed: () => controller.setWidth(
                  (controller.widthIndex + 1) % annotationWidths.length,
                ),
              ),
              _ToolButton(
                key: const ValueKey('annotation-clear-mine'),
                icon: Icons.layers_clear_rounded,
                tooltip: l10n.annotationClearMine,
                selected: false,
                onPressed: controller.hasOwnStrokes ? controller.clear : null,
              ),
            ],
            if (sharer) ...[
              _ToolButton(
                key: const ValueKey('annotation-clear-all'),
                icon: Icons.delete_sweep_rounded,
                tooltip: l10n.annotationClearAll,
                selected: false,
                onPressed: controller.hasStrokes
                    ? () => controller.clear(everyone: true)
                    : null,
              ),
              _ToolButton(
                key: const ValueKey('annotation-let-others-draw'),
                icon: Icons.group_add_rounded,
                tooltip: controller.board.viewersMayDraw
                    ? l10n.annotationOthersMayDraw
                    : l10n.annotationLetOthersDraw,
                selected: controller.board.viewersMayDraw,
                onPressed: () => controller.setViewersMayDraw(
                  !controller.board.viewersMayDraw,
                ),
              ),
            ],
            if (onDone != null)
              _ToolButton(
                key: const ValueKey('annotation-done'),
                icon: Icons.close_rounded,
                tooltip: l10n.annotationDone,
                selected: false,
                onPressed: onDone,
              ),
          ],
        );
      },
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onPressed,
    this.badge,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback? onPressed;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final button = IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      isSelected: selected,
      visualDensity: VisualDensity.compact,
      color: Colors.white,
      disabledColor: Colors.white38,
      style: IconButton.styleFrom(
        backgroundColor: selected ? const Color(0xFF8A5CFF) : null,
      ),
      icon: Icon(icon, size: 20),
    );
    if (badge == null) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          right: 2,
          bottom: 2,
          child: Text(
            badge!,
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
        ),
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    super.key,
    required this.color,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? Colors.white : Colors.white24,
                width: selected ? 3 : 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
