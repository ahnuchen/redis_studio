import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SplitView extends StatefulWidget {
  final Widget left;
  final Widget right;
  final double initialRatio;
  final double minLeftWidth;
  final double minRightWidth;
  final Color dividerColor;
  final double dividerWidth;
  final bool isHorizontal;

  const SplitView({
    super.key,
    required this.left,
    required this.right,
    this.initialRatio = 0.3,
    this.minLeftWidth = 100,
    this.minRightWidth = 100,
    this.dividerColor = Colors.grey,
    this.dividerWidth = 4.0,
    this.isHorizontal = true,
  }) : assert(initialRatio > 0 && initialRatio < 1);

  @override
  State<SplitView> createState() => _SplitViewState();
}

class _SplitViewState extends State<SplitView> {
  late double _ratio;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _ratio = widget.initialRatio;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!mounted) return;

    final containerSize = context.size;
    if (containerSize == null) return;

    setState(() {
      if (widget.isHorizontal) {
        final delta = details.delta.dx / containerSize.width;
        _ratio = (_ratio + delta).clamp(0.0, 1.0);
      } else {
        final delta = details.delta.dy / containerSize.height;
        _ratio = (_ratio + delta).clamp(0.0, 1.0);
      }
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    setState(() {
      _isDragging = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final totalHeight = constraints.maxHeight;

        final leftWidth = (totalWidth * _ratio).clamp(
          widget.minLeftWidth,
          totalWidth - widget.minRightWidth - widget.dividerWidth,
        );
        final rightWidth = totalWidth - leftWidth - widget.dividerWidth;

        return MouseRegion(
          cursor: SystemMouseCursors.resizeColumn,
          child: Stack(
            children: [
              // Left panel
              Positioned(
                left: 0,
                top: 0,
                width: leftWidth,
                height: totalHeight,
                child: widget.left,
              ),

              // Right panel
              Positioned(
                left: leftWidth + widget.dividerWidth,
                top: 0,
                width: rightWidth,
                height: totalHeight,
                child: widget.right,
              ),

              // Divider
              Positioned(
                left: leftWidth,
                top: 0,
                width: widget.dividerWidth,
                height: totalHeight,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: _handleDragUpdate,
                  onHorizontalDragEnd: _handleDragEnd,
                  onHorizontalDragStart: (_) {
                    setState(() {
                      _isDragging = true;
                    });
                  },
                  child: Container(
                    color: _isDragging
                        ? widget.dividerColor.withOpacity(0.7)
                        : widget.dividerColor.withOpacity(0.3),
                    child: Center(
                      child: Container(
                        width: 2,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.white54,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}