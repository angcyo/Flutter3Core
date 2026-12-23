part of '../flutter3_canvas.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @since 2024/02/01
///
/// 画布小部件代理核心类
class CanvasWidget extends LeafRenderObjectWidget {
  @configProperty
  final CanvasDelegate canvasDelegate;

  @configProperty
  final FocusNode? parentNode;

  @configProperty
  final bool autofocus;

  /// 当 Canvas 小部件的大小变化时, 是否抑制大小带来的位置变化
  final bool suppressSizeChange;

  const CanvasWidget(
    this.canvasDelegate, {
    super.key,
    this.autofocus = true,
    this.suppressSizeChange = true,
    this.parentNode,
  });

  @override
  LeafRenderObjectElement createElement() =>
      canvasDelegate.canvasStyle.enableWidgetRender
      ? CanvasRenderObjectElement(this)
      : LeafRenderObjectElement(this);

  @override
  RenderObject createRenderObject(BuildContext context) => CanvasRenderBox(
    context,
    canvasDelegate..delegateContext = context,
    autofocus: autofocus,
    parentNode: parentNode,
    suppressSizeChange: suppressSizeChange,
  );

  @override
  void updateRenderObject(BuildContext context, CanvasRenderBox renderObject) {
    super.updateRenderObject(context, renderObject);
    canvasDelegate.delegateContext = context;
    renderObject
      ..context = context
      ..canvasDelegate = canvasDelegate
      ..autofocus = autofocus
      ..parentNode = parentNode
      ..suppressSizeChange = suppressSizeChange
      ..markNeedsPaint();
  }

  @override
  void didUnmountRenderObject(CanvasRenderBox renderObject) {
    super.didUnmountRenderObject(renderObject);
    //debugger();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty('canvasDelegate', canvasDelegate));
    properties.add(
      FlagProperty(
        'enableWidgetRender',
        value: canvasDelegate.canvasStyle.enableWidgetRender,
        ifTrue: "支持[Widget]渲染",
      ),
    );
    properties.add(DiagnosticsProperty('autofocus', autofocus));
  }
}

/// [Element]负责控制[RenderObject]
class CanvasRenderObjectElement extends LeafRenderObjectElement {
  CanvasRenderObjectElement(super.widget);

  @override
  CanvasRenderBox get renderObject => super.renderObject as CanvasRenderBox;

  @override
  void forgetChild(Element child) {
    //debugger();
    super.forgetChild(child);
  }

  @override
  Element? updateChild(Element? child, Widget? newWidget, Object? newSlot) {
    //debugger();
    return super.updateChild(child, newWidget, newSlot);
  }

  @override
  void deactivateChild(Element child) {
    //debugger();
    if (child.mounted) {
      super.deactivateChild(child);
    }
  }

  /// 停用时, 所有的[RenderObject]都必须[RenderObject.detach]
  /// [Element.updateChildren]
  /// ```
  /// Failed assertion: line 6658 pos 7: '!renderObject.attached': A RenderObject was still attached when attempting to deactivate its RenderObjectElement: RenderDecoratedBox#a056b relayoutBoundary=up4 NEEDS-PAINT
  /// ```
  @override
  void deactivate() {
    //debugger();
    super.deactivate();
  }

  /// [Element.visitChildElements]->[Element.visitChildren]
  @override
  void visitChildren(ElementVisitor visitor) {
    final widget = this.widget;
    if (widget is CanvasWidget) {
      widget.canvasDelegate.visitElementPainter((painter) {
        if (painter is WidgetElementPainter) {
          final element = painter._widgetElement;
          if (element != null) {
            visitor(element);
          }
        }
      });
    }
    super.visitChildren(visitor);
  }

  /// 当有[RenderObject]对象需要插入到当前的树中时, 那么就会触发此回调
  /// [RenderObjectElement._findAncestorRenderObjectElement]
  ///
  /// [Element.inflateWidget]->[Element.mount]->[RenderObjectElement.attachRenderObject]->
  /// [insertRenderObjectChild]
  ///
  @override
  void insertRenderObjectChild(RenderObject child, Object? slot) {
    //debugger();
    renderObject.insertChild(child);
  }

