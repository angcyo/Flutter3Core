part of '../../flutter3_basics.dart';

///
/// 全局的加载提示
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @since 2023/11/09
///
/// 默认的加载提示大小
Size kDefaultLoadingSize = const Size(
  kStrokeLoadingIndicatorDimension + kM,
  kStrokeLoadingIndicatorDimension + kM,
);

/// 弱引用
WeakReference<OverlayEntry>? _currentLoadingEntryRef;

/// 是否显示了加载提示
/// - [$pauseLoadingTimeoutCheck]
bool get $isShowLoading => _currentLoadingEntryRef?.target != null;

/// 是否暂停加载提示的超时检查,
/// 比如在loading的同时, 弹出了一个异步需要确认的交互弹窗时, 则需要暂停超时计时.
/// - [wrapLoading]
bool $pauseLoadingTimeoutCheck = false;

/// 显示加载提示
///
/// [builder] 构建加载提示的Widget
/// [progressValue] 进度值[0~1]
///   - -1: 不确定的进度
///
/// [showStrokeLoading]
/// [postShow] 是否要延迟显示
/// [wrapLoading]
/// [wrapLoadingTimeout]
///
/// - [showLoading]
/// - [hideLoading]
@api
OverlayEntry? showLoading({
  BuildContext? context,
  LoadingValueNotifier? loadingInfoNotifier,
  DataWidgetBuilder<LoadingInfo>? builder,
  bool barrierDismissible = false,
  Color? barrierColor,
  Duration? duration,
  VoidCallback? onDismiss,
  double? progressValue,
  bool postShow = true,
}) {
  if (loadingInfoNotifier == null) {
    progressValue = -1;
  }
  var currentLoadingEntry = _currentLoadingEntryRef?.target;
  if (currentLoadingEntry != null) {
    currentLoadingEntry.remove();
    currentLoadingEntry = null;
  }

  final overlayState = context == null
      ? GlobalConfig.def.findOverlayState()
      : Overlay.of(context);
  if (overlayState == null) {
    assert(() {
      debugPrint('overlayState is null, dispose this call.');
      return true;
    }());
    return currentLoadingEntry;
  }

  //获取当前路由
  final route = context == null
      ? GlobalConfig.def.findModalRouteList().lastOrNull?.$1
      : ModalRoute.of(context);

  // 创建Entry
  currentLoadingEntry = OverlayEntry(
    builder: (context) {
      return _LoadingOverlay(
        route: route,
        loadingInfoNotifier: loadingInfoNotifier,
        builder: builder ??= (context, loadingInfo) {
          //动态构建小部件
          Widget result = GlobalConfig.of(context).loadingOverlayWidgetBuilder(
            context,
            OverlayEntry,
            loadingInfo?.progress ?? progressValue,
            null,
          );
          final message = loadingInfo?.message;
          if (message != null) {
            final globalTheme = GlobalTheme.of(context);
            result = result
                .stackOf(
                  message.text(
                    style: globalTheme.textBodyStyle.copyWith(
                      color: globalTheme.whiteColor,
                    ),
                  ),
                )
                .material();
          }
          return result;
        },
      );
    },
  );
  _currentLoadingEntryRef = WeakReference(currentLoadingEntry);

  void insert() {
    try {
      if (currentLoadingEntry != null) {
        overlayState.insert(currentLoadingEntry);
      }
    } catch (e) {
      assert(() {
        l.e(e);
        return true;
      }());
    }
  }

  if (postShow) {
    postFrameCallbackIfNeed((duration) {
      insert();
    });
  } else {
    insert();
  }

  return currentLoadingEntry;
}

/// 隐藏加载提示
///
/// - [showLoading]
/// - [hideLoading]
@api
void hideLoading() {
  final currentLoadingEntry = _currentLoadingEntryRef?.target;
  if (currentLoadingEntry != null) {
    try {
      currentLoadingEntry.remove(); //移除
      currentLoadingEntry.dispose(); //释放资源, 之后不可用
    } catch (e) {
      assert(() {
        l.e(e);
        return true;
      }());
    } finally {
      _currentLoadingEntryRef = null;
    }
  }
}

