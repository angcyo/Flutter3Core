part of '../../../flutter3_widgets.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2025-01-22
///
/// 菜单相关tile
/// - [LabelMenuTile]
/// - [MenuTriggerWidget]
/// - [SubmenuTriggerWidget]
/// - [DropdownMenuTile]
/// - [DropdownButtonTile]
/// - [MenuAnchorTile]
///
/// 默认的菜单样式
const MenuStyle kMenuStyle = MenuStyle(
  //指定了之后, 无法适配暗色模式
  /*backgroundColor: WidgetStatePropertyAll(Colors.white),*/
  elevation: WidgetStatePropertyAll<double?>(3.0),
  shape: WidgetStatePropertyAll<OutlinedBorder>(
    RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(4.0)),
    ),
  ),
  //菜单显示时, 对齐锚点的方式
  alignment: .bottomCenter,
  //菜单边界与子菜单之间的填充
  padding: WidgetStatePropertyAll(.zero),
);

/// 默认菜单图标大小
const double kMenuIconSize = 28.0;

/// 默认菜单图标内填充
const double kMenuIconPadding = kL;

/// 左[label]...右[value]
/// - 悬停时, 显示[value]菜单布局
/// 使用[HoverAnchorLayout]实现的点击浮窗弹窗tile
///
class LabelMenuTile extends StatefulWidget with LabelMixin {
  //--label

  /// 标签/LabelMixin
  @override
  final String? label;
  @override
  final Widget? labelWidget;
  @override
  final TextStyle? labelTextStyle;
  @override
  final EdgeInsets? labelPadding;
  @override
  final BoxConstraints? labelConstraints;

  /// 标签右边的小部件
  final WidgetNullList? labelActions;

  //--value

  /// 要显示的值
  final dynamic value;

  /// 要显示的值列表
  final List<dynamic>? valueList;

  /// 菜单的值
  final Widget? valueWidget;

  /// 菜单的提示箭头, 会有旋转提示
  final Widget? arrowWidget;

  /// 菜单的值的小部件构造器
  @defInjectMark
  final WidgetValueBuilder? valueWidgetBuilder;

  /// 选中后, 显示的图标
  @defInjectMark
  final Widget? checkedWidget;

  /// 选中回调, 并不需要再此会调用更新界面
  /// - 索引
  /// - value
  final DoubleValueChanged<int, dynamic>? onSelectedAction;

  //--tile

  /// menu的填充
  final EdgeInsetsGeometry? menuPadding;

  /// tile的填充
  final EdgeInsets? tilePadding;

  /// 点击回调
  final GestureTapCallback? onTap;

  const LabelMenuTile({
    super.key,
    //--label
    this.label,
    this.labelWidget,
    this.labelTextStyle,
    this.labelPadding = kLabelPadding,
    this.labelConstraints,
    this.labelActions,
    //--value
    this.value,
    this.valueList,
    this.valueWidget,
    this.arrowWidget,
    this.valueWidgetBuilder,
    this.checkedWidget,
    this.onSelectedAction,
    //--
    this.tilePadding = kTilePadding,
    this.menuPadding = kItemPadding,
    this.onTap,
  });

  @override
  State<LabelMenuTile> createState() => _LabelMenuTileState();
}

class _LabelMenuTileState extends State<LabelMenuTile> {
  /// 初始化值
  dynamic initValue;

  ///
  bool _isShowOverlay = false;

  @override
  void initState() {
    initValue = widget.value;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant LabelMenuTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    initValue = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final globalTheme = GlobalTheme.of(context);

    //需要悬浮显示的值(菜单)
    Widget? value = widget.valueWidget ?? _buildValueWidget(context, initValue);

    //build label
    Widget? label = widget.buildLabelWidgetMixin(
      context,
      labelTextStyle:
          widget.labelTextStyle ??
          (isDesktopOrWeb && value == null ? globalTheme.textBodyStyle : null),
    );
    if (label != null && !isNil(widget.labelActions)) {
      label = [label, ...?widget.labelActions].row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
      );
    }

    //debugger();
    if (value != null) {
      value =
          [
                empty.expanded(),
                value,
                widget.arrowWidget?.rotate(_isShowOverlay ? -180.hd : 0),
              ]
              .row(crossAxisAlignment: CrossAxisAlignment.center)
              ?.ink(() {}, enable: !isNil(widget.valueList))
              /*.material()*/
              .hoverLayout(
                overlayBuilder: (ctx) => [
                  ...?widget.valueList?.mapIndexed((index, v) {
                    return _buildValueWidget(ctx, v, showIcon: true)
                        ?.paddingInsets(widget.menuPadding)
                        .constrained(minWidth: 140)
                        .ink(() {
                          if (initValue != v) {
                            initValue = v;
                            widget.onSelectedAction?.call(index, v);
                            updateState();
                          }
                        })
                        .material();
                  }),
                ].scrollVertical()?.constrained(maxHeight: 300),
                enable: !isNil(widget.valueList),
                showArrow: false,
                onShowAction: (show) {
                  _isShowOverlay = show;
                  updateState();
                },
              );
    }

