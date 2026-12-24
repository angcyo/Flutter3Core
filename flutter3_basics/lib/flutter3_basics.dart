library;

import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter3_basics/flutter3_basics.dart';
import 'package:hsluv/hsluvcolor.dart';
import 'package:html_unescape_xx/html_unescape.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:meta/meta_meta.dart';
import 'package:palette_generator_master/palette_generator_master.dart';
import 'package:universal_platform/universal_platform.dart';
import 'package:uuid/uuid.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

import 'assets_generated/assets.gen.dart';

export 'package:async/async.dart';
export 'package:clock/clock.dart';
export 'package:collection/collection.dart';
export 'package:crypto/crypto.dart';
export 'package:equatable/equatable.dart';
export 'package:fixnum/fixnum.dart';
export 'package:flutter3_res/flutter3_res.dart';
export 'package:flutter_isolate/flutter_isolate.dart';
export 'package:flutter_localizations/flutter_localizations.dart';
export 'package:hsluv/hsluv.dart';
export 'package:matrix4_transform/matrix4_transform.dart';
export 'package:meta/meta.dart';
export 'package:nil/nil.dart';
export 'package:time/time.dart';
export 'package:vector_math/vector_math_64.dart'
    show Vector, Vector2, Vector3, Vector4, Quaternion, Matrix3, Matrix4;

export 'src/basics/basics_actions.dart';
export 'src/component/dart_scope_functions.dart';
export 'src/component/rnd.dart';
export 'src/log/log_scope.dart';
export 'src/mode/lib_app_setting_bean.dart';
export 'src/mode/lib_app_version_bean.dart';
export 'src/mode/lib_geo_ip_bean.dart';
export 'src/mode/lib_label_value_bean.dart';
export 'src/utils/hex.dart';
export 'src/widgets/simple_app.dart';

//export 'package:leak_tracker/leak_tracker.dart';

