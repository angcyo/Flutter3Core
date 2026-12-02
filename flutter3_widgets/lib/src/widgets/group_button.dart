part of '../../flutter3_widgets.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2025/12/12
///
/// 分割按钮
/// [child]..[optionWidget]
///                └─[popupBodyWidget]
/// - split_button: ^0.1.0
/// - split_button_m3e: ^0.2.1
class SplitButton extends StatefulWidget {
  //MARK: - main

  /// 主要的小部件
  final Widget? child;

  final GestureTapCallback? onTap;

  //MARK: - option

  /// 选项小部件, 默认是向下箭头
  @defInjectMark
  final Widget? optionWidget;

  /// 指定箭头的颜色
  final Color? optionColor;

  /// 弹窗内容小部件
  /// - 设置之后才会显示[trailingWidget]
  /// - 弹出弹窗之后, 会自动进入选中状态
  final Widget? popupBodyWidget;

  /// 对齐锚点的什么位置
  @defInjectMark
  final Alignment? popupTargetAnchor;

  /// 强制使用弹窗自身的什么位置对齐锚点
  @defInjectMark
  final Alignment? popupFollowerAnchor;

  /// 弹窗自身的什么位置对齐锚点
  @defInjectMark
  final Alignment? popupPreferredFollowerAlignment;

  /// 选项小部件的提示
  final String? optionTooltip;

  //MARK: - part

  /// 填充的颜色, 默认样式
  @defInjectMark
  final Color? fillColor;

  /// 描边的颜色, 指定描边之后, 则优先使用描边样式
  final Color? strokeColor;

  /// 描边的宽度
  final double strokeWidth;

  /// 圆角大小
  final double radius;

  /// 高度
  final double height;

  /// 主轴大小
  final MainAxisSize mainAxisSize;

  const SplitButton({
    super.key,
    //MARK: - main
    this.child,
    this.onTap,
    //MARK: - option
    this.optionWidget,
    this.optionColor,
    this.popupBodyWidget,
    this.popupTargetAnchor,
    this.popupFollowerAnchor,
    this.popupPreferredFollowerAlignment,
    this.optionTooltip,
    //--
    this.mainAxisSize = .min,
    this.fillColor,
    this.strokeColor,
    this.strokeWidth = 1,
    this.height = kMinInteractiveHeight,
    this.radius = kM,
  });

  @override
  State<SplitButton> createState() => _SplitButtonState();
}

class _SplitButtonState extends State<SplitButton> with DesktopPopupStateMixin {
  /// 显示选项按钮
  bool get showOptionWidget => widget.popupBodyWidget != null;

  bool get isStrokeStyle => widget.strokeColor != null;

  @override
  Widget build(BuildContext context) {
    final globalTheme = GlobalTheme.of(context);
    final optionWidget = !showOptionWidget
        ? null
        : (widget.optionWidget ??
                  Icon(
                    Icons.keyboard_arrow_down,
                    size: 16,
                    color: widget.optionColor,
                  ).box(width: widget.height))
              .tooltip(widget.optionTooltip);
    return [
      widget.child
          ?.center()
          .inkWell(
            widget.onTap,
            /*hoverColor: Colors.purpleAccent,*/
            /*highlightColor: Colors.blue,*/
            borderRadius: buildStartBorderRadius(),
          )
          .material()
          .size(height: widget.height)
          .animatedContainer(
            alignment: Alignment.center,
            decoration: buildStartFillDecoration(context, globalTheme),
          )
          .expanded(enable: widget.mainAxisSize == .max),
      optionWidget
          ?.animatedRotation(isShowPopupMixin ? 180 : 0)
          .center()
          .inkWell(
            showOptionWidget
                ? () {
                    showPopup(context);
                  }
                : null,
            /*hoverColor: Colors.purpleAccent,*/
            /*highlightColor: Colors.blue,*/
            borderRadius: buildEndBorderRadius(),
          )
          .material()
          .localLocation(
            key: ValueKey("option"),
            locationNotifier: locationNotifierMixin,
          )
          .size(height: widget.height)
          .animatedContainer(
            alignment: Alignment.center,
            decoration: buildEndFillDecoration(context, globalTheme),
          ),
    ].row(mainAxisSize: widget.mainAxisSize, crossAxisAlignment: .center)!;
  }

  //MARK: - decoration

  /// 圆角
  BorderRadius buildStartBorderRadius() => BorderRadius.only(
    topLeft: Radius.circular(widget.radius),
    bottomLeft: Radius.circular(widget.radius),
    topRight: showOptionWidget ? Radius.zero : Radius.circular(widget.radius),
    bottomRight: showOptionWidget
        ? Radius.zero
        : Radius.circular(widget.radius),
  );

  /// 边框
  BorderSide buildStartBorderSide() => BorderSide(
    color: widget.strokeColor ?? Colors.transparent,
    width: widget.strokeWidth,
  );

  /// 主要的按钮装饰
  Decoration buildStartFillDecoration(
    BuildContext context,
    GlobalTheme globalTheme,
  ) {
    return BoxDecoration(
      borderRadius: buildStartBorderRadius(),
      border: widget.strokeColor != null
          ? Border(
              top: buildStartBorderSide(),
              left: buildStartBorderSide(),
              bottom: buildStartBorderSide(),
              right: buildStartBorderSide(),
            )
          : null,
      color: widget.strokeColor != null
          ? null
          : widget.fillColor ?? globalTheme.accentColor,
    );
  }

