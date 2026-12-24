part of '../../flutter3_basics.dart';

///
/// Email:angcyo@126.com
/// @author angcyo
/// @date 2023/11/10
///

/// The length of time the notification is fully displayed.
const Duration kNotificationDuration = Duration(milliseconds: 2000);

/// Notification display or hidden animation duration.
const Duration kNotificationSlideDuration = Duration(milliseconds: 300);

/// To build a widget with animated value.
/// [progress] : the progress of overlay animation from 0 - 1
///
typedef OverlayAnimatedWidgetBuilder =
    Widget Function(BuildContext context, double progress);

/// [OverlayAnimatedWidgetBuilder]
typedef OverlayEntryAnimatedWidgetBuilder =
    Widget Function(
      OverlayEntry entry,
      OverlayAnimatedState state,
      BuildContext context,
      double progress,
    );

/// 动画类型
enum OverlayAnimate {
  /// 顶部滑入动画
  topSlide,

  /// 透明动画
  opacity,

  /// 底部滑入动画
  bottomSlide,

  /// 缩放动画
  scale,

  /// 无动画
  none,
}

/// 显示的位置
enum OverlayPosition { top, center, bottom }

/// 最后一次显示的toast
/// - 不同的位置允许同时显示,
/// - 相同的位置才会覆盖
final Map<OverlayPosition, OverlayEntry?> _lastToastEntryMap = {};

/// toast通知
/// [toast] -> [showNotification]->[showOverlay]
OverlayEntry? toast(
  Widget? msg, {
  // 背景颜色
  Color? background,
  // 背景模糊的伽马值
  double? bgBlurSigma,
  // 显示的位置
  OverlayPosition position = .bottom,
  // 显示的动画
  OverlayAnimate? animate,
  // 动态toast数据监听
  LoadingValueNotifier? loadingInfoNotifier,
  // 整体的内边距, 距离屏幕的内边距
  EdgeInsetsGeometry? margin = const EdgeInsets.all(kXh),
  // 内容内边距
  EdgeInsetsGeometry? padding = const EdgeInsets.symmetric(
    horizontal: kXh,
    vertical: kX,
  ),
  // 显示时,是否保留底部的padding, 键盘/导航的高度
  bool maintainBottomViewPadding = true,
  // 显示时, 是否互斥, 互斥的情况下, 会自动隐藏上一次的弹窗
  bool mutex = true,
  //--是否使用堆叠样式
  bool useStackStyle = true,
}) {
  if (msg == null) return null;
  if (useStackStyle) {
    OverlayState? overlayState;
    if (GlobalConfig.def.globalAppContext != null) {
      try {
        overlayState = Overlay.of(GlobalConfig.def.globalAppContext!);
      } catch (e) {
        assert(() {
          l.w(e);
          //debugger();
          return true;
        }());
      }
    }
    if (overlayState == null) {
      if (isSchedulerPhase) {
        assert(() {
          debugPrint('界面正在调度中,请稍后重试.');
          return true;
        }());
      } else {
        GlobalConfig.def.globalTopContext?.eachVisitChildElements((
          element,
          depth,
          childIndex,
        ) {
          if (element.widget is Overlay) {
            overlayState =
                (element as StatefulElement?)?.state as OverlayState?;
            return false;
          }
          return true;
        });
      }
    }
    if (overlayState != null) {
      StackedToast.show(
        overlayState!,
        msg,
        position: position,
        background: background,
        bgBlurSigma: bgBlurSigma,
        margin: margin,
        padding: padding,
        maintainBottomViewPadding: maintainBottomViewPadding,
      );
      return StackedToast._entry;
    }
  }

  OverlayEntry? oldEntry = _lastToastEntryMap[position];
  final haveOldEntry = mutex ? oldEntry != null : false;
  final entry = showNotification(
    (context) {
      return ToastWidget(
        background: background,
        bgBlurSigma: bgBlurSigma,
        loadingInfoNotifier: loadingInfoNotifier,
        padding: padding,
        margin: margin,
        maintainBottomViewPadding: maintainBottomViewPadding,
        child: msg,
      );
    },
    position: position,
    animate: animate ?? (haveOldEntry ? .none : .opacity),
    loadingInfoNotifier: loadingInfoNotifier,
    onRemoveAction: () {
      if (mutex) {
        oldEntry?.remove();
        oldEntry = null;
        _lastToastEntryMap.remove(position);
      }
    },
  );
  if (mutex) {
    oldEntry?.remove();
    oldEntry = null;
    _lastToastEntryMap.remove(position);
    _lastToastEntryMap[position] = entry;
  }
  return entry;
}

