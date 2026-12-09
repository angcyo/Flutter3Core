part of '../../flutter3_canvas.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @since 2024/02/02
///
/// 绘制管理, 所有绘制相关的操作, 都在这里, 绘制的入口
///
/// [CanvasDelegate]的成员
/// [CanvasDelegate.canvasPaintManager]
///
/// [paint]绘制顺序:
/// - [contentManager] 绘制背景
/// - [axisManager] 绘制坐标系
/// - [canvasElementManager] 绘制元素
/// - [axisManager] 绘制参考线
/// - [monitorPainter] 绘制监视信息
///
class CanvasPaintManager with DiagnosticableTreeMixin, DiagnosticsMixin {
  /// 栅格化元素
  /// [element] 要栅格化的元素
  /// [elementBounds] 偷换一下元素的边界, 用来栅格化(线条栅格化的情况)
  /// [extend] 扩展的边距. 默认会在元素的边界上, 扩展1个dp的边距
  /// [rasterizeElementList]
  static Future<UiImage?> rasterizeElement(
    ElementPainter? element, {
    Rect? elementBounds,
    EdgeInsets? extend,
    @defInjectMark BoxFit? fit /*默认 .contain*/,
    int? maxWidth,
    int? maxHeight,
    //--
    double? pixelRatio,
  }) async {
    /*assert(() {
      extend = EdgeInsets.zero;
      return true;
    }());
    debugger();*/
    if (element == null) {
      return null;
    }
    final bounds = elementBounds ?? element.paintProperty?.getBounds(true);
    if (bounds == null) {
      return null;
    }
    //保证1个像素的大小
    final width = max(1, bounds.width);
    final height = max(1, bounds.height);
    Size size = Size(
      width + (extend?.horizontal ?? 0),
      height + (extend?.vertical ?? 0),
    );
    final src = Rect.fromLTWH(bounds.left, bounds.top, size.width, size.height);
    //--
    if (maxWidth != null || maxHeight != null) {
      double? scaleWidth;
      if (maxWidth != null) {
        if (size.width > maxWidth) {
          //宽度超出, 需要缩小宽度
          scaleWidth = maxWidth / size.width;
        }
      }
      double? scaleHeight;
      if (maxHeight != null) {
        if (size.height > maxHeight) {
          scaleHeight = maxHeight / size.height;
        }
      }
      if (scaleWidth != null && scaleHeight != null) {
        //都需要缩小
        final scale = min(scaleWidth, scaleHeight);
        size = Size(size.width * scale, size.height * scale);
      } else if (scaleWidth != null || scaleHeight != null) {
        final scale = scaleWidth ?? scaleHeight ?? 1;
        size = Size(size.width * scale, size.height * scale);
      }
      fit ??= .contain;
    }
    //--
    final result = await drawImage(size, (canvas) {
      canvas.drawInRect(
        size.toRect(),
        src,
        () {
          element.painting(canvas, const PaintMeta(host: rasterizeElementHost));
        },
        dstPadding: extend,
        fit: fit,
      );
    }, pixelRatio);
    /*final base64 = await result.toBase64();
    debugger();*/
    return result;
  }

  ///[rasterizeElement]
  static Future<UiImage?> rasterizeElementList(
    List<ElementPainter>? elements, {
    Rect? elementBounds,
    EdgeInsets? extend,
    int? maxWidth,
    int? maxHeight,
    double? pixelRatio,
  }) async {
    if (isNil(elements)) {
      return null;
    }
    final group = ElementGroupPainter();
    group.resetChildren(elements);
    return rasterizeElement(
      group,
      elementBounds: elementBounds,
      extend: extend,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      pixelRatio: pixelRatio,
    );
  }

  final CanvasDelegate canvasDelegate;

  /// 坐标系管理
  late CanvasAxisManager axisManager = CanvasAxisManager(this);

  /// 画布内容管理, 可见背景, 背景颜色等
  late CanvasContentManager contentManager = CanvasContentManager(this);

  /// 元素管理
  CanvasElementManager get canvasElementManager =>
      canvasDelegate.canvasElementManager;

  /// 监视信息, 比如缩放比例, fps帧率等
  late CanvasMonitorPainter monitorPainter = CanvasMonitorPainter(
    canvasDelegate,
  );

  CanvasPaintManager(this.canvasDelegate);

  /// 绘制边界大小更新后触发, 用来定位坐标系的绘制位置
  /// [CanvasDelegate.layout]
  @entryPoint
  void onUpdatePaintBounds() {
    if (canvasDelegate.canvasStyle.showAxis) {
      final paintBounds = canvasDelegate.canvasViewBox.paintBounds;
      final xAxisLeft = paintBounds.left + axisManager.yAxisWidth;
      final yAxisTop = paintBounds.top + axisManager.xAxisHeight;
      axisManager.xAxisBounds = Rect.fromLTRB(
        xAxisLeft,
        paintBounds.top,
        paintBounds.right,
        paintBounds.top + axisManager.xAxisHeight,
      );
      axisManager.yAxisBounds = Rect.fromLTRB(
        paintBounds.left,
        yAxisTop,
        paintBounds.left + axisManager.yAxisWidth,
        paintBounds.bottom,
      );
    } else {
      axisManager.xAxisBounds = null;
      axisManager.yAxisBounds = null;
    }
  }

  /// [canvas] 最原始的canvas, 未经过加工处理
  /// 由[CanvasDelegate.paint]驱动
  @entryPoint
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    canvas.withOffset(offset, () {
      //开始绘制流程
      if (isDebug) {
        /*canvas.drawRect(canvasDelegate.canvasViewBox.canvasBounds,
            Paint()..color = Colors.blue);*/
      }
      final viewBox = canvasDelegate.canvasViewBox;
      final paintMeta = PaintMeta(
        host: canvasDelegate,
        paintContext: context,
        originMatrix: viewBox.originMatrix,
        canvasMatrix: viewBox.canvasMatrix,
        viewBounds: viewBox.paintBounds,
      );

      //1: 绘制背景画布内容
      contentManager.painting(canvas, paintMeta);
      //2: 绘制坐标系
      axisManager.painting(canvas, paintMeta);
      //3: 绘制元素/以及控制点
      canvasElementManager.paintElements(canvas, paintMeta);
      //4: 绘制参考系
      axisManager.paintRefLine(canvas, paintMeta);
      //5: 绘制监视信息
      if (canvasDelegate.canvasStyle.showMonitor) {
        monitorPainter.painting(canvas, paintMeta);
      }
    });
    /*canvas.drawRect(canvasDelegate.canvasViewBox.canvasBounds + offset,
        Paint()..color = Colors.blue);
    TextPainter(
        text: TextSpan(
            text: '${canvasDelegate.repaint.value}',
            style: const TextStyle(
              color: Colors.redAccent,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            )),
        textDirection: TextDirection.ltr)
      ..layout()
      ..paint(canvas, offset);*/
  }

  @override
  String toStringShort() =>
      '画布大小:${canvasDelegate.canvasViewBox.paintBounds} '
      '可视区域:${canvasDelegate.canvasViewBox.canvasSceneVisibleBounds} ';

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty('坐标系单位', axisManager.axisUnit));
    properties.add(
      DiagnosticsProperty('画布大小', canvasDelegate.canvasViewBox.paintBounds),
    );
    properties.add(
      DiagnosticsProperty(
        '可视区域',
        canvasDelegate.canvasViewBox.canvasSceneVisibleBounds,
      ),
    );
  }
}
