part of '../../../flutter3_widgets.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @since 2023/12/21
///
/// 快速创建一个具有[Scaffold]脚手架和[RScrollView]滚动的页面
///
/// 重写[getTitle]设置标题, 如果需要的话
/// 一般情况下重写[buildScrollBody]构建滚动体, 即可
///
/// [RScrollView]
/// [AbsScrollPage] 基础[RScrollView]页面
/// [RScrollPage] 刷新,加载更多. 在[buildBody]中兼容[RScrollPage].
/// [RStatusScrollPage] 状态切换
///
/// [RebuildBodyMixin].[buildScaffold]
///
/// [build]->[buildScaffold]->[buildBody]->[buildScrollBody]
/// [buildScrollBody] 重写此方法实现滚动内容构建
/// [buildAppBar]     重写此方法实现标题栏构建
mixin AbsScrollPage {
  /// 直接写一个[build]方法, 也可以继承[State.build]方法
  /// @override
  ///
  /// [buildScaffold]
  /// [buildAppBar]
  /// [buildBody]
  @overridePoint
  @initialize
  Widget build(BuildContext context) {
    return wrapPageFocusNode(context, buildScaffold(context));
  }

  /// 页面焦点, 配置之后, 启用页面焦点
  /// ```
  /// final FocusNode _pageFocusNode = FocusNode();
  ///
  /// @override
  /// FocusNode? get pageFocusNode => _pageFocusNode;
  /// ```
  @configProperty
  FocusNode? get absPageFocusNode => null;

  /// 返回页面是否有焦点
  bool get isPageFocused => absPageFocusNode?.hasFocus == true;

  /// 需要主动调用[FocusNode.dispose]释放焦点
  /// - [FocusNode.dispose]
  @overridePoint
  Widget wrapPageFocusNode(BuildContext context, Widget body) {
    final pageFocusNode = absPageFocusNode;
    if (pageFocusNode != null) {
      return FocusScope(
        autofocus: true,
        onFocusChange: isDebug
            ? (focused) {
                l.i("[${classHash()}]页面焦点变化->$focused");
              }
            : null,
        onKeyEvent: isDebug
            ? (node, event) {
                //debugger();
                return .ignored;
              }
            : null,
        child: Focus(
          focusNode: pageFocusNode,
          autofocus: true,
          /*onFocusChange: isDebug
              ? (focused) {
                  debugger();
                }
              : null,*/
          onKeyEvent: isDebug
              ? (node, event) {
                  //debugger();
                  return .ignored;
                }
              : null,
          child: body,
        ),
      );
    }
    return body;
  }

  //region Page

  /// 构建脚手架[Scaffold]
  ///
  /// - [getResizeToAvoidBottomInset] 键盘适配
  ///
  /// - [buildAppBar]
  /// - [buildBody]
  ///
  @api
  @entryPoint
  Widget buildScaffold(
    BuildContext context, {
    WidgetList? children,
    bool? resizeToAvoidBottomInset,
    Color? backgroundColor,
    PreferredSizeWidget? appBar,
    Widget? body,
    //--SafeArea
    bool? useSafeArea,
    bool safeAreaLeft = true,
    bool safeAreaTop = false,
    bool safeAreaRight = true,
    bool safeAreaBottom = true,
  }) {
    //debugger();
    resizeToAvoidBottomInset ??= getResizeToAvoidBottomInset(context);
    useSafeArea ??= usePageSafeArea ?? true;
    final useSliverAppBar = this.useSliverAppBar(context) == true;
    return Scaffold(
      appBar: useSliverAppBar
          ? null
          : enableAppBar(context) == true
          ? (appBar ?? buildAppBar(context))
          : null,
      backgroundColor: backgroundColor ?? getBackgroundColor(context),
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body:
          (body ??
                  (this is RebuildBodyMixin
                      ? rebuild(
                          (this as RebuildBodyMixin).bodyUpdateSignal,
                          (context, value) => buildBody(context, children),
                        )
                      : buildBody(context, children)))
              .safeArea(
                useSafeArea: useSafeArea,
                left: safeAreaLeft,
                top: safeAreaTop,
                right: safeAreaRight,
                bottom: safeAreaBottom,
                maintainBottomViewPadding: safeAreaBottom,
              ),
    );
  }

  /// 获取页面背景颜色
  @property
  Color? getBackgroundColor(BuildContext context) {
    final globalTheme = GlobalTheme.of(context);
    //final globalConfig = GlobalConfig.of(context);
    return context.isInRootNavigator
        ? globalTheme.surfaceBgColor
        : Colors.transparent;
  }

  /// 是否使用[SafeArea]
  bool? get usePageSafeArea => true;

  /// 默认不适配底部键盘
  bool getResizeToAvoidBottomInset(BuildContext context) => false;

  //endregion Page

  //region Body

  /// 页面为空数据时的情感图状态
  /// - [buildBody]中使用
  WidgetBuildState get pageEmptyWidgetState => .empty;

  /// [buildBody]->[RScrollView]的[RScrollView.children]更新信号
  /// [createUpdateSignal]
  ///
  /// [RebuildScrollChildrenMixin]
  ///
  UpdateValueNotifier? get pageScrollChildrenUpdateSignal =>
      this is RebuildScrollChildrenMixin
      ? (this as RebuildScrollChildrenMixin).scrollChildrenUpdateSignal
      : null;

  /// 列表项包装器
  ///
  /// ```
  /// @override
  /// RItemTileWrapBuilder? get pageItemTileWrapBuilder =>
  ///     (ctx, transform, list, child, index, {firstAnchor}) {
  ///       final globalTheme = GlobalTheme.of(ctx);
  ///       return Stack(
  ///         alignment: .bottomCenter,
  ///         children: [
  ///           child,
  ///           if (index < list.length - 1)
  ///             Divider(
  ///               height: ydLineMargin.bottom,
  ///               indent: ydXh,
  ///               endIndent: ydXh,
  ///               color: globalTheme.lineColor,
  ///             ),
  ///         ],
  ///       );
  ///     };
  /// ```
  RItemTileWrapBuilder? get pageItemTileWrapBuilder => null;

  /// 滚动控制器
  RScrollController? get pageScrollController => null;

  /// 构建滚动内容
  /// [build]->[buildScaffold]->[buildBody]->[buildScrollBody]
  /// [RScrollPage.pageRScrollView]
  ///
  /// [RebuildBodyMixin]
  ///
  /// # 底部按钮示例
  /// ```
  /// @override
  /// Widget buildBody(BuildContext context, WidgetList? children) {
  ///   return [
  ///     super.buildBody(context, children).expanded(),
  ///     GradientButton(
  ///       onTap: () {},
  ///       child: "xx".text(),
  ///     ).matchParentWidth().paddingAll(kX),
  ///   ].column()!;
  /// }
  /// ```
  ///
  @property
  @overridePoint
  Widget buildBody(BuildContext context, WidgetList? children) {
    //构建子节点
    WidgetList? buildChildren() {
      WidgetList? result = children ?? buildScrollBody(context);
      final enableAppBar = this.enableAppBar(context) == true;
      final useSliverAppBar = this.useSliverAppBar(context) == true;
      if (enableAppBar && useSliverAppBar) {
        //只能使用[SliverAppBar]
        result = [
          buildAppBar(context, useSliverAppBar: true),
          ...?result,
        ].filterNull();
      }
      return result;
    }

    //--
    final Widget body;
    if (this is RScrollPage) {
      final page = this as RScrollPage;
      body = page.pageRScrollView(
        children: buildChildren(),
        itemTileWrapBuilder: pageItemTileWrapBuilder,
      );
    } else {
      final scrollController = pageScrollController ?? RScrollController();
      body = RScrollView(
        /*physics: null,
          scrollBehavior: null,*/
        /*children: children,*/
        tag: classHash(),
        itemTileWrapBuilder: pageItemTileWrapBuilder,
        updateSignal: pageScrollChildrenUpdateSignal,
        childrenBuilder: (context) {
          final children = buildChildren();
          if (isNil(children)) {
            return [
              scrollController
                  .buildAdapterStateWidget(context, pageEmptyWidgetState, null)
                  .rFill(),
            ];
          }
          //debugger();
          return children;
        },
      );
    }
    final before = buildBodyBefore(context);
    final after = buildBodyAfter(context);
    return before == null && after == null
        ? body
        : [?before, body.expanded(), ?after].column(mainAxisSize: .max)!;
  }

  /// 构建内容前面的内容
  /// - [buildBody]
  /// - [buildBodyBefore]
  /// - [buildBodyAfter]
  @overridePoint
  Widget? buildBodyBefore(BuildContext context) {
    return null;
  }

  /// 构建内容后面的内容
  /// - [buildBody]
  /// - [buildBodyBefore]
  /// - [buildBodyAfter]
  @overridePoint
  Widget? buildBodyAfter(BuildContext context) {
    return null;
  }

  /// 如果没有指定[children]时, 则调用此方法构建滚动内容
  /// [buildBody]
  /// [pageScrollChildrenUpdateSignal]
  @property
  @overridePoint
  WidgetList? buildScrollBody(BuildContext context) {
    return null;
  }

  /// [buildBody]->[RScrollView]重构子节点更新信号
  /// 需要重写[pageScrollChildrenUpdateSignal]
  @updateSignalMark
  void updatePageScrollChildren() {
    rebuildPageScrollChildren();
  }

  @updateSignalMark
  void rebuildPageScrollChildren() {
    assert(() {
      if (pageScrollChildrenUpdateSignal == null) {
        l.w("请使用[RebuildScrollChildrenMixin]安装");
      }
      return true;
    }());
    pageScrollChildrenUpdateSignal?.update();
  }

  //endregion Body

  //region AppBar

  /// 标题更新信号
  /// - 在[buildTitle]中使用
  /// - [rebuildPageTitle] 重构标题
  UpdateValueNotifier? get pageTitleUpdateSignal =>
      this is RebuildPageTitleMixin
      ? (this as RebuildPageTitleMixin).titleUpdateSignal
      : null;

  /// AppBar 更新信号
  /// - 在[buildAppBar]中使用
  /// - [rebuildPageAppBar] 重构AppBar
  UpdateValueNotifier? get pageAppBarUpdateSignal =>
      this is RebuildPageAppBarMixin
      ? (this as RebuildPageAppBarMixin).appBarUpdateSignal
      : null;

  /// 获取页面标题
  @property
  String? getTitle(BuildContext context) {
    if (this is State) {
      return (this as State).widget.runtimeType.toString();
    }
    return runtimeType.toString();
  }

  /// 获取标题文本的对齐方式
  @property
  TextAlign? getTitleTextAlign(BuildContext context) => ui.TextAlign.center;

  /// 获取页面标题, 支持富文本
  /// [TextSpan]
  @property
  TextSpan? getTitleTextSpan(BuildContext context) => null;

  /// 构建标题栏
  /// [buildAppBar]
  @property
  @CallFrom("buildAppBar")
  Widget? buildTitle(BuildContext context) {
    //--
    Widget? buildTitleInner() {
      final globalConfig = GlobalConfig.of(context);
      final textStyle = globalConfig.globalTheme.textTitleStyle.copyWith(
        fontWeight: FontWeight.bold,
        color:
            getAppBarForegroundColor(context) ??
            globalConfig.globalTheme.appBarForegroundColor,
      );
      final titleTextSpan = getTitleTextSpan(context);
      final titleWidget = titleTextSpan != null
          ? "".text(
              textSpan: titleTextSpan,
              style: textStyle,
              textAlign: getTitleTextAlign(context),
            )
          : getTitle(
              context,
            )?.text(style: textStyle, textAlign: getTitleTextAlign(context));
      return titleWidget;
    }

    //--
    final signal = pageTitleUpdateSignal;
    if (signal == null) {
      return buildTitleInner();
    } else {
      return rebuild(signal, (context, value) => buildTitleInner());
    }
  }

  /// [buildBody]->[RScrollView]重构子节点更新信号
  /// 需要重写[pageScrollChildrenUpdateSignal]
  @updateSignalMark
  void updatePageTitle() {
    rebuildPageTitle();
  }

  /// - [rebuildPageTitle]
  /// - [rebuildPageAppBar]
  @updateSignalMark
  void rebuildPageTitle() {
    assert(() {
      if (pageTitleUpdateSignal == null) {
        l.w("请使用[RebuildPageTitleMixin]安装");
      }
      return true;
    }());
    pageTitleUpdateSignal?.update();
  }

  /// - [rebuildPageTitle]
  /// - [rebuildPageAppBar]
  @updateSignalMark
  void rebuildPageAppBar() {
    assert(() {
      if (pageAppBarUpdateSignal == null) {
        l.w("请使用[RebuildPageAppBarMixin]安装");
      }
      return true;
    }());
    pageAppBarUpdateSignal?.update();
  }

  /// 是否是居中标题
  @property
  bool? isCenterTitle(BuildContext context) => null;

  /// 是否激活标题栏
  @property
  bool? enableAppBar(BuildContext context) =>
      context.isInRootNavigator || useSliverAppBar(context) == true;

  /// 获取标题栏系统样式, 优先于[isDarkAppBar]
  ///
  /// - [SystemUiOverlayStyle.light]
  /// - [SystemUiOverlayStyle.dark]
  ///
  /// - [buildAppBar]
  @property
  SystemUiOverlayStyle? getAppBarSystemUiOverlayStyle(BuildContext context) =>
      null;

  /// 本身的[AppBar]是什么模式, 或以什么模式初始化状态栏的样式
  /// # true : 本身是暗色模式 -> [SystemUiOverlayStyle.light]
  ///   - 背景黑色, 状态栏图标/文本为白色
  /// # false : 本身是亮色模式 -> [SystemUiOverlayStyle.dark]
  ///   - 背景白色, 状态栏图标/文本为黑色
  @property
  bool? isDarkAppBar(BuildContext context) {
    //debugger();
    final globalConfig = GlobalConfig.of(context);
    if (globalConfig.isThemeDark) {
      return true;
    }
    Color? refColor;
    final appBarBackgroundColor = getAppBarBackgroundColor(context);
    if (appBarBackgroundColor == null ||
        appBarBackgroundColor == Colors.transparent) {
      refColor = getBackgroundColor(context);
      if (refColor == Colors.transparent) {
        refColor = null;
      }
    } else {
      refColor = appBarBackgroundColor;
    }
    if (refColor == null) {
      return null;
    }
    return refColor.isDark;
  }

  /// 是否使用[SliverAppBar], 否则使用[buildAppBar]
  @property
  bool? useSliverAppBar(BuildContext context) => null;

  /// 构建标题栏上的返回按钮,
  /// 重写之后, 需要手动处理页面的[pop]操作
  @property
  Widget? buildAppBarLeading(BuildContext context) => null;

  /// 只在可以返回的情况下, 才会调用
  /// 重写之后, 需要手动处理页面的[pop]操作
  ///
  /// ```
  ///  @override
  ///  Widget? buildAppBarDismissal(BuildContext context) {
  ///    return ydResSvgWidget(ydCoreSvgRes.back, size: 18)?.icon(() {
  ///      context.maybePop();
  ///    });
  ///  }
  /// ```
  ///
  @property
  Widget? buildAppBarDismissal(BuildContext context) => null;

  /// 构建标题栏上的动作按钮
  @property
  List<Widget>? buildAppBarActions(BuildContext context) => null;

  /// 获取标题栏高度
  /// - [getAppBarElevation]
  /// - [getAppBarScrolledUnderElevation]
  /// - [getAppBarShadowColor]
  @property
  double? getAppBarElevation(BuildContext context) =>
      GlobalTheme.of(context).appBarElevation;

  /// 获取标题栏滚动时的阴影高度
  /// - [getAppBarElevation]
  /// - [getAppBarScrolledUnderElevation]
  @property
  double? getAppBarScrolledUnderElevation(BuildContext context) =>
      getAppBarElevation(context);

  /// 获取标题栏阴影颜色
  /// - [getAppBarElevation]
  /// - [getAppBarScrolledUnderElevation]
  /// - [getAppBarShadowColor]
  @property
  Color? getAppBarShadowColor(BuildContext context) =>
      GlobalTheme.of(context).appBarShadowColor;

  /// 获取标题栏前景色
  /// - [getAppBarForegroundColor]
  /// - [getAppBarBackgroundColor]
  @property
  Color? getAppBarForegroundColor(BuildContext context) {
    final foregroundColor = GlobalTheme.of(context).appBarForegroundColor;
    /*final backgroundColor = getAppBarBackgroundColor(context);
    if(backgroundColor == Colors.transparent){
      return foregroundColor.darkColor;
    }*/
    return foregroundColor;
  }

  /// 获取标题栏背景色
  /// 要实现渐变效果请使用[buildAppBarFlexibleSpace]
  /// - [getAppBarForegroundColor]
  /// - [getAppBarBackgroundColor]
  @property
  Color? getAppBarBackgroundColor(BuildContext context) =>
      GlobalTheme.of(context).appBarBackgroundColor;

  /// 构建渐变背景
  /// [FlexibleSpaceBar]
  @property
  Widget? buildAppBarFlexibleSpace(BuildContext context) {
    /*final globalTheme = GlobalTheme.of(context);
    return linearGradientWidget(
        listOf(globalTheme.themeWhiteColor));*/
    /*return listOf(globalTheme.primaryColor, globalTheme.primaryColorDark),*/
    return null;
  }

  /// 构建顶部导航[AppBar]
  /// - [AppBar]
  /// - [PreferredSizeSliverAppBar]
  ///
  /// [AppBarBuilderFn]
  ///
  /// [GlobalConfig.appBarBuilder]
  ///
  @property
  PreferredSizeWidget? buildAppBar(
    BuildContext context, {
    bool? useSliverAppBar,
    Widget? title,
    Color? backgroundColor,
    Color? foregroundColor,
    double? elevation,
    bool? centerTitle,
    bool? automaticallyImplyLeading,
    Widget? leading,
    Widget? dismissal,
    Widget? trailing,
    PreferredSizeWidget? bottom,
    List<Widget>? actions,
  }) {
    //--
    PreferredSizeWidget? buildAppBarInner() {
      final globalConfig = GlobalConfig.of(context);
      //debugger();
      if (actions == null) {
        if (trailing != null) {
          actions = [trailing];
        }
      }
      final overlayStyle = getAppBarSystemUiOverlayStyle(context);
      final darkStatusBar = isDarkAppBar(context);
      assert(() {
        l.i("[${classHash()}]状态栏样式->$overlayStyle $darkStatusBar");
        return true;
      }());

      return globalConfig.appBarBuilder(
        context,
        this,
        useSliverAppBar: useSliverAppBar ?? this.useSliverAppBar(context),
        leading: leading ?? buildAppBarLeading(context),
        dismissal: dismissal ?? buildAppBarDismissal(context),
        automaticallyImplyLeading: automaticallyImplyLeading,
        title: title ?? buildTitle(context),
        centerTitle: centerTitle ?? isCenterTitle(context),
        actions: actions ?? buildAppBarActions(context),
        bottom: bottom ?? buildAppBarBottom(context),
        //阴影高度
        elevation: elevation ?? getAppBarElevation(context),
        scrolledUnderElevation:
            getAppBarScrolledUnderElevation(context) ?? elevation,
        //阴影颜色
        shadowColor: getAppBarShadowColor(context),
        foregroundColor: foregroundColor ?? getAppBarForegroundColor(context),
        backgroundColor: backgroundColor ?? getAppBarBackgroundColor(context),
        flexibleSpace: buildAppBarFlexibleSpace(context),
        //渐变背景
        systemOverlayStyle:
            overlayStyle ??
            (darkStatusBar == null ? null : (darkStatusBar ? .light : .dark)),
      );
    }

    //--
    final signal = pageAppBarUpdateSignal;
    final appBar = buildAppBarInner();
    if (signal == null || appBar == null) {
      return appBar;
    } else {
      return PreferredSize(
        preferredSize: appBar.preferredSize,
        child: rebuild(signal, (context, value) => buildAppBarInner()),
      );
    }
  }

  /// 构建顶部导航[AppBar]
  @property
  PreferredSizeWidget? buildAppBarBottom(BuildContext context) {
    return null;
  }

  //endregion AppBar
}

