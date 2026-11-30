part of '../../flutter3_basics.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/11/30
///
/// 圆形信息
@immutable
class CircleInfo {
  /// 圆心
  final Offset center;

  /// 半径
  final double radius;

  const CircleInfo(this.center, this.radius);

  /// 从2个点创建
  /// - [clockwise] = true：圆弧沿 Flutter 屏幕坐标系的顺时针方向。
  /// - [sagitta]：弓高的绝对值，必须大于 0。
  /// 返回圆心和半径。
  /// 计算的是经过两个端点、符合指定方向的圆弧。
  factory CircleInfo.fromPoints(
    Offset p1,
    Offset p2, {
    double? sagitta,
    bool clockwise = true,
  }) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    sagitta ??= dy.abs();

    final d = sqrt(dx * dx + dy * dy);

    if (d < 1e-9 || sagitta <= 0) {
      return CircleInfo(Offset.zero, 0);
    }

    final s = sagitta.abs();

    // 圆半径
    final radius = d * d / (8 * s) + s / 2;

    // 两点中点
    final midpoint = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);

    // 单位法向量（Flutter 坐标系）
    final nx = -dy / d;
    final ny = dx / d;

    // 顺时针弧凸起方向为 +N
    final direction = clockwise ? 1.0 : -1.0;

    // 圆心到弦中点的有符号距离
    final offset = s - radius;

    final center = Offset(
      midpoint.dx + direction * nx * offset,
      midpoint.dy + direction * ny * offset,
    );

    return CircleInfo(center, radius);
  }
}