  @override
  void moveRenderObjectChild(
    RenderObject child,
    Object? oldSlot,
    Object? newSlot,
  ) {
    debugger();
  }

  /// [Element.deactivateChild]->[Element.detachRenderObject]->[Element.visitChildren]->
  /// [child.detachRenderObject()]
  @override
  void removeRenderObjectChild(RenderObject child, Object? slot) {
    //debugger();
    renderObject.removeChild(child);
  }

  /// 当自己是一个[RenderObjectElement]元素, 那么[mount]时, 就会触发此回调
  /// [RenderObjectWidget.createRenderObject]
  @override
  void attachRenderObject(Object? newSlot) {
    //debugger();
    super.attachRenderObject(newSlot);
  }

  //

  /// 安装一个[Widget]得到对应的[Element]
  /// 通过[Element.findRenderObject]获取对应的[RenderObject]
  @callPoint
  Element? mountWidget(Widget widget, {Object? slot}) {
    Element? widgetElement;
    final owner = this.owner;
    if (owner != null) {
      owner.lockState(() {
        final newChild = inflateWidget(widget, slot);
        widgetElement = newChild;
        /*widgetElement = newChild.findRenderObject();
        widgetElement?.attach(renderObject.owner!);*/
      });
    } else {
      assert(() {
        l.w("不支持的操作->owner is null");
        return true;
      }());
    }
    return widgetElement;
  }

  /// [CanvasRenderObjectElement.deactivateChild]
  /// 卸载一个[Element]
  ///
  /// ```
  /// Failed assertion: line 4519 pos 12: 'child._parent == this': is not true.
  /// ```
  ///
  @callPoint
  void unmountWidget(Element element) {
    try {
      //debugger();
      deactivateChild(element);
    } catch (e) {
      // Clean-up failed. Only surface original exception.
      assert(() {
        printError(e);
        return true;
      }());
    }
  }
}