/// 更新body混入, 配合[AbsScrollPage]使用
/// [AbsScrollPage.buildScaffold]
///
/// 使用[updateBody]方法更新body
///
mixin RebuildBodyMixin {
  /// [buildBody]更新的信号
  final bodyUpdateSignal = UpdateSignalNotifier<Object?>(null);

  /// 重建[buildBody]
  @updateMark
  void updateBody() {
    rebuildBody();
  }

  @updateMark
  void rebuildBody() {
    bodyUpdateSignal.notify();
  }
}

/// 更新body混入, 配合[AbsScrollPage]使用
/// [AbsScrollPage.buildScaffold]
///
/// 使用[updateScrollChildren]方法更新滚动体
///
mixin RebuildScrollChildrenMixin {
  /// [buildBody]更新的信号
  final scrollChildrenUpdateSignal = UpdateSignalNotifier<Object?>(null);

  /// 发送更新信号
  @updateMark
  void updateScrollChildren() {
    rebuildScrollChildren();
  }

  @updateMark
  void rebuildScrollChildren() {
    scrollChildrenUpdateSignal.notify();
  }
}

mixin RebuildPageTitleMixin {
  /// 标题更新的信号
  final titleUpdateSignal = UpdateSignalNotifier<Object?>(null);

  /// 发送更新信号
  @updateMark
  void updateTitle() {
    rebuildTitle();
  }

  @updateMark
  void rebuildTitle() {
    titleUpdateSignal.notify();
  }
}

mixin RebuildPageAppBarMixin {
  /// AppBar 更新的信号
  final appBarUpdateSignal = UpdateSignalNotifier<Object?>(null);

  /// 发送更新信号
  @updateMark
  void updateAppBar() {
    rebuildAppBar();
  }

  @updateMark
  void rebuildAppBar() {
    appBarUpdateSignal.notify();
  }
}