/// 包裹[showLoading].[hideLoading].[Future]
/// - [future] 需要包裹的[Future], 等带这个[future]的返回结果
/// - [onStart] 自定义开始时的回调, 拦截默认显示加载提示
/// - [delay] 延迟多久后显示加载提示
/// - [timeout] 超时多久后触发[onEnd]回调, 并阻止[Future]的返回值,
/// - [showCountDown] 是否显示超时倒计时
/// - [loadingInfoNotifier] 用来控制加载中的数据
///
/// - [wrapLoading]
/// - [wrapLoadingTimeout]
///
/// @return future 的返回值
Future wrapLoading(
  Future future, {
  Duration? delay,
  Duration? timeout,
  VoidCallback? onStart,
  ValueErrorCallback? onEnd /*超时异常回调*/,
  bool? toastError /*出现异常时提示*/,
  bool showCountDown = false,
  bool autoHideLoading = true,
  //--
  DataWidgetBuilder<LoadingInfo>? loadingWidgetBuilder,
  LoadingValueNotifier? loadingInfoNotifier,
  //--
  String? debugLabel,
}) {
  Timer? timer;
  bool isTimeout = false;
  bool isEnd = false;
  final startTime = nowTimestamp();

  if (onStart == null) {
    if (timeout != null) {
      loadingInfoNotifier ??= LoadingValueNotifier.fromValue(
        LoadingInfo(message: showCountDown ? "${timeout.inSeconds}" : null),
      );
    }
    if (delay != null && delay > Duration.zero) {
      countdownCallback(delay, (duration) {
        if ($pauseLoadingTimeoutCheck) {
          return false;
        }
        if (duration.inSeconds <= 0) {
          if (isEnd || isTimeout) {
          } else {
            showLoading(
              postShow: false,
              loadingInfoNotifier: loadingInfoNotifier,
              builder: loadingWidgetBuilder,
            );
          }
        }
      }, just: false);
      /*postDelayCallback(() {
        //debugger();
        //l.w("delay end");
        if (isEnd || isTimeout) {
        } else {
          showLoading(
            postShow: false,
            loadingInfoNotifier: loadingInfoNotifier,
            builder: loadingWidgetBuilder,
          );
        }
      }, delay);*/
    } else {
      showLoading(
        loadingInfoNotifier: loadingInfoNotifier,
        builder: loadingWidgetBuilder,
      );
    }
  } else {
    onStart.call();
  }
  //--
  if (timeout != null) {
    if (showCountDown) {
      //需要显示倒计时
      timer = countdownCallback(timeout, (duration) {
        loadingInfoNotifier?.value = LoadingInfo(
          message: "${duration.inSeconds}",
        );
      });
    }

    //需要检查超时
    postDelayCallback(() {
      if (!isEnd) {
        isTimeout = true;
        timer?.cancel();
        hideLoading();
        onEnd?.call(null, RTimeoutException(message: 'wrapLoading timeout.'));
      }
    }, timeout);
  }
  return future.get((value, error) {
    final endTime = nowTimestamp();
    assert(() {
      l.i(
        "[${debugLabel ?? "wrapLoading"}]耗时->${LTime.diffTime(startTime, endTime: endTime)}",
      );
      if (error != null) {
        l.e('[${debugLabel ?? "wrapLoading"}]异常->$error');
      }
      return true;
    }());
    debugger(when: !isIos && debugLabel != null);
    //l.w("future end");
    if (isTimeout) {
      assert(() {
        l.w('忽略结果, 因为已经超时了.');
        return true;
      }());
      return null;
    }
    isEnd = true;
    timer?.cancel();
    if (autoHideLoading) {
      hideLoading();
    }
    if (onEnd == null) {
      //hideLoading();
    } else {
      onEnd.call(value, error);
    }
    //--
    if (error != null) {
      if (toastError == true) {
        toast("$error".text(useDefStyle: false));
      } else if (onEnd == null) {
        throw error;
      }
    }
    return value;
  });
}

