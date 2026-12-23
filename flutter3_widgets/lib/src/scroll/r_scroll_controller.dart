part of '../../flutter3_widgets.dart';

/// 滚动控制, 刷新/加载更多控制, 情感图状态切换控制
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @since 2023/12/08
///

/// [Completer]
///
/// ## 分页信息
/// - [RScrollController.requestPage]
///
/// - [wrapRefreshWidget]        :实现自定义的刷新小部件
/// - [buildAdapterStateWidget]  :实现自定义的情感图
/// - [buildLoadMoreStateWidget] :实现自定义的加载更多
///
/// - [notifyRebuildScrollViewWidget] 触发更新界面
///
class RScrollController extends ScrollController {
  /// [RScrollView.scrollType]
  RScrollType? scrollType;

  /// 加载数据的触发类型
  RLoadDataType? loadDataType;

  /// 用来控制刷新的key
  /// - [wrapRefreshWidget] 中使用
  /// [RefreshIndicatorState]
  final GlobalKey<RefreshIndicatorState> scrollRefreshKey = GlobalKey();

  /// 用来控制加载更多的key
  /// - [buildLoadMoreStateWidget] 中使用
  final GlobalKey<WidgetStateBuildWidgetState> loadMoreKey = GlobalKey();

  /// 滚动视图更新信号, 调用更新信号, 更新滚动小部件重构更新
  /// - 触发更新整体的界面
  /// - 一般是重建[RScrollView]
  /// - 在[RScrollPage.pageRScrollView]中赋值. 驱动
  @configProperty
  UpdateValueNotifier? scrollViewUpdateSignal;

  /// 当前的刷新状态, 可以监听这个值的变化触发刷新
  /// [WidgetBuildState]
  final ValueNotifier<WidgetBuildState> refreshStateValue = ValueNotifier(
    .none,
  );

  /// 情感图的状态
  /// [WidgetBuildState]
  ///
  /// [buildAdapterStateWidget]
  final ValueNotifier<WidgetBuildState> adapterStateValue = ValueNotifier(
    .preLoading,
  );

  /// 加载更多的状态
  /// [WidgetBuildState]
  ///
  /// [buildLoadMoreStateWidget]
  final ValueNotifier<WidgetBuildState> loadMoreStateValue = ValueNotifier(
    .none,
  );

  /// 情感图状态切换拦截
  ///
  /// [buildAdapterStateWidget]
  WidgetBuildStateIntercept widgetStateIntercept = WidgetBuildStateIntercept();

  /// 请求的分页信息
  @configProperty
  RequestPage requestPage = RequestPage();

  bool? _enableAutoLoadMore;

  /// 是否自动触发支持加载更多
  @configProperty
  bool get enableAutoLoadMore => _enableAutoLoadMore ?? _isEnableLoadMore;

  set enableAutoLoadMore(bool? value) {
    _enableAutoLoadMore = value;
  }

  //MARK: callback

  /// 也可以设置[onRefreshCallback]来监听刷新
  /// 刷新回调
  @configProperty
  VoidCallback? onRefreshCallback;

  /// 加载更多回调
  @configProperty
  VoidCallback? onLoadMoreCallback;

  /// 加载数据的回调[onRefreshCallback].[onLoadMoreCallback]的结合体
  /// 通过[requestPage]判断是否是刷新
  /// [_onRefreshStart]
  /// [_onLoadMoreStart]
  @configProperty
  VoidCallback? onLoadDataCallback;

  /// 是否支持加载更多的触发
  /// [checkScrollPosition]->[isSupportScrollLoadData]
  @configProperty
  bool Function()? isSupportScrollLoadDataCallback;

  //MARK: - tag

  /// 用来控制刷新完成
  /// [_onRefresh]
  /// [finishRefresh]
  @tempFlag
  Completer<void> _refreshCompleter = Completer();

  /// 标签
  /// - [ScrollController.debugLabel]
  String? tag;

  /// 状态对应的任意数据
  @tempFlag
  Object? _widgetStateData;

