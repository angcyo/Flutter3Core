part of '../../flutter3_widgets.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2025/12/18
///
/// 多标签管理
/// - [TabEntryInfo] 被管理的标签信息
/// - [TabsManagerWidget] 管理多个标签的小部件
///
/// - [selectTab] 使用索引选择标签
/// - [switchTab] 切换到指定标签
class TabsManagerController {
  /// 从[BuildContext]中获取到[TabsManagerController]
  static TabsManagerController? of(
    BuildContext? context, {
    bool createDependency = false,
  }) {
    if (createDependency) {
      return context
          ?.dependOnInheritedWidgetOfExactType<TabsManagerControllerScope>()
          ?.controller;
    } else {
      return context
          ?.getInheritedWidgetOfExactType<TabsManagerControllerScope>()
          ?.controller;
    }
  }

  /// 标签列表
  final tabEntryListLive = $live<List<TabEntryInfo>>([]);

  /// 当前选中的标签
  final currentTabEntryLive = $live<TabEntryInfo?>(null);

  /// 当前活动的上下文, 用户自定义的数据, 框架无逻辑
  /// - 用于存储选中标签的对应的自定义上下文
  final currentActiveContextLive = $live<Object>(null);

  /// 当前选中标签对应的内容上下文
  Object? get currentTabContext =>
      currentTabEntryLive.value?.tabContextLive.value;

  /// 当前选中标签对应的数据信息
  Object? get currentTabInfo => currentTabEntryLive.value?.tabInfoLive.value;

  /// 标签数量
  int get tabCount => tabEntryListLive.value?.length ?? 0;

  TabsManagerController({
    List<TabEntryInfo>? tabEntryList,
    TabEntryInfo? currentTabEntry,
    this.onCreateCloseTabWidgetBuilder,
    this.onCreateNewTabWidgetBuilder,
    this.onCreateNewTabAction,
  }) {
    if (!isNil(tabEntryList)) {
      tabEntryListLive << (tabEntryList ?? []);
    }
    currentTabEntry ??= tabEntryList?.firstOrNull;
    if (currentTabEntry != null) {
      currentTabEntryLive << currentTabEntry;
    }
  }

  /// 创建标签的WidgetBuilder
  @configProperty
  final Widget? Function(
    TabsManagerController controller,
    BuildContext context,
    Widget child,
  )?
  onCreateNewTabWidgetBuilder;

  /// 创建新的标签
  @configProperty
  final TabEntryInfo? Function(
    TabsManagerController controller,
    BuildContext? context,
    Object? data,
  )?
  onCreateNewTabAction;

  /// 创建关闭标签的WidgetBuilder
  @configProperty
  final Widget? Function(
    TabsManagerController controller,
    TabEntryInfo entry,
    BuildContext context,
    Widget child,
  )?
  onCreateCloseTabWidgetBuilder;

  //MARK: - api

  /// 关闭当前选中的标签
  @api
  bool closeCurrentTab() {
    return removeTab(currentTabEntryLive.value);
  }

  /// 尝试关闭当前选中的标签
  /// @return true 表示有标签被关闭
  @api
  Future<bool> maybeCloseCurrentTab({AxisDirection direction = .right}) async {
    return maybeRemoveTab(currentTabEntryLive.value, direction: direction);
  }

  /// 尝试关闭所有标签
  /// @return true 表示有标签被关闭
  @api
  Future<bool> maybeCloseAllTabs() async {
    final currentTabEntry = currentTabEntryLive.value;
    if (currentTabEntry == null) {
      return true;
    }
    final result = await maybeRemoveTab(currentTabEntry, direction: null);
    final list = tabEntryListLive.value!.clone(true);
    if (result) {
      list.remove(currentTabEntry);
      final removeList = <TabEntryInfo>[];
      for (final tabEntry in list) {
        switchTab(tabEntry, force: true);
        final removed = await maybeRemoveTab(tabEntry, direction: null);
        if (!removed) {
          return false;
        }
        if (!tabEntry.isFixed) {
          removeList.add(tabEntry);
        }
      }
      //--
      final newList = tabEntryListLive.value!.clone(true);
      newList.removeAll(removeList);
      tabEntryListLive << newList;
      switchTab(newList.lastOrNull);
    }
    return result;
  }