/// [msg] 显示小部件
/// [text] 显示文本
/// [toast] -> [showNotification]->[showOverlay]
OverlayEntry? toastBlur({
  Widget? msg,
  Object? text,
  double? bgBlurSigma = kM,
  OverlayPosition position = .center,
  LoadingValueNotifier? loadingInfoNotifier,
  bool maintainBottomViewPadding = true /*是否保持底部的Padding(键盘/导航)*/,
  //--是否使用堆叠样式
  bool useStackStyle = true,
}) => toast(
  msg ?? text?.toString().text(useDefStyle: false),
  bgBlurSigma: bgBlurSigma,
  position: position,
  loadingInfoNotifier: loadingInfoNotifier,
  maintainBottomViewPadding: maintainBottomViewPadding,
  useStackStyle: useStackStyle,
);

/// 顶部全屏toast
/// [black] 背景是否是黑色,影响[background]
///
/// [toastMessage]->[showNotification]->[showOverlay]
OverlayEntry? toastMessage(
  Widget? msg, {
  //--
  Color? background,
  double? bgBlurSigma,
  EdgeInsetsGeometry? padding,
  EdgeInsetsGeometry? margin,
  //--
  OverlayPosition position = .top,
  OverlayAnimate? animate = .scale,
  //--是否使用堆叠样式
  bool useStackStyle = true,
}) => msg == null
    ? null
    : showNotification(
        (context) {
          Widget child = ToastWidget(
            background:
                background ?? GlobalConfig.def.globalTheme.themeWhiteColor,
            elevation: 10,
            bgBlurSigma: bgBlurSigma,
            padding:
                padding ??
                const EdgeInsets.symmetric(horizontal: kXh, vertical: kX),
            margin: margin ?? const EdgeInsets.all(kXh),
            child: msg,
          );
          return child;
        },
        position: position,
        animate: animate ?? .opacity,
      );

/// [toastInfo] -> [toastMessage] -> [showNotification]->[showOverlay]
OverlayEntry? toastInfo(
  String? msg, {
  //-- 图标
  IconData? icon,
  Color? iconColor,
  Widget? iconWidget,
  //--
  Widget? child,
  Color? background,
  EdgeInsetsGeometry? padding,
  EdgeInsetsGeometry? margin,
  //--
  double? bgBlurSigma,
  OverlayPosition position = .top,
  OverlayAnimate? animate = .scale,
  //--
  TextStyle? textStyle,
}) {
  if (msg == null) return null;
  final globalTheme = GlobalConfig.def.globalTheme;
  return toastMessage(
    child ??
        LastExtendRow(
          crossAxisAlignment: .center,
          mainAxisSize: .min,
          lastExtend: true,
          children: [
            iconWidget ??
                Icon(
                  icon ?? Icons.info_outline,
                  color: iconColor /*GlobalConfig.def.themeData.primaryColor*/,
                ),
            //间隙
            Empty.width(8),
            Text(
              msg,
              style:
                  textStyle ??
                  globalTheme.textGeneralStyle.copyWith(
                    color: $darkOr(
                      globalTheme.whiteColor,
                      globalTheme.themeWhiteColor,
                    ),
                  ),
            ),
            /*Text(
              msg,
              maxLines: 1,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
            )*/
            /*.expanded(), 不使用`expanded`无法换行*/
          ],
        ),
    background: background ?? globalTheme.blackBgColor.withValues(alpha: 0.8),
    position: position,
    bgBlurSigma: bgBlurSigma,
    padding: padding,
    margin: margin,
    animate: animate,
  );
}

