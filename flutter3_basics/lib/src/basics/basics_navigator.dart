part of '../../flutter3_basics.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2025/10/13
///
/// 导航相关
//region 导航相关

/// 路由动画
/// [DialogPageRoute] 对话框路由, 动画
///
/// [RouteWidgetEx.toRoute] 路由动画
/// [DialogExtensionEx.showDialog] 对话框
/// [showDialogWidget]
///
/// [showDialog]
enum TranslationType {
  /// 无动画
  none,

  /// 无动画, 但是需要时间, 以便执行[Hero]动画
  hero,

  /// 默认动画
  def,

  /// [MaterialPageRoute]
  material,

  /// [CupertinoPageRoute]
  cupertino,

  /// [FadePageRoute]
  fade,

  /// [SlidePageRoute]
  /// - 默认rtl滑动动画
  slide(withFade: false, withLeftToRight: false),
  slideLeftToRight(withFade: false, withLeftToRight: true),

  /// [ScalePageRoute]
  scale,

  /// [ScalePageRoute]
  scaleFade(withFade: true),

  /// [TranslationPageRoute]
  translation(withTranslation: true),

  /// [TranslationPageRoute]
  translationTopToBottom(withTranslation: true, withTopToBottom: true),

  /// [TranslationPageRoute]
  translationFade(withTranslation: true, withFade: true),

  /// [ZoomPageRoute]
  /// [ZoomPageTransitionsBuilder]
  zoom;

  const TranslationType({
    this.withTranslation = false,
    this.withFade = false,
    this.withTopToBottom = false,
    this.withLeftToRight = false,
  });

  final bool withTranslation;
  final bool withFade;
  final bool withTopToBottom;
  final bool withLeftToRight;

  /// [MaterialPageRoute]
  /// [CupertinoPageRoute]
  ///
  /// [MaterialPage]
  /// [PageTransitionsBuilder]
  /// [ZoomPageTransitionsBuilder]
  ///
  ModalRoute<T> toRoute<T>(
    WidgetBuilder builder, {
    RouteSettings? settings,
    TranslationType? type,
    bool maintainState = true,
    bool fullscreenDialog = false,
    bool allowSnapshotting = true,
    bool barrierDismissible = false,
    //--
    bool opaque = true /*不透明*/,
  }) {
    final type = this;
    dynamic targetRoute;
    switch (type) {
      case .none:
        targetRoute = PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          settings: settings,
          opaque: opaque,
          transitionDuration: .zero,
          reverseTransitionDuration: .zero,
          /*transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return child;
          },*/
        );
        break;
      case .hero: //hero 动画需要时间
        targetRoute = PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          settings: settings,
          opaque: opaque,
          /*transitionDuration: .zero,
          reverseTransitionDuration: .zero,*/
          /*transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return child;
          },*/
        );
        break;
      case .cupertino:
        targetRoute = CupertinoPageRoute(
          builder: builder,
          settings: settings,
          /*opaque: opaque,*/
          maintainState: maintainState,
          fullscreenDialog: fullscreenDialog,
          allowSnapshotting: allowSnapshotting,
          barrierDismissible: barrierDismissible,
        );
        break;
      case .fade:
        targetRoute = FadePageRoute(
          builder: builder,
          settings: settings,
          /*opaque: opaque,*/
          maintainState: maintainState,
          fullscreenDialog: fullscreenDialog,
          allowSnapshotting: allowSnapshotting,
          barrierDismissible: barrierDismissible,
        );
        break;
      case .slide:
      case .slideLeftToRight:
        targetRoute = SlidePageRoute(
          builder: builder,
          settings: settings,
          /*opaque: opaque,*/
          maintainState: maintainState,
          fullscreenDialog: fullscreenDialog,
          allowSnapshotting: allowSnapshotting,
          barrierDismissible: barrierDismissible,
          fade: type.withFade == true,
          leftToRight: type.withLeftToRight == true,
        );
        break;
      case .scale:
      case .scaleFade:
        targetRoute = ScalePageRoute(
          fade: type.withFade == true,
          builder: builder,
          settings: settings,
          /*opaque: opaque,*/
          maintainState: maintainState,
          fullscreenDialog: fullscreenDialog,
          allowSnapshotting: allowSnapshotting,
          barrierDismissible: barrierDismissible,
        );
        break;
      case .zoom:
        targetRoute = ZoomPageRoute(
          builder: builder,
          settings: settings,
          /*opaque: opaque,*/
          maintainState: maintainState,
          fullscreenDialog: fullscreenDialog,
          allowSnapshotting: allowSnapshotting,
          barrierDismissible: barrierDismissible,
        );
        break;
      case .translation:
      case .translationTopToBottom:
      case .translationFade:
        targetRoute = TranslationPageRoute(
          fade: type.withFade == true,
          topToBottom: type.withTopToBottom == true,
          builder: builder,
          settings: settings,
          /*opaque: opaque,*/
          maintainState: maintainState,
          fullscreenDialog: fullscreenDialog,
          allowSnapshotting: allowSnapshotting,
          barrierDismissible: barrierDismissible,
        );
        break;
      default:
        targetRoute = MaterialPageRoute(
          builder: builder,
          settings: settings,
          /*opaque: opaque,*/
          maintainState: maintainState,
          fullscreenDialog: fullscreenDialog,
          allowSnapshotting: allowSnapshotting,
          barrierDismissible: barrierDismissible,
        );
        break;
    }
    return targetRoute;
  }
}