  /// 按照索引选择标签
  /// - [index] 标签索引, 从0开始, 0有可能是首页
  @api
  bool selectTab(int index) {
    return switchTab(tabEntryListLive.value?.get(index));
  }

  /// 切换到指定的标签
  /// - [tabEntry] 标签
  /// - [tabInfo] 通过标签数据获取[tabEntry]
  /// - [force] 是否强制选中
  @api
  bool switchTab(
    TabEntryInfo? tabEntry, {
    bool force = false,
    Object? tabInfo,
  }) {
    final newTabEntry = tabEntry ?? findTabEntryByTabInfo(tabInfo);
    if (newTabEntry == null) {
      return false;
    }
    final oldTabEntry = currentTabEntryLive.value;
    if (!force && newTabEntry == oldTabEntry) {
      assert(() {
        l.w("[${classHash()}]当前已是标签: $oldTabEntry");
        return true;
      }());
      return false;
    }
    currentTabEntryLive << newTabEntry;
    tabEntryListLive.notify();
    //--请求内容焦点
    newTabEntry.requestContentFocus();
    //--callback
    oldTabEntry?.onSelectedTabAction?.call(oldTabEntry, false);
    newTabEntry.onSelectedTabAction?.call(newTabEntry, true);
    return true;
  }

  /// 切换下一个标签
  @api
  bool switchNextTab() {
    final list = tabEntryListLive.value;
    if (list == null || list.isEmpty) {
      return false;
    }
    final current = currentTabEntryLive.value;
    if (current == null) {
      return false;
    }
    final index = list.indexOf(current);
    int nextIndex = index + 1;
    if (nextIndex >= list.length) {
      nextIndex = 0;
    }
    return switchTab(list[nextIndex]);
  }

  /// 切换上一个标签
  @api
  bool switchPrevTab() {
    final list = tabEntryListLive.value;
    if (list == null || list.isEmpty) {
      return false;
    }
    final current = currentTabEntryLive.value;
    if (current == null) {
      return false;
    }
    final index = list.indexOf(current);
    int prevIndex = index - 1;
    if (prevIndex < 0) {
      prevIndex = list.length - 1;
    }
    return switchTab(list[prevIndex]);
  }

  /// 添加新的标签
  @api
  bool addTab(TabEntryInfo? tabEntry, {bool selected = true}) {
    if (tabEntry == null) {
      return false;
    }
    tabEntryListLive << [...tabEntryListLive.value!, tabEntry];
    if (selected) {
      switchTab(tabEntry);
    }
    return true;
  }

  /// 添加新标签
  @api
  TabEntryInfo? addNewTab(
    BuildContext? context, {
    dynamic data,
    bool selected = true,
  }) {
    final tabEntry = onCreateNewTabAction?.call(this, context, data);
    if (tabEntry != null) {
      addTab(tabEntry, selected: selected);
    } else {
      assert(() {
        l.w("[${classHash()}]创建标签失败: $data");
        //debugger();
        return true;
      }());
    }
    return tabEntry;
  }

