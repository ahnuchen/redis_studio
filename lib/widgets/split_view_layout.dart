import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SplitViewLayout extends StatefulWidget {
  final Widget leftPanel;
  final Widget rightPanel;
  final double initialLeftWidth;
  final double minLeftWidth;
  final double maxLeftWidth;

  const SplitViewLayout({
    super.key,
    required this.leftPanel,
    required this.rightPanel,
    this.initialLeftWidth = 300,
    this.minLeftWidth = 200,
    this.maxLeftWidth = 600,
  });

  @override
  State<SplitViewLayout> createState() => _SplitViewLayoutState();
}

class _SplitViewLayoutState extends State<SplitViewLayout> {
  late double _leftWidth;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _leftWidth = widget.initialLeftWidth;
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Left panel
        SizedBox(
          width: _leftWidth.w,
          child: widget.leftPanel,
        ),
        
        // Resizable divider
        MouseRegion(
          cursor: SystemMouseCursors.resizeLeftRight,
          child: GestureDetector(
            onHorizontalDragStart: (details) {
              setState(() => _isDragging = true);
            },
            onHorizontalDragUpdate: (details) {
              setState(() {
                _leftWidth = (_leftWidth + details.delta.dx)
                    .clamp(widget.minLeftWidth, widget.maxLeftWidth);
              });
            },
            onHorizontalDragEnd: (details) {
              setState(() => _isDragging = false);
            },
            child: Container(
              width: 4.w,
              color: _isDragging
                  ? FluentTheme.of(context).accentColor
                  : Colors.grey.withValues(alpha: 0.5),
              child: Center(
                child: Container(
                  width: 2.w,
                  height: 20.h,
                  decoration: BoxDecoration(
                    color: _isDragging
                        ? FluentTheme.of(context).accentColor
                        : Colors.grey,
                    borderRadius: BorderRadius.circular(1.w),
                  ),
                ),
              ),
            ),
          ),
        ),
        
        // Right panel
        Expanded(
          child: widget.rightPanel,
        ),
      ],
    );
  }
}