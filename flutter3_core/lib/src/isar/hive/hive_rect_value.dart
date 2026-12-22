part of '../../../flutter3_core.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/22
///
/// 持久化[Rect]类型
///
/// - [HiveStringValue]
/// - [HiveRectValue]
@immutable
@hiveFlag
final class HiveRectValue {
  /// 关键key
  final String key;

  /// 将这个值转存到另一个key中
  final String? relayKey;

  /// 默认值
  final Rect? def;

  const HiveRectValue(this.key, {this.def, this.relayKey});

  //MARK: - setter

  /// 赋值操作符
  Rect? operator <<(Rect? value) {
    final str = value?.ltrbString;
    key.hivePut(str);
    relayKey?.hivePut(str);
    return value;
  }

  /// 赋值
  Rect? set(Rect? value) => this << value;

  //MARK: - getter

  /// 获取
  Rect? get value => key.hiveGet<String?>()?.tryParseLTRBRect ?? def;

  /// 获取
  Rect? get() => value;

  /// 获取一个非空值
  Rect get it => value ?? Rect.zero;

  //MARK: - other

  /// 判断是否和[Rect]对象相等
  bool isEqual(Rect? value) => value == this.value;

  @override
  bool operator ==(Object other) {
    if (other is HiveRectValue) {
      return other.value == value;
    }
    return this == other;
  }

  @override
  int get hashCode => value?.hashCode ?? super.hashCode;
}

/// [HiveRectValue]
HiveRectValue $hiveRect(String? key, {Rect? def, String? relayKey}) =>
    HiveRectValue(key ?? $uuid, def: def, relayKey: relayKey);