  /// 移除指定的标签, 不检查
  /// - [direction] 移除之后, 默认选中右边的标签
  ///   - null: 不选择新标签
  ///
  /// - [removeTab]
  /// - [maybeRemoveTab]
  @api
  bool removeTab(TabEntryInfo? tabEntry, {AxisDirection? direction = .right}) {
    if (tabEntry == null) {
      return false;
    }
    TabEntryInfo? beforeTabEntry;
    TabEntryInfo? afterTabEntry;

    final tabEntryList = tabEntryListLive.value!;
    List<TabEntryInfo> newTabEntryList = [];
    for (final (index, entry) in tabEntryList.indexed) {
      if (entry == tabEntry) {
        beforeTabEntry = tabEntryList.getOrNull(index - 1);
        afterTabEntry = tabEntryList.getOrNull(index + 1);
      } else {
        newTabEntryList.add(entry);
      }
    }
    tabEntryListLive << newTabEntryList;
    if (direction == .right) {
      switchTab(afterTabEntry ?? newTabEntryList.lastOrNull, force: true);
    } else if (direction == .left) {
      switchTab(beforeTabEntry ?? newTabEntryList.firstOrNull, force: true);
    }
    return true;
  }

  /// 检查是否可以移除指定的标签
  @api
  Future<bool> maybeRemoveTab(
    TabEntryInfo? tabEntry, {
    AxisDirection? direction = .right,
  }) async {
    if (tabEntry != null) {
      final result = await tabEntry.onCloseTabAction?.call(tabEntry);
      if (result == null || result == true) {
        // 可以关闭
        if (tabEntry.isFixed) {
          //固定的标签, 不需要关闭
          return true;
        }
      } else {
        return false;
      }
    }
    return removeTab(tabEntry, direction: direction);
  }

  /// 更新指定标签
  @api
  void updateTabEntry({dynamic tabInfo}) {
    final tabEntry = findTabEntryByTabInfo(tabInfo);
    if (tabEntry != null) {
      tabEntry.tabInfoLive << tabInfo;
    }
  }

  /// 通过[tabInfo]查找指定的标签
  @api
  TabEntryInfo? findTabEntryByTabInfo(dynamic tabInfo) {
    if (tabInfo == null) {
      return null;
    }
    return tabEntryListLive.value?.firstWhereOrNull(
      (element) => element.tabInfoLive.value == tabInfo,
    );
  }

  /// 查找符合条件的标签列表
  @api
  List<TabEntryInfo>? findTabEntryList(
    bool Function(TabEntryInfo element) predicate,
  ) {
    return tabEntryListLive.value?.whereToList((element) => predicate(element));
  }

  /// 更新所有标签信息
  @api
  void updateTabEntryList({List<TabEntryInfo>? tabEntryList}) {
    tabEntryListLive << (tabEntryList ?? tabEntryListLive.value);
  }

  //MARK: - build

  /// 构建标签列表
  @api
  WidgetList buildTabList(
    BuildContext context, {
    TransformDataWidgetBuilder<TabEntryInfo>? transformWidgetBuilder,
  }) {
    return [
      for (final (index, entry) in tabEntryListLive.value!.indexed)
        transformWidgetBuilder?.call(
              context,
              entry.buildTabWidget(
                context,
                index,
                entry == currentTabEntryLive.value,
              ),
              index,
              entry,
              entry == currentTabEntryLive.value,
            ) ??
            entry.buildTabWidget(
              context,
              index,
              entry == currentTabEntryLive.value,
            ),
    ];
  }

  /// 构建内容列表
  @api
  WidgetList buildContentList(
    BuildContext context, {
    TransformDataWidgetBuilder<TabEntryInfo>? transformWidgetBuilder,
  }) {
    return [
      for (final (index, entry) in tabEntryListLive.value!.indexed)
        buildContentContainer(
          context,
          (transformWidgetBuilder?.call(
                context,
                entry.buildContentWidget(
                  context,
                  index,
                  entry == currentTabEntryLive.value,
                ),
                index,
                entry,
                entry == currentTabEntryLive.value,
              ) ??
              entry.buildContentWidget(
                context,
                index,
                entry == currentTabEntryLive.value,
              )),
          entry,
        ),
    ];
  }