/// 过渡动画类型
///
/// [NavigatorStateDialogEx.showWidgetDialog]
///
/// [DialogMixin]
/// `mixin DialogMixin implements TranslationTypeImpl`
///
/// [RouteWidgetEx.getWidgetDialogBarrierDismissible]
class TranslationTypeImpl {
  /// [Dialog]对话框外点击是否关闭
  /// [DialogPageRoute]
  bool get dialogBarrierDismissible => true;

  /// [Dialog]对话框背景色 [Colors.black54]
  ///
  /// - [Colors.transparent] 可以指定透明颜色
  ///
  @defInjectMark
  Color? get dialogBarrierColor => null;

  /// [Dialog]对话框路径是否使用根导航器
  bool get dialogUseRootNavigator => true;

  /// [TranslationType]
  /// [DialogPageRoute]
  TranslationType get translationType => TranslationType.material;

  /// [PopupEx.showPopupDialog] 弹窗哪个位置优先对齐锚点
  Alignment? get preferredFollowerAlignment => .bottomCenter;
}

/// [DialogMixin]
/// [TranslationTypeImpl]
mixin TranslationTypeMixin implements TranslationTypeImpl {
  /// 对话框外点击是否关闭
  @override
  bool get dialogBarrierDismissible => true;

  @override
  Color? get dialogBarrierColor => null;

  @override
  bool get dialogUseRootNavigator => true;

  /// 对话框路径过度动画
  @override
  TranslationType get translationType {
    //默认页面过渡动画
    return .def;
    /*final type = runtimeType.toString().toLowerCase();
    //debugger();
    if (type.isScreenName) {
      return TranslationType.translation;
    }
    return TranslationType.translationFade;*/
  }

  @override
  Alignment? get preferredFollowerAlignment => .bottomCenter;
}

/// [TranslationTypeImpl]
/// - 路由小部件扩展
///
/// - [RouteWidgetEx]
/// - [NavigatorWidgetEx]
extension RouteWidgetEx on Widget {
  /// 获取[Widget]的指定的过渡类型对象
  TranslationTypeImpl? getWidgetTranslationTypeImpl({int depth = 3}) {
    if (depth <= 0) {
      return null;
    }
    if (this is TranslationTypeImpl) {
      return (this as TranslationTypeImpl);
    } else if (this is SingleChildRenderObjectWidget) {
      final child = (this as SingleChildRenderObjectWidget).child;
      if (child != null) {
        return child.getWidgetTranslationTypeImpl(depth: depth - 1);
      }
    } else {
      try {
        final child = (this as dynamic).child;
        if (child is Widget) {
          return child.getWidgetTranslationTypeImpl(depth: depth - 1);
        }
      } catch (e, s) {
        /*assert(() {
          printError(e, s);
          return true;
        }());*/
      }
    }
    return null;
  }