/// 自动超时, 自动延时.
/// ```
/// wrapLoadingTimeout(() async {}());
/// ```
/// [wrapLoading]
Future wrapLoadingTimeout(
  Future future, {
  Duration? delay = const Duration(seconds: 1),
  Duration? timeout = const Duration(seconds: 30),
  bool showCountDown = false,
  //--
  VoidCallback? onStart,
  ValueErrorCallback? onEnd,
}) {
  return wrapLoading(
    future,
    delay: delay,
    timeout: timeout,
    showCountDown: showCountDown,
    onStart: onStart,
    onEnd: onEnd,
  );
}

/// 加载框支持的数据
/// [_LoadingOverlay]
class LoadingInfo {
  /// 指定进度的值, [0~1]
  /// - [ProgressStateInfo]
  /// - [ProgressStateInfo.noProgress]
  /// - [ProgressStateInfo.infinityProgress]
  double? progress;

  /// 指定需要显示的消息
  String? message;

  /// 自定义小部件构建器, 不指定则使用[_LoadingOverlay.builder]
  @defInjectMark
  WidgetBuilder? builder;

  LoadingInfo({this.progress, this.message, this.builder});
}

/// 通知值改变的桥梁, 当设置[ValueNotifier.value]的值时, 会自动刷新对应的界面
/// - [_LoadingOverlay]
/// - [ValueListenableBuilder]
class LoadingValueNotifier extends ValueNotifier<LoadingInfo?>
    with NotifierMixin {
  LoadingValueNotifier() : super(null);

  LoadingValueNotifier.fromValue(super.value);
}

/// [_LoadingOverlay.loadingInfoNotifier]
class _LoadingOverlay extends StatefulWidget {
  const _LoadingOverlay({
    super.key,
    required this.builder,
    this.route,
    this.loadingInfoNotifier,
  });

  final ModalRoute<dynamic>? route;
  final DataWidgetBuilder<LoadingInfo> builder;
  final LoadingValueNotifier? loadingInfoNotifier;

  @override
  State<_LoadingOverlay> createState() => _LoadingOverlayState();
}

class _LoadingOverlayState extends State<_LoadingOverlay> {
  @override
  void initState() {
    widget.loadingInfoNotifier?.addListener(_rebuild);
    super.initState();
  }

  @override
  void dispose() {
    //debugger();
    widget.loadingInfoNotifier?.removeListener(_rebuild);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _LoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    //debugger();
    oldWidget.loadingInfoNotifier?.removeListener(_rebuild);
    widget.loadingInfoNotifier?.removeListener(_rebuild);
    widget.loadingInfoNotifier?.addListener(_rebuild);
  }

  void _rebuild() {
    //debugger();
    updateState();
  }

  /// 拦截返回键
  Future<bool> _onWillPop() async {
    //debugger();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final loadingInfoNotifier = widget.loadingInfoNotifier;
    Widget result = loadingInfoNotifier == null
        ? widget.builder(context, null)
        : ValueListenableBuilder(
            valueListenable: loadingInfoNotifier,
            builder: (context, value, child) {
              return value?.builder?.call(context) ?? child ?? empty;
            },
            child: widget.builder(context, loadingInfoNotifier.value),
          );
    /*return RouteWillPopScope(
      route: widget.route,
      onWillPop: _onWillPop,
      child: AbsorbPointer(absorbing: true, child: result), // 拦截手势
    );*/
    return RoutePopScope(
      route: widget.route,
      onCallPop: _onWillPop,
      child: AbsorbPointer(absorbing: true, child: result), // 拦截手势
    );
    /*return PopScope(
      canPop: false,
      child: AbsorbPointer(absorbing: true, child: result),
    );*/
  }
}