  /// 构建内容的容器
  /// - 通过可见性, 控制内容是否显示
  @api
  Widget buildContentContainer(
    BuildContext context,
    Widget content,
    TabEntryInfo entry,
  ) {
    final contentKey = entry.contentKey ??= GlobalKey(
      debugLabel: "content_${entry.tabInfoLive.hashCode}",
    );
    final contentFocusNode = entry.contentFocusNode ??= FocusScopeNode(
      debugLabel: "content_${entry.tabInfoLive.hashCode}",
    );
    return FocusScope(
      key: contentKey,
      node: contentFocusNode,
      autofocus: false,
      onFocusChange: (focus) {
        assert(() {
          l.d("标签内容焦点变化:$focus ${entry.tabInfoLive.value}");
          return true;
        }());
      },
      child: content.visible(
        key: ValueKey(entry.tabInfoLive.hashCode),
        visible: entry == currentTabEntryLive.value,
        maintainState: true /*保持页面状态*/,
      ),
    );
  }
}

typedef TabEntryWidgetBuilder<T> =
    Widget Function(
      TabEntryInfo tabEntry,
      BuildContext context,
      Widget? child,
      int index,
      T data,
      bool? isSelected,
    );

/// 标签信息
class TabEntryInfo with Equatable {
  //MARK: - config

  /// Tab 的上下文信息
  @configProperty
  final tabContextLive = $live<Object>(null);

  Object? get tabContext => tabContextLive.value;

  /// 标签的信息
  @configProperty
  final tabInfoLive = $live<Object>(null);

  Object? get tabInfo => tabInfoLive.value;

  /// 是否固定的标签, 固定的标签不能被移除
  @configProperty
  final fixedLive = $live<bool>(false);

  /// 标签小部件
  final Widget? tabWidget;

  /// 完全自定义的tab构建方法, 数据是[tabInfoLive.value]
  @configProperty
  final TabEntryWidgetBuilder? tabBuilder;

  //--

  /// 直接指定内容小部件
  final Widget? contentWidget;

  /// 完全自定义的内容构建方法, 数据是[tabInfoLive.value]
  @configProperty
  final TransformDataWidgetBuilder? contentBuilder;

  /// 在使用[contentBuilder]构建内容时, 是否要保持状态, 否则每次切换tab都会重新创建
  final bool? keepAlive;

  //--

  /// 是否可以关闭当前的标签回调
  /// - [TabsManagerController.maybeRemoveTab] 驱动
  /// @return true: 可以关闭
  @configProperty
  final FutureOr<bool> Function(TabEntryInfo tabEntry)? onCloseTabAction;

  /// Tab选中, 取消选中回调
  @configProperty
  final FutureOr Function(TabEntryInfo tabEntry, bool selected)?
  onSelectedTabAction;

  /// 是否固定的标签, 固定的标签不支持关闭
  /// - 不会出现关闭按钮
  /// - [buildCloseTabButton]
  bool get isFixed => fixedLive.value == true;

  TabEntryInfo({
    Object? tabContext,
    Object? tabInfo,
    this.tabWidget,
    this.tabBuilder,
    this.contentWidget,
    this.contentBuilder,
    this.keepAlive,
    this.onCloseTabAction,
    this.onSelectedTabAction,
    bool fixed = false /*固定的标签不能被移除*/,
  }) {
    tabContextLive << tabContext;
    tabInfoLive << tabInfo;
    fixedLive << fixed;
  }

  //MARK: - property

  /// 内容的key
  @property
  GlobalKey? contentKey;

  /// 内容的焦点
  @property
  FocusScopeNode? contentFocusNode;

  //MARK: - api

  /// 切换标签时, 标签的内容需要请求到焦点
  @api
  void requestContentFocus() {
    final content = contentKey?.currentContext;
    if (content != null) {
      final focusScope = FocusScope.of(content);
      //debugger();
      focusScope.requestFocus(contentFocusNode);
    }
    //contentFocusNode?.requestScopeFocus();
  }

  //MARK: - build