  /// 获取[Widget]的指定的过渡动画类型
  TranslationType? getWidgetTranslationType({int depth = 3}) =>
      getWidgetTranslationTypeImpl(depth: depth)?.translationType;

  /// 获取[Widget]的指定的障碍区域点击可销毁
  bool? getWidgetDialogBarrierDismissible({int depth = 3}) =>
      getWidgetTranslationTypeImpl(depth: depth)?.dialogBarrierDismissible;

  /// 获取[Widget]的指定的障碍区域颜色
  Color? getWidgetDialogBarrierColor({int depth = 3}) =>
      getWidgetTranslationTypeImpl(depth: depth)?.dialogBarrierColor;

  /// 获取[Widget]的路由使用情况
  bool? getWidgetDialogUseRootNavigator({int depth = 3}) =>
      getWidgetTranslationTypeImpl(depth: depth)?.dialogUseRootNavigator;

  /// 获取[Widget]的指定的过渡动画类型
  Alignment? getWidgetPreferredFollowerAlignment({int depth = 3}) =>
      getWidgetTranslationTypeImpl(depth: depth)?.preferredFollowerAlignment;

  /// [MaterialPageRoute]
  /// [CupertinoPageRoute]
  ///
  /// [MaterialPage]
  /// [PageTransitionsBuilder]
  /// [ZoomPageTransitionsBuilder]
  ///
  ModalRoute<T> toRoute<T>({
    RouteSettings? settings,
    TranslationType? type,
    bool maintainState = true,
    bool fullscreenDialog = false,
    bool allowSnapshotting = true,
    bool barrierDismissible = false,
    //--
    bool opaque = true /*不透明*/,
  }) {
    type ??= getWidgetTranslationType() ?? .def;
    return type.toRoute(
      (ctx) => this,
      settings: settings,
      type: type,
      opaque: opaque,
      maintainState: maintainState,
      fullscreenDialog: fullscreenDialog,
      allowSnapshotting: allowSnapshotting,
      barrierDismissible: barrierDismissible,
    );
  }
}

/// - 导航小部件扩展
///
/// - [RouteWidgetEx]
/// - [NavigatorWidgetEx]
extension NavigatorWidgetEx on Widget {
  /// 将当前小部件转换成路由, 并且放在导航的路由栈中
  /// - [home] 指定首页, 不指定则就是[this]
  /// - [onGenerateRoute] 路由生成器[RouteSettings]
  Widget navigator({
    Key? key,
    Widget? home,
    RouteFactory? onGenerateRoute,
    List<NavigatorObserver>? observers,
    NavigatorObserverMixin? navigatorObserver,
    //--
    String? debugLabel,
  }) {
    return Navigator(
      key: key,
      initialRoute: Navigator.defaultRouteName,
      /*transitionDelegate: NoTransitionDelegate(),*/
      observers: [
        /*navigatorObserverDispatcher,*/
        NavigatorObserverDispatcher()
          ..debugLabel = debugLabel
          ..add(navigatorObserver),
        NavigatorObserverLog(),
        ...?observers,
      ],
      onGenerateRoute: (settings) {
        return onGenerateRoute?.call(settings) ??
            /*PageRouteBuilder(
              settings: settings,
              pageBuilder: (context, animation, secondaryAnimation) =>
                  home ?? this,
            );*/
            MaterialPageRoute(
              settings: settings,
              builder: (context) => home ?? this,
            );
      },
      onUnknownRoute: isDebug
          ? (settings) {
              return MaterialPageRoute(
                settings: settings,
                builder: (context) => "onUnknownRoute->$settings".text(),
              );
            }
          : null,
      onDidRemovePage: isDebug
          ? (route) {
              l.d("onDidRemovePage->$route");
            }
          : null,
    );
  }
}

/// 导航扩展
///使用 ModalRoute.of(context).settings.arguments; 获取参数
extension NavigatorEx on BuildContext {
  //--NavigatorState↓

  /// 从上往下查找 [NavigatorState]
  /// [Navigator.of]
  NavigatorState? findNavigatorState() {
    final element = findElementOfWidget<Navigator>();
    if (element is StatefulElement) {
      return element.state as NavigatorState;
    }
    return null;
  }