/// 画布渲染核心类
/// 负责画布的绘制入口
/// 负责画布的手势入口
class CanvasRenderBox extends RenderBox
    with KeyEventMixin
    implements MouseTrackerAnnotation {
  @property
  BuildContext context;

  @property
  CanvasDelegate canvasDelegate;

  CanvasStyle get canvasStyle => canvasDelegate.canvasStyle;

  CanvasKeyManager get canvasKeyManager => canvasDelegate.canvasKeyManager;

  /// 父级焦点[FocusNode]
  ///
  /// - [parentNode]
  /// - [_canvasFocusNode]
  @configProperty
  FocusNode? parentNode;

  /// 是否自动请求焦点
  @configProperty
  bool autofocus = true;

  /// 当画布大小变化时, 是否抑制大小带来的位置变化
  @configProperty
  bool suppressSizeChange = true;

  //

  /// 焦点[FocusNode]
  /// - [Focus]
  ///
  /// - [parentNode]
  /// - [_canvasFocusNode]
  ///
  /// - [onFocusChange]焦点变化
  late final FocusNode _canvasFocusNode = FocusNode(
    debugLabel: "CanvasRenderBoxFocusNode",
    onKeyEvent: (node, event) {
      //debugger();
      final handle = handleKeyEventResultMixin(event);
      assert(() {
        //l.w("_canvasFocusNode[$event]->$handle");
        return true;
      }());
      return handle;
    },
  );

  CanvasRenderBox(
    this.context,
    this.canvasDelegate, {
    this.autofocus = true,
    this.parentNode,
    this.suppressSizeChange = true,
  });

  //region core

  /// 重绘边界, 不影响绘制到边界外
  @override
  bool get isRepaintBoundary => true;

  @override
  void performLayout() {
    final constraints = this.constraints;
    double? width = constraints.maxWidth == double.infinity
        ? null
        : constraints.maxWidth;
    double? height = constraints.maxHeight == double.infinity
        ? null
        : constraints.maxHeight;
    //debugger();
    size = Size(
      width ?? height ?? screenWidth,
      height ??
          (isDesktopOrWeb
              ? (width ?? screenHeight) / 3
              : (width ?? screenHeight)),
    );
    //debugger();
    canvasDelegate.layout(size, suppressLeftTopSizeChange: suppressSizeChange);
  }

  /// [RenderProxyBoxMixin.performLayout]
  ///
  /// ```
  /// To set the gesture recognizers at other times, trigger a new build using setState() and provide the new gesture recognizers as constructor arguments to the corresponding RawGestureDetector or GestureDetector object.
  /// ```
  ///
  @override
  void layout(Constraints constraints, {bool parentUsesSize = false}) {
    //debugger();
    /*visitWidgetElementPainter((painter) {
      //debugger();
      final render = painter._widgetRender;
      if (render?.hasRenderSize == true) {
        //no op
      } else if (render != null) {
        final paintProperty = painter.paintProperty;
        if (paintProperty == null) {
          render.layout(BoxConstraints(), parentUsesSize: true);
          final renderSize = render.renderSize;
          if (renderSize == null) {
            assert(() {
              l.w("[WidgetElementPainter][${render.runtimeType}] renderSize == null");
              return true;
            }());
          }
          final size = renderSize ?? Size.zero;
          //debugger();
          painter.initPaintProperty(
              rect: Rect.fromLTWH(0, 0, size.width, size.height));
        } else {
          render.layout(
              BoxConstraints.expand(
                width: paintProperty.width,
                height: paintProperty.height,
              ),
              parentUsesSize: true);
        }
      }
    });*/
    super.layout(constraints, parentUsesSize: parentUsesSize);
  }

  /// [RendererBinding.drawFrame]->[PipelineOwner.flushPaint]->[PaintingContext.repaintCompositedChild]
  /// [RenderProxyBoxMixin.paint]
  @override
  void paint(PaintingContext context, Offset offset) {
    //debugger();
    canvasDelegate.paint(context, offset);
  }

  /// [GestureBinding.handlePointerEvent]->[RenderView.hitTest]->[RenderBox.hitTest]
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    //debugger();
    return super.hitTest(result, position: position);
  }

  @override
  bool hitTestSelf(Offset position) {
    return true;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return super.hitTestChildren(result, position: position);
  }

  /// [GestureBinding.handlePointerEvent]->[RendererBinding.dispatchEvent]->[RenderBox.handleEvent]
  ///
  /// [RenderTransform]
  /// [RenderPointerListener]
  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    //debugger();
    if (event.isPointerDown) {
      requestFocus(reason: "PointerDown");
    }
    final hitInterceptBox = GestureHitInterceptScope.of(context);
    hitInterceptBox?.interceptHitBox = this;
    if (event.isTouchPointerEvent) {
      //在canvas内, 不触发下拉返回, 直到手势触发结束
      context.postNotification(
        PullBackControlNotification(event.isPointerFinish),
      );
    }
    canvasDelegate.handlePointerEvent(event, entry);
    /*assert((){
      l.w("handleEvent:${event.runtimeType} ${event.buttons}");
      return true;
    }());*/
    //debugger();
  }

  /// [CanvasRenderBox]
  /// [RenderObjectElement.attachRenderObject]->[SingleChildRenderObjectElement.insertRenderObjectChild]->
  /// [RenderObjectWithChildMixin.adoptChild]->[RenderObject.attach]
  /// 在这里直接[mountWidget]会出现
  /// ```
  /// parent!._relayoutBoundary
  /// ```
  /// 所以延迟调用.
  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    assert(() {
      l.d("[${classHash()}]attach");
      return true;
    }());

    //--
    _canvasFocusNode.addListener(onFocusChange);
    _focusAttachment = _canvasFocusNode.attach(context);
    _focusAttachment?.reparent(parent: parentNode);

    //debugger();
    if (canvasDelegate.canvasStyle.enableCanvasKeyEventRegister) {
      canvasKeyManager.registerKeyEventHandler(this);
    } else {
      canvasKeyManager.unregisterKeyEventHandler(this);
    }
    postFrame(() {
      visitWidgetElementPainter((painter) {
        //debugger();
        painter.mountWidget(canvasDelegate, isUpdate: false);
      });
    });
    canvasDelegate.repaint.addListener(_repaintListener);
    canvasDelegate.attach(this);
    //
    _handleAutofocus();
  }

  /// [CanvasRenderBox]
  /// 所有的[RenderObject]child都必须[remove]
  /// [ContainerRenderObjectMixin.remove]
  ///
  /// ```
  /// Failed assertion: line 1873 pos 12: 'child.attached == attached': is not true.
  /// ```
  ///
  @override
  void detach() {
    //debugger();
    assert(() {
      l.d("[${classHash()}]detach:$hasFocus");
      return true;
    }());
    //debugger();
    _canvasFocusNode
      ..unfocus()
      ..removeListener(onFocusChange);
    _focusAttachment?.detach();

    canvasKeyManager.unregisterKeyEventHandler(this);

    //--
    _validForMouseTracker = false;
    visitWidgetElementPainter((painter) {
      final render = painter._widgetRender;
      if (render != null) {
        //debugger();
        removeChild(render);
      }
    });
    super.detach();
    //--
    _validForMouseTracker = true;
    canvasDelegate.repaint.removeListener(_repaintListener);
    canvasDelegate.detach(this);
  }

  @override
  void dispose() {
    _canvasFocusNode.dispose();
    _didAutofocus = false;
    //2025-09-26 有可能是从一个浮窗界面, 移动到另一个浮窗界面, 所以这里不销毁数据,
    //canvasDelegate.dispose();
    super.dispose();
  }

  /// [FocusNode]的附加点
  FocusAttachment? _focusAttachment;

  /// 是否已经处理过自动请求焦点
  @tempFlag
  bool _didAutofocus = false;

  /// 处理自动请求焦点
  void _handleAutofocus() {
    if (!_didAutofocus && autofocus) {
      FocusScope.of(context).autofocus(_canvasFocusNode);
      _didAutofocus = true;
    }
  }

  /// 焦点变化监听
  @overridePoint
  void onFocusChange() {
    canvasDelegate.dispatchCanvasFocusChanged(
      _canvasFocusNode,
      hasFocus,
      isAttached,
    );
  }

  //endregion core

  //region api

  /// 画布是否已挂载
  bool get isAttached => attached;

  /// 是否有焦点
  bool get hasFocus => _canvasFocusNode.hasFocus;

  /// 请求焦点
  void requestFocus({String? reason}) {
    if (!hasFocus) {
      FocusScope.of(context).requestFocus(_canvasFocusNode);
    }
  }

  //

  /// 重绘
  void _repaintListener() {
    if (owner != null && !owner!.debugDoingPaint) {
      markNeedsPaint();
    } else {
      postCallback(() {
        _repaintListener();
      });
    }
  }

  //

  /// 只有在[Layer]层的[RenderObject]才能调用[paint]方法
  ///
  /// ```
  /// A RenderObject that still has dirty compositing bits cannot be painted because this indicates that the tree has not yet been properly configured for creating the layer tree.
  /// This usually indicates an error in the Flutter framework itself.
  /// ```
  ///
  @callPoint
  void insertChild(RenderObject child) {
    //debugger();
    adoptChild(child);
  }

  @callPoint
  void removeChild(RenderObject child) {
    //debugger();
    dropChild(child);
  }

  /// [CanvasRenderBox]
  ///
  /// [RendererBinding.drawFrame]->[PipelineOwner.flushCompositingBits]->
  /// [RenderObject._updateCompositingBits]->[RenderObject.visitChildren]
  ///
  /// [ContainerRenderObjectMixin.visitChildren]
  @override
  void visitChildren(RenderObjectVisitor visitor) {
    //debugger();
    visitWidgetElementPainter((painter) {
      final render = painter._widgetRender;
      if (render != null) {
        visitor(render);
      }
    });
  }

  @callPoint
  void visitElementPainter(ElementPainterVisitor visitor) {
    canvasDelegate.visitElementPainter(visitor);
  }

  @callPoint
  void visitWidgetElementPainter(
    void Function(WidgetElementPainter element) visitor,
  ) {
    visitElementPainter((painter) {
      if (painter is WidgetElementPainter) {
        visitor(painter);
      }
    });
  }

  //endregion api

  //region KeyEvent

  /// 画布键盘事件处理
  /// - [_canvasFocusNode]驱动
  @override
  KeyEventResult handleKeyEventResultMixin(KeyEvent event) {
    KeyEventResult handler = .ignored;
    //
    if (canvasStyle.enableElementControl ||
        (canvasStyle.enableCanvasKeyEvent == true &&
            canvasStyle.isCanvasKeyEvent(event))) {
      //快捷按键匹配
      handler = super.handleKeyEventResultMixin(event);
      final keyHandler = canvasKeyManager.handleKeyEvent(this, event);
      if (keyHandler == .handled) {
        handler = keyHandler;
      }
      //debugger();
    }
    if (canvasDelegate.handleKeyEvent(this, event, handler)) {
      handler = .handled;
    }
    return handler;
  }

  //endregion KeyEvent

  //region Mouse

  @override
  MouseCursor get cursor => (canvasDelegate.isDragMode
      ? (canvasDelegate.isPointerDown
            ? SystemMouseCursors.grabbing
            : SystemMouseCursors.grab)
      : canvasDelegate.currentCursorStyle ?? MouseCursor.defer);

  @override
  PointerEnterEventListener? get onEnter => null;

  @override
  PointerExitEventListener? get onExit => null;

  bool _validForMouseTracker = false;

  /// 鼠标追踪
  @override
  bool get validForMouseTracker => _validForMouseTracker;

  //endregion Mouse
}

