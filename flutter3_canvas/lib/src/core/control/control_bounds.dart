part of '../../../flutter3_canvas.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/11/29
///
/// 控制点边界信息
class ControlBounds {
  /// 控制点的坐标边界
  Rect bounds;

  //MARK: - ref

  /// 控制点相对于的参考坐标边界
  Rect? refBounds;

  /// 控制点相对于[refBounds]的对齐方式
  Alignment refAlign;

  ControlBounds(this.bounds, {this.refBounds, required this.refAlign});

  /// 从圆心, 半径创建
  ControlBounds.fromCenter(
    Offset center,
    double radius, {
    Offset centerOffset = Offset.zero,
    this.refBounds,
    this.refAlign = .center,
  }) : bounds = Rect.fromCenter(
         center: center + centerOffset,
         width: radius * 2,
         height: radius * 2,
       );

  //MARK: - method

  /// 是否包含指定的点
  bool contains(Offset offset) => bounds.contains(offset);

  @override
  String toString() {
    return 'ControlBounds(bounds: $bounds, refBounds: $refBounds, refAlign: $refAlign)';
  }
}