  /// 当前路由是否是根路由
  bool get isInRootNavigator =>
      navigatorMaybeOf(false) == navigatorMaybeOf(true);

  //---Route↓

  /// 获取当前路由
  /// [Route]
  /// [OverlayRoute]
  /// [TransitionRoute]
  /// [ModalRoute]
  ModalRoute? get modalRoute {
    try {
      return ModalRoute.of(this);
    } catch (e) {
      assert(() {
        l.e(e);
        return true;
      }());
      return null;
    }
  }

  /// [ModalRoute] -> [PageRoute] 页面路由
  /// [ModalRoute] -> [PopupRoute] 弹窗路由
  PageRoute? get pageRoute {
    final route = modalRoute;
    return route is PageRoute ? route : null;
  }

  /// 当前路由是否是页面路由[PageRoute]
  bool get isPageRoute => modalRoute is PageRoute;

  /// 当前路由是否是弹窗路由[PopupRoute]
  bool get isPopupRoute => modalRoute is PopupRoute;

  /// [ModalRoute.settingsOf]
  RouteSettings? get routeSettings => modalRoute?.settings;

  /// 路由处于活跃状态
  bool get isRouteActive => modalRoute?.isActive ?? false;

  /// 是否是第一个路由
  bool get isRouteFirst => modalRoute?.isFirst ?? false;

  /// 是否是最上面的路由
  bool get isRouteCurrent => modalRoute?.isCurrent ?? false;

  /// 是否要显示返回按键, 路由页面下面是否还有活动的路由
  /// [Route.hasActiveRouteBelow]
  bool get isAppBarDismissal => modalRoute?.impliesAppBarDismissal ?? false;

  /// 获取导航元素的上下文
  BuildContext? get navigatorContext => navigatorOf().buildContext;

  ///  - [navigatorOf]
  NavigatorState? navigatorMaybeOf([bool rootNavigator = false]) {
    try {
      return navigatorOf(rootNavigator);
    } catch (e) {
      return null;
    }
  }

  /// 获取一个导航器[NavigatorState]
  NavigatorState navigatorOf([bool rootNavigator = false]) {
    try {
      return Navigator.of(this, rootNavigator: rootNavigator);
    } catch (e) {
      if (rootNavigator) {
        assert(() {
          l.w(
            "当前上下文[${classHash()}]中, 未找到[NavigatorState], 降级成[findNavigatorState]处理!",
          );
          return true;
        }());
        final findNavigator = findNavigatorState();
        if (findNavigator == null) {
          rethrow;
        }
        return findNavigator;
      } else {
        assert(() {
          l.w("当前上下文[${classHash()}]中, 无[NavigatorState]");
          return true;
        }());
      }
      rethrow;
    }
  }

  /// 获取导航中的所有页面
  List<Page<dynamic>>? getRoutePages({bool rootNavigator = false}) {
    return navigatorOf(rootNavigator).getRoutePages();
  }

  //---push↓

  /// 推送一个路由
  /// 与`go_router`中的扩展命名冲突
  /// [popTop] 是否弹出之前的顶层
  /// [toRoot] 是否直接跳到顶层, 移除之前所有路由
  Future<T?> push<T extends Object?>(
    Route<T> route, {
    bool rootNavigator = false,
    bool popTop = false,
    bool toRoot = false,
    bool removeAll = false,
  }) {
    final navigator = navigatorOf(rootNavigator);
    if (toRoot || removeAll) {
      //debugger();
      return navigator.pushAndRemoveToRoot(route, removeAll: removeAll);
    } else {
      if (popTop) {
        navigator.pop();
      }
      return navigator.push(route);
    }
  }

  /// 命名冲突
  Future<T?> pushRoute<T extends Object?>(
    Route<T> route, {
    bool rootNavigator = false,
    bool popTop = false,
    bool toRoot = false,
  }) =>
      push(route, rootNavigator: rootNavigator, popTop: popTop, toRoot: toRoot);