// @formatter:off
part 'src/basics/basics.dart';
part 'src/basics/basics_animation.dart';
part 'src/basics/basics_async.dart';
part 'src/basics/basics_breakpoints.dart';
part 'src/basics/basics_bytes.dart';
part 'src/basics/basics_color.dart';
part 'src/basics/basics_crypto.dart';
part 'src/basics/basics_date_time.dart';
part 'src/basics/basics_debug.dart';
part 'src/basics/basics_decoration.dart';
part 'src/basics/basics_display.dart';
part 'src/basics/basics_dynamic.dart';
part 'src/basics/basics_event.dart';
part 'src/basics/basics_ex.dart';
part 'src/basics/basics_file.dart';
part 'src/basics/basics_geometry.dart';
part 'src/basics/basics_image.dart';
part 'src/basics/basics_io.dart';
part 'src/basics/basics_layout.dart';
part 'src/basics/basics_math.dart';
part 'src/basics/basics_navigator.dart';
part 'src/basics/basics_notifier.dart';
part 'src/basics/basics_painting.dart';
part 'src/basics/basics_path.dart';
part 'src/basics/basics_render.dart';
part 'src/basics/basics_scroll.dart';
part 'src/basics/basics_state_property.dart';
part 'src/basics/basics_ui.dart';
part 'src/basics/custom_page_route.dart';
part 'src/basics/matrix_ex.dart';
part 'src/basics/system.dart';
part 'src/bom.dart';
part 'src/component/app_lifecycle_mixin.dart';
part 'src/component/async_operation.dart';
part 'src/component/batch_completer.dart';
part 'src/component/circle_info.dart';
part 'src/component/compliance.dart';
part 'src/component/custom_painter.dart';
part 'src/component/data_chunk_info.dart';
part 'src/component/date_template_parser.dart';
part 'src/component/debounce.dart';
part 'src/component/default_extension_map.dart';
part 'src/component/distance_length.dart';
part 'src/component/four_point.dart';
part 'src/component/fps.dart';
part 'src/component/frame_paint.dart';
part 'src/component/future_cancel.dart';
part 'src/component/gradient/gradient_borders.dart';
part 'src/component/hook.dart';
part 'src/component/id_gen.dart';
part 'src/component/key_event_mixin.dart';
part 'src/component/limit.dart';
part 'src/component/list_string.dart';
part 'src/component/listenable.dart';
part 'src/component/live_stream_controller.dart';
part 'src/component/mutex_key.dart';
part 'src/component/number_template_parser.dart';
part 'src/component/painter.dart';
part 'src/component/provider.dart';
part 'src/component/r_exception.dart';
part 'src/component/request_page.dart';
part 'src/component/shortcut_matcher.dart';
part 'src/component/stack_list.dart';
part 'src/component/string_cache.dart';
part 'src/component/string_iterator.dart';
part 'src/component/substring_highlight.dart';
part 'src/component/task_queue.dart';
part 'src/component/throttle.dart';
part 'src/component/undo_manager.dart';
part 'src/component/uri_transform.dart';
part 'src/component/value_change_mixin.dart';
part 'src/component/version_matcher.dart';
part 'src/debug/debug.dart';
part 'src/debug/debug_keys.dart';
part 'src/debug/navigator_observer_log.dart';
part 'src/debug/state_log.dart';
part 'src/global/global.dart';
part 'src/global/global_config.dart';
part 'src/global/global_constants.dart';
part 'src/global/global_initialize.dart';
part 'src/global/global_overlays.dart';
part 'src/global/global_theme.dart';
part 'src/global/global_typedef.dart';
part 'src/global/keyboard/shortcut_config_bean.dart';
part 'src/global/keyboard/shortcut_config_manager.dart';
part 'src/global/keyboard/shortcut_manager.dart';
part 'src/global/overlay/overlay_animation.dart';
part 'src/global/overlay/overlay_manage.dart';
part 'src/global/overlay/overlay_notification.dart';
part 'src/global/overlay/overlay_stacked.dart';
part 'src/l.dart';
part 'src/meta/meta.dart';
part 'src/meta/package_info_meta.dart';
part 'src/meta/point.dart';
part 'src/overlay/gradient_loading.dart';
part 'src/overlay/loading.dart';
part 'src/overlay/loading_indicator.dart';
part 'src/overlay/loading_overlay.dart';
part 'src/overlay/progress_bar.dart';
part 'src/overlay/rotate_animation.dart';
part 'src/overlay/route_will_pop_scope.dart';
part 'src/overlay/stroke_loading.dart';
part 'src/scope/open_file_scope.dart';
part 'src/scope/window_close_scope.dart';
part 'src/unit/unit.dart';
part 'src/utils/bytes.dart';
part 'src/utils/canvas_intent_actions.dart';
part 'src/utils/file_size.dart';
part 'src/utils/frame_split.dart';
part 'src/utils/l_time.dart';
part 'src/utils/list_utils.dart';
part 'src/utils/password_generator.dart';
part 'src/utils/process_util.dart';
part 'src/utils/shapes.dart';
part 'src/utils/socket_mix.dart';
part 'src/utils/string_utils.dart';
part 'src/utils/text_span_builder.dart';
part 'src/widgets/anchor_location_layout.dart';
part 'src/widgets/anchor_overlay_layout.dart';
part 'src/widgets/anchor_trace_layout.dart';
part 'src/widgets/any_widget.dart';
part 'src/widgets/arrow_widget.dart';
part 'src/widgets/bounds_widget.dart';
part 'src/widgets/data_provider.dart';
part 'src/widgets/empty.dart';
part 'src/widgets/hover_anchor_layout.dart';
part 'src/widgets/ignore_self_pointer.dart';
part 'src/widgets/last_extend_row.dart';
part 'src/widgets/local_location_widget.dart';
part 'src/widgets/media_query_data_widget.dart';
part 'src/widgets/mouse_region_scope.dart';
part 'src/widgets/offset_paint_widget.dart';
part 'src/widgets/path_widget.dart';
part 'src/widgets/pointer_listener.dart';
part 'src/widgets/preferred_size_sliver_app_bar.dart';
part 'src/widgets/progress_listener.dart';
part 'src/widgets/rebuild_widget.dart';
part 'src/widgets/scale_animation.dart';
part 'src/widgets/test_constraints_layout.dart';
part 'src/widgets/touch_detector_widget.dart';
part 'src/widgets/value_listener.dart';

// @formatter:on

/// 类型重定义
typedef UiImage = ui.Image;
typedef UiPicture = ui.Picture;
typedef UiPath = ui.Path;
typedef UiColor = ui.Color;
typedef UiBlendMode = ui.BlendMode;
typedef UiOffset = ui.Offset;
typedef UiSize = ui.Size;
typedef UiRect = ui.Rect;
typedef UiTextStyle = ui.TextStyle;
typedef UiImageByteFormat = ui.ImageByteFormat;
typedef UiPixelFormat = ui.PixelFormat;
typedef UiImageFilter = ui.ImageFilter;
typedef UiColorFilter = ui.ColorFilter;
typedef UiGradient = ui.Gradient;
typedef UiPlatformDispatcher = ui.PlatformDispatcher;
typedef UiLocale = ui.Locale;
typedef UiPaintingStyle = ui.PaintingStyle;
typedef UiLineMetrics = ui.LineMetrics;
typedef UiAppExitResponse = ui.AppExitResponse;
typedef AnimateAction = void Function(AnimationController controller);
typedef NumFormat = String? Function(num? number);