    return ([
              label,
              value?.expanded(),
            ].row(crossAxisAlignment: CrossAxisAlignment.center) ??
            empty)
        .paddingInsets(widget.tilePadding)
        .inkWell(
          widget.onTap,
          enable: widget.onTap != null,
          useDisableCursorStyle: false,
        );
  }

  /// 构建值小部件
  Widget? _buildValueWidget(
    BuildContext context,
    dynamic value, {
    bool showIcon = false,
  }) {
    if (value == null) {
      return null;
    }
    final valueWidget =
        widget.valueWidgetBuilder?.call(context, value) ??
        widgetOf(context, value, tryTextWidget: true);
    if (valueWidget == null) {
      return null;
    }
    if (!showIcon) {
      return valueWidget;
    }
    final globalTheme = GlobalTheme.of(context);
    final isChecked = initValue == value;
    final checkedWidget =
        widget.checkedWidget ??
        Icon(Icons.check, size: 16, color: globalTheme.accentColor);
    return [
      valueWidget.expanded(),
      isChecked ? checkedWidget : empty,
    ].row()?.iw();
  }
}

//--

/// 桌面端文本菜单tile
/// 左[leadingWidget]...[text]...右[trailingWidget]
/// - 支持选中/悬停高亮
///
/// - [DesktopTextMenuTile]
/// - [DesktopIconMenuTile]
/// - [SingleDesktopGridTile]
@desktopLayout
class DesktopTextMenuTile extends StatefulWidget {
  //--leading

  ///领头的小部件.
  final Widget? leadingWidget;

  /// [leadingWidget] 后面的菜单图标小部件, 会自动限制大小, (不指定也占空间)
  ///- 推荐大小[placeholderSize]
  ///- [kMenuIconSize]
  final Widget? iconWidget;

  /// [iconWidget] 的内边距
  final double? iconPadding;

  //--trailing

  /// 尾随的小部件. (不指定也占空间)
  /// 当指定了[popupBodyWidget], 会有默认值的向右箭头
  @defInjectMark
  final Widget? trailingWidget;

  /// 不指定[leadingWidget].[trailingWidget]时的占位大小
  final Size placeholderSize;

  //--text

  /// 中间的文本内容
  final String? text;
  final Widget? textWidget;

  /// 文本显示最大的行数
  final int? textMaxLines;

  //--

  /// 是否激活, 否则自动识别
  @autoInjectMark
  final bool? enable;

  /// 是否处于选中状态, 会有背景装饰
  final bool isSelected;

  /// 是否处于勾选状态, 会有前置勾选icon
  final bool? isChecked;

  /// 弹窗内容小部件
  /// - 设置之后才会显示[trailingWidget]
  /// - 弹出弹窗之后, 会自动进入选中状态
  final Widget? popupBodyWidget;

  /// 当显示的[popupBodyWidget]被关闭时, 是否自动关闭当前的[PopupRoute]
  final bool? autoClosePopup;

  /// 自定义点击事件
  /// - 会拦截默认的弹出[popupBodyWidget]处理
  final GestureTapCallback? onTap;

  /// 具有上下文的点击事件回调
  final GestureContextTapCallback? onContextTap;

  /// [onContextTap]的基础上, 添加了按下的事件信息
  final GestureContextTapDownCallback? onContextClickDown;

  /// 菜单的宽度
  @defInjectMark
  final double? tileWidth;

  /// 菜单最小宽度
  @defInjectMark
  final double? tileMinWidth;

  //--

  /// 菜单的填充
  @defInjectMark
  final EdgeInsets? tilePadding;

  //--

  /// 快捷键配置信息
  final ShortcutConfigBean? shortcutConfig;

  const DesktopTextMenuTile({
    super.key,
    this.text,
    this.textWidget,
    this.textMaxLines,
    this.leadingWidget,
    this.iconWidget,
    this.iconPadding = kMenuIconPadding,
    this.placeholderSize = const Size(kMenuIconSize, kMenuIconSize),
    this.trailingWidget,
    //--
    this.enable,
    this.isSelected = false,
    this.isChecked,
    this.tileWidth,
    this.tileMinWidth,
    this.popupBodyWidget,
    this.autoClosePopup,
    this.onTap,
    this.onContextTap,
    this.onContextClickDown,
    //--
    this.tilePadding,
    this.shortcutConfig,
  });