/// 画布回调监听
class CanvasListener {
  /// [CanvasDelegate.dispatchCanvasPaint]
  final void Function(CanvasDelegate delegate, int paintCount)?
  onCanvasPaintAction;

  /// [CanvasDelegate.dispatchCanvasAttach]
  final void Function(CanvasDelegate delegate, RenderObject render)?
  onCanvasAttachAction;

  /// [CanvasDelegate.dispatchCanvasDetach]
  final void Function(CanvasDelegate delegate, RenderObject render)?
  onCanvasDetachAction;

  /// [CanvasDelegate.dispatchCanvasIdle]
  final void Function(CanvasDelegate delegate, Duration lastRefreshTime)?
  onCanvasIdleAction;

  /// [CanvasDelegate.dispatchCanvasViewBoxPaintBoundsChanged]
  final void Function(
    CanvasViewBox canvasViewBox,
    Rect fromPaintBounds,
    Rect toPaintBounds,
    bool isFirstInitialize,
  )?
  onCanvasViewBoxPaintBoundsChangedAction;

  /// [CanvasDelegate.dispatchCanvasViewBoxChanged]
  final void Function(
    CanvasViewBox canvasViewBox,
    bool fromInitialize,
    bool isFirstInitialize,
    bool isCompleted,
  )?
  onCanvasViewBoxChangedAction;