  /// [TabEntryInfo]构建tab
  @api
  @overridePoint
  Widget buildTabWidget(BuildContext context, int index, bool isSelected) {
    return tabInfoLive.buildFn(() {
      final child =
          tabWidget ??
          widgetOf(context, tabInfoLive.value, tryTextWidget: true);
      if (tabBuilder != null) {
        return tabBuilder!.call(
          this,
          context,
          child,
          index,
          tabInfoLive.value,
          isSelected,
        );
      }
      return child;
    });
  }

  /// [TabEntryInfo]构建内容
  @api
  @overridePoint
  Widget buildContentWidget(BuildContext context, int index, bool isSelected) {
    if (contentWidget != null) {
      return contentWidget!;
    }
    if (isSelected || keepAlive == true) {
      return contentBuilder?.call(
            context,
            empty,
            index,
            tabInfoLive.value,
            isSelected,
          ) ??
          empty;
    } else {
      //未选中tab时, 返回 空, 提高性能
      return empty;
    }
  }

  //MARK: - other

  @override
  String toString() {
    return 'TabEntryInfo{tabInfo: ${tabInfoLive.value}, fixed: ${fixedLive.value}}';
  }

  @override
  List<Object?> get props => [tabInfoLive];
}

/// 用于提供[TabsManagerController]的小部件
/// - 使用[TabsManagerControllerScope]
class TabsManagerControllerScope extends InheritedWidget {
  final TabsManagerController controller;

  const TabsManagerControllerScope({
    super.key,
    required super.child,
    required this.controller,
  });

  @override
  bool updateShouldNotify(TabsManagerControllerScope oldWidget) =>
      controller != oldWidget.controller;
}

/// 标签项的默认宽度
const kTabsItemWidth = 50.0;

/// 标签项的默认高度
const kTabsItemHeight = 50.0;

/// 标签项图标大小
const kTabsItemIconSize = 20.0;

/// 使用[TabsManagerController]管理标签页面的小部件
class TabsManagerWidget extends StatefulWidget {
  /// 管理器
  final TabsManagerController controller;

  /// 轴向
  /// - 标签与内容的布局排列方式
  final Axis axis;

  /// [Axis.horizontal]时的宽度
  final double tabWidth;

  /// [Axis.vertical]时的高度
  final double tabHeight;

  /// 标签的最小宽度
  final double? tabMinWidth;

  /// 标签的最小高度
  final double? tabMinHeight;

  /// 标签的背景装饰
  final Decoration? tabDecoration;

  /// 选中的标签的背景装饰
  @defInjectMark
  final Decoration? tabSelectedDecoration;

  /// 选中的颜色, [tabSelectedDecoration]的细分
  /// - 同时也决定鼠标悬停的颜色
  @defInjectMark
  final Color? tabSelectedColor;

  /// 内容的背景装饰
  final Decoration? contentDecoration;

  //MARK: - focus

  /// 有焦点时的按键事件
  final FocusOnKeyEventCallback? onKeyEvent;

  /// 焦点事件
  final ValueChanged<bool>? onFocusChange;

  //MARK: - actions

  /// 标签操作按钮列表
  final List<Widget?>? tabActions;

  const TabsManagerWidget({
    super.key,
    required this.controller,
    this.axis = .vertical,
    this.tabWidth = 200,
    this.tabHeight = kTabsItemHeight,
    this.tabMinWidth = kTabsItemWidth,
    this.tabMinHeight = kTabsItemHeight,
    this.tabDecoration,
    this.tabSelectedDecoration,
    this.tabSelectedColor,
    this.contentDecoration,
    //--
    this.onKeyEvent,
    this.onFocusChange,
    //--
    this.tabActions,
  });

  @override
  State<TabsManagerWidget> createState() => _TabsManagerWidgetState();
}