  /// 是否启用加载更多, 自动在
  /// [buildLoadMoreStateWidget]中激活
  @tempFlag
  var _isEnableLoadMore = false;

  //--

  /// 满状态控制器
  RScrollController({this.tag, super.debugLabel});

  /// 简单状态控制器
  RScrollController.single() {
    adapterStateValue.value = .none;
  }

  /// 当前滚动了多少距离
  @api
  double? get currentScrollPixels {
    final ScrollPosition? position;
    try {
      position = this.position;
    } catch (e) {
      assert(() {
        l.e(e);
        return true;
      }());
      return null;
    }
    return position.pixels;
  }

  /// 检查滚动位置
  /// 监听滚动到底部,驱动触发加载更多
  @api
  void checkScrollPosition() {
    //debugger();
    final ScrollPosition? position;
    try {
      position = this.position;
    } catch (e) {
      assert(() {
        l.e(e);
        return true;
      }());
      return;
    }
    if (!position.isScrollingNotifier.value /*没有在滚动*/ &&
        position.hasContentDimensions /*具有内容的尺寸信息*/ &&
        position.pixels >= position.maxScrollExtent /*到底了*/ ) {
      //滚动到底部了
      if (!adapterStateValue.value.isNoneState) {
        //debugger();
        assert(() {
          l.d("[${tag ?? debugLabel}]情感图状态不是[none], 忽略滚动状态监听.");
          return true;
        }());
      } else if (_isEnableLoadMore) {
        //debugger();
        if (refreshStateValue.value == .loading) {
          assert(() {
            l.d("[${tag ?? debugLabel}]正在刷新中,忽略加载更多处理!");
            return true;
          }());
        } else if (loadMoreStateValue.value == .loading) {
          //正在加载中...
          //l.d("正在加载中...忽略加载更多处理.");
        } else if (loadMoreStateValue.value.isEmpty) {
          //没有更多数据了
          assert(() {
            l.d("[${tag ?? debugLabel}]没有更多数据了,忽略加载更多处理!");
            return true;
          }());
        } else if (isSupportScrollLoadData()) {
          assert(() {
            l.d(
              "[${tag ?? debugLabel}][${loadMoreStateValue.value}]滚动到底啦,触发加载更多...",
            );
            return true;
          }());
          loadDataType = .loadMore;
          updateLoadMoreState(enableAutoLoadMore ? .loading : .manual, null);
        } else {
          assert(() {
            l.d(
              "[${tag ?? debugLabel}][${loadMoreStateValue.value}]忽略滚动到底加载更多!",
            );
            return true;
          }());
        }
      }
    }
  }

  @override
  void attach(ScrollPosition position) {
    //debugger();
    addListener(checkScrollPosition);
    position.isScrollingNotifier.addListener(checkScrollPosition);
    super.attach(position);
  }

  @override
  void detach(ScrollPosition position) {
    //debugger();
    removeListener(checkScrollPosition);
    position.isScrollingNotifier.removeListener(checkScrollPosition);
    super.detach(position);
  }

  /// 释放资源
  @override
  void dispose() {
    super.dispose();
  }

  /// 是否支持加载更多
  @overridePoint
  bool isSupportScrollLoadData() {
    try {
      return isSupportScrollLoadDataCallback?.call() ?? true;
    } catch (e, s) {
      assert(() {
        printError(e, s);
        return true;
      }());
    }
    return true;
  }

  //---

  /// 开始触发刷新, 并显示刷新头
  /// [useWidgetState] 是否使用[widgetStateValue]来触发刷新, 否则使用刷新头
  /// [state] 用来触发界面刷新
  /// - [atTop] 刷新提示器在顶部 / 底部
  /// - [refreshPage] 是否刷新页码
  @callPoint
  @updateMark
  void startRefresh({@defInjectMark bool? useWidgetState, bool atTop = true}) {
    useWidgetState ??= !adapterStateValue.value.isNoneState;
    if (useWidgetState) {
      //非内容状态下, 统一使用情感图状态刷新界面
      updateAdapterState(.loading, null);
    } else {
      final refreshState = scrollRefreshKey.currentState;
      if (refreshState == null) {
        assert(() {
          l.w(
            "[${tag ?? debugLabel}]无法触发刷新[startRefresh], 请检查是否调用了[wrapRefreshWidget]!",
          );
          return true;
        }());
      } else {
        refreshState.show(atTop: atTop);
      }
    }
  }

