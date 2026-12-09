part of '../../../flutter3_widgets.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2025/04/10
///

/// 标签混入
/// [kLabelPadding]
/// [LabelMixin]
/// [TextMixin]
///
/// [LabelLayoutTile]
///
/// ```
///   /// 标签/LabelMixin
///   @override
///   final String? label;
///   @override
///   final Widget? labelWidget;
///   @override
///   final TextStyle? labelTextStyle;
///   @override
///   final TextAlign? labelTextAlign;
///   @override
///   final EdgeInsets? labelPadding;
///   @override
///   final BoxConstraints? labelConstraints;
/// ```
mixin LabelMixin {
  //--label
  /// 标签
  String? get label => null;

  /// [labelWidget]的提示
  String? get labelTooltip => null;

  /// [label].[labelWidget]标签 *(必填提示) [labelTrailingWidget]之间的间隙
  @defInjectMark
  double? get labelGap => null;

  Widget? get labelWidget => null;

  /// [labelWidget]尾随的小部件
  Widget? get labelTrailingWidget => null;

  TextStyle? get labelTextStyle => null;

  TextAlign? get labelTextAlign => null;

  EdgeInsets? get labelPadding => null;

  BoxConstraints? get labelConstraints => null;

  /// 构建对应的小部件
  /// [buildLabelWidget]
  @callPoint
  Widget? buildLabelWidgetMixin(
    BuildContext context, {
    bool themeStyle = true,
    EdgeInsets? padding,
    String? label,
    String? labelTooltip,
    double? labelGap,
    Widget? labelWidget,
    Widget? labelTrailingWidget,
    BoxConstraints? labelConstraints,
    TextStyle? labelTextStyle,
    TextAlign? labelTextAlign,
    //--
    bool? isRequired,
  }) {
    label ??= this.label;
    labelTooltip ??= this.labelTooltip;
    labelGap ??= this.labelGap;
    labelWidget ??= this.labelWidget;
    labelTextStyle ??= this.labelTextStyle;
    labelTextAlign ??= this.labelTextAlign;
    labelConstraints ??= this.labelConstraints;
    labelTrailingWidget ??= this.labelTrailingWidget;
    final globalTheme = GlobalTheme.of(context);
    final widget =
        [
              (labelWidget ??
                      label?.text(
                        style:
                            labelTextStyle ??
                            (themeStyle
                                ? globalTheme.tileTextLabelStyle
                                : null),
                        textAlign: labelTextAlign,
                      ))
                  ?.tooltip(labelTooltip),
              isRequired == true
                  ? " *".text(textColor: Colors.redAccent)
                  : null,
              labelTrailingWidget,
            ]
            .row(
              mainAxisAlignment: .start,
              mainAxisSize: .min,
              gap: labelGap ?? kL,
              firstExtend: labelTrailingWidget != null,
              /*debugLabel: "buildLabelWidgetMixin",*/
            )
            ?.constrainedBox(labelConstraints)
            .paddingInsets(labelPadding);
    return widget?.paddingInsets(padding);
  }
}

/// ```
///   /// 标签/DesMixin
///   @override
///   final String? des;
///   @override
///   final Widget? desWidget;
///   @override
///   final TextStyle? desTextStyle;
///   @override
///   final TextAlign? desTextAlign;
///   @override
///   final EdgeInsets? desPadding;
///   @override
///   final BoxConstraints? desConstraints;
/// ```
mixin DesMixin {
  //MARK: - des
  /// 标签
  String? get des => null;

  /// [desWidget]的提示
  String? get desTooltip => null;

  /// [des].[desWidget]标签 *(必填提示) [desTrailingWidget]之间的间隙
  @defInjectMark
  double? get desGap => null;

  Widget? get desWidget => null;

  /// [desWidget]尾随的小部件
  Widget? get desTrailingWidget => null;

  TextStyle? get desTextStyle => null;

  TextAlign? get desTextAlign => null;

  EdgeInsets? get desPadding => null;

  BoxConstraints? get desConstraints => null;

  /// 构建对应的小部件
  /// [buildLabelWidget]
  @callPoint
  Widget? buildDesWidgetMixin(
    BuildContext context, {
    bool themeStyle = true,
    EdgeInsets? padding,
    String? des,
    String? desTooltip,
    double? desGap,
    Widget? desWidget,
    Widget? desTrailingWidget,
    BoxConstraints? desConstraints,
    TextStyle? desTextStyle,
    TextAlign? desTextAlign,
    //--
    bool? isRequired,
  }) {
    des ??= this.des;
    desTooltip ??= this.desTooltip;
    desGap ??= this.desGap;
    desWidget ??= this.desWidget;
    desTextStyle ??= this.desTextStyle;
    desTextAlign ??= this.desTextAlign;
    desConstraints ??= this.desConstraints;
    desTrailingWidget ??= this.desTrailingWidget;
    final globalTheme = GlobalTheme.of(context);
    final widget =
        [
              (desWidget ??
                      des?.text(
                        style:
                            desTextStyle ??
                            (themeStyle ? globalTheme.textDesStyle : null),
                        textAlign: desTextAlign,
                        maxLines: null,
                      ))
                  ?.tooltip(desTooltip),
              isRequired == true
                  ? " *".text(textColor: Colors.redAccent)
                  : null,
              desTrailingWidget,
            ]
            .row(
              mainAxisAlignment: .start,
              mainAxisSize: .min,
              gap: desGap ?? kL,
              firstExtend: true,
              /*debugLabel: "buildLabelWidgetMixin",*/
            )
            ?.constrainedBox(desConstraints)
            .paddingInsets(desPadding);
    return widget?.paddingInsets(padding);
  }
}

