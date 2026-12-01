part of '../../flutter3_basics.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @since 2023/10/23
///

/// 创建字符串
String buildStringBuffer(void Function(StringBuffer builder) action) {
  StringBuffer stringBuffer = StringBuffer();
  action(stringBuffer);
  return stringBuffer.toString();
}

String buildString(void Function(StringBuilder builder) action) =>
    stringBuilder(action);

String stringBuilder(void Function(StringBuilder builder) action) {
  StringBuilder builder = StringBuilder();
  action(builder);
  return builder.toString();
}

class StringBuilder {
  StringBuffer stringBuffer = StringBuffer();

  StringBuilder write(Object? object) {
    if (object != null) {
      stringBuffer.write(object);
    }
    return this;
  }

  StringBuilder operator +(Object? object) => write(object);

  StringBuilder operator <<(Object? object) => write(object);

  /// 带换行
  StringBuilder operator <=(Object? object) => writeln(object);

  @alias
  StringBuilder add(Object? object) => write(object);

  @alias
  StringBuilder addText(Object? object) => write(object);

  StringBuilder writeln([Object? object = ""]) {
    if (object != null) {
      stringBuffer.writeln(object);
    }
    return this;
  }

  StringBuilder append(
    Object? object, [
    Object? object2,
    Object? object3,
    Object? object4,
    Object? object6,
    Object? object7,
    Object? object8,
    Object? object9,
  ]) {
    if (object != null) {
      stringBuffer.write(object);
    }
    if (object2 != null) {
      stringBuffer.write(object2);
    }
    if (object3 != null) {
      stringBuffer.write(object3);
    }
    if (object4 != null) {
      stringBuffer.write(object4);
    }
    if (object6 != null) {
      stringBuffer.write(object6);
    }
    if (object7 != null) {
      stringBuffer.write(object7);
    }
    if (object8 != null) {
      stringBuffer.write(object8);
    }
    if (object9 != null) {
      stringBuffer.write(object9);
    }
    return this;
  }

  @alias
  StringBuilder appendLn(
    Object? object, [
    Object? object2,
    Object? object3,
    Object? object4,
    Object? object6,
    Object? object7,
    Object? object8,
    Object? object9,
  ]) => appendLine(
    object,
    object2,
    object3,
    object4,
    object6,
    object7,
    object8,
    object9,
  );

  StringBuilder appendLine(
    Object? object, [
    Object? object2,
    Object? object3,
    Object? object4,
    Object? object6,
    Object? object7,
    Object? object8,
    Object? object9,
  ]) {
    if (object != null) {
      stringBuffer.writeln(object);
    }
    if (object2 != null) {
      stringBuffer.writeln(object2);
    }
    if (object3 != null) {
      stringBuffer.writeln(object3);
    }
    if (object4 != null) {
      stringBuffer.writeln(object4);
    }
    if (object6 != null) {
      stringBuffer.writeln(object6);
    }
    if (object7 != null) {
      stringBuffer.writeln(object7);
    }
    if (object8 != null) {
      stringBuffer.writeln(object8);
    }
    if (object9 != null) {
      stringBuffer.writeln(object9);
    }
    return this;
  }

  StringBuilder newLine() {
    stringBuffer.writeln();
    return this;
  }

  StringBuilder newLineIfNotEmpty() {
    if (stringBuffer.isNotEmpty) {
      stringBuffer.writeln();
    }
    return this;
  }

  @alias
  StringBuilder appendLineIfNotEmpty() => newLineIfNotEmpty();

  void appendAll(Object? msg) {
    if (msg == null) {
      return;
    }
    final list = msg.toString().split('\n');
    list.forEachIndexed((index, element) {
      if (index == list.lastIndex) {
        stringBuffer.write(element);
      } else {
        stringBuffer.writeln(element);
      }
    });
  }

  @override
  String toString() {
    return stringBuffer.toString();
  }
}

extension StringUtilsEx on String {
  /// 获取gravatar头像地址
  String get gravatarUrl {
    return 'https://www.gravatar.com/avatar/${this.md5()}';
  }
}
