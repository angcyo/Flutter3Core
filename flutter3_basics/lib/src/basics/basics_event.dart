part of '../../flutter3_basics.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @since 2024/01/30
///

/// 按键事件处理
/// [HardwareKeyboard]
/// [HardwareKeyboard.instance]

/// [LogicalKeyboardKey.control]
/// [LogicalKeyboardKey.controlLeft]
/// [LogicalKeyboardKey.controlRight]
///
/// 是否是控制按键
/// Windows: Ctrl
/// macOs: control
/// Linux: Ctrl
/// [HardwareKeyboard.isControlPressed]
bool get isCtrlPressed => isKeyPressed(
  key: LogicalKeyboardKey.control,
  keys: [LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.controlRight],
);

/// 是否是选项按键
/// Windows: Alt
/// macOs: option
/// Linux: Alt
/// [HardwareKeyboard.isAltPressed]
bool get isAltPressed => isKeyPressed(
  key: LogicalKeyboardKey.alt,
  keys: [LogicalKeyboardKey.altLeft, LogicalKeyboardKey.altRight],
);

/// 是否是meta按键
/// Windows: Windows
/// macOs: command
/// Linux: ...
/// [HardwareKeyboard.isMetaPressed]
bool get isMetaPressed => isKeyPressed(
  key: LogicalKeyboardKey.meta,
  keys: [LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.metaRight],
);

/// [HardwareKeyboard.isShiftPressed]
bool get isShiftPressed => isKeyPressed(
  key: LogicalKeyboardKey.shift,
  keys: [LogicalKeyboardKey.shiftLeft, LogicalKeyboardKey.shiftRight],
);

/// 空格按键是否按下
bool get isSpacePressed => isKeyPressed(key: LogicalKeyboardKey.space);

/// 指定的按键, 任意按键是否按下
bool isKeyPressed({
  KeyboardKey? key,
  List<KeyboardKey>? keys,
  //--
  Set<LogicalKeyboardKey>? logicalPressedKeys,
  Set<PhysicalKeyboardKey>? physicalPressedKeys,
  bool matchKeyCount = false,
}) {
  if (key != null) {
    if (key is LogicalKeyboardKey) {
      return isLogicalKeyPressed(
        [key],
        pressedKeys: logicalPressedKeys,
        matchKeyCount: matchKeyCount,
      );
    }
    if (key is PhysicalKeyboardKey) {
      return isPhysicalKeyPressed(
        [key],
        pressedKeys: physicalPressedKeys,
        matchKeyCount: matchKeyCount,
      );
    }
    return false;
  }
  if (isNil(keys)) {
    return true;
  }
  return isLogicalKeyPressed(
        keys!.filterLogicalKeysPressed,
        pressedKeys: logicalPressedKeys,
        matchKeyCount: matchKeyCount,
      ) &&
      isPhysicalKeyPressed(
        keys!.filterPhysicalKeysPressed,
        pressedKeys: physicalPressedKeys,
        matchKeyCount: matchKeyCount,
      );
}

/// 所有的逻辑按键是否都按下
/// - [matchKeyCount] 是否要匹配按键的数量
bool isLogicalKeyPressed(
  Iterable<LogicalKeyboardKey>? keys, {
  Set<LogicalKeyboardKey>? pressedKeys,
  bool matchKeyCount = false,
}) {
  final keyboard = HardwareKeyboard.instance;
  final logicalKeysPressed = pressedKeys ?? keyboard.logicalKeysPressed;
  bool result =
      isNil(keys) ||
      keys?.every((key) {
            if (key == LogicalKeyboardKey.control) {
              return logicalKeysPressed.containsAny(<LogicalKeyboardKey>{
                LogicalKeyboardKey.control,
                LogicalKeyboardKey.controlLeft,
                LogicalKeyboardKey.controlRight,
              });
            }
            if (key == LogicalKeyboardKey.alt) {
              return logicalKeysPressed.containsAny(<LogicalKeyboardKey>{
                LogicalKeyboardKey.alt,
                LogicalKeyboardKey.altLeft,
                LogicalKeyboardKey.altRight,
              });
            }
            if (key == LogicalKeyboardKey.meta) {
              return logicalKeysPressed.containsAny(<LogicalKeyboardKey>{
                LogicalKeyboardKey.meta,
                LogicalKeyboardKey.metaLeft,
                LogicalKeyboardKey.metaRight,
              });
            }
            if (key == LogicalKeyboardKey.shift) {
              return logicalKeysPressed.containsAny(<LogicalKeyboardKey>{
                LogicalKeyboardKey.shift,
                LogicalKeyboardKey.shiftLeft,
                LogicalKeyboardKey.shiftRight,
              });
            }
            return pressedKeys == null
                ? HardwareKeyboard.instance.isLogicalKeyPressed(key)
                : pressedKeys.contains(key);
          }) ==
          true;
  if (matchKeyCount) {
    result = result && keys?.length == logicalKeysPressed.length;
  }
  return result;
}

/// 所有的物理按键是否都按下
bool isPhysicalKeyPressed(
  Iterable<PhysicalKeyboardKey>? keys, {
  Set<PhysicalKeyboardKey>? pressedKeys,
  bool matchKeyCount = false,
}) {
  final keyboard = HardwareKeyboard.instance;
  final physicalKeysPressed = pressedKeys ?? keyboard.physicalKeysPressed;
  bool result =
      isNil(keys) ||
      keys?.every((key) => physicalKeysPressed.contains(key)) == true;
  if (matchKeyCount) {
    result = result && keys?.length == physicalKeysPressed.length;
  }
  return result;
}

/// 是否是相同的按键
bool isSameLogicalKey(KeyboardKey? key1, KeyboardKey? key2) {
  if (key1 == null || key2 == null) {
    return false;
  }
  if (key1 == key2) {
    return true;
  }
  if (key1.isControlKey && key2.isControlKey) {
    return true;
  }
  if (key1.isAltKey && key2.isAltKey) {
    return true;
  }
  if (key1.isMetaKey && key2.isMetaKey) {
    return true;
  }
  return false;
}

/// 指定的按键, 是否都按下
bool isKeysPressedAll(
  List<KeyboardKey>? keys, {
  bool matchKeyCount = true,
  bool def = false,
  //--
  Set<LogicalKeyboardKey>? logicalPressedKeys,
  Set<PhysicalKeyboardKey>? physicalPressedKeys,
}) => isNil(keys)
    ? def
    : matchKeyCount
    ? (keys!.length == pressedKeyCount &&
          keys.all(
            (key) => isKeyPressed(
              key: key,
              logicalPressedKeys: logicalPressedKeys,
              physicalPressedKeys: physicalPressedKeys,
            ),
          ))
    : keys!.all(
        (key) => isKeyPressed(
          key: key,
          logicalPressedKeys: logicalPressedKeys,
          physicalPressedKeys: physicalPressedKeys,
        ),
      );

extension KeyboardKeyIterableEx on Iterable<KeyboardKey> {
  Iterable<LogicalKeyboardKey> get filterLogicalKeysPressed =>
      whereType<LogicalKeyboardKey>().cast<LogicalKeyboardKey>();

  Iterable<PhysicalKeyboardKey> get filterPhysicalKeysPressed =>
      whereType<PhysicalKeyboardKey>().cast<PhysicalKeyboardKey>();
}

/// 当前有多少按键被按下
int get pressedKeyCount => HardwareKeyboard.instance.logicalKeysPressed.length;

//--

/// 手势事件回调
/// - [PointerEvent.localPosition] 鼠标在当前box上的坐标
typedef PointerAction = void Function(PointerEvent event);

/// 手势事件回调
/// - [RenderBox.size] box的大小
/// - [PointerEvent.localPosition] 鼠标在当前box上的坐标
typedef BoxPointerAction =
    void Function(RenderBox renderBox, PointerEvent event);