/// 文本混入
/// [LabelMixin]
/// [TextMixin]
///
/// [TextTile]
///
/// ```
///   /// 文本/TextMixin
///   @override
///   final String? text;
///   @override
///   final Widget? textWidget;
///   @override
///   final TextStyle? textStyle;
///   @override
///   final TextAlign? textAlign;
///   @override
///   final EdgeInsets? textPadding;
///   @override
///   final BoxConstraints? textConstraints;
/// ```
///
mixin TextMixin {
  //--text
  /// 文本
  String? get text => null;

  Widget? get textWidget => null;

  TextStyle? get textStyle => null;

  TextAlign? get textAlign => null;

  EdgeInsets? get textPadding => null;

  BoxConstraints? get textConstraints => null;

  /// 构建对应的小部件
  /// [buildTextWidgetMixin]
  @callPoint
  Widget? buildTextWidgetMixin(
    BuildContext context, {
    bool themeStyle = true,
    bool textSelectable = false,
    bool? bold,
    EdgeInsets? padding,
    String? text,
    Widget? textWidget,
    TextStyle? textStyle,
    TextAlign? textAlign,
    //--
    int? maxLines,
  }) {
    final globalTheme = GlobalTheme.of(context);
    text ??= this.text;
    textWidget ??= this.textWidget;
    textStyle ??= this.textStyle;
    textAlign ??= this.textAlign;

    textStyle ??= (themeStyle ? globalTheme.tileTextBodyStyle : null);
    if (bold == true) {
      textStyle = textStyle?.copyWith(fontWeight: FontWeight.bold);
    }
    final widget =
        textWidget ??
        (text
            ?.text(
              style: textStyle,
              textAlign: textAlign,
              maxLines: maxLines,
              selectable: textSelectable,
            )
            .constrainedBox(textConstraints)
            .paddingInsets(textPadding));
    return widget?.paddingInsets(padding);
  }
}

///
///
/// ```
///   /// 标题/TitleMixin
///   @override
///   final String? title;
///   @override
///   final Widget? titleWidget;
///   @override
///   final TextStyle? titleTextStyle;
///   @override
///   final TextAlign? titleTextAlign;
///   @override
///   final EdgeInsets? titlePadding;
///   @override
///   final BoxConstraints? titleConstraints;
/// ```
///
mixin TitleMixin {
  //--title
  /// 标题
  String? get title => null;

  Widget? get titleWidget => null;

  TextStyle? get titleTextStyle => null;

  TextAlign? get titleTextAlign => null;

  EdgeInsets? get titlePadding => null;

  BoxConstraints? get titleConstraints => null;

  /// 构建对应的小部件
  /// [buildTitleWidget]
  @callPoint
  Widget? buildTitleWidgetMixin(
    BuildContext context, {
    bool themeStyle = true,
    EdgeInsets? padding,
    String? title,
    Widget? titleWidget,
    TextStyle? titleTextStyle,
    TextAlign? titleTextAlign,
  }) {
    final globalTheme = GlobalTheme.of(context);
    title ??= this.title;
    titleWidget ??= this.titleWidget;
    titleTextStyle ??= this.titleTextStyle;
    titleTextAlign ??= this.titleTextAlign;
    final widget =
        titleWidget ??
        (title
            ?.text(
              style:
                  titleTextStyle ??
                  (themeStyle ? globalTheme.tileTextTitleStyle : null),
              textAlign: titleTextAlign,
            )
            .constrainedBox(titleConstraints)
            .paddingInsets(titlePadding));
    return widget?.paddingInsets(padding);
  }
}
