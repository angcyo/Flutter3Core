part of '../../flutter3_widgets.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/02
///
/// 高亮块组件, 类似 Markdown 中的 `==高亮==`
/// ==高亮==
class HighlightWidget extends StatelessWidget {
  /// 子组件
  final Widget? child;

  /// 高亮颜色
  @defInjectMark
  final Color? highlightColor;

  /// 圆角
  @defInjectMark
  final double? radius;

  //--

  /// 领头小部件
  final Widget? leading;

  /// 尾部小部件
  final Widget? trailing;

  /// 间距
  @defInjectMark
  final double? gap;

  /// 内边距
  @defInjectMark
  final EdgeInsetsGeometry? padding;

  const HighlightWidget({
    super.key,
    this.highlightColor,
    this.radius,
    required this.child,
    this.leading,
    this.trailing,
    this.gap,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final globalTheme = GlobalTheme.of(context);
    final padding =
        this.padding ??
        const EdgeInsets.symmetric(vertical: kH, horizontal: kX);
    final highlightColor = this.highlightColor ?? globalTheme.accentColor;
    final fillColor = highlightColor.withValues(alpha: 0.3);
    final strokeColor = highlightColor;
    return ([leading, child?.expanded(), trailing].row(gap: gap ?? kH) ?? empty)
        .paddingInsets(padding)
        .backgroundDecoration(
          strokeDecoration(
            context: context,
            color: strokeColor,
            radius: radius ?? kDefaultBorderRadiusX,
            fillColor: fillColor,
          ),
        );
  }
}

extension HighlightWidgetEx on Widget {
  /// 高亮块组件
  HighlightWidget highlightWidget({
    @defInjectMark Color? highlightColor,
    Widget? leading,
    Widget? trailing,
    @defInjectMark double? gap,
    @defInjectMark double? radius,
    @defInjectMark EdgeInsetsGeometry? padding,
  }) {
    return HighlightWidget(
      highlightColor: highlightColor,
      leading: leading,
      trailing: trailing,
      gap: gap,
      radius: radius,
      padding: padding,
      child: this,
    );
  }
}