/// [GestureTapCallback]
typedef GestureContextTapCallback = void Function(BuildContext contet);

/// [GestureLongPressCallback]
typedef GestureContextLongPressCallback = void Function(BuildContext contet);

/// [GestureContextTapCallback] 带按下事件信息的回调
typedef GestureContextTapDownCallback =
void Function(BuildContext contet, TapDownDetails details);

/// [GestureTapCallback] 异步手势回调
/// [GestureContextTapCallback]
typedef AsyncGestureContextTapCallback = FutureOr Function(BuildContext contet);

/// 像素配置类型
enum PixelConfigType {
  rgb565(".rgb565"),
  rgb565a8(".rgb565a8"),
  rgba8888(".rgba8888"),
  ;

  /// 后缀
  final String suffix;

  const PixelConfigType(this.suffix);
}

///[isNullOrEmpty]
bool isNil(dynamic value) => isNullOrEmpty(value);

/// 判断2个bool值是否相等
bool isBoolEqual(bool? a, bool? b, {
  bool defA = false,
  bool defB = false,
}) => (a ?? defA) == (b ?? defB);

/// 当前的数据有多个
bool isMore(dynamic value) {
  if (value is Iterable) {
    return value.length > 1;
  }
  if (value is Map) {
    return value.length > 1;
  }
  return false;
}

/// 这个数字的绝对值。
int abs(int value) => value.abs();

/// 浮点数的绝对值
double fabs(double value) => value.abs();

/// 判断[value]是否为空
bool isNullOrEmpty(dynamic value) {
  if (value == null) {
    return true;
  }
  if (value is String) {
    return value.isEmpty;
  }
  if (value is Iterable) {
    return value.isEmpty;
  }
  if (value is Map) {
    return value.isEmpty;
  }
  if (value is Rect) {
    return value.isEmpty;
  }
  if (value is Size) {
    return value.isEmpty;
  }
  if (value is Path) {
    return value.isEmpty;
  }
  if (value is TextEditingValue) {
    return value.text.isEmpty;
  }
  return false;
}

/// 将所有非空对象转换为字符串
/// [separator] 分隔符
String join(String separator, [
  Object? part1,
  Object? part2,
  Object? part3,
  Object? part4,
  Object? part5,
  Object? part6,
  Object? part7,
  Object? part8,
  Object? part9,
  Object? part10,
  Object? part11,
  Object? part12,
  Object? part13,
  Object? part14,
  Object? part15,
]) {
  return [
    part1,
    part2,
    part3,
    part4,
    part5,
    part6,
    part7,
    part8,
    part9,
    part10,
    part11,
    part12,
    part13,
    part14,
    part15,
  ].whereNotNull().join(separator);
}

//MARK: - assets

/// Flutter3Basics包名
const String libFlutter3BasicsPackage = Assets.package;

/// Png图片资源
const $AssetsPngGen libPngAssets = Assets.png;
const $AssetsSvgGen libSvgAssets = Assets.svg;

/// 情感状态: 加载失败的图片资源key
String libAssetsStateLoadErrorKey = Assets.png.stateLoadError.keyName;

/// 情感状态: 没有数据的图片资源key
String libAssetsStateNoDataKey = Assets.png.stateNoData.keyName;

//MARK: - app

/// 退出应用
/// - [code] 0..255 , 退出码,含义,状态,约定使用范围
///   - 0,       成功 (Success),             唯一,  程序正常完成其所有任务。
///   - 1,       通用错误 (General Error),    失败,  最常见的非零退出码，表示发生了未指明的内部错误、文件未找到等。
///   - 2,       使用错误 (Misuse of Shell),  失败,  通常表示命令参数错误、权限不足或文件不存在等。
///   - 126,     命令不可执行,                 失败,  Shell 找到了命令但无法执行（如权限问题）。
///   - 127,     命令未找到,                   失败,  Shell 无法找到指定的命令。
///   - 128 + N, 信号退出,                    失败,  程序被信号 N 终止。例如，被 SIGKILL 信号 (9) 终止，退出码为 128+9=137。
///
/// - [Isolate.current]
/// - [Isolate.kill]
/// - [exit]
@api
void exitApp([int code = 0]) {
  exit(code);
}

/// 异常退出app
@api
void crashApp([Object? message]) {
  if (message != null) {
    print(message);
  }
  exit(1);
}

//--

@testPoint
void testBasicsLibrary() {
  //importTest();
}