  /// [CanvasDelegate.dispatchCanvasUnitChanged]
  final void Function(IUnit from, IUnit to)? onCanvasUnitChangedAction;

  /// [CanvasDelegate.dispatchCanvasSelectBoundsChanged]
  final void Function(Rect? bounds)? onCanvasSelectBoundsChangedAction;

  /// [CanvasDelegate.dispatchCanvasElementPropertyChanged]
  final void Function(
    ElementPainter elementPainter,
    Object? from,
    Object? to,
    PainterPropertyType propertyType,
    Object? fromObj,
    UndoType? fromUndoType,
  )?
  onCanvasElementPropertyChangedAction;

  /// [CanvasDelegate.dispatchCanvasElementSelectChanged]
  /// 选择的元素改变后回调
  /// 要想监听在一个选中的元素上重复点击, 可以通过[onPointerDownAction].[isRepeatSelect]参数实现
  final void Function(
    ElementSelectComponent selectComponent,
    List<ElementPainter>? from,
    List<ElementPainter>? to,
    ElementSelectType selectType,
  )?
  onCanvasElementSelectChangedAction;

  /// [CanvasDelegate.dispatchCanvasChooseSelectElementList]
  /// 按下时, 有多个元素需要被选中.
  final void Function(
    ElementSelectComponent selectComponent,
    List<ElementPainter>? list,
    ElementSelectType selectType,
  )?
  onCanvasChooseSelectElementListAction;

