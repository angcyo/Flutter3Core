import 'package:flutter3_basics/flutter3_basics.dart';
import 'package:pasteboard/pasteboard.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/09/15
///
/// 允许从剪贴板读取图像和文件，以及向剪贴板写入文件。

/// 读取剪切板中的图像
/// available on iOS, Desktop, Web, Android
///
/// - [$pasteboardImage]
/// - [$setPasteboardImage]
Future<UiImage?> get $pasteboardImage async {
  try {
    final imageBytes = await Pasteboard.image;
    //print(imageBytes?.length);
    return imageBytes?.toImage();
  } catch (e) {
    assert(() {
      l.e(e);
      return true;
    }());
    return null;
  }
}

/// 写入剪切板中的图像
/// available on iOS, Android, Web
/// - Windows 测试有效 / 复制的[UiImage], 在粘贴时背景是黑色的
///
/// - [$pasteboardImage]
/// - [$setPasteboardImage]
Future<bool> $setPasteboardImage(UiImage? image) async {
  try {
    if (image != null) {
      await Pasteboard.writeImage(await image.toBytes());
    } else {
      await Pasteboard.writeImage(null);
    }
    return true;
  } catch (e) {
    assert(() {
      l.e(e);
      return true;
    }());
    return false;
  }
}

/// 读取剪切板中的文件路径
/// available on Desktop, Android.
/// - Windows 测试有效
Future<List<String>?> get $pasteboardFiles async {
  try {
    final files = await Pasteboard.files();
    //print(imageBytes?.length);
    return files;
  } catch (e) {
    assert(() {
      l.e(e);
      return true;
    }());
    return null;
  }
}

/// 写入剪切板中的文件路径
/// Only available on desktop platforms.
Future<bool> $setPasteboardFiles(List<String>? files) async {
  try {
    if (files != null) {
      await Pasteboard.writeFiles(files);
      return true;
    }
    return false;
  } catch (e) {
    assert(() {
      l.e(e);
      return true;
    }());
    return false;
  }
}

/// 读取剪切板中的文本
/// available on iOS, Desktop, Web, Android
Future<String?> get $pasteboardText async {
  try {
    final text = await Pasteboard.text;
    //print(imageBytes?.length);
    return text;
  } catch (e) {
    assert(() {
      l.e(e);
      return true;
    }());
    return null;
  }
}

/// 写入剪切板中的文本
/// available on iOS, Android, Web
/// - Windows 测试有效
bool $setPasteboardText(String? text) {
  try {
    if (text != null) {
      Pasteboard.writeText(text);
      return true;
    }
    return false;
  } catch (e) {
    assert(() {
      l.e(e);
      return true;
    }());
    return false;
  }
}