/// 黑色模式下的[toastInfo]方法
OverlayEntry? toastInfoBlack(
  String? msg, {
  //-- 图标
  IconData? icon = Icons.info,
  Color? iconColor,
  Widget? iconWidget,
  //--
  Widget? child,
  Color? background,
  EdgeInsetsGeometry? padding,
  EdgeInsetsGeometry? margin,
  //--
  OverlayPosition position = .top,
  OverlayAnimate? animate = .scale,
}) => toastInfo(
  msg,
  padding: padding,
  margin: margin,
  background: background,
  icon: icon,
  iconColor: iconColor ?? GlobalConfig.def.globalTheme.accentColor,
  iconWidget: iconWidget,
  child: child,
  bgBlurSigma: kM,
  position: position,
  animate: animate,
);

//---

/// 显示一个简单的通知
/// [showNotification]->[showOverlay]的简单封装
OverlayEntry? showSimpleNotification(
  Widget content, {

  /// 通知的背景颜色
  Color? background,

  /// 高度,决定阴影
  double elevation = 16,

  /// 显示的位置
  OverlayPosition position = .top,

  /// 显示的动画
  OverlayAnimate? animate,

  /// 滑动删除的方向
  DismissDirection? slideDismissDirection = .horizontal,

  //---ListTile---

  /// See more [ListTile.leading].
  Widget? leading,

  /// See more [ListTile.subtitle].
  Widget? subtitle,

  /// See more [ListTile.trailing].
  Widget? trailing,

  /// See more [ListTile.contentPadding].
  EdgeInsetsGeometry? contentPadding,
}) {
  final stateKey = GlobalKey<OverlayAnimatedState>();
  final dismissDirection = slideDismissDirection ?? .none;

  //判断背景颜色是否是亮色, 亮色用默认的文本图标颜色
  final isLight = background?.isLight ?? false;
  final textColor = isLight ? null : Colors.white;
  final iconColor = isLight ? null : Colors.white;

  Widget child = SafeArea(
    top: true,
    child: ListTile(
      iconColor: iconColor,
      textColor: textColor,
      title: content,
      leading: leading,
      subtitle: subtitle,
      trailing: trailing,
      contentPadding: contentPadding,
    ),
  );
  child = Material(
    color:
        background ??
        GlobalConfig.def.themeData?.colorScheme.secondary ??
        GlobalConfig.def.globalTheme.whiteBgColor,
    elevation: elevation,
    child: child,
  );
  if (dismissDirection != DismissDirection.none) {
    child = _SlideDismissible(
      direction: dismissDirection,
      key: ValueKey(stateKey),
      overlayAnimatedStateKey: stateKey,
      child: child,
    );
  }
  return showNotification(
    (context) {
      return child;
    },
    position: position,
    animate: animate,
  );
}

/// 显示一个通知
/// [showNotification]->[showOverlay]的简单封装
OverlayEntry? showNotification(
  WidgetBuilder builder, {
  Duration? duration = kNotificationDuration,
  Duration? animationDuration,
  Duration? reverseAnimationDuration,
  Key? key,
  GlobalKey<OverlayAnimatedState>? overlayStateKey,
  OverlayPosition position = .center,
  OverlayAnimate? animate,
  BuildContext? context,
  LoadingValueNotifier? loadingInfoNotifier,
  VoidCallback? onRemoveAction,
}) {
  return showOverlay(
    (entry, state, context, progress) {
      Widget content;
      OverlayAnimate anim;
      if (animate == null) {
        switch (position) {
          case .top:
            anim = .topSlide;
            break;
          case .center:
            anim = .opacity;
            break;
          case .bottom:
            anim = .bottomSlide;
            break;
        }
      } else {
        anim = animate;
      }

      if (anim == .topSlide) {
        content = TopSlideNotification(builder: builder, progress: progress);
      } else if (anim == .opacity) {
        content = OpacityNotification(builder: builder, progress: progress);
      } else if (anim == .bottomSlide) {
        content = BottomSlideNotification(builder: builder, progress: progress);
      } else if (anim == .scale) {
        content = ScaleNotification(builder: builder, progress: progress);
      } else {
        content = builder(context);
      }

      Alignment alignment;
      if (position == .center) {
        alignment = .center;
      } else if (position == .top) {
        alignment = .topCenter;
      } else if (position == .bottom) {
        alignment = .bottomCenter;
      } else {
        alignment = .center;
      }
      return Align(alignment: alignment, child: content);
    },
    duration: duration,
    animationDuration: animationDuration,
    reverseAnimationDuration: reverseAnimationDuration,
    key: key,
    overlayStateKey: overlayStateKey,
    context: context,
    curve: animate == .scale ? Curves.easeOutBack : null,
    loadingInfoNotifier: loadingInfoNotifier,
    onRemoveAction: onRemoveAction,
  );
}