  /// [CanvasDelegate.dispatchCanvasElementListChanged]
  /// 元素列表发生改变
  final void Function(
    List<ElementPainter> from,
    List<ElementPainter> to,
    List<ElementPainter> op,
    ElementChangeType changeType,
    UndoType undoType,
  )?
  onCanvasElementListChangedAction;

  /// [CanvasDelegate.dispatchCanvasElementListAddChanged]
  final void Function(
    CanvasElementType type,
    List<ElementPainter> list,
    List<ElementPainter> op,
  )?
  onCanvasElementListAddChanged;

  /// [CanvasDelegate.dispatchCanvasElementListRemoveChanged]
  final void Function(
    CanvasElementType type,
    List<ElementPainter> list,
    List<ElementPainter> op,
  )?
  onCanvasElementListRemoveChanged;

  /// [CanvasDelegate.dispatchDoubleTapElement]
  final void Function(ElementPainter elementPainter)? onDoubleTapElementAction;

  /// [CanvasDelegate.dispatchTouchDetectorElement]
  final void Function(
    List<ElementPainter> elementList,
    TouchDetectorType touchType,
  )?
  onTouchDetectorElement;

  /// [CanvasDelegate.dispatchTranslateElement]
  final void Function(
    ElementPainter? targetElement,
    bool isFirstTranslate,
    bool isEnd,
  )?
  onTranslateElementAction;

  /// [CanvasDelegate.dispatchPointerDown]
  final void Function(
    @viewCoordinate Offset position,
    ElementMenu? downMenu,
    List<ElementPainter>? downElementList,
    bool isRepeatSelect,
  )?
  onPointerDownAction;

  /// [CanvasDelegate.dispatchElementTapMenu]
  final void Function(ElementMenu menu)? onElementTapMenuAction;

  /// [CanvasDelegate.dispatchControlStateChanged]
  final void Function({
    required BaseControl control,
    ElementPainter? controlElement,
    required ControlStateEnum state,
  })?
  onControlStateChangedAction;

  /// [CanvasDelegate.dispatchCanvasUndoChanged]
  /// 回退栈发生改变时回调
  final void Function(CanvasUndoManager undoManager)? onCanvasUndoChangedAction;

  /// [CanvasDelegate.dispatchCanvasGroupChanged]
  final void Function(ElementGroupPainter group, List<ElementPainter> elements)?
  onCanvasGroupChangedAction;

  /// [CanvasDelegate.dispatchCanvasUngroupChanged]
  final void Function(ElementGroupPainter group)? onCanvasUngroupChangedAction;

  /// [CanvasDelegate.dispatchCanvasContentChanged]
  final void Function()? onCanvasContentChangedAction;

  /// [CanvasDelegate.dispatchCanvasMultiStateChanged]
  final void Function(
    List<CanvasStateData> canvasStateList,
    CanvasStateData canvasStateData,
    CanvasStateType type,
  )?
  onCanvasMultiStateChanged;

  /// [CanvasDelegate.dispatchCanvasMultiStateListChanged]
  final void Function(List<CanvasStateData> to)? onCanvasMultiStateListChanged;

  /// [CanvasDelegate.dispatchCanvasSelectedStateChanged]
  final void Function(
    CanvasStateData? from,
    CanvasStateData? to,
    ElementSelectType selectType,
  )?
  onCanvasSelectedStateChanged;

  /// [CanvasDelegate.dispatchElementAttachToCanvasDelegate]
  final void Function(CanvasDelegate delegate, IElementPainter painter)?
  onElementAttachToCanvasDelegate;

  /// [CanvasDelegate.dispatchElementDetachFromCanvasDelegate]
  final void Function(CanvasDelegate delegate, IElementPainter painter)?
  onElementDetachFromCanvasDelegate;

  /// [CanvasDelegate.dispatchBuildCanvasMenu]
  /// [onCreateElementMenuAction]
  /// [onBuildCanvasMenu]
  final void Function(
    CanvasDelegate delegate,
    CanvasMenuManager manager,
    @viewCoordinate Offset? anchorPosition,
    List<Widget> menus,
    List<ElementPainter>? selectedElements,
  )?
  onBuildCanvasMenu;