/// 手指移动多少距离时, 视为移动
/// [kTouchSlop] 18.0
@dp
const double kTouchMoveSlop = 5;

extension LogicalKeyboardKeyEx on KeyboardKey {
  bool get isControlKey =>
      this == LogicalKeyboardKey.control ||
      this == LogicalKeyboardKey.controlLeft ||
      this == LogicalKeyboardKey.controlRight;

  bool get isAltKey =>
      this == LogicalKeyboardKey.alt ||
      this == LogicalKeyboardKey.altLeft ||
      this == LogicalKeyboardKey.altRight;

  bool get isMetaKey =>
      this == LogicalKeyboardKey.meta ||
      this == LogicalKeyboardKey.metaLeft ||
      this == LogicalKeyboardKey.metaRight;

  bool get isShiftKey =>
      this == LogicalKeyboardKey.shift ||
      this == LogicalKeyboardKey.shiftLeft ||
      this == LogicalKeyboardKey.shiftRight;

  bool get isModifier => isControlKey || isAltKey || isMetaKey || isShiftKey;
}

/// - [PointerEvent.buttons]
extension EventIntEx on int {
  /// 是否是鼠标左键
  bool get isMouseLeft => (this & kPrimaryMouseButton) == kPrimaryMouseButton;

  /// 是否是鼠标右键
  bool get isMouseRight =>
      (this & kSecondaryMouseButton) == kSecondaryMouseButton;

  /// 是否是鼠标中键,
  bool get isMouseMiddle => (this & kMiddleMouseButton) == kMiddleMouseButton;
}

extension PointerEventEx on PointerEvent {
  double get x => localPosition.dx;

  double get y => localPosition.dy;

  /// 是否是手指类型事件
  /// [isMouseEventKind]
  /// [isTouchEventKind]
  /// [isTrackpadEventKind]
  bool get isTouchEventKind => kind == PointerDeviceKind.touch;

  /// 是否是触控板/托盘类型事件
  /// [isMouseEventKind]
  /// [isTouchEventKind]
  /// [isTrackpadEventKind]
  bool get isTrackpadEventKind => kind == PointerDeviceKind.trackpad;

  /// 是否是手指操作相关事件
  /// - [isPanPointerEvent]
  /// - [isTouchPointerEvent]
  bool get isTouchPointerEvent =>
      synthesized == false /*非合成的事件*/ &&
      (isPointerDown || isPointerMove || isPointerFinish);

  /// 是否是非有效的操作事件
  bool get isInvalidEvent => synthesized || isPointerHover;

  /// 是否是普通Touch事件
  bool get isNormalTouchEvent =>
      isPointerDown || isPointerMove || isPointerUp || isPointerCancel;

  /// 是否是按下事件
  bool get isPointerDown => this is PointerDownEvent;

  /// 是否是移动事件
  bool get isPointerMove => this is PointerMoveEvent;

  /// 是否是抬起事件
  bool get isPointerUp => this is PointerUpEvent;

  /// 是否是取消事件
  bool get isPointerCancel => this is PointerCancelEvent;

  /// 是否是鼠标悬停事件
  bool get isPointerHover => this is PointerHoverEvent;

  /// 是否完成
  bool get isPointerFinish => isPointerUp || isPointerCancel;

  /// 移动是否超过阈值.
  /// 当前的事件与[other]之间, 是否超过了指定的移动阈值
  bool isMoveExceed(Offset? other, [double threshold = kTouchMoveSlop]) {
    if (other == null) {
      return false;
    }
    return (localPosition.dx - other.dx).abs() >= threshold ||
        (localPosition.dy - other.dy).abs() >= threshold;
  }

  //-- mouse event

  /// 鼠标按下的按钮记录, 因为鼠标弹起时, 按钮记录会重置为0, 所以需要记录一下
  static var _mouseDownButtons = 0;

  /// 保存鼠标按下的按钮记录
  /// [_mouseDownButtons]
  bool get _saveMouseDownButtons {
    if (isMouseEventKind && (isPointerDown || isPointerMove)) {
      _mouseDownButtons = buttons;
    }
    return true;
  }

  /// 是否是鼠标事件
  /// [isMouseEventKind]
  /// [isTouchEventKind]
  /// [isTrackpadEventKind]
  bool get isMouseEventKind => kind == .mouse;

  /// 是否是鼠标左键
  bool get isMouseLeftEvent =>
      _saveMouseDownButtons && isMouseEventKind && buttons.isMouseLeft;

  /// 是否是鼠标左键按下, 只有在[PointerDownEvent]时才能确定
  bool get isMouseLeftDown => isMouseLeftEvent && isPointerDown;

  bool get isMouseLeftUp =>
      _saveMouseDownButtons &&
      isMouseEventKind &&
      _mouseDownButtons.isMouseLeft &&
      isPointerUp;

  /// 是否是鼠标右键
  bool get isMouseRightEvent =>
      _saveMouseDownButtons && isMouseEventKind && buttons.isMouseRight;

  /// 是否是鼠标右键按下, 只有在[PointerDownEvent]时才能确定
  bool get isMouseRightDown => isMouseRightEvent && isPointerDown;

  bool get isMouseRightUp =>
      _saveMouseDownButtons &&
      isMouseEventKind &&
      _mouseDownButtons.isMouseRight &&
      isPointerUp;

  /// 是否是鼠标中键按下, 只有在[PointerDownEvent]时才能确定
  bool get isMouseMiddleDown =>
      _saveMouseDownButtons &&
      isMouseEventKind &&
      buttons.isMouseMiddle &&
      isPointerDown;

  bool get isMouseMiddleUp =>
      _saveMouseDownButtons &&
      isMouseEventKind &&
      _mouseDownButtons.isMouseMiddle &&
      isPointerUp;

  /// 鼠标滚动事件[_TransformedPointerScrollEvent]
  bool get isMouseScrollEvent => this is PointerScrollEvent;

  /// [PointerScrollEvent]事件的鼠标当前滚动量
  /// 在使用的时候通常需要取反
  Offset get mouseScrollDelta => this is PointerScrollEvent
      ? (this as PointerScrollEvent).scrollDelta
      : Offset.zero;

  //-- trackpad event

  /// 是否是触控板事件
  /// - [isPanPointerEvent]
  /// - [isTouchPointerEvent]
  bool get isPanPointerEvent =>
      isPanZoomStart || isPanZoomUpdate || isPanZoomEnd;

  /// [PointerPanZoomStartEvent]
  /// [PointerPanZoomUpdateEvent]
  /// [PointerPanZoomEndEvent]
  bool get isPanZoomStart => this is PointerPanZoomStartEvent;

  /// [PointerPanZoomUpdateEvent.pan] 从开始到结束的偏移量
  /// [PointerPanZoomUpdateEvent.panDelta] 偏移增量
  ///
  /// [PointerPanZoomUpdateEvent.scale] 从开始到结束的缩放比例
  /// [PointerPanZoomUpdateEvent.rotation] 从开始到结束的旋转弧度
  ///
  bool get isPanZoomUpdate => this is PointerPanZoomUpdateEvent;

  double get panScale => this is PointerPanZoomUpdateEvent
      ? (this as PointerPanZoomUpdateEvent).scale
      : 1.0;

  bool get isPanZoomEnd => this is PointerPanZoomEndEvent;

  bool get isPanFinish =>
      isPanZoomEnd || this is PointerScrollInertiaCancelEvent;
}

extension KeyEventEx on KeyEvent {
  bool get isKeyDown => this is KeyDownEvent;

  bool get isKeyRepeat => this is KeyRepeatEvent;

  bool get isKeyDownOrRepeat => isKeyDown || isKeyRepeat;