  @override
  State<DesktopTextMenuTile> createState() => _DesktopTextMenuTileState();
}

class _DesktopTextMenuTileState extends State<DesktopTextMenuTile>
    with DesktopPopupStateMixin {
  @override
  Widget build(BuildContext context) {
    final globalTheme = GlobalTheme.of(context);
    final radius = kDefaultBorderRadiusH;
    final shortcutConfig = widget.shortcutConfig;
    final tileMinWidth =
        widget.tileMinWidth ?? (shortcutConfig == null ? kMenuMinWidth : null);
    final width =
        widget.tileWidth ?? (shortcutConfig == null ? null : kMenuItemMinWidth);
    final textMaxLines =
        widget.textMaxLines ?? (shortcutConfig == null ? null : 1);

    final isSelected = widget.isSelected || isShowPopupMixin;
    final isEnableTap =
        widget.popupBodyWidget != null ||
        widget.onTap != null ||
        widget.onContextTap != null ||
        widget.onContextClickDown != null;

    Widget? trailingWidget = widget.trailingWidget;
    if (trailingWidget == null && widget.popupBodyWidget != null) {
      trailingWidget = Icon(
        Icons.navigate_next,
        size: 16,
        color: globalTheme.icoDisableColor,
      ).paddingOnly(horizontal: kL);
    }
    return [
          if (widget.isChecked != null)
            Icon(
              Icons.check_sharp,
              color: globalTheme.successColor,
            ).invisible(enable: !(widget.isChecked == true)).insets(h: kL),
          //-- leading
          widget.leadingWidget,
          //-- icon
          if (widget.leadingWidget == null || widget.iconWidget != null)
            SizedBox.fromSize(
              size: widget.placeholderSize,
              child: widget.iconWidget?.center().insets(
                all: widget.iconPadding,
              ),
            ),
          (widget.textWidget ??
                  (widget.text ?? "").text(
                    style: globalTheme.textBodyStyle,
                    maxLines: textMaxLines,
                  ))
              .expanded(),
          if (shortcutConfig != null)
            ShortcutLabelWidget(configBean: shortcutConfig).insets(left: kH),
          //-- trailing
          trailingWidget ??
              SizedBox.fromSize(
                size: widget.placeholderSize / (shortcutConfig == null ? 1 : 4),
              ),
        ]
        .row(/*mainAxisSize: .max*/)!
        .insets(vertical: kL)
        .colorFiltered(
          color: (widget.enable ?? isEnableTap)
              ? null
              : globalTheme.textDisableStyle.color,
        )
        .constrainedMin(minWidth: tileMinWidth, width: width)
        .backgroundColor(
          isSelected ? globalTheme.hoverColor : null,
          fillRadius: radius,
        )
        .inkWell(
          widget.onTap ??
              (widget.onContextTap != null
                  ? () {
                      widget.onContextTap!(context);
                    }
                  : (widget.popupBodyWidget == null
                        ? null
                        : () {
                            wrapShowPopupMixin(() async {
                              await buildContext?.showPopupDialog(
                                widget.popupBodyWidget!,
                              );
                            }).get((data, error) {
                              if (widget.autoClosePopup == true) {
                                buildContext?.popMenu();
                              }
                            });
                          })),
          onClickDown: widget.onContextClickDown == null
              ? null
              : (details) {
                  widget.onContextClickDown!(context, details);
                },
          borderRadius: BorderRadius.circular(radius),
          enable: widget.enable ?? isEnableTap,
          disableColor: !isEnableTap,
        )
        .material()
        .paddingOnly(horizontal: kM, vertical: kM, insets: widget.tilePadding)
        .localLocation(
          key: widget.key,
          locationNotifier: locationNotifierMixin,
        );
  }
}

//--

/// 桌面端图标菜单tile
/// 左[leadingWidget]...[icon]...右[trailingWidget]
/// - 支持选中/悬停高亮
///
/// - [DesktopTextMenuTile]
/// - [DesktopIconMenuTile]
/// - [SingleDesktopGridTile]
class DesktopIconMenuTile extends StatefulWidget {
  //--leading

  ///领头的小部件
  final Widget? leadingWidget;

  //--trailing

  /// 尾随的小部件
  /// 当指定了[popupBodyWidget], 会有默认值的向下箭头
  @defInjectMark
  final Widget? trailingWidget;

  //--text

  /// 中间的图标
  final Widget? iconWidget;

  /// 底部的文本
  final String? label;

  //--

  final MainAxisAlignment? mainAxisAlignment;