class _TabsManagerWidgetState extends State<TabsManagerWidget>
    with HookMixin, HookStateMixin, GlobalAppStateMixin {
  /// 是否有创建标签的按钮
  bool get haveAddNewTab => widget.controller.onCreateNewTabAction != null;

  /// 圆角
  double get radius => widget.axis == .vertical ? 0.0 : 4.0;

  /// 标签项大小
  double? get tabItemWidth =>
      widget.axis == .horizontal ? widget.tabWidth : null;

  double? get tabItemHeight =>
      widget.axis == .vertical ? widget.tabHeight : null;

  ///
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final globalTheme = GlobalTheme.of(context);
    //MARK: - child
    final Widget child;
    if (widget.axis == .vertical) {
      child = [
        //top布局 标签列表
        widget.controller.tabEntryListLive
            .buildFn(() {
              final scrollWidget =
                  buildTabList(
                    context,
                    globalTheme,
                  ).scrollHorizontal(mainAxisSize: .max) ??
                  empty;
              if (widget.tabActions == null) {
                return scrollWidget.matchParentWidth();
              }
              return [
                scrollWidget.expanded(),
                ...?widget.tabActions,
              ].row()!.matchParentWidth();
            })
            .constrainedMin(
              height: widget.tabHeight,
              minWidth: widget.tabMinWidth,
            )
            .decoration(widget.tabDecoration),
        //bottom布局 内容列表
        widget.controller.tabEntryListLive
            .buildFn(() {
              return buildContentList(
                context,
                globalTheme,
              ).stack(fit: .expand)!;
            })
            .matchParentWidth()
            .decoration(widget.contentDecoration)
            .expanded(),
      ].column(mainAxisSize: .max)!;
    } else {
      child = [
        //left布局 标签列表
        widget.controller.tabEntryListLive
            .buildFn(() {
              final scrollWidget =
                  buildTabList(
                    context,
                    globalTheme,
                  ).scrollVertical(mainAxisSize: .max) ??
                  empty;
              if (widget.tabActions == null) {
                return scrollWidget.matchParentWidth();
              }
              return [
                scrollWidget.expanded(),
                ...?widget.tabActions,
              ].column()!.matchParentWidth();
            })
            .constrainedMin(
              width: widget.tabWidth,
              minHeight: widget.tabMinHeight,
            )
            .decoration(widget.tabDecoration)
            .bounds(),
        //right布局 内容列表
        widget.controller.tabEntryListLive
            .buildFn(() {
              return buildContentList(
                context,
                globalTheme,
              ).stack(fit: .expand)!;
            })
            .matchParentHeight()
            .decoration(widget.contentDecoration)
            .bounds()
            .expanded(),
      ].row(mainAxisSize: .max)!;
    }
    return FocusScope(
      autofocus: true,
      canRequestFocus: true,
      skipTraversal: true,
      onFocusChange:
          widget.onFocusChange ??
          (focus) {
            //debugger();
            assert(() {
              l.d("[${classHash()}]焦点状态变化:$focus");
              return true;
            }());
          },
      onKeyEvent:
          widget.onKeyEvent ??
          (node, event) {
            assert(() {
              l.d("[${classHash()}]按键事件:$event");
              return true;
            }());
            return .ignored;
          },
      child: TabsManagerControllerScope(
        controller: widget.controller,
        child: child,
      ),
    );
  }

  //MARK: - build

  /// 获取悬浮颜色
  Color _getHoverColor(
    BuildContext context,
    GlobalTheme globalTheme, {
    int alpha = 30,
  }) {
    return (widget.tabSelectedColor ?? globalTheme.itemWhiteSubBgColor)
        .withAlpha(alpha);
  }

  /// 创建标签列表
  /// - [build]
  ///   - [buildTabList] 创建标签列表
  ///   - [buildContentList] 创建内容列表
  @callPoint
  WidgetList buildTabList(BuildContext context, GlobalTheme globalTheme) {
    final tabList = widget.controller.buildTabList(
      context,
      transformWidgetBuilder: (context, child, index, entry, isSelected) {
        return child
            /*.box(width: tabItemWidth, height: tabItemHeight)*/
            .center()
            .constrainedMin(
              width: tabItemWidth,
              height: tabItemHeight,
              minWidth: widget.tabMinWidth,
            )
            .rowOf(
              isSelected == true && !entry.isFixed
                  ? (buildCloseTabButton(context, globalTheme, entry) ?? empty)
                  : empty,
            )
            .decoration(
              isSelected == true
                  ? widget.tabSelectedDecoration ??
                        fillDecoration(
                          radius: radius,
                          color: _getHoverColor(
                            context,
                            globalTheme,
                            alpha: 255,
                          ),
                        )
                  : null,
            )
            .inkWell(
              () {
                widget.controller.switchTab(entry);
              },
              borderRadiusNum: radius,
              hoverColor: _getHoverColor(context, globalTheme),
              useDisableCursorStyle: false,
            )
            .material(key: ValueKey(entry.tabInfoLive.hashCode));
      },
    );
    if (haveAddNewTab) {
      final addNewTabButton = buildAddNewTabButton(context, globalTheme);
      if (addNewTabButton != null) {
        tabList.add(addNewTabButton);
      }
    }
    return tabList.filterAndFillGap(
      gapWidget: widget.axis == .vertical
          ? vLine(context, color: _getHoverColor(context, globalTheme))
          : hLine(context, color: _getHoverColor(context, globalTheme)),
    );
  }

  /// 创建内容列表
  /// - [buildTabList] 创建标签列表
  /// - [buildContentList] 创建内容列表
  @callPoint
  WidgetList buildContentList(BuildContext context, GlobalTheme globalTheme) {
    final contentList = widget.controller.buildContentList(context);
    return contentList;
  }

  /// 创建添加标签按钮
  ///
  /// - [buildAddNewTabButton]
  /// - [buildCloseTabButton]
  Widget? buildAddNewTabButton(BuildContext context, GlobalTheme globalTheme) {
    final icon = Icon(Icons.add, color: Colors.white, size: kTabsItemIconSize)
        /*.box(width: tabItemWidth, height: tabItemHeight)*/
        .center()
        .constrainedMin(
          width: tabItemWidth,
          height: tabItemHeight,
          minWidth: widget.tabMinWidth,
        )
        /*.insets(h: kX)*/
        .inkWell(
          () {
            widget.controller.addNewTab(context, data: this);
          },
          borderRadiusNum: radius,
          hoverColor: _getHoverColor(context, globalTheme),
        )
        .material();
    final onCreateNewTabWidgetBuilder =
        widget.controller.onCreateNewTabWidgetBuilder;
    if (onCreateNewTabWidgetBuilder != null) {
      return onCreateNewTabWidgetBuilder(widget.controller, context, icon);
    }
    return icon;
  }

  /// 创建关闭标签按钮
  /// - 关闭标签的按钮
  ///
  /// - [_TabsManagerWidgetState.buildTabList]
  ///
  /// - [buildAddNewTabButton]
  /// - [buildCloseTabButton]
  Widget? buildCloseTabButton(
    BuildContext context,
    GlobalTheme globalTheme,
    TabEntryInfo entry,
  ) {
    final icon = Icon(Icons.close, color: Colors.white, size: 14)
        .insets(all: 6)
        .inkWellCircle(
          () {
            widget.controller.maybeRemoveTab(entry);
          },
          borderRadiusNum: radius,
          hoverColor: _getHoverColor(context, globalTheme),
        )
        .material();
    final onCreateCloseTabWidgetBuilder =
        widget.controller.onCreateCloseTabWidgetBuilder;
    if (onCreateCloseTabWidgetBuilder != null) {
      return onCreateCloseTabWidgetBuilder(
        widget.controller,
        entry,
        context,
        icon,
      );
    }
    return icon;
  }
}