  bool get isKeyUp => this is KeyUpEvent;

  /// 是否是Tab键
  bool get isTabKey => isKeyboardKey(LogicalKeyboardKey.tab);

  /// 是否是回车键
  bool get isEnterKey => isKeyboardKey(LogicalKeyboardKey.enter);

  /// 是否是空格键
  bool get isSpaceKey => isKeyboardKey(LogicalKeyboardKey.space);

  /// 是否是Esc键
  bool get isEscKey => isKeyboardKey(LogicalKeyboardKey.escape);

  /// 是否是退格键
  bool get isBackKey => isKeyboardKey(LogicalKeyboardKey.backspace);

  /// 是否是Ctrl键
  bool get isCtrlKey => isKeyboardKey(LogicalKeyboardKey.control);

  /// 是否是Alt键
  bool get isAltKey => isKeyboardKey(LogicalKeyboardKey.alt);

  /// 是否是Shift键
  bool get isShiftKey => isKeyboardKey(LogicalKeyboardKey.shift);

  /// 是否是Meta键
  bool get isMetaKey => isKeyboardKey(LogicalKeyboardKey.meta);

  /// 是否是修饰键
  bool get isModifierKey => isCtrlKey || isAltKey || isShiftKey || isMetaKey;

  /// 是否是左箭头
  bool get isLeftArrowKey => isKeyboardKey(LogicalKeyboardKey.arrowLeft);

  /// 是否是右箭头
  bool get isRightArrowKey => isKeyboardKey(LogicalKeyboardKey.arrowRight);

  /// 是否是上箭头
  bool get isUpArrowKey => isKeyboardKey(LogicalKeyboardKey.arrowUp);

  /// 是否是下箭头
  bool get isDownArrowKey => isKeyboardKey(LogicalKeyboardKey.arrowDown);

  /// 数字按键对应的数字
  int? get number => character?.toIntOrNull();

  /// 是否是数字键
  bool get isDigitKey => isNumberKey;

  /// 是否是数字键
  bool get isNumberKey =>
      logicalKey == LogicalKeyboardKey.digit1 ||
      logicalKey == LogicalKeyboardKey.digit2 ||
      logicalKey == LogicalKeyboardKey.digit3 ||
      logicalKey == LogicalKeyboardKey.digit4 ||
      logicalKey == LogicalKeyboardKey.digit5 ||
      logicalKey == LogicalKeyboardKey.digit6 ||
      logicalKey == LogicalKeyboardKey.digit7 ||
      logicalKey == LogicalKeyboardKey.digit8 ||
      logicalKey == LogicalKeyboardKey.digit9 ||
      logicalKey == LogicalKeyboardKey.digit0;

  /// 是否是+-键
  bool get isPlusMinusKey =>
      logicalKey == LogicalKeyboardKey.equal ||
      logicalKey == LogicalKeyboardKey.minus;

  /// 是否是小数点
  bool get isDotKey => logicalKey == LogicalKeyboardKey.period;

  /// 是否是指定的按键
  /// - [PhysicalKeyboardKey]
  /// - [LogicalKeyboardKey]
  bool isKeyboardKey(KeyboardKey? key) {
    if (key is LogicalKeyboardKey) {
      if (key == LogicalKeyboardKey.control) {
        return logicalKey == LogicalKeyboardKey.controlLeft ||
            logicalKey == LogicalKeyboardKey.controlRight;
      }
      if (key == LogicalKeyboardKey.alt) {
        return logicalKey == LogicalKeyboardKey.altLeft ||
            logicalKey == LogicalKeyboardKey.altRight;
      }
      if (key == LogicalKeyboardKey.shift) {
        return logicalKey == LogicalKeyboardKey.shiftLeft ||
            logicalKey == LogicalKeyboardKey.shiftRight;
      }
      if (key == LogicalKeyboardKey.meta) {
        return logicalKey == LogicalKeyboardKey.metaLeft ||
            logicalKey == LogicalKeyboardKey.metaRight;
      }
      return key == logicalKey;
    }
    return key == physicalKey;
  }
}

/// 事件处理
///
/// - [PointerDispatchMixin]
/// - [IHandlePointerEventMixin]
mixin IHandlePointerEventMixin {
  /// 是否要激活手势事件处理, 需要在外层判断此属性的处理逻辑
  /// [PointerDispatchMixin]
  bool enableEventHandled = true;

  /// 是否是第一个手指按下
  bool get isFirstEventDown => firstDownEvent != null;

  /// 是否是第一个手指事件
  /// - [isFirstPointerEvent]
  int? firstEventPointer;

  /// 第一个手指按下事件
  PointerEvent? firstDownEvent;
  PointerEvent? firstMoveEvent;

  /// 最后一个有效的手指移动事件
  /// - 自定义处理
  PointerEvent? lastMoveEvent;

  //--

  /// 第一个手指按下位置
  Offset? firstDownPosition;

  /// 第一个手指移动位置
  Offset? firstMovePosition;

  /// 第一个手指每次[PointerMoveEvent]事件的移动距离
  Offset firstMoveOffset = Offset.zero;

  /// 第一个手指相对于[firstDownEvent]事件的移动距离
  Offset firstDownMoveOffset = Offset.zero;

  //--

  /// 标记, 第一个手指的事件是否在指定目标按下, 会在up/cancel时, 自动重置为false
  /// - 自定义flag
  @flagProperty
  bool isFirstEventDownInTarget = false;

  /// 标记, 第一个手指的事件是否处理了, 会在下次down时, 自动重置为false
  /// - 自定义flag
  @flagProperty
  bool isFirstEventHandled = false;

  /// 是否临时忽略处理事件, 请在手势抬起/取消时, 重置为false
  @flagProperty
  bool ignoreEventHandle = false;

  /// 获取事件位置, 可以映射变换
  @overridePoint
  Offset getHandlePointerEventPosition(PointerEvent event) =>
      event.localPosition;

  /// 开始派发事件, 一定会调用
  @entryPoint
  void dispatchPointerEvent(PointerDispatchMixin dispatch, PointerEvent event) {
    if (event is PointerDownEvent) {
      if (firstDownEvent == null) {
        firstEventPointer = event.pointer;
        isFirstEventHandled = false;
        firstDownEvent = event;
        firstMoveEvent = event;
        firstDownPosition = getHandlePointerEventPosition(event);
        dispatchFirstPointerEvent(dispatch, event);
      }
    } else {
      final firstDownEvent = this.firstDownEvent;
      if (firstDownEvent != null && isFirstPointerEvent(dispatch, event)) {
        if (event is PointerMoveEvent) {
          firstMovePosition = getHandlePointerEventPosition(event);
          firstMoveOffset =
              firstMovePosition! -
              getHandlePointerEventPosition(firstMoveEvent ?? event);
          firstDownMoveOffset = firstMovePosition! - firstDownPosition!;
          firstMoveEvent = event;
        }
        dispatchFirstPointerEvent(dispatch, event);
        if (event is PointerUpEvent) {
          //ignoreHandle = false; //请手动重置
          this.firstDownEvent = null;
          firstMoveEvent = null;
          isFirstEventDownInTarget = false;
        }
      }
      if (event is PointerCancelEvent) {
        //取消事件
        this.firstDownEvent = null;
        firstMoveEvent = null;
        isFirstEventDownInTarget = false;
      }
    }
  }

  /// 询问, 是否要拦截事件, 如果返回true, 则[onPointerEvent]执行, 并中断继续派发事件
  @property
  bool interceptPointerEvent(
    PointerDispatchMixin dispatch,
    PointerEvent event,
  ) {
    if (isFirstPointerEvent(dispatch, event)) {
      return onInterceptFirstPointerEvent(dispatch, event);
    }
    return false;
  }

  /// 处理事件, 返回true表示事件被处理了, 否则继续派发事件
  @property
  bool onPointerEvent(PointerDispatchMixin dispatch, PointerEvent event) {
    if (isFirstPointerEvent(dispatch, event)) {
      return onFirstPointerEvent(dispatch, event);
    }
    return false;
  }

  /// 当执行了回调[onPointerEvent]后, [ignoreEventHandle]被设为[true]时回调
  /// [ignoreEventHandle]
  ///
  /// [PointerDispatchMixin.handleDispatchEvent]中驱动
  @property
  void onIgnorePointerEvent(
    PointerDispatchMixin dispatch,
    PointerEvent event,
  ) {}

  //---

  /// 只回调第一个点的事件
  /// - [dispatchPointerEvent] 驱动
  void dispatchFirstPointerEvent(
    PointerDispatchMixin dispatch,
    PointerEvent event,
  ) {}

  /// 只回调第一个点的事件
  /// - [interceptPointerEvent] 驱动
  bool onInterceptFirstPointerEvent(
    PointerDispatchMixin dispatch,
    PointerEvent event,
  ) => false;

  /// 只回调第一个点的事件
  /// - [onPointerEvent] 驱动
  bool onFirstPointerEvent(PointerDispatchMixin dispatch, PointerEvent event) =>
      false;

  //---

  /// 是否是第一个手指的事件
  bool isFirstPointerEvent(PointerDispatchMixin dispatch, PointerEvent event) =>
      firstEventPointer == event.pointer;

  /// 第一个手指, 移动的距离是否超过指定的阈值
  bool isFirstMoveExceed([double threshold = kTouchSlop]) {
    if (firstDownEvent == null || firstMoveEvent == null) return false;
    return firstDownEvent?.isMoveExceed(
          firstMoveEvent!.localPosition,
          threshold,
        ) ==
        true;
  }
}