  /// 结束刷新, 在不指定[widgetState]状态的情况下.并自动根据[loadData].[stateData]切换至对应的状态
  /// [updateState] 用来触发界面刷新
  /// [allData] 当前所有的数据, 用来识别是否为空数据
  /// [loadData] 当前加载的数据, 用来识别是否无更多数据
  /// [stateData] 当前状态的附加信息, 用来识别是否有错误
  /// [Exception]
  @callPoint
  @updateMark
  void finishRefresh([
    Iterable? loadData,
    dynamic stateData,
    WidgetBuildState? widgetState,
  ]) {
    //debugger();
    //stopScroll();
    //获取目标的情感图状态
    final toState =
        widgetState ??
        widgetStateIntercept.interceptorWidgetBuildState(
          requestPage,
          loadData,
          stateData,
        );

    if (refreshStateValue.value == .loading) {
      refreshStateValue.value = toState;
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
    }
    if (requestPage.isFirstPage) {
      //jumpTo(0); //回到顶部
      updateAdapterState(toState, stateData);
    } else if (toState.isNoneState == loadMoreStateValue.value.isNoneState) {
      //指定页码加载的情况
      /*if (adapterStateValue.value != .none) {
        adapterStateValue.value = .none;
      }*/
      updateAdapterState(toState, stateData);
    } else {
      updateLoadMoreState(
        toState,
        stateData,
        isDataEmpty: isNullOrEmpty(loadData),
      );
    }
    // 清空加载数据类型
    loadDataType = null;
  }

  /// 更新情感图状态
  /// [buildAdapterStateWidget]
  /// - [refreshPage] 是否刷新页码
  /// @return true 表示状态更新成功
  @updateMark
  bool updateAdapterState(WidgetBuildState widgetState, Object? stateData) {
    //debugger();
    if (adapterStateValue.value != widgetState) {
      _widgetStateData = stateData;
      adapterStateValue.value = widgetState;
      // 提前调用, 防止[_onRefreshStart]内有异步方法阻塞导致没有更新界面
      notifyRebuildScrollViewWidget();
      if (widgetState == .loading) {
        loadDataType ??= .adapterState;
        _onRefreshStart();
      } else if (widgetState.isNoneState || widgetState == .empty) {
        requestPage.pageLoadEnd();
        //debugger();
      }
      return true;
    } else {
      notifyRebuildScrollViewWidget();
      return false;
    }
  }

  /// 更新加载更多状态
  /// [buildLoadMoreStateWidget]
  @updateMark
  bool updateLoadMoreState(
    WidgetBuildState widgetState,
    Object? stateData, {
    bool? isDataEmpty,
  }) {
    //debugger();
    //debugger(when: widgetState == .empty);
    final oldLoadMoreState = loadMoreStateValue.value;
    if (oldLoadMoreState != widgetState) {
      _widgetStateData = stateData;
      loadMoreStateValue.value = widgetState;
      //scrollViewUpdateSignal?.update();
      notifyRebuildLoadMoreWidget();
      if (widgetState == .loading) {
        loadDataType = .loadMore;
        _onLoadMoreStart();
      } else if (widgetState == .none) {
        requestPage.pageLoadEnd();
        notifyRebuildScrollViewWidget();
      } else if (widgetState == .empty || widgetState == .noMore) {
        //无加载更多了
        //debugger();
        requestPage.pageLoadEnd(isEmpty: isDataEmpty == true);
        if (oldLoadMoreState.isLoading) {
          notifyRebuildScrollViewWidget();
        }
      } else {
        assert(() {
          l.d("[${tag ?? debugLabel}]未处理的状态[$widgetState]");
          return true;
        }());
        debugger(when: widgetState != .manual && widgetState != .error);
      }
      return true;
    } else {
      assert(() {
        l.d(
          "[${tag ?? debugLabel ?? "updateLoadMoreState"}][$oldLoadMoreState]已是目标状态[$widgetState]!",
        );
        return true;
      }());
    }
    return false;
  }