  /// 支持路由动画
  /// [popTop] 是否弹出之前的顶层
  /// [push]
  Future<T?> pushWidget<T extends Object?>(
    Widget page, {
    String? routeName,
    RouteSettings? settings,
    TranslationType? type,
    bool opaque = true /*不透明*/,
    //--
    bool rootNavigator = false,
    bool popTop = false,
    bool toRoot = false,
    bool removeAll = false,
    //--
  }) {
    return push(
      page.toRoute(
        type: type,
        opaque: opaque,
        settings:
            settings ??
            (routeName != null ? RouteSettings(name: routeName) : null),
      ),
      rootNavigator: rootNavigator,
      popTop: popTop,
      toRoot: toRoot,
      removeAll: removeAll,
    );
  }

  /// 推送一个路由, 并且移除之前的路由
  Future<T?> pushReplacement<T extends Object?>(
    Route<T> route, {
    bool rootNavigator = false,
    dynamic result,
  }) {
    return navigatorOf(rootNavigator).pushReplacement(route, result: result);
  }

  /// [pushReplacement]
  Future<T?> pushReplacementWidget<T extends Object?>(
    Widget page, {
    String? routeName,

    RouteSettings? settings,
    TranslationType? type,
    bool rootNavigator = false,
  }) {
    return pushReplacement(
      page.toRoute(
        type: type,
        settings:
            settings ??
            (routeName != null ? RouteSettings(name: routeName) : null),
      ),
      rootNavigator: rootNavigator,
    );
  }

  /// [pushAndRemoveUntil]
  Future<T?> pushAndRemoveToRootWidget<T extends Object?>(
    Widget page, {
    String? routeName,

    RouteSettings? settings,
    TranslationType? type,
    RoutePredicate? predicate,
    bool rootNavigator = false,
  }) {
    var root = ModalRoute.withName('/');
    return navigatorOf(rootNavigator).pushAndRemoveUntil(
      page.toRoute(
        type: type,
        settings:
            settings ??
            (routeName != null ? RouteSettings(name: routeName) : null),
      ),
      predicate ?? root,
    );
  }

  /// [pushAndRemoveUntil]
  Future<T?> pushAndRemoveToRoot<T extends Object?>(
    Route<T> route, {
    RoutePredicate? predicate,
    bool rootNavigator = false,
  }) {
    var root = ModalRoute.withName('/');
    return navigatorOf(
      rootNavigator,
    ).pushAndRemoveUntil(route, predicate ?? root);
  }

  //---pop↓

  /// 是否可以弹出一个路由
  /// [checkDismissal] 是否检测弹出最后一个根路由
  bool canPop({bool rootNavigator = false, bool checkDismissal = true}) {
    if (!checkDismissal || (checkDismissal && isAppBarDismissal)) {
      return navigatorOf(rootNavigator).canPop();
    } else {
      return false;
    }
  }

  /// 弹出一个路由, 不能被[PopScope]拦截.
  ///
  /// 与`go_router`中的扩展命名冲突
  /// - [rootNavigator] 是否使用根导航器
  /// - [checkCurrent] 是否仅弹出当前的路由
  /// - [checkDismissal] 是否弹出检测, 保留最后一个根路由页面.
  /// - [doPop] 是否执行当前操作
  ///
  /// - [isAppBarDismissal]
  void pop<T extends Object?>({
    T? result,
    bool? checkCurrent,
    bool rootNavigator = false,
    bool checkDismissal = true,
    bool maybePop = false,
    bool doPop = true,
  }) {
    //debugger();
    if (!doPop) {
      //不执行
      return;
    }
    if (checkCurrent == true && isRouteCurrent != true) {
      //不是当前路由, 不执行
      return;
    }
    if (!checkDismissal || (checkDismissal && isAppBarDismissal)) {
      if (maybePop) {
        navigatorOf(rootNavigator).maybePop(result);
      } else {
        navigatorOf(rootNavigator).pop(result);
      }
    }
  }

  /// 别名, 和go路由命名冲突
  @alias
  void popRoute<T extends Object?>({
    T? result,
    bool? checkCurrent,
    bool rootNavigator = false,
    bool checkDismissal = true,
    bool maybePop = false,
  }) => pop(
    result: result,
    checkCurrent: checkCurrent,
    rootNavigator: rootNavigator,
    checkDismissal: checkDismissal,
    maybePop: maybePop,
  );