/// 指针事件派发
///
/// [handleDispatchEvent]->将事件派发给[IHandlePointerEventMixin]
///                      1:[IHandlePointerEventMixin.dispatchPointerEvent]
///                      2:[IHandlePointerEventMixin.interceptPointerEvent]
///                      3:[IHandlePointerEventMixin.onPointerEvent]
///
mixin PointerDispatchMixin {
  /// 是否临时忽略派发事件, 在 up / cancel 时重置
  /// - [ignoreDispatchPointerEvent] 调用此方法控制
  bool ignorePointerEventDispatch = false;

  /// 事件处理客户端列表
  Set<IHandlePointerEventMixin> handleEventClientList = {};

  /// 当前事件处理被此目标拦截
  IHandlePointerEventMixin? interceptHandleTarget;

  /// N个手指对应的事件
  Map<int, PointerEvent> pointerMap = {};

  /// 指定的手势, 是否要忽略处理
  Map<int, bool> ignorePointerMap = {};

  /// 当前按下的手指数量
  int get pointerCount => pointerMap.length;

  /// 派发事件, 入口点
  /// 事件分发到[handleEventClientList]客户端中
  /// [isIgnorePointer]
  /// [ignoreHandlePointer]
  /// @return 返回事件是否被处理了
  @entryPoint
  bool handleDispatchEvent(PointerEvent event) {
    if (isIgnorePointer(event)) {
      if (event.isPointerFinish) {
        ignoreHandlePointer(event, false);
        _handlePointerFinish(event);
      }
      return false;
    }
    //debugger(when: event.isPointerFinish);

    if (event.isNormalTouchEvent) {
      //非合成的事件
      pointerMap[event.pointer] = event;
      /*l.w(
        "${classHash()} 记录手势[${event.pointer}] ${event.classHash()} :${pointerMap.length}",
      );*/
    }

    bool handled = false;
    if (!ignorePointerEventDispatch) {
      final clientList = handleEventClientList
          .where((e) => !ignoreClientHandlePointer(e, event))
          .clone();

      //1:dispatchPointerEvent
      for (final element in clientList) {
        element.dispatchPointerEvent(this, event);
      }

      //2:interceptPointerEvent
      if (interceptHandleTarget != null &&
          !interceptHandleTarget!.ignoreEventHandle) {
        if (interceptHandleTarget!.ignoreEventHandle) {
          //拦截器, 忽略了手势处理
          handled = true;
        } else {
          handled = interceptHandleTarget!.onPointerEvent(this, event);
          assert(() {
            if (event.isPointerDown) {
              l.v(
                "手势(PointerDown)被拦截的目标处理[$handled]->${interceptHandleTarget.runtimeType}",
              );
            }
            return true;
          }());
        }
      } else {
        for (final element in clientList) {
          if (element.interceptPointerEvent(this, event)) {
            //debugger();
            interceptHandleTarget = element;
            assert(() {
              if (event.isPointerDown) {
                l.v(
                  "手势(PointerDown)被新拦截目标->${interceptHandleTarget.runtimeType}",
                );
              }
              return true;
            }());
            if (!element.ignoreEventHandle) {
              handled = element.onPointerEvent(this, event);
              assert(() {
                if (event.isPointerDown) {
                  l.v(
                    "手势(PointerDown)被新目标处理[$handled]->${interceptHandleTarget.runtimeType}",
                  );
                }
                return true;
              }());
              break;
            }
          }
        }
        if (interceptHandleTarget != null && handled) {
          //事件被拦截, 而且处理了, 则其他接收器发送取消事件
          final cancelEvent = createPointerCancelEvent(event);
          for (var element in clientList) {
            if (element != interceptHandleTarget) {
              //--dispatch
              element.dispatchPointerEvent(this, cancelEvent);
              //--
              element.onPointerEvent(this, cancelEvent);
            }
          }
        }
        if (interceptHandleTarget == null || !handled) {
          //3:onPointerEvent
          for (final element in clientList) {
            if (!element.ignoreEventHandle) {
              handled = element.onPointerEvent(this, event);
              /*assert(() {
              if (event.isPointerDown) {
                l.v("手势(PointerDown)分发轮询处理[$handled]->${element
                    .runtimeType}");
              }
              return true;
            }());*/
              if (element.ignoreEventHandle) {
                //此时忽略了, 则其他接收器发送取消事件
                element.onIgnorePointerEvent(this, event);
              }
            }
            if (handled) break;
          }
        }
      }
    }

    //4:last
    if (event.isPointerFinish) {
      _handlePointerFinish(event);
    }
    return handled;
  }

  /// 处理手势完成事件
  void _handlePointerFinish(PointerEvent event) {
    //debugger();
    pointerMap.remove(event.pointer);
    /*l.e(
      "${classHash()} 移除手势[${event.pointer}] ${event.classHash()} :${pointerMap.length}",
    );*/
    if (pointerMap.isEmpty) {
      interceptHandleTarget = null;
    }
    ignorePointerEventDispatch = false;
  }

  /// 添加事件处理
  void addHandleEventClient(IHandlePointerEventMixin handleEvent) {
    handleEventClientList.add(handleEvent);
  }

  /// 移除事件处理
  void removeHandleEventClient(IHandlePointerEventMixin handleEvent) {
    handleEventClientList.remove(handleEvent);
  }

  /// 是否忽略了指定手势的处理
  /// [isIgnorePointer]
  /// [ignoreHandlePointer]
  bool isIgnorePointer(PointerEvent event) =>
      ignorePointerMap[event.pointer] == true;

  /// 忽略指定手势的处理
  /// [isIgnorePointer]
  /// [ignoreHandlePointer]
  void ignoreHandlePointer(PointerEvent event, [bool ignore = true]) {
    ignorePointerMap[event.pointer] = ignore;
  }

  /// 是否要忽略当前客户端的手势处理
  /// @return true 忽略客户端
  bool ignoreClientHandlePointer(
    IHandlePointerEventMixin client,
    PointerEvent event,
  ) {
    return !client.enableEventHandled;
  }

  /// - [ignorePointerEventDispatch]
  void ignoreDispatchPointerEvent(PointerEvent event, {bool ignore = true}) {
    if (ignore) {
      final cancelEvent = createPointerCancelEvent(event);
      handleDispatchEvent(cancelEvent);
    }
    ignorePointerEventDispatch = ignore;
  }
}