  BorderRadius buildEndBorderRadius() => BorderRadius.only(
    topRight: Radius.circular(widget.radius),
    bottomRight: Radius.circular(widget.radius),
  );

  /// 结束按钮的装饰
  Decoration buildEndFillDecoration(
    BuildContext context,
    GlobalTheme globalTheme,
  ) {
    return BoxDecoration(
      borderRadius: buildEndBorderRadius(),
      border: widget.strokeColor != null
          ? Border(
              top: buildStartBorderSide(),
              right: buildStartBorderSide(),
              bottom: buildStartBorderSide(),
            )
          : null,
      color: widget.strokeColor != null
          ? null
          : widget.fillColor ?? globalTheme.accentColor,
    );
  }

  /// 显示弹窗
  @api
  void showPopup(BuildContext? context) {
    final popupBodyWidget = widget.popupBodyWidget;
    if (popupBodyWidget != null) {
      wrapShowPopupMixin(() async {
        await context?.showPopupDialog(
          popupBodyWidget,
          targetAnchor: widget.popupTargetAnchor ?? .bottomCenter,
          followerAnchor: widget.popupFollowerAnchor,
          preferredFollowerAlignment:
              widget.popupPreferredFollowerAlignment ?? .topCenter,
        );
      });
    }
  }
}

/// 胶囊按钮 - 类似小程序右上角的按钮
/// [start]..[end]
class CapsuleButton extends StatefulWidget {
  /// 开始的按钮
  final Widget? start;

  /// 结束的按钮
  final Widget? end;

  final String? startTooltip;
  final String? endTooltip;

  /// 图标
  @defInjectMark
  final IconData? iconStart;
  @defInjectMark
  final IconData? iconEnd;

  /// 图标大小
  @defInjectMark
  final double? iconSize;

  /// 图标颜色
  @defInjectMark
  final Color? iconColor;

  /// 点击事件, 默认询问关闭路由
  @defInjectMark
  final GestureTapCallback? onStartTap;

  /// 点击事件, 默认关闭路由
  @defInjectMark
  final GestureTapCallback? onEndTap;

  /// 整体宽度, 会平分给[start].[end] 默认80
  @defInjectMark
  final double? width;

  /// 整体高度, 默认28
  @defInjectMark
  final double? height;

  //--

  /// 整体对齐方式, 默认[Alignment.centerRight]
  @defInjectMark
  final AlignmentGeometry? alignment;

  /// 背景是否模糊
  final bool enableBlur;

  /// 外部额外的填充
  final EdgeInsets? padding;

  //--

  /// 边框的颜色
  /// - [Colors.transparent]
  @defInjectMark
  final Color? strokeColor;

  /// 填充的颜色
  /// - [Colors.black26]
  final Color? fillColor;

  /// 分割线的颜色
  /// - [Colors.white24]
  @defInjectMark
  final Color? dividerColor;

  const CapsuleButton({
    super.key,
    this.start,
    this.iconStart,
    this.end,
    this.iconEnd,
    this.startTooltip,
    this.endTooltip,
    this.iconSize,
    this.iconColor,
    this.onStartTap,
    this.onEndTap,
    this.width,
    this.height,
    //--
    this.alignment,
    this.enableBlur = false,
    this.padding = const EdgeInsets.only(right: kX),
    //--
    this.dividerColor,
    this.strokeColor,
    this.fillColor,
  });

  @override
  State<CapsuleButton> createState() => _CapsuleButtonState();
}

class _CapsuleButtonState extends State<CapsuleButton> {
  /// # Material 图标 material 图标
  /// https://fonts.google.com/icons?hl=zh-cn
  ///
  /// [Icons.more_horiz]
  /// [Icons.radio_button_checked]
  ///
  /// [Icons.remove]
  /// [Icons.remove_circle_outlined]
  ///
  /// [Icons.close]
  @override
  Widget build(BuildContext context) {
    final globalTheme = GlobalTheme.of(context);
    final borderColor = widget.strokeColor ?? globalTheme.borderColor;
    final dividerColor = widget.dividerColor ?? borderColor;
    final fillColor = widget.fillColor;
    final iconColor = widget.iconColor ?? dividerColor;
    final size = widget.iconSize ?? 16;
    final width = widget.width ?? size * 5;
    final height = widget.height ?? size * 1.8;
    final start =
        widget.start ??
        Icon(widget.iconStart ?? Icons.remove, color: iconColor, size: size);
    final line = vLine(context, color: dividerColor, indent: height / 4 / 2);
    final end =
        widget.end ??
        Icon(
          widget.iconEnd ?? Icons.radio_button_checked,
          color: iconColor,
          size: size,
        );

    return Row(
          mainAxisSize: .min,
          mainAxisAlignment: .spaceBetween,
          crossAxisAlignment: .center,
          children: [
            start
                .size(width: width / 2, height: height)
                .ink(
                  widget.onStartTap ??
                      () {
                        buildContext?.popDialog(maybePop: true);
                      },
                )
                .tooltip(widget.startTooltip),
            line,
            end
                .size(width: width / 2, height: height)
                .ink(
                  widget.onEndTap ??
                      () {
                        buildContext?.popDialog();
                      },
                )
                .tooltip(widget.endTooltip),
          ],
        )
        .decoration(
          strokeDecoration(
            color: borderColor,
            fillColor: fillColor,
            radius: height / 2,
          ),
        )
        .blur(enable: widget.enableBlur)
        .material()
        .clipRadius(radius: height / 2)
        .size(height: height)
        .insets(insets: widget.padding)
        .align(widget.alignment ?? Alignment.centerRight);
  }
}