  /// 弹出一个菜单路由
  /// - [doPop] 是否执行当前操作
  void popDialog<T extends Object?>({
    T? result,
    bool? checkCurrent,
    bool rootNavigator = false,
    bool checkDismissal = false,
    bool maybePop = false,
    bool doPop = true,
  }) => pop(
    result: result,
    checkCurrent: checkCurrent,
    rootNavigator: rootNavigator,
    checkDismissal: checkDismissal,
    maybePop: maybePop,
    doPop: doPop,
  );

  /// 弹出一个菜单路由
  @alias
  void popMenu<T extends Object?>({
    T? result,
    bool? checkCurrent,
    bool rootNavigator = false,
    bool checkDismissal = false,
  }) => pop(
    result: result,
    checkCurrent: checkCurrent,
    rootNavigator: rootNavigator,
    checkDismissal: checkDismissal,
  );

  /// 尝试弹出一个路由, 可以被[PopScope]拦截
  /// - [checkDismissal] 是否弹出检测, 保留最后一个根路由页面.
  Future<bool> maybePop<T extends Object?>({
    T? result,
    bool rootNavigator = false,
    bool checkDismissal = true,
    NavigatorState? navigator,
  }) async {
    //debugger();
    final navigatorState = navigator ?? navigatorMaybeOf(rootNavigator);
    final modalRoute =
        navigator?.context.modalRoute ??
        this.modalRoute ??
        navigatorState?.context.modalRoute;
    final dismissal = modalRoute?.impliesAppBarDismissal ?? true;
    if (!checkDismissal || (checkDismissal && dismissal)) {
      return await navigatorState?.maybePop(result) == true;
    } else {
      assert(() {
        if (navigatorState == null) {
          l.d("操作被忽略, 无法找到导航器!");
        } else if (checkDismissal) {
          l.d("操作被忽略, 路由是根路由->[$modalRoute]");
        }
        return true;
      }());
    }
    return false;
  }

  /// [ModalRoute.withName('/login')]
  void popUntil<T extends Object?>(
    RoutePredicate predicate, [
    bool rootNavigator = false,
    bool checkDismissal = true,
  ]) {
    if (!checkDismissal || (checkDismissal && isAppBarDismissal)) {
      navigatorOf(rootNavigator).popUntil(predicate);
    }
  }

  Future<T?> popAndPushNamed<T extends Object?, TO extends Object?>(
    String routeName, {
    TO? result,
    Object? arguments,
    bool rootNavigator = false,
  }) {
    return navigatorOf(
      rootNavigator,
    ).popAndPushNamed(routeName, arguments: arguments, result: result);
  }

  /// 弹出所有非指定的路由
  /// [RoutePredicate]
  void popToRoot([bool rootNavigator = false, RoutePredicate? predicate]) {
    navigatorOf(rootNavigator).popToRoot(predicate);
  }

  /// 弹出所有路由
  void popAll([bool rootNavigator = false]) {
    navigatorOf(rootNavigator).popAll();
  }

  /// 关闭当前路由
  /// - [popCurrentRoute]
  /// - [removeModalRoute]
  @api
  void popCurrentRoute<T extends Object?>({
    T? result,
    bool rootNavigator = false,
  }) => removeModalRoute(result: result, rootNavigator: rootNavigator);

  /// 移除当前路由
  @api
  void removeModalRoute<T extends Object?>({
    bool rootNavigator = false,
    T? result,
  }) {
    removeRouteIf(modalRoute, rootNavigator: rootNavigator, result: result);
  }

  /// 移除指定的路由
  /// - [route] 路由, 不指定则表示当前
  void removeRouteIf<T extends Object?>(
    Route<dynamic>? route, {
    bool rootNavigator = false,
    T? result,
  }) {
    navigatorOf(rootNavigator).removeRouteIf(route, result);
  }
}

extension NavigatorStateEx on NavigatorState {
  /// 获取导航中的所有页面
  List<Page<dynamic>>? getRoutePages() {
    return widget.pages;
  }

  //---push↓