/// 创建一个取消手势事件
/// [GestureBinding.instance]
/// [GestureBinding.cancelPointer]
PointerCancelEvent createPointerCancelEvent(PointerEvent event) {
  return PointerCancelEvent(
    pointer: event.pointer,
    kind: event.kind,
    device: event.device,
    position: event.position,
    timeStamp: event.timeStamp,
  );
}

/// 手势探测到的类型
enum TouchDetectorType {
  /// 点击事件
  click,

  /// 双击事件
  doubleClick,

  /// 长按事件, 此时手势还未抬起
  longPress,
}

/// 点击/长按事件探测
mixin TouchDetectorMixin {
  //--

  /// 是否要检查长按事件
  @configProperty
  bool checkLongPress = true;

  /// 是否激活移动后的长按检测, 否则移动后就不会检测长按了
  @configProperty
  bool enableMoveLongPress = false;

  /// 是否激活长按保持回调
  /// 激活后, 每隔[loopLongPressDelay]毫秒触发一个长按
  @configProperty
  bool enableLoopLongPress = false;

  /// [enableLoopLongPress]
  @configProperty
  double loopLongPressDelay = 60;

  /// 按下时长超过此值, 视为长按
  @configProperty
  Duration touchLongPressTimeout = kLongPressTimeout;

  /// 长按循环触发器
  @output
  Timer? _loopLongPressTimer;

  //--

  /// 双击事件探测触发的点击次数. 这里可以指定N次触发
  /// - <2: 表示关闭双击检查
  /// - 2: 表示短时间点击2次即触发事件
  @configProperty
  int touchDoubleClickCount = 2;

  /// 是否要检查双击事件
  /// - 关闭双击检查, 点击事件会触发的更快
  bool get checkDoubleClick => touchDoubleClickCount > 1;

  /// 第二次点击抬手时的时间间隔小于此值, 视为双击
  /// - 距离上一次的点击事件不能超过此时, 超过则会重置有效的点击计数
  ///
  /// - [kDoubleTapTimeout]
  /// - [kDoubleTapMinTime]
  @configProperty
  Duration touchDoubleTimeout = Duration(milliseconds: 160);

  /// 上一次有效的手指抬手的时间, null表示还未抬手过
  /// - 双击时, 必须只有一个手势触发. 不支持多个手势下的双击
  /// -
  @output
  int? _lastPointerUpTime;

  /// 已经点击的有效点击次数
  @output
  int _touchDetectorClickCount = 0;

  /// 双击模式下, 点击事件的触发器
  @output
  Timer? _clickDetectorTimer;

  //--

  /// 移动超过此值的点视为无效的点击操作
  @dp
  @configProperty
  double touchDetectorSlop = kTouchSlop;

  /// 第一个按下的手指id
  @tempFlag
  int? _firstDownPointer;

  /// 第一个手指按下的时间, 超过长按检测时间则取消点击事件回调
  @tempFlag
  int? _firstDownTime;

  /// N个手指对应的按下事件
  @output
  final Map<int, PointerEvent> _pointerDownMap = {};

  /// N个手指的长按定时器
  @output
  final Map<int, Timer> _pointerLongTimerMap = {};

  /// 是否是鼠标右键
  @output
  bool isMouseRightDownDetector = false;

  /// 入口方法, 添加手势事件
  @entryPoint
  bool addTouchDetectorPointerEvent(PointerEvent event) {
    bool handle = false;
    final pointer = event.pointer;
    if (_firstDownPointer == null &&
        event.isPointerDown &&
        event.buttons.isMouseLeft /*鼠标左键*/ ) {
      _firstDownPointer = pointer;
      _firstDownTime = nowTime();
    }
    isMouseRightDownDetector = event.isMouseRightDown;
    if (event.isPointerDown && event.buttons.isMouseLeft) {
      _loopLongPressTimer?.cancel();
      _loopLongPressTimer = null;
      _pointerDownMap[pointer] = event;
      if (checkLongPress) {
        _pointerLongTimerMap[pointer] = Timer(touchLongPressTimeout, () {
          _checkLongPress(event);
        });
      }
      if (_pointerDownMap.length > 1) {
        _clearDoubleClickCount();
      }
    } else if (event.isPointerMove) {
      //手势移动一定距离后,移除长按事件探测
      if (event.isMoveExceed(
        _pointerDownMap[pointer]?.localPosition,
        touchDetectorSlop,
      )) {
        _clearLongPress(pointer);
        _clearDoubleClickCount();
        if (checkLongPress && enableMoveLongPress) {
          _pointerDownMap[pointer] = event;
          _pointerLongTimerMap[pointer] = Timer(touchLongPressTimeout, () {
            _checkLongPress(event);
          });
        }
      }
    } else if (event.isPointerUp) {
      //debugger();
      _clearLongPress(pointer);
      if (nowTime() - (_firstDownTime ?? 0) <
          touchLongPressTimeout.inMilliseconds) {
        // 检查点击事件
        handle = _checkClick(event);
      }
    }
    if (event.isPointerFinish) {
      if (isFirstPointer(event)) {
        _firstDownPointer = null;
      }
      _loopLongPressTimer?.cancel();
      _loopLongPressTimer = null;
      _clear(event);
    }
    return handle;
  }

  /// 处理点击/长按事件
  /// [touchType] 事件类型,
  ///  [TouchDetectorType.click] 点击事件
  ///  [TouchDetectorType.longPress] 长按事件
  @overridePoint
  bool onTouchDetectorPointerEvent(
    PointerEvent event,
    TouchDetectorType touchType,
  ) => false;

  /// 当前手指是否是第一个按下的手指
  @api
  bool isFirstPointer(PointerEvent? event) {
    if (event == null) return false;
    return _firstDownPointer == null || _firstDownPointer == event.pointer;
  }

  /// 检查当前的手势, 是否应该触发点击事件
  bool _checkClick(PointerEvent event) {
    bool handle = false;
    final downEvent = _pointerDownMap[event.pointer];
    if (downEvent == null ||
        event.isMoveExceed(downEvent.localPosition, touchDetectorSlop)) {
      //超出了移动范围
      _clearDoubleClickCount();
      return handle;
    }
    if (checkDoubleClick) {
      //双击检查
      _clickDetectorTimer?.cancel();
      //debugger(when: _touchDetectorClickCount > 0);
      final time = nowTime();
      if (_lastPointerUpTime == null ||
          time - _lastPointerUpTime! <= touchDoubleTimeout.inMilliseconds) {
        //第一次点击, 或者有效的点击
        _lastPointerUpTime = time;
        _touchDetectorClickCount++;
      } else {
        //间隔很长, 无效的点击
        _clearDoubleClickCount();
      }

      if (_touchDetectorClickCount >= touchDoubleClickCount) {
        //触发双击事件
        handle = onTouchDetectorPointerEvent(event, .doubleClick);
        _clearDoubleClickCount();
      } else {
        handle = true;
        _clickDetectorTimer = Timer(touchDoubleTimeout, () {
          onTouchDetectorPointerEvent(event, .click);
          _clearDoubleClickCount();
        });
      }
    } else {
      handle = onTouchDetectorPointerEvent(event, .click);
    }
    return handle;
  }

  /// 检查是否需要触发长按事件回调
  bool _checkLongPress(PointerEvent event) {
    final downEvent = _pointerDownMap[event.pointer];
    if (downEvent == null ||
        event.isMoveExceed(downEvent.localPosition, touchDetectorSlop)) {
      //超出了移动范围
      return false;
    }
    final handle = onTouchDetectorPointerEvent(
      event,
      TouchDetectorType.longPress,
    );
    if (enableLoopLongPress) {
      _loopLongPressTimer?.cancel();
      _loopLongPressTimer = null;
      _loopLongPressTimer = Timer.periodic(loopLongPressDelay.milliseconds, (
        timer,
      ) {
        onTouchDetectorPointerEvent(event, TouchDetectorType.longPress);
      });
    }
    _clear(event);
    return handle;
  }

  /// 清理指定手指的数据
  void _clear(PointerEvent event) {
    final pointer = event.pointer;
    _pointerDownMap.remove(pointer);
    _clearLongPress(pointer);
  }

  /// 清理指定手指的长按事件定时器
  void _clearLongPress(int pointer) {
    _pointerLongTimerMap[pointer]?.cancel();
    _pointerLongTimerMap.remove(pointer);
  }

  /// 清理双击点击计数, 这样会重置双击检查
  void _clearDoubleClickCount() {
    _lastPointerUpTime = null;
    _touchDetectorClickCount = 0;
    _clickDetectorTimer?.cancel();
    _clickDetectorTimer = null;
  }
}