  /// 刷新界面
  /// 通知滚动布局重新构建
  /// - [notifyRebuildScrollViewWidget]
  /// - [notifyRebuildLoadMoreWidget]
  @api
  void notifyRebuildScrollViewWidget() {
    final signal = scrollViewUpdateSignal;
    if (signal == null) {
      assert(() {
        final state = adapterStateValue.value;
        l.d("[${classHash()}]无法从[$state]状态重建布局!");
        debugger(when: state != .preLoading);
        return true;
      }());
    } else {
      signal.update();
    }
  }

  /// 通知加载更多布局重新构建
  /// - [notifyRebuildScrollViewWidget]
  /// - [notifyRebuildLoadMoreWidget]
  @api
  void notifyRebuildLoadMoreWidget() {
    final state = loadMoreKey.currentState;
    if (state == null) {
      assert(() {
        l.d("[${classHash()}]无法重建布局, 请检查是否使用了[loadMoreKey]!");
        debugger(when: scrollType == .customScrollView);
        return true;
      }());
    } else {
      state.updateWidgetState(loadMoreStateValue.value, _widgetStateData);
      //state.updateState();
    }
  }

  /// 使用刷新布局包裹[child]
  /// [RefreshIndicator]
  /// [RScrollView.build]驱动
  @configProperty
  late WidgetWrapBuilder wrapRefreshWidget = (context, child) {
    //debugger();
    if (adapterStateValue.value.isLoading) {
      //如果情感图状态是加载中, 则不需要下拉刷新
      return child;
    }
    return RefreshIndicator(
      key: scrollRefreshKey,
      color: GlobalTheme.of(context).accentColor,
      onRefresh: _onRefresh,
      child: child,
    );
  };

  /// 为指定的[WidgetBuildState]状态, 注册指定的[Widget]
  /// [buildAdapterStateWidget]驱动
  final Map<WidgetBuildState, WidgetStateBuilder?> widgetStateBuilderMap = {};

  /// 情感图[Widget], 可以自定义
  /// 根据不同的状态, 构建不同的Widget
  /// [RScrollView.build]驱动
  @configProperty
  late WidgetStateBuilder buildAdapterStateWidget =
      (context, widgetState, stateData) {
        return widgetStateBuilderMap[widgetState]?.call(
              context,
              widgetState,
              stateData,
            ) ??
            AdapterStateWidget(
              widgetState: widgetState,
              stateData: stateData,
              requestChangeStateFn: (_, oldWidgetState, newWidgetState) {
                adapterStateValue.value = newWidgetState;
                if (newWidgetState == .loading) {
                  loadDataType = .adapterState;
                  _onRefreshStart();
                }
                return false;
              },
              onBuildStateClick: (state, data) {
                return _onAdapterStateBuildStateClick(state, data);
              },
            );
      };

  /// 为加载更多指定的[WidgetBuildState]状态, 注册指定的[Widget]
  /// [buildLoadMoreStateWidget]驱动
  final Map<WidgetBuildState, WidgetStateBuilder?> loadMoreStateBuilderMap = {};