/// 全局显示一个[OverlayEntry]
/// - [curve] 动画曲线/差值器
///
/// - [OverlayState]
/// - [Overlay.of]
/// - [GlobalConfig.findOverlayState]
///
/// - [Navigator.of]
/// - [NavigatorState.overlay]
OverlayEntry? showOverlay(
  OverlayEntryAnimatedWidgetBuilder builder, {
  BuildContext? context,
  Curve? curve,
  Duration? duration,
  Key? key,
  GlobalKey<OverlayAnimatedState>? overlayStateKey,
  Duration? animationDuration,
  Duration? reverseAnimationDuration,
  LoadingValueNotifier? loadingInfoNotifier,
  VoidCallback? onRemoveAction,
}) {
  OverlayState? overlayState;
  if (context == null) {
    if (GlobalConfig.def.globalAppContext != null) {
      try {
        overlayState = Overlay.of(GlobalConfig.def.globalAppContext!);
      } catch (e) {
        assert(() {
          l.w(e);
          //debugger();
          return true;
        }());
      }
    }
    if (overlayState == null) {
      if (isSchedulerPhase) {
        assert(() {
          debugPrint('界面正在调度中,请稍后重试.');
          return true;
        }());
      } else {
        GlobalConfig.def.globalTopContext?.eachVisitChildElements((
          element,
          depth,
          childIndex,
        ) {
          if (element.widget is Overlay) {
            overlayState =
                (element as StatefulElement?)?.state as OverlayState?;
            return false;
          }
          return true;
        });
      }
    }
    //Overlay
  } else {
    overlayState = Overlay.of(context);
  }
  if (overlayState == null) {
    assert(() {
      debugPrint('overlayState is null, dispose this call');
      return true;
    }());
    return null;
  }
  context ??= GlobalConfig.def.globalTopContext;
  if (context == null) {
    assert(() {
      debugPrint('context is null, dispose this call');
      return true;
    }());
    return null;
  }
  final overlayKey = key ?? UniqueKey();
  final stateKey = overlayStateKey ?? GlobalKey<OverlayAnimatedState>();

  OverlayEntry? entry;
  entry = OverlayEntry(
    builder: (context) {
      return KeyedSubtree(
        key: key,
        child: OverlayAnimated(
          key: stateKey,
          builder: (context, progress) => builder(
            entry!,
            stateKey.currentState as OverlayAnimatedState,
            context,
            progress,
          ),
          curve: curve,
          animationDuration: animationDuration ?? kNotificationSlideDuration,
          reverseAnimationDuration:
              reverseAnimationDuration ?? kNotificationSlideDuration,
          duration: duration ?? Duration.zero,
          overlayKey: overlayKey,
          loadingInfoNotifier: loadingInfoNotifier,
          onRemoveAction: onRemoveAction,
        ),
      ).material(type: MaterialType.transparency /*浮窗不拦截手势*/);
    },
  );

  GlobalConfig.of(context).addOverlayEntry(entry, key: overlayKey);
  postFrameCallbackIfNeed((_) {
    overlayState?.insert(entry!);
  });
  return entry;
}