/// 双击探测
mixin DoubleTapDetectorMixin {
  /// 双击间隔时间
  /// [kDoubleTapTimeout]
  /// [kDoubleTapMinTime]
  Duration doubleTapTime = kDoubleTapTimeout;

  /// 2次手指之间的距离不能超过此值
  @dp
  double doubleTapThreshold = kTouchSlop;

  /// 上一次按下的时间
  DateTime lastDownTime = 0.toDateTime();

  /// 上一次按下的位置
  Offset lastDownPoint = Offset.zero;

  /// 记录按下时的鼠标按键
  /// [PointerDownEvent.buttons]
  int lastDownButtons = 0;

  /// 双击检测时, 是否是第一次触摸
  bool isDoubleFirstTouch = true;

  @entryPoint
  void addDoubleTapDetectorPointerEvent(PointerEvent event) {
    final point = event.localPosition;
    final nowTime = DateTime.now();
    if (event.isPointerDown &&
        (!event.isMouseEventKind || event.isMouseLeftEvent)) {
      isDoubleFirstTouch =
          nowTime.difference(lastDownTime) > doubleTapTime ||
          (point.dx - lastDownPoint.dx).abs() >= doubleTapThreshold ||
          (point.dy - lastDownPoint.dy).abs() >= doubleTapThreshold;

      if (isDoubleFirstTouch) {
        lastDownTime = DateTime.now();
        lastDownPoint = point;
      }
      //--鼠标按键
      lastDownButtons = event.buttons;
    } else if (event.isPointerUp) {
      if (!isDoubleFirstTouch) {
        //debugger();
        if ((point.dx - lastDownPoint.dx).abs() < doubleTapThreshold &&
            (point.dy - lastDownPoint.dy).abs() < doubleTapThreshold) {
          //触发双击事件
          onDoubleTapDetectorPointerEvent(event);
        }
        isDoubleFirstTouch = true;
        lastDownButtons = 0;
      }
    } else if (event.isPointerCancel) {
      isDoubleFirstTouch = true;
      lastDownButtons = 0;
    }
  }

  /// 处理双击事件
  @overridePoint
  bool onDoubleTapDetectorPointerEvent(PointerEvent event) => false;
}