  /// 加载更多[Widget], 可以自定义
  /// 根据不同的状态, 构建不同的Widget
  /// [_RScrollViewState._buildTileList]驱动
  @configProperty
  late WidgetStateBuilder buildLoadMoreStateWidget =
      (context, widgetState, stateData) {
        _isEnableLoadMore = true;
        return loadMoreStateBuilderMap[widgetState]?.call(
              context,
              widgetState,
              stateData,
            ) ??
            LoadMoreStateWidget(
              key: loadMoreKey,
              widgetState: widgetState,
              stateData: stateData,
              requestChangeStateFn: (context, oldWidgetState, newWidgetState) {
                loadMoreStateValue.value = newWidgetState;
                if (newWidgetState == .loading) {
                  loadDataType = .loadMore;
                  _onLoadMoreStart();
                }
                return false;
              },
              onBuildStateClick: (state, data) {
                return _onLoadMoreBuildStateClick(state, data);
              },
            );
      };

  /// [RefreshIndicator]的刷新回调
  @property
  Future<void> _onRefresh() async {
    //debugger();
    if (refreshStateValue.value != .loading) {
      refreshStateValue.value = .loading;
      loadDataType = .refresh;
      //这里要异步调用, 否则可能状态会被同步更改,
      //而导致没有等到await, 就结束了.
      delayCallback(() {
        _onRefreshStart();
      });
      await _refreshCompleter.future;
    }
  }

  /// 内部刷新处理开始处理
  /// 如果[_onRefreshStart]内部有异步方法
  /// [updateAdapterState] -> [_onRefreshStart]
  /// [buildAdapterStateWidget]
  /// [_onRefresh]
  ///
  /// - [refreshPage] 是否刷新页码
  @property
  void _onRefreshStart() {
    //debugger();
    loadMoreStateValue.value = .none;
    if (loadDataType == .pagination) {
      //分页加载触发的开始加载, 不刷新页码
    } else {
      requestPage.pageRefresh();
    }
    onRefreshCallback?.call();
    onLoadDataCallback?.call();
  }

  /// 内部刷新处理开始处理
  /// [updateLoadMoreState]
  @property
  void _onLoadMoreStart() {
    requestPage.pageLoadMore();
    onLoadMoreCallback?.call();
    onLoadDataCallback?.call();
  }

  /// 情感图状态点击回调
  @configProperty
  BuildStateClickAction? onAdapterStateBuildStateClick;

  /// 加载更多状态点击回调
  @configProperty
  BuildStateClickAction? onLoadMoreBuildStateClick;

  /// 情感图的不同状态小部件点击事件
  @property
  dynamic _onAdapterStateBuildStateClick(WidgetBuildState state, Object? data) {
    return onAdapterStateBuildStateClick?.call(state, data);
  }

  /// 加载更多的不同状态小部件点击事件
  @property
  dynamic _onLoadMoreBuildStateClick(WidgetBuildState state, Object? data) {
    if (loadMoreStateValue.value.isEmpty) {
      //点击滚动到顶部
      scrollToTop(anim: false);
    }
    return onLoadMoreBuildStateClick?.call(state, data);
  }
}

/// 情感图状态切换拦截
/// 可以继承[extends]也可以[implements]
class WidgetBuildStateIntercept {
  /// 获取可能的[WidgetBuildState]
  /// [requestPage] 请求的分页信息
  /// [loadData] 当前页加载到的数据, 非所有数据
  /// [stateData] 当前状态的附加信息, 用来识别是否有错误
  WidgetBuildState interceptorWidgetBuildState(
    RequestPage requestPage,
    Iterable? loadData,
    dynamic stateData,
  ) {
    WidgetBuildState toState = .none;
    if (stateData is Exception) {
      toState = .error;
    } else {
      if (isNullOrEmpty(loadData)) {
        toState = requestPage.isFirstPage ? .empty : .noMore;
      } else if (loadData!.length < requestPage.requestPageSize) {
        if (requestPage.isFirstPage) {
          toState = .none;
        } else {
          toState = .noMore;
        }
      } else {
        toState = .none;
      }
    }
    return toState;
  }
}

/// 加载数据的类型
/// - 什么方式触发的数据加载
enum RLoadDataType {
  /// 刷新
  refresh,

  /// 情感图状态
  adapterState,

  /// 加载更多
  loadMore,

  /// 分页组件
  pagination,
}