  //--

  /// 是否处于选中状态, 会有背景装饰
  final bool isSelected;

  /// 弹窗内容小部件
  /// - 设置之后才会显示[trailingWidget]
  /// - 弹出弹窗之后, 会自动进入选中状态
  final Widget? popupBodyWidget;

  /// 自定义点击事件
  /// - 会拦截默认的弹出[popupBodyWidget]处理, 返回true表示拦截默认处理
  final ResultDynamicAction? onTap;

  /// 对齐锚点的什么位置
  final Alignment? targetAnchor;

  /// 优先使用自身的什么位置对齐
  final Alignment? preferredFollowerAlignment;

  /// 对齐自身的什么位置
  final Alignment? followerAnchor;

  /// 对齐后的偏移
  final Offset? alignmentOffset;

  //--

  /// 点击后是否自动关闭当前所在的菜单, 建议在菜单中开启
  final bool autoCloseMenu;

  /// 长按提示文本
  final String? tooltip;

  /// 快捷键ID
  final String? shortcutId;

  const DesktopIconMenuTile({
    super.key,
    this.mainAxisAlignment = .start,
    //--
    this.iconWidget,
    this.leadingWidget,
    this.trailingWidget,
    //--
    this.isSelected = false,
    this.popupBodyWidget,
    this.onTap,
    this.targetAnchor,
    this.preferredFollowerAlignment,
    this.followerAnchor,
    this.alignmentOffset,
    //--
    this.autoCloseMenu = false,
    this.tooltip,
    this.shortcutId,
    //--
    this.label,
  });

  @override
  State<DesktopIconMenuTile> createState() => _DesktopIconMenuTileState();
}

class _DesktopIconMenuTileState extends State<DesktopIconMenuTile>
    with DesktopPopupStateMixin {
  @override
  Widget build(BuildContext context) {
    final globalTheme = GlobalTheme.of(context);
    final radius = kDefaultBorderRadiusH;

    final isSelected = widget.isSelected || isShowPopupMixin;
    final isEnableTap = widget.popupBodyWidget != null || widget.onTap != null;

    Widget? trailingWidget = widget.trailingWidget;
    if (trailingWidget == null && widget.popupBodyWidget != null) {
      trailingWidget = Icon(
        Icons.navigate_next,
        size: 16,
        color: globalTheme.icoDisableColor,
      ).rotate(90.hd).animatedRotation(isShowPopupMixin ? 180 : 0);
    }
    return [
          //-- leading
          widget.leadingWidget,
          widget.iconWidget?.paddingOnly(
            left: kM,
            vertical: kM,
            right: trailingWidget == null ? kM : null,
          ),
          //-- trailing
          trailingWidget,
        ]
        .row(mainAxisAlignment: widget.mainAxisAlignment)!
        .colorFiltered(
          color: isEnableTap ? null : globalTheme.textDisableStyle.color,
        )
        .columnOf(
          widget.label
              ?.text(textStyle: globalTheme.textDesStyle, maxLines: 1)
              .constrainedMax(maxWidth: 80)
              .insets(h: kL),
        )
        .backgroundColor(
          isSelected ? globalTheme.hoverColor : Colors.transparent,
          fillRadius: radius,
        )
        .inkWell(
          widget.onTap != null
              ? () {
                  final result = widget.onTap!();
                  if (widget.autoCloseMenu && result is Future) {
                    result.then((data) {
                      if (data is bool && data == true) {
                      } else {
                        buildContext?.popMenu();
                      }
                    });
                  } else if (!widget.autoCloseMenu ||
                      result is bool && result == true) {
                    // 拦截默认处理
                  } else {
                    buildContext?.popMenu();
                  }
                }
              : widget.popupBodyWidget != null
              ? () {
                  //点击之后显示弹窗内容
                  wrapShowPopupMixin(() async {
                    await buildContext?.showPopupDialog(
                      widget.popupBodyWidget!,
                      targetAnchor: widget.targetAnchor ?? .topRight,
                      preferredFollowerAlignment:
                          widget.preferredFollowerAlignment,
                      followerAnchor: widget.followerAnchor,
                      alignmentOffset: widget.alignmentOffset ?? .zero,
                    );
                  }).get((data, error) {
                    if (widget.autoCloseMenu == true) {
                      buildContext?.popMenu();
                    }
                  });
                }
              : null,
          borderRadius: BorderRadius.circular(radius),
          enable: isEnableTap,
        )
        .tooltip(widget.tooltip, shortcutId: widget.shortcutId)
        .material()
        .localLocation(
          key: widget.key,
          locationNotifier: locationNotifierMixin,
        );
  }
}