/// 多指探测
mixin MultiPointerDetectorMixin {
  /// 获取N个手势对应的包裹矩形
  @dp
  static Rect getPointerBounds(Map<int, PointerEvent> pointerMap) {
    if (pointerMap.isEmpty) {
      return Rect.zero;
    }
    double left = doubleMaxValue;
    double top = doubleMaxValue;
    double right = doubleMinValue;
    double bottom = doubleMinValue;

    pointerMap.forEach((key, value) {
      left = math.min(left, value.localPosition.dx);
      top = math.min(top, value.localPosition.dy);
      right = math.max(right, value.localPosition.dx);
      bottom = math.max(bottom, value.localPosition.dy);
    });

    return Rect.fromLTRB(left, top, right, bottom);
  }

  /// 获取每个手指之间的移动距离
  /// [pointerMoveMap] 当前移动时的点
  /// [pointerDownMap] 当前按下的点
  /// [pointerDownMap2] 最开始按下的点
  @dp
  static List<Offset> getPointerDeltaList(
    Map<int, PointerEvent> pointerMoveMap,
    Map<int, PointerEvent> pointerDownMap, [
    Map<int, PointerEvent>? pointerDownMap2,
  ]) {
    if (pointerMoveMap.isEmpty || pointerDownMap.isEmpty) {
      return [];
    }
    List<Offset> result = [];
    pointerMoveMap.forEach((key, move) {
      var down = pointerDownMap[key] ?? pointerDownMap2?[key];
      if (down != null) {
        double dx = move.localPosition.dx - down.localPosition.dx;
        double dy = move.localPosition.dy - down.localPosition.dy;
        result.add(Offset(dx, dy));
      }
    });
    return result;
  }

  /// 获取每个手指的位置
  @dp
  static List<Offset> getPointerPositionList(
    Map<int, PointerEvent> pointerMap,
  ) {
    List<Offset> result = [];
    pointerMap.forEach((key, pointer) {
      result.add(pointer.localPosition);
    });
    return result;
  }

  /// 是否已经处理了事件, 会在手势抬起/取消时, 重置为false
  bool isHandledMultiPointerDetectorEvent = false;

  /// 按下的点
  final Map<int, PointerEvent> pointerDownMap = {};

  /// 当前移动时的点
  final Map<int, PointerEvent> pointerMoveMap = {};

  /// 上一次移动时的坐标
  final Map<int, PointerEvent> pointerMoveLastMap = {};

  /// 当前手指的数量
  int get pointerCount =>
      math.min(pointerDownMap.length, pointerMoveMap.length);

  @entryPoint
  void addMultiPointerDetectorPointerEvent(PointerEvent event) {
    if (!event.isTouchPointerEvent && !event.isPanPointerEvent) {
      return;
    }
    //1---
    final pointer = event.pointer;
    if (event.isPointerDown || event.isPanZoomStart) {
      //手势按下
      pointerDownMap[pointer] = event;
      pointerMoveMap[pointer] = event;
      pointerMoveLastMap[pointer] = event;
      startCheckMultiLongPress();
    } else if (event.isPointerMove || event.isPanZoomUpdate) {
      //手势移动
      pointerMoveMap[pointer] = event;
      if (isEnableMultiLongPress) {
        if (isHaveMoveDeltaExceedX(isSameDirection: false) ||
            isHaveMoveDeltaExceedY(isSameDirection: false)) {
          //有手势移动, 取消长按检查
          stopCheckMultiLongPress();
        }
      }
    } else if (event.isPointerFinish || event.isPanFinish) {
      //有手势抬起, 取消长按检查
      stopCheckMultiLongPress();
    }
    //2---
    if (handleMultiPointerDetectorPointerEvent(event)) {
      //处理了事件, 将down坐标更新
      isHandledMultiPointerDetectorEvent = true;

      resetPointerMap(pointerDownMap, pointerMoveMap);
    }
    pointerMoveLastMap[pointer] = event;
    //3---
    if (event.isPointerFinish || event.isPanFinish) {
      removePointer(event);
    }
    if (isHandledMultiPointerDetectorEvent && pointerDownMap.isEmpty) {
      isHandledMultiPointerDetectorEvent = false;
    }
  }

  /// 处理多指操作事件
  @overridePoint
  bool handleMultiPointerDetectorPointerEvent(PointerEvent event) => false;

  /// 重置数据
  void resetPointerMap(Map from, Map to) {
    from.clear();
    from.addAll(to);
  }

  /// 第一个手指移动的距离
  Offset firstMoveDownDelta() {
    final first = pointerDownMap.keys.first;
    final move = pointerMoveMap[first];
    final down = pointerDownMap[first];
    if (move != null && down != null) {
      return move.localPosition - down.localPosition;
    }
    return Offset.zero;
  }

  /// 当前移动的手势与按下的手势, 之间的偏移
  Offset minMoveDownDelta() {
    final offsetList = getPointerDeltaList(pointerMoveMap, pointerDownMap);
    if (offsetList.isNotEmpty) {
      //返回最小的偏移
      return offsetList.reduce((value, element) {
        if (value.dx < element.dx || value.dy < element.dy) {
          return value;
        }
        return element;
      });
    }
    return Offset.zero;
  }

  /// 第一个手指移动的距离
  Offset firstMoveLastDelta() {
    final first = pointerDownMap.keys.first;
    final move = pointerMoveMap[first];
    final down = pointerMoveLastMap[first] ?? pointerDownMap[first];
    if (move != null && down != null) {
      return move.localPosition - down.localPosition;
    }
    return Offset.zero;
  }

  /// 当前移动的手势与上一次移动的手势, 之间的偏移
  Offset moveLastDelta() {
    final offsetList = getPointerDeltaList(
      pointerMoveMap,
      pointerMoveLastMap,
      pointerDownMap,
    );
    if (offsetList.isNotEmpty) {
      //返回最小的偏移
      return offsetList.reduce((value, element) {
        if (value.dx < element.dx || value.dy < element.dy) {
          return value;
        }
        return element;
      });
    }
    return Offset.zero;
  }

  /// 指定的手指, 移动的距离是否超过指定的阈值
  /// [PointerEventEx.isMoveExceed]
  bool isPointerMoveExceed(int pointer, [double threshold = kTouchSlop]) {
    final move = pointerMoveMap[pointer];
    final down = pointerDownMap[pointer];
    if (move != null && down != null) {
      return (move.localPosition.dx - down.localPosition.dx).abs() >= threshold;
    }
    return false;
  }

  /// 所有手指横向移动的距离是否大于指定的阈值, 并且是同方向的
  /// [isSameDirection] 是否是同方向
  /// [kTouchSlop]
  bool isAllMoveDeltaExceedX({
    double threshold = kTouchSlop,
    bool isSameDirection = true,
  }) {
    final offsetList = getPointerDeltaList(pointerMoveMap, pointerDownMap);
    if (offsetList.isNotEmpty) {
      int? direction;
      for (var offset in offsetList) {
        if (offset.dx.abs() < threshold) {
          //x轴移动距离不够
          return false;
        }
        if (isSameDirection) {
          //还需要判断同方向
          int d = offset.dx > 0 ? 1 : -1;
          direction ??= d;
          if (direction != d) {
            return false;
          }
        }
      }
      return true;
    }
    return false;
  }

  /// 所有手指纵向移动的距离是否大于指定的阈值, 并且是同方向的
  /// [kTouchSlop]
  bool isAllMoveDeltaExceedY({
    double threshold = kTouchSlop,
    bool isSameDirection = true,
  }) {
    final offsetList = getPointerDeltaList(pointerMoveMap, pointerDownMap);
    if (offsetList.isNotEmpty) {
      int? direction;
      for (var offset in offsetList) {
        if (offset.dy.abs() < threshold) {
          //y轴移动距离不够
          return false;
        }
        if (isSameDirection) {
          //还需要判断同方向
          int d = offset.dy > 0 ? 1 : -1;
          direction ??= d;
          if (direction != d) {
            return false;
          }
        }
      }
      return true;
    }
    return false;
  }

  /// 判断是否有手指在横向的移动距离达到阈值
  /// [isHaveMoveDeltaExceedX]
  /// [isHaveMoveDeltaExceedY]
  bool isHaveMoveDeltaExceedX({
    double threshold = kTouchSlop,
    bool isSameDirection = false,
  }) {
    final offsetList = getPointerDeltaList(pointerMoveMap, pointerDownMap);
    if (offsetList.isNotEmpty) {
      int? direction;
      for (var offset in offsetList) {
        if (offset.dx.abs() >= threshold) {
          //y轴移动距离超过阈值
          if (isSameDirection) {
            //还需要判断同方向
            int d = offset.dx > 0 ? 1 : -1;
            direction ??= d;
            if (direction != d) {
              return false;
            }
          } else {
            return true;
          }
        }
      }
    }
    return false;
  }

  /// 判断是否有手指在纵向的移动距离达到阈值
  /// [isHaveMoveDeltaExceedX]
  /// [isHaveMoveDeltaExceedY]
  bool isHaveMoveDeltaExceedY({
    double threshold = kTouchSlop,
    bool isSameDirection = false,
  }) {
    final offsetList = getPointerDeltaList(pointerMoveMap, pointerDownMap);
    if (offsetList.isNotEmpty) {
      int? direction;
      for (var offset in offsetList) {
        if (offset.dy.abs() >= threshold) {
          //y轴移动距离超过阈值
          if (isSameDirection) {
            //还需要判断同方向
            int d = offset.dy > 0 ? 1 : -1;
            direction ??= d;
            if (direction != d) {
              return false;
            }
          } else {
            return true;
          }
        }
      }
    }
    return false;
  }

  //--

  /// 移除指针缓存
  void removePointer(PointerEvent event) {
    final pointer = event.pointer;
    pointerDownMap.remove(pointer);
    pointerMoveMap.remove(pointer);
    pointerMoveLastMap.remove(pointer);
    /*assert(() {
      l.w("[${classHash()}]移除点位信息->$pointer");
      return true;
    }());*/
  }

  /// 移除所有指针缓存
  void removeAllPointer() {
    pointerDownMap.clear();
    pointerMoveMap.clear();
    pointerMoveLastMap.clear();
    /*assert(() {
      l.w("[${classHash()}]移除所有点位信息.");
      return true;
    }());*/
  }

  // ---多指长按检测---

  /// 多指长按检测时长, 同时也是开启此功能的标志
  Duration? multiLongPressDuration;

  Timer? _multiLongPressTimer;

  /// 是否开启多指同时长按检测
  bool get isEnableMultiLongPress => multiLongPressDuration != null;

  /// 开始检查多指同时长按
  /// [kTouchSlop]
  void startCheckMultiLongPress() {
    stopCheckMultiLongPress();
    final duration = multiLongPressDuration;
    if (duration == null) {
      return;
    }
    final timer = Timer(duration, () {
      stopCheckMultiLongPress();
      onSelfMultiLongPress();
    });
    _multiLongPressTimer = timer;
  }

  /// 停止检查长按
  void stopCheckMultiLongPress() {
    _multiLongPressTimer?.cancel();
    _multiLongPressTimer = null;
  }

  /// 多指同时长按事件触发
  @overridePoint
  void onSelfMultiLongPress() {}
}

