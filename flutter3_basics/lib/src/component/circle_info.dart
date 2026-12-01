part of '../../flutter3_basics.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/11/30
///
/// 圆形信息
@immutable
class CircleInfo {
  /// 判断圆心相对于 p1 -> p2 连线的位置
  ///  1：右下侧 和 左上侧
  /// -1：右上侧 和 左下侧
  ///  0：在线上
  static int getCenterSide(Offset p1, Offset p2, Offset center) {
    final cross =
        (p2.dx - p1.dx) * (center.dy - p1.dy) -
        (p2.dy - p1.dy) * (center.dx - p1.dx);

    if (cross.abs() < 1e-10) return 0;

    // Flutter Y 轴向下，叉积为正代表屏幕坐标的右侧
    return cross > 0 ? 1 : -1;
  }

  /// 判断点 p2 是否在 p1 的左面
  ///  1：右面
  /// -1：左面
  ///  0：在线上
  static int getPointSideX(Offset p1, Offset p2) {
    return p2.dx == p1.dx
        ? 0
        : p2.dx < p1.dx
        ? -1
        : 1;
  }

  /// 判断点 p2 是否在 p1 的上面
  ///  1：下面
  /// -1：上面
  ///  0：在线上
  static int getPointSideY(Offset p1, Offset p2) {
    return p2.dy == p1.dy
        ? 0
        : p2.dy < p1.dy
        ? -1
        : 1;
  }

  /// 已知圆周点、圆心和目标点，
  /// 计算圆心 -> p2 射线上距离 p2 最近的圆周交点。
  /// ---
  /// 计算 p2 与圆心连线上,距离 p2 最近的圆周交点
  /// [center] 圆心, [p1] 圆上一点(用于求半径), [p2] 外部/内部任意点
  static Offset calculateCircleIntersection({
    required Offset center,
    required Offset p1,
    required Offset p2,
  }) {
    final double radius = (p1 - center).distance; // 半径
    final Offset d = p2 - center; // 方向向量
    final double len = d.distance; // |d|

    if (len < 1e-9) return center; // p2 与圆心重合,无唯一解

    final Offset u = d / len; // 单位向量
    return center + u * radius; // Q = C + r·u
  }

  /// 圆心
  final Offset center;

  /// 半径
  final double radius;

  ///  1：下侧
  /// -1：上侧
  ///  0：在线上
  final int side;

  /// 半径的负值，根据 side 的正负
  double get radiusSide => side * radius;

  const CircleInfo(this.center, this.radius, {this.side = 0});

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
      return CircleInfo(Offset.zero, 0, side: 0);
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

    return CircleInfo(
      center,
      radius,
      side: getPointSideY(p1, p2) /*getCenterSide(p1, p2, center)*/,
    );
  }

  /// 已知圆周上的两个点 p1、p2，并且要求圆心的 X 坐标等于 p1.x，可以通过垂直平分线求出圆心。
  ///
  /// 设：
  /// - p1 = (x1, y1)
  /// - p2 = (x2, y2)
  /// - 圆心 c = (x1, cy)
  ///
  /// - [fromPointsSameX]
  /// - [fromPointsSameY]
  factory CircleInfo.fromPointsSameX(Offset p1, Offset p2, {double? cx}) {
    cx ??= p1.dx;
    final dy = p1.dy - p2.dy;

    if (dy.abs() < 1e-10) {
      return CircleInfo(Offset.zero, 0, side: 0);
    }

    final cy =
        (pow(cx - p1.dx, 2) +
            pow(p1.dy, 2) -
            pow(cx - p2.dx, 2) -
            pow(p2.dy, 2)) /
        (2 * dy);

    final center = Offset(cx, cy);
    final radius = (center - p1).distance;

    return CircleInfo(
      center,
      radius,
      side: getPointSideY(p1, p2) /*getCenterSide(p1, p2, center)*/,
    );

    /*final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;

    // 两点 Y 坐标相同时，不存在有限半径的唯一解
    if (dy.abs() < 1e-10) {
      return CircleInfo(Offset.zero, 0);
    }

    final cy = (dx * dx + p2.dy * p2.dy - p1.dy * p1.dy) / (2 * dy);

    final center = Offset(p1.dx, cy);
    final radius = sqrt(pow(center.dx - p1.dx, 2) + pow(center.dy - p1.dy, 2));

    return CircleInfo(center, radius);*/
  }

  /// 已知圆周上的两个点 p1、p2，并且要求圆心的 Y 坐标等于 p1.y，可以通过垂直平分线求出圆心。
  /// - [fromPointsSameX]
  /// - [fromPointsSameY]
  factory CircleInfo.fromPointsSameY(Offset p1, Offset p2, {double? cy}) {
    cy ??= p1.dy;
    final dx = p1.dx - p2.dx;

    // 两点 X 坐标相同，无法得到有限半径的唯一解
    if (dx.abs() < 1e-10) {
      return CircleInfo(Offset.zero, 0, side: 0);
    }

    final cx =
        (pow(cy - p1.dy, 2) +
            pow(p1.dx, 2) -
            pow(cy - p2.dy, 2) -
            pow(p2.dx, 2)) /
        (2 * dx);

    final center = Offset(cx, cy);
    final radius = (center - p1).distance;

    return CircleInfo(center, radius, side: getPointSideX(p1, p2));
  }

  /// 固定 p1，圆心沿 center -> p1 方向移动
  ///---
  /// 保持 p1 在圆上不变,半径改为 newR,返回新圆心
  /// [center] 原圆心, [keepPoint] 圆上固定点, [newRadius] 新半径
  CircleInfo adjustCircleRadius({
    required Offset keepPoint,
    required double newRadius,
  }) {
    final double r = (center - keepPoint).distance; // 原半径
    if (r < 1e-9) return this; // 圆心与 p1 重合,方向未定义
    final Offset u = (center - keepPoint) / r; // 单位向量 P1 -> C
    return CircleInfo(
      keepPoint + u * newRadius, // C' = P1 + u * newR
      newRadius,
      side: side,
    );
  }

  /// - [keepPoint] 圆上固定点
  /// - [p2] 需要计算的点
  /// @return [p2] 在新圆上的点
  Offset calculateNewPoint({required Offset keepPoint, required Offset p2}) {
    return CircleInfo.calculateCircleIntersection(
      center: center,
      p1: keepPoint,
      p2: p2,
    );
  }
}
