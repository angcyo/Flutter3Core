//import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';

import 'dart:async';
import 'dart:developer';

import 'package:flutter3_basics/flutter3_basics.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @since 2024/01/15
/// Android iOS 通用扩展
///
/// `image_gallery_saver_plus: ^5.1.1`
///
extension ImageGalleryEx on UiImage {
  /// 保存图片到相册
  /// https://pub.dev/packages/image_gallery_saver
  /// https://juejin.cn/post/7249347871564300345
  FutureOr<dynamic> saveToGallery({
    String? albumName,
    String? fileName,
    UiImageByteFormat format = UiImageByteFormat.png,
  }) async {
    /*final bytes = await toBytes(format);
    if (bytes == null) {
      return null;
    }
    return ImageGallerySaverPlus.saveImage(bytes, name: fileName);*/
    debugger();
  }
}