/// fling 快速滑动探测
/// - [VerticalDragGestureRecognizer]
///
/// - [DragGestureRecognizer._velocityTrackers]
/// - [DragGestureRecognizer._defaultBuilder]
/// - [DragGestureRecognizer.isFlingGesture]
mixin FlingDetectorMixin {
  /// 每个手指的速度追踪器
  final Map<int, VelocityTracker> velocityTrackersMap = {};

  /// 入口函数
  ///
  /// - [DragGestureRecognizer.handleEvent]
  @entryPoint
  void addFlingDetectorPointerEvent(PointerEvent event) {
    //l.d("[${event.runtimeType}][${event.pointer}]->${event.localPosition}");
    if (event is PointerPanZoomUpdateEvent) {
      /*l.d(
        "[${event.runtimeType}]->localPan:${event.localPan} pan:${event.pan}",
      );*/
    }
    if (event is PointerDownEvent || event is PointerPanZoomStartEvent) {
      //DragGestureRecognizer._defaultBuilder
      velocityTrackersMap[event.pointer] = VelocityTracker.withKind(event.kind);
      //l.d("[${event.runtimeType}]_startPosition->$_startPosition");
    }
    final tracker = velocityTrackersMap[event.pointer];
    //1
    if (!event.synthesized &&
        (event is PointerDownEvent ||
            event is PointerMoveEvent ||
            event is PointerPanZoomStartEvent ||
            event is PointerPanZoomUpdateEvent)) {
      final Offset position = switch (event) {
        PointerPanZoomStartEvent() => Offset.zero,
        PointerPanZoomUpdateEvent() => event.pan,
        _ => event.localPosition,
      };
      tracker?.addPosition(event.timeStamp, position);
    }

    //2
    if (tracker != null &&
        (event is PointerUpEvent || event is PointerPanZoomEndEvent)) {
      //final velocity = tracker.getVelocity();
      final estimate = tracker.getVelocityEstimate();
      //debugger();
      //l.w("estimate->$estimate");
      if (estimate != null &&
          handleFlingDetectorPointerEvent(event, estimate)) {
        velocityTrackersMap.remove(event.pointer);
      }
    }

    //3
    if ((event is PointerUpEvent || event is PointerPanZoomEndEvent) ||
        (event is PointerCancelEvent ||
            event is PointerScrollInertiaCancelEvent)) {
      velocityTrackersMap.remove(event.pointer);
    }
  }

  /// 当手势抬起时, 处理是否需要快速滑动事件
  @overridePoint
  bool handleFlingDetectorPointerEvent(
    PointerEvent event,
    VelocityEstimate estimate,
  ) {
    //estimate.pixelsPerSecond;
    return false;
  }

  /// 开始快速滑动
  /// - [ScrollUpdateNotification]
  /// - [ScrollStartNotification]
  /// - [OverscrollNotification]
  /// - [ScrollPosition.setPixels]
  /// - [ScrollPosition.didOverscrollBy]
  /// - [BouncingScrollPhysics.applyPhysicsToUserOffset]
  ///
  /// - [ClampingScrollSimulation]
  /// - [BouncingScrollSimulation]
  /// - [FrictionSimulation]
  @api
  AnimationController startFling(
    void Function(double value) flingAction, {
    required TickerProvider vsync,
    required double fromValue,
    required double velocity,
    Duration duration = const Duration(seconds: 1),
  }) {
    /*final physics = const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics());
    final Simulation? simulation = physics.createBallisticSimulation(vsync, velocity);*/
    final simulation = ClampingScrollSimulation(
      position: fromValue,
      velocity: velocity,
    );
    return animation(
      vsync,
      (value, isCompleted) {
        //debugger();
        final x = simulation.x(duration.inSeconds * value);
        //l.d('fling $isCompleted :$value x:$x');
        flingAction(x);
      },
      duration: duration,
      tag: classHash(),
    );
  }

  /// 开始快速滑动
  /// [AnimationController] 实现的fling必须从当前值开始, 到指定值结束
  @api
  @implementation
  AnimationController startAnimationFling({
    required TickerProvider vsync,
    required double fromValue,
    required double velocity,
    Duration duration = const Duration(seconds: 1),
    SpringDescription? springDescription,
    AnimationBehavior? animationBehavior,
  }) {
    AnimationController controller = AnimationController(
      value: fromValue,
      vsync: vsync,
      lowerBound: doubleMinValue,
      upperBound: doubleMaxValue,
      duration: duration,
      debugLabel: '快速滑动:$fromValue :$velocity $duration',
    );
    if (isDebug) {
      controller.addStatusListener((status) {
        l.d('fling status:$status');
      });
      controller.addListener(() {
        l.d('fling value:${controller.value}');
      });
    }
    debugger();
    controller.fling(
      velocity: velocity,
      springDescription: springDescription,
      animationBehavior: animationBehavior,
    );
    return controller;
  }
}

/// 移动手势探测
/// - [TranslateDetectorMixin]
/// - [FlingDetectorMixin]
/// - [TouchDetectorMixin]
/// - [MultiPointerDetectorMixin]
mixin TranslateDetectorMixin {
  /// >=此值的移动点视为有效移动
  @dp
  @configProperty
  double translateDetectorSlopX = kTouchMoveSlop;
  double translateDetectorSlopY = kTouchMoveSlop;

  /// 当已经触发移动后, 此时的移动阈值, 不指定则使用
  /// - [translateDetectorSlopX]
  /// - [translateDetectorSlopY]
  @dp
  @configProperty
  double? translateDetectorSecondSlopX;

  double? translateDetectorSecondSlopY;

  /// 是否发生过移动
  @output
  bool isTranslateHappened = false;

  /// 是否正在发生移动
  @output
  bool isTranslating = false;

  //--

  /// 按下时的手指
  int _downPointer = -1;

  /// 按下时的位置
  Offset _downPosition = Offset.zero;

  /// 当前移动的位置
  Offset _movePosition = Offset.zero;

  /// 入口函数
  @entryPoint
  bool addTranslateDetectorPointerEvent(PointerEvent event) {
    bool handle = false;
    final pointer = event.pointer;
    if (event.isPointerDown) {
      isTranslating = false;
      _downPointer = pointer;
      _downPosition = transformDetectorPointerEventPosition(event);
      _movePosition = _downPosition;
    } else if (event is PointerMoveEvent && pointer == _downPointer) {
      final localPosition = transformDetectorPointerEventPosition(event);
      final mdx = localPosition.dx - _movePosition.dx;
      final mdy = localPosition.dy - _movePosition.dy;
      final ddx = localPosition.dx - _downPosition.dx;
      final ddy = localPosition.dy - _downPosition.dy;

      final slopX = isTranslateHappened
          ? translateDetectorSecondSlopX ?? translateDetectorSlopX
          : translateDetectorSlopX;
      final slopY = isTranslateHappened
          ? translateDetectorSecondSlopY ?? translateDetectorSlopY
          : translateDetectorSlopY;

      if (mdx.abs() >= slopX || mdy.abs() >= slopY) {
        //有有效的移动
        isTranslateHappened = true;
        isTranslating = true;
        _movePosition = localPosition;
        handle = handleTranslateDetectorPointerEvent(event, ddx, ddy, mdx, mdy);
      }
    } else if (event.isPointerFinish) {
      if (isTranslating) {
        final localPosition = event.localPosition;
        final ddx = localPosition.dx - _downPosition.dx;
        final ddy = localPosition.dy - _downPosition.dy;
        handle = handleTranslateDetectorPointerEvent(event, ddx, ddy, 0, 0);
      }
      _downPointer = -1;
      isTranslating = false;
    }
    return handle;
  }

  /// 获取当前手势对应的位置坐标
  /// - 在这个方法中可以变换事件的坐标系
  @overridePoint
  Offset transformDetectorPointerEventPosition(PointerEvent event) {
    return event.localPosition;
  }

  /// 事件处理函数. [mdx].[mdy]都为0时, 表示结束了平移
  /// - 移动事件会触发此回调
  /// - 抬起事件也会触发此回调
  ///
  /// - [ddx] 与按下时移动的距离差
  /// - [ddy]
  /// - [mdx] 与上一次移动的距离差.
  /// - [mdy]
  @overridePoint
  bool handleTranslateDetectorPointerEvent(
    PointerEvent event,
    double ddx,
    double ddy,
    double mdx,
    double mdy,
  ) {
    return false;
  }
}
