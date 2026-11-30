part of '../../flutter3_basics.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/11/29
///
/// 距离长度
@immutable
class DistanceLength {
  /// 根据点 p1 和中心点 c，获取八方向的 Alignment
  static Alignment getAlignment8(Offset p1, Offset c) {
    final dx = p1.dx - c.dx;
    final dy = p1.dy - c.dy;

    if (dx == 0 && dy == 0) return .center;

    final angle = math.atan2(dy, dx);
    final index = ((angle / (math.pi / 4)).round() + 8) % 8;

    const directions = [
      Alignment.centerRight,
      Alignment.bottomRight,
      Alignment.bottomCenter,
      Alignment.bottomLeft,
      Alignment.centerLeft,
      Alignment.topLeft,
      Alignment.topCenter,
      Alignment.topRight,
    ];

    return directions[index];
  }

  /// 第一个点
  final Offset start;

  /// 第二个点
  final Offset end;

  const DistanceLength(this.start, this.end);

  /// 从指针事件创建
  factory DistanceLength.fromPointerEvent(
    PointerEvent start,
    PointerEvent end,
  ) {
    return DistanceLength(end.localPosition, start.localPosition);
  }

  //MARK: - method

  /// X的距离
  double get distanceX => end.dx - start.dx;

  /// Y的距离
  double get distanceY => end.dy - start.dy;

  /// 距离
  double get distance =>
      math.sqrt(distanceX * distanceX + distanceY * distanceY);

  /// 根据 Alignment 计算有符号斜边移动距离
  ///
  /// - [center]参考中心
  /// - [alignment]参考方位
  ///
  /// alignment: 移动方向参考
  /// 返回值：
  ///   正数：沿 Alignment 向[Alignment.center]方向移动
  ///   负数：沿 Alignment 向[Alignment.center]相反方向移动
  double distanceWithAlignment({
    Offset? center,
    Alignment? alignment,
    //double tolerance = 0.001,
  }) {
    alignment ??= getAlignment8(start, center ?? Offset.zero);

    final dx = distanceX;
    final dy = distanceY;

    // Alignment 指向 Center 的方向，即反转 Alignment 向量
    final dirX = -alignment.x;
    final dirY = -alignment.y;

    final length = math.sqrt(dirX * dirX + dirY * dirY);

    if (length == 0) return 0;

    // 单位方向向量
    final unitX = dirX / length;
    final unitY = dirY / length;

    // 有符号投影距离
    return dx * unitX + dy * unitY;

    /*final dx = distanceX;
    final dy = distanceY;

    // Alignment 转换为单位方向向量
    final length = math.sqrt(
      alignment.x * alignment.x + alignment.y * alignment.y,
    );

    if (length == 0) return 0;

    final dirX = alignment.x / length;
    final dirY = alignment.y / length;

    // 向量投影，保留正反方向
    return dx * dirX + dy * dirY;*/

    /*final dx = distanceX;
    final dy = distanceY;

    final distance = this.distance;

    if (distance == 0) return 0;

    final directionLength = math.sqrt(
      alignment.x * alignment.x + alignment.y * alignment.y,
    );

    if (directionLength == 0) return 0;

    final dot = dx * alignment.x + dy * alignment.y;

    // 判断是否与参考方向平行
    final cross = dx * alignment.y - dy * alignment.x;

    if (cross.abs() > distance * directionLength * tolerance) {
      return 0;
    }

    return dot >= 0 ? distance : -distance;*/
  }
}

extension DistanceOffsetEx on Offset {
  /// 移动是否超过阈值.
  bool isMoveExceed(Offset? other, [double threshold = kTouchMoveSlop]) {
    if (other == null) {
      return false;
    }
    return (dx - other.dx).abs() >= threshold ||
        (dy - other.dy).abs() >= threshold;
  }

  /// 移动是否超过阈值.
  bool isExceed([double threshold = kTouchMoveSlop]) {
    return dx.abs() >= threshold || dy.abs() >= threshold;
  }
}