  /// [CanvasDelegate.dispatchKeyEvent]
  /// @return true: 拦截事件, false: 不拦截事件
  final bool Function(
    CanvasDelegate delegate,
    RenderObject render,
    KeyEvent event,
    KeyEventResult handler,
  )?
  onKeyEventAction;

  /// [CanvasDelegate.dispatchPointerEvent]
  final bool Function(
    CanvasDelegate delegate,
    @viewCoordinate PointerEvent event,
  )?
  onPointerEventAction;

  /// [CanvasDelegate.dispatchCanvasStyleModeChanged]
  final void Function(
    CanvasDelegate delegate,
    CanvasStyleMode from,
    CanvasStyleMode to,
  )?
  onCanvasStyleModeChangedAction;

  /// [CanvasDelegate.dispatchCanvasStyleChanged]
  final void Function(CanvasDelegate delegate, CanvasStyle style)?
  onCanvasStyleChangedAction;

  /// [CanvasDelegate.dispatchCanvasStyleChanged]
  final void Function(CanvasDelegate delegate, BaseControl control)?
  onCanvasControlChangedAction;

  /// [CanvasDelegate.dispatchCanvasOpenProject]
  final FutureOr<bool> Function(
    CanvasDelegate delegate,
    Object? from,
    Object? to,
  )?
  onCanvasOpenProject;

  /// [CanvasDelegate.dispatchCanvasProjectUpdate]
  final Future<bool> Function(CanvasDelegate delegate, Object? project)?
  onCanvasProjectUpdate;

  /// [CanvasDelegate.dispatchCanvasOverlayComponentChanged]
  final void Function(
    CanvasDelegate delegate,
    CanvasOverlayComponent? from,
    CanvasOverlayComponent? to,
  )?
  onCanvasOverlayComponentAction;

  /// [CanvasDelegate.dispatchCanvasMaybePop]
  final Future<bool> Function(CanvasDelegate delegate)? onCanvasMaybePop;

  /// [CanvasDelegate.dispatchCanvasFocusChanged]
  final void Function(
    CanvasDelegate delegate,
    FocusNode node,
    bool focus,
    bool isAttached,
  )?
  onCanvasFocusChanged;

  /// [CanvasDelegate.dispatchCanvasCustomEvent]
  final void Function(CanvasDelegate delegate, Object event, Object? data)?
  onCanvasCustomEventAction;

  CanvasListener({
    this.onCanvasPaintAction,
    this.onCanvasAttachAction,
    this.onCanvasDetachAction,
    this.onCanvasIdleAction,
    this.onCanvasViewBoxPaintBoundsChangedAction,
    this.onCanvasViewBoxChangedAction,
    this.onCanvasUnitChangedAction,
    this.onCanvasSelectBoundsChangedAction,
    this.onCanvasElementPropertyChangedAction,
    this.onCanvasElementSelectChangedAction,
    this.onCanvasChooseSelectElementListAction,
    this.onCanvasElementListChangedAction,
    this.onCanvasElementListAddChanged,
    this.onCanvasElementListRemoveChanged,
    this.onDoubleTapElementAction,
    this.onTouchDetectorElement,
    this.onTranslateElementAction,
    this.onPointerDownAction,
    this.onElementTapMenuAction,
    this.onCanvasUndoChangedAction,
    this.onCanvasGroupChangedAction,
    this.onCanvasUngroupChangedAction,
    this.onControlStateChangedAction,
    this.onCanvasContentChangedAction,
    this.onCanvasMultiStateChanged,
    this.onCanvasMultiStateListChanged,
    this.onCanvasSelectedStateChanged,
    this.onElementAttachToCanvasDelegate,
    this.onElementDetachFromCanvasDelegate,
    this.onBuildCanvasMenu,
    this.onKeyEventAction,
    this.onPointerEventAction,
    this.onCanvasStyleModeChangedAction,
    this.onCanvasStyleChangedAction,
    this.onCanvasControlChangedAction,
    this.onCanvasOpenProject,
    this.onCanvasProjectUpdate,
    this.onCanvasOverlayComponentAction,
    this.onCanvasMaybePop,
    this.onCanvasFocusChanged,
    this.onCanvasCustomEventAction,
  });
}