  /// 支持路由动画
  /// - [toRoot]是否要移除之前所有的路由
  /// - [routeName] 路由名称
  ///
  /// - [push]
  Future<T?> pushWidget<T extends Object?>(
    Widget page, {
    TranslationType? type,
    String? routeName,
    RouteSettings? settings,
    bool removeAll = false,
  }) {
    final route = page.toRoute<T>(
      type: type,
      settings:
          settings ??
          (routeName != null ? RouteSettings(name: routeName) : null),
    );
    if (removeAll) {
      return pushAndRemoveUntil(route, (route) => false);
    }
    return push(route);
  }

  /// [pushReplacement]
  Future<T?> pushReplacementWidget<T extends Object?>(
    Widget page, {
    TranslationType? type,
    String? routeName,
    RouteSettings? settings,
  }) {
    return pushReplacement(
      page.toRoute(
        type: type,
        settings:
            settings ??
            (routeName != null ? RouteSettings(name: routeName) : null),
      ),
    );
  }

  /// 推送一个路由, 并移除之前除home之外的所有路由
  /// [pushAndRemoveUntil]
  Future<T?> pushAndRemoveToRootWidget<T extends Object?>(
    Widget page, {
    TranslationType? type,
    RoutePredicate? predicate,
    String? routeName,
    RouteSettings? settings,
  }) {
    final root = ModalRoute.withName('/');
    return pushAndRemoveUntil(
      page.toRoute(
        type: type,
        settings:
            settings ??
            (routeName != null ? RouteSettings(name: routeName) : null),
      ),
      predicate ?? root,
    );
  }

  /// 推送一个路由, 并移除之前除home之外的所有路由
  /// [pushAndRemoveUntil]
  Future<T?> pushAndRemoveToRoot<T extends Object?>(
    Route<T> route, {
    bool removeAll = false,
    RoutePredicate? predicate,
  }) {
    final root = removeAll ? (route) => false : ModalRoute.withName('/');
    return pushAndRemoveUntil(route, predicate ?? root);
  }

  //---pop↓

  /// 是否可以弹出一个路由
  bool canPop() => this.canPop();

  /// 弹出一个路由
  void pop<T extends Object?>([T? result]) {
    this.pop(result);
  }

  /// 尝试弹出一个路由
  Future<bool> maybePop<T extends Object?>([T? result]) {
    return this.maybePop(result);
  }

  /*void popUntil<T extends Object?>(RoutePredicate predicate) {
    popUntil(predicate);
  }*/

  Future<T?> popAndPushNamed<T extends Object?, TO extends Object?>(
    String routeName, {
    TO? result,
    Object? arguments,
  }) {
    return this.popAndPushNamed(
      routeName,
      arguments: arguments,
      result: result,
    );
  }

  /// 弹出所有非指定的路由
  /// [RoutePredicate]
  void popToRoot([RoutePredicate? predicate]) {
    final root = ModalRoute.withName('/');
    popUntil(predicate ?? root);
  }

  /// 弹出所有路由
  void popAll() {
    popUntil((route) => false);
  }

  /// 移除指定的路由
  void removeRouteIf<T extends Object?>([Route<dynamic>? route, T? result]) {
    if (route != null) {
      try {
        removeRoute(route, result);
      } catch (e, s) {
        l.e(e, stack: s);
        debugger();
      }
    }
  }

  /// 移除指定名字的路由
  /// - 现将[name]上面的所有路由移除
  /// - 再移除自身
  void removeRouteByName(String name, [Object? result]) {
    final root = ModalRoute.withName(name);
    popUntil(root);
    pop(result);
  }

  /// [removeRoute]
  /// [removeRouteBelow]
  void testRoute() {
    //removeRoute(route)
    //removeRouteBelow(anchorRoute)
  }
}

//endregion 导航相关

/// 没有过度动画的[DefaultTransitionDelegate]
class NoTransitionDelegate<T> extends TransitionDelegate<T> {
  @override
  Iterable<RouteTransitionRecord> resolve({
    required List<RouteTransitionRecord> newPageRouteHistory,
    required Map<RouteTransitionRecord?, RouteTransitionRecord>
    locationToExitingPageRoute,
    required Map<RouteTransitionRecord?, List<RouteTransitionRecord>>
    pageRouteToPagelessRoutes,
  }) {
    debugger();
    throw UnimplementedError();
  }
}
