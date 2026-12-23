part of '../../flutter3_basics.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @since 2023/10/20
///

//const kDebugMode = bool.fromEnvironment("dart.vm.product") == false;
/// 默认的小数点后几位
const kDefaultDigits = 2;

/// 一天的毫秒数
const kDay = 24 * 60 * 60 * kSecond;

/// 一小时的毫秒数
const kHour = 60 * 60 * kSecond;

/// 一分钟的毫秒数
const kMinute = 60 * kSecond;

/// 一秒的毫秒数
const kSecond = 1000;

/// [uuid]
/// 默认小写输出 `11341dea9934435487e415bc66048394`
String get $uuid {
  //debugger();
  return uuid();
}

/// ```
/// // Generate a v1 (time-based) id
/// uuid.v1(); // -> '6c84fb90-12c4-11e1-840d-7b25c5ee775a'
///
/// // Generate a v4 (random) id
/// uuid.v4(); // -> '110ec58a-a0f2-4ac4-8393-c866d813b8d1'
///
/// // Generate a v5 (namespace-name-sha1-based) id
/// uuid.v5(Uuid.NAMESPACE_URL, 'www.google.com'); // -> 'c74a196f-f19d-5ea9-bffd-a2742432fc9c'
/// ```
/// 默认小写输出 `11341dea9934435487e415bc66048394`
///
/// - https://pub.dev/packages/flake_uuid
/// - https://pub.dev/packages/ulid
///
//String get uuid => uuidOrigin(true);
String uuid([bool trim = true]) {
  var v4 = const Uuid().v4();
  if (trim) {
    v4 = v4.replaceAll("-" /*RegExp(r'-')*/, '');
  }
  return v4;
}

/// [UniqueKey]
/// [868497392] 28位
/// - [uuid]
/// - [uniqueId]
/// - [microsecondsId]
int get uniqueId => UniqueKey().hashCode;

/// [4219854331] 32位
/// - [uuid]
/// - [uniqueId]
/// - [microsecondsId]
int get microsecondsId => DateTime.now().microsecondsSinceEpoch & 0xFFFFFFFF;

/// 行的分隔符
/// [_newlineRegExp]
/// [Platform.lineTerminator]
String get lineSeparator =>
    Platform.lineTerminator; //Platform.isWindows ? "\r\n" : "\n";

/// [WidgetBuilder]
/// [WidgetErrorBuilder]
typedef WidgetErrorBuilder =
    Widget Function(BuildContext context, Object error, StackTrace stackTrace);

/// 判断当前数据是否是普通类型/基础数据类型
bool isBaseType(dynamic value) {
  if (value is num || value is bool || value is String) {
    return true;
  }
  return false;
}

/// 将任意对象转换成json字符串
String? jsonString(dynamic obj, [String? indent]) {
  if (obj == null || obj is! Object) {
    return null;
  }
  return JsonEncoder.withIndent(indent).convert(obj);
}

//region Object 扩展

/// 动态[dynamic]的扩展, 只是在编译的时候有代码提示,
/// 最终还是要对应的类型上有方法才行, 否则会抛异常.
/// ```
/// throw UnimplementedError();
/// ```
extension DynamicEx on dynamic {
  /// [DynamicEx.fromJson]
  /// [ObjectEx.fromJson]
  /// [StringEx.fromJson]
  /// [JsonDecoder]
  /// [JsonEncoder]
  /// [encode]
  /// [_defaultToEncodable]
  /// 从json字符串中解析出对应的数据类型
  dynamic fromJson() =>
      this is String ? (this as String).fromJson() : toString().fromJson();

  Iterable<dynamic>? fromJsonArray() => this is String
      ? (this as String).fromJsonArray()
      : toString().fromJsonArray();

  /// 请在具体的类型上实现[toJson]方法, 否则会抛异常
  /// 此方法通常返回的是Map<String, dynamic>类型
  /// [json.decode(this)]
  /// - [DynamicEx.toJson]
  /// - [StringEx.toJson]
  dynamic toJson() => this.toJson();

  /// 直接转成json字符串
  /// [toJsonString]
  String toJsonString([String? indent]) =>
      (this as Object).toJsonString(indent);

  /// [runtimeType]
  /// [toString]
  /// [classHash]
  String toRuntimeString() => "[$runtimeType]${toString()}";
}

final int __int64MaxValue = double.maxFinite.toInt();

extension ObjectNullEx on Object? {
  bool get isNil => this == null || isNullOrEmpty(this);
}

extension ObjectEx on Object {
  /// 弱引用
  WeakReference<T> toWeakRef<T extends Object>() => WeakReference<T>(this as T);

  /// [runtimeType]
  /// [toString]
  String toRuntimeString() => "[$runtimeType]${toString()}";

  /// [Object]的hash值
  String hash() => hashCode.toRadixString(16);

  /// [Object]的hash值
  String classHash() => "$runtimeType(${hash()})";

  /// 当前字符串是否是有效的json字符串
  bool get isJsonString {
    try {
      toStringOrJson().toJson();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 优先使用[Object]的[toJson]方法转成[String]
  /// 如果没有[toJson]方法,则直接使用[toString]方法
  String toStringOrJson() {
    try {
      final json = toJson();
      return json.toString();
    } catch (e) {
      return toString();
    }
  }

  /// 如果是Json字符串, 则格式化输出
  String formatIfJson({String? indent = '  '}) {
    final text = toStringOrJson();
    try {
      final json = jsonDecode(text);
      final jsonString = JsonEncoder.withIndent(indent).convert(json);
      return jsonString;
    } catch (e) {
      return text;
    }
  }

  void ld() {
    assert(() {
      l.d(this);
      return true;
    }());
  }

  void li() {
    assert(() {
      l.i(this);
      return true;
    }());
  }

  void lw() {
    assert(() {
      l.w(this);
      return true;
    }());
  }

  void le() {
    assert(() {
      l.e(this);
      return true;
    }());
  }

  /// 类型转换
  List<T> ofList<T>() => [this as T];

  /// 数据结构转换成json字符串
  /// ```
  /// @JsonKey(ignore: true)
  /// @JsonKey(includeFromJson: false, includeToJson: false)
  /// ```
  /// [indent] 缩进后就是多行输出, 如果不指定则是单行输出.
  /// 所有的类型, 必须实现`toJson`这个方法, 否则会报错.
  ///
  /// [json]
  /// [JsonKey]
  /// [jsonDecode]
  /// [jsonEncode]
  String toJsonString([String? indent = '  ']) =>
      JsonEncoder.withIndent(indent).convert(this);

  /// [DynamicEx.fromJson]
  /// [ObjectEx.fromJson]
  /// [StringEx.fromJson]
  /// 从json字符串中解析出对应的数据类型
  dynamic fromJson() => toString().fromJson();

  /// 使用[Text]包裹
  /// [textSpan] 富文本.[InlineSpan]->[TextSpan]
  /// ...
  /// [textStyle] 文本样式
  /// [bold] 是否加粗[fontWeight]
  /// [lineHeight].[TextStyle.height] 行高, 默认值`1.464`附近
  /// ...
  /// [highlight] 需要高亮的文本
  /// [highlightList] 需要高亮的文本列表
  /// [caseSensitive] 是否区分大小写
  /// [words] 是否只匹配单词(匹配完整的单词)
  /// ...
  /// [Text]
  /// [RichText]
  /// https://pub.dev/packages/substring_highlight
  /// https://pub.dev/packages/highlightable
  /// https://pub.dev/packages/search_highlight_text
  ///
  /// [selectable] 是否可以选择文本, 使用[SelectableText]小部件实现
  /// [SelectableText]
  Widget text({
    //--
    TextSpan? textSpan,
    //--
    TextStyle? style,
    TextStyle? textStyle,
    //--
    double? fontSize,
    Color? textColor,
    FontWeight? fontWeight,
    double? lineHeight,
    bool? bold /*加粗*/,
    bool isUnderline = false, //下划线
    bool isLineThrough = false, //删除线
    FontStyle? fontStyle,
    String? fontFamily,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
    bool? softWrap,
    //--highlight
    Color? highlightColor,
    TextStyle? highlightTextStyle,
    String? highlight,
    List<String>? highlightList,
    bool caseSensitive = false,
    // default is to match substrings (hence the package name!)
    bool words = false,
    //--
    bool selectable = false,
    bool useDefStyle = true /*是否使用默认的文本样式*/,
    String? debugLabel,
  }) {
    textStyle ??=
        style ??
        (useDefStyle ? GlobalConfig.def.globalTheme.textNormalStyle : null);
    if (maxLines != null) {
      overflow ??= .ellipsis;
    }
    if (bold == true) {
      fontWeight ??= .bold;
    }

    //普通文本处理
    if (textStyle != null) {
      //如果style不为空, 则使用参数覆盖style
      if (fontSize != null ||
          textColor != null ||
          fontWeight != null ||
          fontFamily != null ||
          fontStyle != null ||
          lineHeight != null ||
          isUnderline ||
          isLineThrough) {
        textStyle = textStyle.copyWith(
          fontSize: fontSize ?? textStyle.fontSize,
          color: textColor ?? textStyle.color,
          fontWeight: fontWeight ?? textStyle.fontWeight,
          fontStyle: fontStyle ?? textStyle.fontStyle,
          fontFamily: fontFamily ?? textStyle.fontFamily,
          height: lineHeight ?? textStyle.height,
          decorationColor: textColor ?? textStyle.color,
          decoration: TextDecoration.combine([
            if (isUnderline) TextDecoration.underline,
            if (isLineThrough) TextDecoration.lineThrough,
          ]),
        );
      }
    }

    //style参数为空, 则使用参数创建样式
    final innerTextStyle =
        textStyle ??
        (fontSize == null &&
                textColor == null &&
                fontWeight == null &&
                fontFamily == null &&
                fontStyle == null &&
                lineHeight == null &&
                !isUnderline &&
                !isLineThrough
            ? null
            : TextStyle(
                fontSize: fontSize,
                color: textColor,
                fontWeight: fontWeight,
                fontStyle: fontStyle,
                fontFamily: fontFamily,
                height: lineHeight,
                decorationColor: textColor,
                decoration: TextDecoration.combine([
                  if (isUnderline) TextDecoration.underline,
                  if (isLineThrough) TextDecoration.lineThrough,
                ]),
              ));

    //使用正则匹配高亮文本
    final highlightHandle =
        !isNullOrEmpty(highlight) || !isNullOrEmpty(highlightList);
    if (highlightHandle) {
      highlightTextStyle ??= innerTextStyle?.copyWith(
        color: highlightColor ?? Colors.red,
      );

      final children = SubstringHighlight.build(
        toString(),
        words: words,
        caseSensitive: caseSensitive,
        term: highlight,
        terms: highlightList,
        textStyle: innerTextStyle,
        textStyleHighlight: highlightTextStyle,
      );

      //debugger(when: debugLabel != null);
      //高亮处理
      if (selectable) {
        return SelectableText.rich(
          TextSpan(children: children, style: innerTextStyle),
          style: innerTextStyle,
          textAlign: textAlign,
          maxLines: maxLines,
          /*softWrap: softWrap,
          overflow: overflow,*/
        );
      }
      return Text.rich(
        TextSpan(children: children, style: innerTextStyle),
        style: innerTextStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        softWrap: softWrap,
        overflow: overflow,
      );
    }

    debugger(when: debugLabel != null && highlightHandle);

    if (selectable) {
      //SelectableText
      if (textSpan != null) {
        return SelectableText.rich(
          textSpan,
          style: innerTextStyle,
          textAlign: textAlign,
          maxLines: maxLines,
        );
      }
      return SelectableText(
        "$this",
        style: innerTextStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        /*softWrap: softWrap,
        overflow: overflow,*/
      );
    }

    //text
    if (textSpan != null) {
      return Text.rich(
        textSpan,
        style: innerTextStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        softWrap: softWrap,
        overflow: overflow,
      );
    }
    return Text(
      "$this",
      style: innerTextStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      softWrap: softWrap,
      overflow: overflow,
    );
  }
}

//endregion Object 扩展

//region String 扩展

typedef StringEachCallback = dynamic Function(String element);
typedef StringIndexEachCallback = dynamic Function(int index, String element);

/// 获取剪切板的文本, 读取剪切板文本内容
/// [StringEx.copy]
@allPlatformFlag
Future<String?> getClipboardText() async {
  try {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    return data?.text;
  } catch (e) {
    assert(() {
      l.w(e);
      return true;
    }());
    return null;
  }
}

/// 设置剪切板文本
/// - [setClipboardText]
/// - [getClipboardText]
Future<void> setClipboardText([String? text]) =>
    Clipboard.setData(ClipboardData(text: text ?? ""));

extension PatternEx on Pattern {
  RegExp toRegex() => this is RegExp ? this as RegExp : RegExp("$this");
}

extension StringEx on String {
  /// - [String.endsWith]
  bool endsWiths(List<String> otherList) => otherList.any(endsWith);

  /// 获取非空的字符串
  String? get strOrNull => isNil(this) ? null : this;

  /// 默认不区分大小写判断2个字符串是否相等
  /// - [caseSensitive] 是否区分大小写
  bool equalsIgnoreCase(String? other, {bool caseSensitive = false}) {
    if (other == null) {
      return false;
    }
    return caseSensitive ? toLowerCase() == other.toLowerCase() : this == other;
  }

  //MARK: - json

  /// - [DynamicEx.toJson]
  /// - [StringEx.toJson]
  dynamic toJson() => isNil(this) ? null : jsonDecode();

  //MARK: - semver

  /// https://semver.org/lang/zh-CN/
  /// 语义化版本信息数据
  /// 主版本
  int get major => split(".").getOrNull(0)?.toIntOrNull() ?? 0;

  /// 次版本
  int get minor => split(".").getOrNull(1)?.toIntOrNull() ?? 0;

  /// 修订版本
  int get patch => split(".").getOrNull(2)?.toIntOrNull() ?? 0;

  //MARK: - part

  /// 获取非空的字符串
  String? get orNull => isEmpty ? null : this;

  String? orNull2([bool enable = true]) => enable && isEmpty ? null : this;

  /// 限制字符串返回的最大长度
  /// - [length] 最大返回的长度
  /// - [ellipsis] 超过之后使用"..."
  String limit({int length = 1024 * 64, String? ellipsis = "..."}) {
    if (length > 0 && this.length > length) {
      return substring(0, length).connect(ellipsis);
    }
    return this;
  }

  /// [Uri]
  /// [Uri.host]
  Uri? get uri => Uri.tryParse(this);

  /// 获取当前字符串, 如果为空, 则返回[value]
  String orEmpty(String value) => isEmpty ? value : this;

  /// 追加查询参数
  String? appendUriQuery(Map<String, dynamic>? queryParameters) {
    if (queryParameters == null || queryParameters.isEmpty) {
      return null;
    }
    final uri = this.uri;
    if (uri == null) {
      return null;
    }
    return uri
        .replace(queryParameters: {...uri.queryParameters, ...queryParameters})
        .toString();
  }

  /// [Alignment]
  Alignment? get alignment {
    return switch (this) {
      "topLeft" => .topLeft,
      "topCenter" => .topCenter,
      "topRight" => .topRight,
      "centerLeft" => .centerLeft,
      "centerRight" => .centerRight,
      "bottomLeft" => .bottomLeft,
      "bottomCenter" => .bottomCenter,
      "bottomRight" => .bottomRight,
      _ => null,
    };
  }

  /// 当前类名, 是否是全屏的页面
  bool get isScreenName => endsWith("page") || endsWith("screen");

  /// 获取小数点后的位数
  int get decimalDigits {
    final list = split(".");
    if (list.length <= 1) {
      return 0;
    }
    return list.last.length;
  }

  /// 截取字符串, 超过[length]的部分, 会用[ellipsis]代替
  /// 系统用的时[_kEllipsis]
  String ellipsis(int? length, [String ellipsis = '\u2026']) =>
      (length != null && length < this.length)
      ? "${substring(0, length)}$ellipsis"
      : this;

  /// 从指定的字符串开始, 截取后面的所有字符串
  /// [last] 是否截取最后一个
  /// [substringStart]
  /// [substringEnd]
  String substringEnd(Pattern pattern, [bool last = true]) {
    final int index;
    if (last) {
      index = lastIndexOf(pattern);
    } else {
      index = indexOf(pattern);
    }
    return index == -1 ? this : substring(index + "$pattern".length);
  }

  /// 从0开始, 截取指定字符前的所有字符串
  /// [substringStart]
  /// [substringEnd]
  String substringStart(Pattern pattern, [bool last = false]) {
    final int index;
    if (last) {
      index = lastIndexOf(pattern);
    } else {
      index = indexOf(pattern);
    }
    return index == -1 ? this : substring(0, index);
  }

  /// 将对应的字符串时间转换成13位ms时间戳
  int? toTimestamp([String? pattern = "yyyy-MM-dd HH:mm:ss.SSS"]) =>
      toDateTime(pattern)?.millisecondsSinceEpoch;

  /// 转换成[DateTime]
  /// [pattern] 时间模板 'yyyy-MM-dd'
  /// ```
  /// "yyyy-MM-dd HH:mm:ss" 转换成时间
  /// DateTime toDateTime() => DateTime.parse(this);
  /// ```
  DateTime? toDateTime([String? pattern = "yyyy-MM-dd HH:mm:ss"]) {
    // 解析日期字符串
    try {
      intl.DateFormat inputFormat = intl.DateFormat(pattern);
      return inputFormat.parse(this);
    } catch (e) {
      assert(() {
        l.e(e);
        return true;
      }());
      return null;
    }
  }

  /// 反序字符串
  String get reversed {
    final range = Characters(this).iteratorAtEnd;
    final buffer = StringBuffer();
    while (range.moveBack()) {
      buffer.write(range.current);
    }
    return buffer.toString();
  }

  /// 将unicode字符串值转换成对应的字符串字符
  /// - `&nbsp;` : ` ` 空格
  /// - `&#225;` : `á` 十进制unicode
  /// - `&#xE3;` : `ã` 十六进制unicode
  ///
  /// # 支持码点字符
  /// - 将 Unicode 码点字符串（如 "U+4E2D" 或 "4E2D"）解析为内存中真实的字符 "中"，
  /// - `U+4E2D` : 20013 中
  String get unicode {
    if (startsWith("U+") || startsWith("u+")) {
      // 1. 清理字符串：去掉 "U+" 或 "u+" 前缀
      final hexStr = toUpperCase().replaceAll('U+', '');
      // 2. 将 16 进制字符串解析为 10 进制整型 (int)
      // "4E2D" -> 20013
      final codePoint = int.parse(hexStr, radix: 16);
      // 3. 转换为真实字符
      return String.fromCharCode(codePoint);
    } else {
      return HtmlUnescapeAll().convert(this);
    }
  }

  /// 获取单字符对应的ASCII码
  /// [IntEx.ascii]
  /// [StringEx.ascii]
  int get ascii => codeUnitAt(0);

  /// 获取单字符对应的码点
  /// - [codePointGbk]
  ///
  /// - `啊` : codePoint 21834
  /// - `啊` : codePointGbk 45217
  ///
  int get codePoint => ascii;

  /// 转换为标准的 "U+XXXX" 16进制大写字符串
  String get unicodeStr => "U+${codePoint.toRadixString(16).toUpperCase()}";

  /// 获取[ascii]对应的字节数组
  /// 在都占用1个字节的情况下和[bytes]返回的数据一致.
  ///
  /// - [StringEx.asciiBytes]
  /// - [ListIntEx.charCodes]
  List<int> get asciiBytes => codeUnits;

  int charAt(int index) => codeUnitAt(index);

  /// 从前开始取多少位字符串
  /// - [substring]
  String firstSubstring(int count) {
    return substring(0, min(length, count));
  }

  /// 从后开始取多少位字符串
  /// - [substring]
  String lastSubstring(int count) {
    final length = this.length;
    //return substring(length - min(length, 10));
    return substring(max(0, length - count));
  }

  /// 将ascii对应的int值解析出来
  /// 7e2b7dfc->2116779516
  /// [StringEx.toAsciiInt]
  /// [IntEx.toAsciiString]
  int toAsciiInt() {
    var result = 0;
    final length = this.length * 4;
    forEachIndex((index, char) {
      //7e2b7dfc
      final hex = char.toString();
      final int = hex.toHexInt();
      result = result | (int << (length - (index + 1) * 4));
    });
    return result;
  }

  /// 使用base64加密当前的字符串
  /// 'Dart is open source' -> `RGFydCBpcyBvcGVuIHNvdXJjZQ==`
  String get toBase64 => base64Encode(bytes);

  /// - [StringEx.fromBase64]
  /// - [ListIntEx.toBase64]
  /// - [StringEx.toBase64Bytes]
  Uint8List get toBase64Bytes => base64Decode(this);

  /// 使用base64解密当前的字符串
  /// - [StringEx.fromBase64]
  /// - [ListIntEx.toBase64]
  /// - [StringEx.toBase64Bytes]
  String get fromBase64 => base64Decode(this).utf8Str;

  /// 判断当前字符串是否是http协议开头
  bool get isHttpScheme {
    final lowerCase = toLowerCase();
    return lowerCase.startsWith('http://') || lowerCase.startsWith('https://');
  }

  /// 判断当前字符串是否是ip字符串
  bool get isIpStr => isMatch(r'^(\d{1,3}\.){3}\d{1,3}$');

  /// 判断当前字符串是否是ip v6字符串
  bool get isIpv6Str => isMatch(r'^([0-9a-fA-F]{1,4}:){7}[0-9a-fA-F]{1,4}$');

  /// 取ip地址的前3段
  String get subnet => contains(".") ? substring(0, lastIndexOf('.')) : "";

  String get local => endsWith('.local') ? this : '$this.local';

  /// 判断当前字符串
  /// - 如果是http协议, 则直接返回
  /// - 如果是ip, 则返回 http://ip:port
  /// - 如果是域名, 则返回 http://域名.local:port
  String toLocal([int? port]) {
    port ??= 80;
    if (isHttpScheme /*isMatch(r'^https?://')*/ ) {
      //已经是http开头
      if (port == 80) {
        return this;
      } else {
        return '$this:$port';
      }
    } else if (isIpStr) {
      //ip
      if (port == 80) {
        return 'http://$this';
      } else {
        return 'http://$this:$port';
      }
    } else {
      //域名
      if (port == 80) {
        return 'http://$this.local';
      } else {
        return 'http://$this.local:$port';
      }
    }
  }

  /// 是否是有效的账号
  /// ```
  /// ^[a-zA-Z][a-zA-Z0-9_-]{6,30}$
  /// ^(?:[a-zA-Z0-9_-]+@\w+(?:\.\w+)+|1[3-9]\d{9}|[a-zA-Z0-9_-]{6,30})$
  /// ```
  bool isValidAccount({
    String? regex,
    //--
    int minLength = 6,
    int? maxLength = 30,
  }) =>
      isMatch(regex ?? '^[a-zA-Z0-9_-]{${minLength - 1},${maxLength ?? ""}}\$');

  /// 是否是有效的密码
  /// ```
  /// ^[a-zA-Z0-9_@#$!%*?&-]{6,30}$
  /// ?=(.*[a-zA-Z])(?=.*\d).{6,}$
  /// ^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{6,30}$
  /// ```
  bool isValidPassword({
    String? regex,
    //--
    int minLength = 6,
    int? maxLength = 30,
  }) => isMatch(
    regex ?? '^[a-zA-Z0-9_@#\$!%*?&-]{$minLength,${maxLength ?? ""}}\$',
  );

  /// 判断当前字符串是否是邮箱
  bool get isEmail => isMatch(r'^.+@[a-zA-Z0-9_-]+(\.[a-zA-Z0-9_-]+)+$');

  /// 判断当前字符是否是数字
  bool get isNumber => isMatch(r'^\d+$');

  /// 移除数字
  String get removeNumbers => this.replaceAll(RegExp(r'\d'), '');

  /// 从字符串中提取正负整数数字
  int? get getIntOrNull {
    final reg = RegExp(r'[+-]?\d+');
    final match = reg.firstMatch(this);
    return match?.group(0)?.toInt();
  }

  /// 从字符串中提取正负小数数字
  double? get getDoubleOrNull {
    final reg = RegExp(r'[+-]?\d+(\.\d+)?');
    final match = reg.firstMatch(this);
    return match?.group(0)?.toDouble();
  }

  /// 获取指定索引位置的字符串, 支持安全索引
  /// [negative] 是否要支持-索引
  String? getOrNull(int index, {bool negative = true}) {
    if (negative) {
      if (index < 0) {
        index = length + index;
      }
    }
    if (index >= 0 && index < length) {
      return this[index];
    }
    return null;
  }

  /// 快速散列函数
  /// 针对 Dart 字符串优化的 64 位哈希算法 FNV-1a
  /// https://isar.dev/zh/recipes/string_ids.html#%E5%BF%AB%E9%80%9F%E6%95%A3%E5%88%97%E5%87%BD%E6%95%B0
  int get fastHash {
    var hash = 0xcbf29ce484222325;
    var i = 0;
    while (i < length) {
      final codeUnit = codeUnitAt(i++);
      hash ^= codeUnit >> 8;
      hash *= 0x100000001b3;
      hash ^= codeUnit & 0xFF;
      hash *= 0x100000001b3;
    }
    return hash;
  }

  /// 分割文本, 并且去除空白字符
  List<String> splitAndTrim(
    String separator, {
    bool trim = true,
    bool removeEmpty = true,
  }) {
    final list = split(separator);
    if (removeEmpty) {
      return list
          .map((e) => trim ? e.trim() : e)
          .where((element) => element.isNotEmpty)
          .toList();
    }
    return list.map((e) => trim ? e.trim() : e).toList();
  }

  /// 转换成[utf8]字节数组
  /// [byteData]
  ///
  /// [asciiBytes]
  Uint8List get bytes => utf8.encode(this);

  String get bytesSizeStr => bytes.length.toSizeStr();

  /// 转换成[utf8]字节数组
  /// [bytes]
  ByteData get byteData => ByteData.view(Uint8List.fromList(bytes).buffer);

  /// 重复当前字符串多少次
  String repeat(int count) =>
      count <= 0 ? this : List.filled(count, this).join();

  /// 重复字符串多少次[repeat]
  String operator *(int repeat) =>
      repeat <= 0 ? this : List.filled(repeat, this).join();

  //MARK: - wrap

  /// 调试字符串标识
  String get debug => "$this'";

  /// 将字符串用()圆括号 (Parentheses / Round Brackets)包裹起来
  /// - [wph]
  /// - [wsb]
  /// - [wqj]
  String get wph => "($this)";

  /// 将字符串用[]方括号 (Square Brackets / Brackets)包裹起来
  String get wsb => "[$this]";

  /// （）
  String get wph2 => "（$this）";

  /// 使用「」左角/右角括号, 包裹起来
  /// - 「」 单角引号 (Single Corner Brackets / Single Quotation Marks)
  /// - 『』 双角引号 (Double Corner Brackets)
  /// - ‹›
  /// - «»
  /// - ［］
  /// - 〖〗
  String get wqj => "「$this」";

  ///【】
  String get wsb2 => "【$this】";

  /// 将字符串用{}花括号 (Curly Braces / Braces)包裹起来
  String get wcb => "{$this}";

  /// ｛｝
  String get wcb2 => "｛$this｝";

  /// 将字符串用quoted "" 引号 (Quotation Marks)包裹起来
  /// - 单引号 (Single Quotation Marks)
  String get wqs => '"$this"';

  /// “” “ ” 双引号 (Double Quotation Marks)
  String get wqs2 => "“$this”";

  /// 将字符串用『』 双鱼尾引号 (Square Quotation Marks / Corner Brackets)
  /// - 「 」 单角引号 (Single Corner Brackets / Single Quotation Marks)
  String get wqf => "『$this』";

  /// 将字符串用‹›尖括号 (Angle Brackets / Chevrons)包裹起来
  String get wab => "<$this>";

  /// 将字符串用《》书名号 (Title Mark / Double Angle Quotation Marks)
  String get wtm => "《$this》";

  /// 将字符串用 «» 双角引号 (Guillemets)
  String get wgm => "«$this»";

  /// ‹› 单角引号 (Single Guillemets)
  String get wsg => "‹$this›";

  /// 〈〉 / 〔〕/ 〖〗 / 〘〙 / 〚〛

  /// 拼接字符
  /// - [after] 在后面拼接
  /// - [before] 在前面拼接
  String connect([String? after, String? before]) =>
      "${before ?? ""}$this${after ?? ""}";

  /// 在前面拼接字符
  String cb(String? before) {
    if (before != null && before.isNotEmpty) {
      return "$before$this";
    }
    return this;
  }

  /// 在后面拼接字符
  String ca(String? after) {
    if (after != null && after.isNotEmpty) {
      return "$this$after";
    }
    return this;
  }

  //MARK: - to

  /// 字符串转换成int
  int toInt({int? radix}) => int.parse(this, radix: radix);

  /// 字符串转换成int
  int? toIntOrNull({int? radix}) => int.tryParse(this, radix: radix);

  /// 字符串转换成double
  double toDouble() => double.parse(this);

  double? toDoubleOrNull() => double.tryParse(this);

  /// 字符串转换成布尔
  bool toBool() => bool.parse(this, caseSensitive: false);

  bool? toBoolOrNull() => bool.tryParse(this, caseSensitive: false);

  /// ARGB字符`#ffaabbcc`转换成Color对象
  Color toColor([Color def = Colors.black]) => ColorEx.fromHex(this) ?? def;

  Color? toColorOrNull() => ColorEx.fromHex(this);

  /// 使用json解析字符串, 返回[Map], [List]数据结构
  ///
  /// 支持带有注释和尾随逗号的 JSON https://pub.dev/packages/jsonc
  dynamic jsonDecode() {
    try {
      return json.decode(this);
    } catch (e) {
      assert(() {
        l.e(e);
        return true;
      }());
      return null;
    }
  }

  /// 从json字符串中解析出对应的数据类型
  /// [DynamicEx.fromJson]
  /// [ObjectEx.fromJson]
  /// [StringEx.fromJson]
  /// [JsonDecoder]
  /// [JsonEncoder]
  /// [encode]
  /// [_defaultToEncodable]
  /// [jsonDecode]
  /// - 将`jsonObject`解析成`Map<String, dynamic>`类型
  /// - 将`jsonArray`解析成`List<dynamic>`类型
  /// [fromJsonBeanList]
  /// @return [Map] / [List]
  dynamic fromJson() => json.decode(this);

  /// 将json字符串, 转换成数组对象
  Iterable<dynamic>? fromJsonArray() {
    try {
      return json.decode(this);
    } catch (e, s) {
      assert(() {
        printError(e, s);
        return true;
      }());
      return null;
    }
  }

  /// Bean bean = "".fromJsonBean<Bean>();
  Bean fromJsonBean<Bean>(Bean Function(dynamic json) map) =>
      map(json.decode(this));

  /// List<Bean> list = "[]".fromJsonBeanList<Bean>()`
  /// [Iterable.map]
  List<Bean>? fromJsonBeanList<Bean>(Bean Function(dynamic json) map) =>
      json.decode(this).map<Bean>(map).toList();

  /// 将`jsonArray`解析成`Iterable<dynamic>`类型
  Iterable? fromJsonIterable() => json.decode(this) as Iterable?;

  /// `List<String> list = "[]".fromJsonList<String>()`
  List<T>? fromJsonList<T>() => json.decode(this).cast<T>();

  /// [TextSpan]
  TextSpan toTextSpan({TextStyle? style}) => TextSpan(text: this, style: style);

  ///为每个字符间隔插入一个指定字符
  /// 返回新的字符串
  /// [HexStringEx.fillHexSpace]
  String insertChar(String char) {
    if (isEmpty) {
      return this;
    }
    return split('').join(char);
  }

  /// [File.readAsLines]
  /// [split]
  List<String> lines([Pattern pattern = '\n']) => split(pattern);

  //region 正则

  /// 正则表达式
  RegExp get regex => toRegex();

  /// 当前的文本是否正则匹配通过
  /// ```dart
  /// var string = 'Dash is a bird';
  /// var regExp = RegExp(r'(humming)?bird');
  /// var match = regExp.hasMatch(string); // true
  ///
  /// regExp = RegExp(r'dog');
  /// match = regExp.hasMatch(string); // false
  /// ```
  bool isMatch(String regex) => regex.toRegex().hasMatch(this);

  /// 获取匹配的字符串集合
  /// - [StringEx.getIntList]
  /// - [StringEx.getFloatList]
  /// - [StringEx.matchList]
  /// - [RegExp.allMatches]
  List<String> matchList(Pattern from) =>
      regex.toRegex().allMatches(this).map((e) => e.group(0)!).toList();

  /// 使用正则替换字符串
  /// - [replaceAll]
  /// - [replaceAllVariable]
  String replaceAll(Pattern from, String replace) => from is RegExp
      ? this.replaceAll(from, replace)
      : regex.toRegex().allMatches(this).fold(this, (previousValue, element) {
          return previousValue.replaceRange(
            element.start,
            element.end,
            replace,
          );
        });

  /// 替换正则表达式key对应的内容
  /// 使用正则替换字符串中的{xxx}字符
  /// - 支持 `{xxx}`
  /// - 支持 `{{xxx}}`
  /// ```
  /// "你好，{name}！你的积分是 {score}".replaceAllVariable({
  ///     "name": "angcyo",
  ///     "score": "100",
  ///   });
  /// //你好，angcyo！你的积分是 100
  /// ```
  /// - [params] 需要替换的数据
  /// - [isDoubleBrace] 是否是双花括号`{{}}`, 某则就是`{}`
  /// - [replace] 拦截替换函数, 否则默认使用 [params] 中对应的值
  ///
  /// - [replaceAll]
  /// - [replaceAllVariable]
  String replaceAllVariable(
    Map<String, dynamic>? params, {
    String? regex,
    bool? isDoubleBrace,
    String Function(Match)? replace,
  }) => replaceAllMapped(
    regex ??
        (isDoubleBrace == true
            ? RegExp(r'\{{2}(\w+)\}{2}')
            : RegExp(r'\{(\w+)\}')),
    (match) =>
        replace?.call(match) ??
        params?[match.group(1)!]?.toString() ??
        match.group(0) ??
        match.group(1) ??
        "",
  );

  /// [Match]
  /// [RegExpMatch]
  /// [Match.start]
  /// [Match.end]
  /// [Match.groupCount]
  Iterable<RegExpMatch> allMatches(String regex, [int start = 0]) =>
      regex.toRegex().allMatches(this, start);

  /// 通过正则匹配, 判断字符串中是否包含指定的字符
  /// [match] 是否是全匹配, 否则包含即可
  bool have(Pattern? text, [bool match = false]) {
    if (text == null) {
      return false;
    }
    if (this == text) {
      return true;
    }
    try {
      final regex = text is RegExp ? text : text.toString().toRegex();
      if (match) {
        return regex.hasMatch(this);
      } else {
        return contains(regex);
      }
    } catch (e) {
      return false;
    }
  }

  /// 使用正则, 获取字符串中所有的正负浮点数
  /// - [StringEx.getIntList]
  /// - [StringEx.getFloatList]
  /// - [StringEx.matchList]
  /// - [RegExp.allMatches]
  List<double> getFloatList() {
    const regex = r"[-+]?\d?\.?\d+";
    return allMatches(regex).map((e) => double.parse(e.group(0)!)).toList();
  }

  /// 使用正则, 获取字符串中所有的正负整数
  /// - [StringEx.getIntList]
  /// - [StringEx.getFloatList]
  /// - [StringEx.matchList]
  /// - [RegExp.allMatches]
  List<int> getIntList() {
    const regex = r"[-+]?[0-9]+";
    return allMatches(regex).map((e) => int.parse(e.group(0)!)).toList();
  }

  /// 移除首尾指定的字符
  String trimBoth(String chars) {
    return trimStart(chars).trimEnd(chars);
  }

  /// 移除所有换行符
  String trimLines([String replace = ""]) {
    return replaceAll(r"\n", replace);
  }

  /// 替换头部指定字符
  String trimStart(String chars) {
    if (startsWith(chars)) {
      return substring(chars.length);
    }
    return this;
  }

  /// 替换尾部指定字符串
  String trimEnd(String chars) {
    if (endsWith(chars)) {
      return substring(0, length - chars.length);
    }
    return this;
  }

  //endregion 正则

  //region 加密

  /// [StringEx]
  String sha1() => bytes.sha1();

  /// [StringEx]
  String sha256() => bytes.sha256();

  /// [StringEx] 小写
  String md5() => bytes.md5();

  /// [Uri]
  String decodeUri() {
    try {
      return Uri.decodeFull(this);
    } catch (e) {
      assert(() {
        l.w("无法解码[$this]->$e");
        return true;
      }());
      return this;
    }
  }

  /// [Uri]
  String encodeUri() {
    try {
      return Uri.encodeFull(this);
    } catch (e) {
      assert(() {
        l.w("无法编码[$this]->$e");
        return true;
      }());
      return this;
    }
  }

  //endregion 加密

  /// 去除Url中的参数, 获取没有参数的链接
  String get baseRawUrl {
    //var uri = Uri.parse(this);
    //return uri.replace(queryParameters: null).toString();
    return split("?").first;
  }

  /// [Uri]
  /// [amendScheme] 如果解析失败, 则使用此scheme再解析一次
  /// - [Uri.parse]
  /// - [Uri.tryParse]
  ///
  /// - [Uri.file]
  /// - [Uri.http]
  /// - [Uri.https]
  Uri? toUri([String? amendScheme]) {
    //debugger();
    final uri = Uri.tryParse(this);
    if (isNotEmpty &&
        amendScheme?.isNotEmpty == true &&
        uri?.scheme.isEmpty == true) {
      return Uri.parse("$amendScheme://$this");
    }
    return uri;
  }

  /// 确保前缀是指定的字符串
  /// 返回新的字符串
  String ensurePrefix(String? prefix) {
    if (prefix == null || prefix.isEmpty) {
      return this;
    }
    if (!startsWith(prefix)) {
      return '$prefix$this';
    }
    return this;
  }

  /// 指定[package]的前缀
  /// [package] 包名, 比如`flutter3_basics` 或者`flutter3_core` 或者`flutter3_widgets`
  /// [prefix] 前缀, 比如`assets/images/` 或者`assets/svg/`
  /// 最终返回`packages/flutter3_basics/assets/images/xxx.xxx`
  /// `packages/flutter3_canvas/assets/svg/canvas_lock_point.svg`
  ///
  /// [kDefAssetsPrefix]
  /// [kDefAssetsPngPrefix]
  /// [kDefAssetsSvgPrefix]
  ///
  String ensurePackagePrefix([
    String? package,
    String? prefix = kDefAssetsPrefix,
  ]) {
    if (startsWith("packages/")) {
      //指定了包名根路径
      return this;
    }
    var before = "";
    if (package == null || package.isEmpty) {
    } else {
      before = "packages/$package/";
    }
    if (prefix == null || prefix.isEmpty) {
      return '$before$this';
    }
    if (!startsWith(prefix)) {
      if (prefix.endsWith('/')) {
        return '$before$prefix$this';
      }
      return '$before$prefix/$this';
    }
    return '$before$this';
  }

  /// 确保后缀
  /// 返回新的字符串
  String ensureSuffix(String? suffix) {
    if (suffix == null || suffix.isEmpty) {
      return this;
    }
    if (!endsWith(suffix)) {
      return '$this$suffix';
    }
    return this;
  }

  //region 遍历

  /// 遍历字符串, 不带索引
  /// [callback] 返回true, 中断遍历
  void forEach(StringEachCallback callback) {
    for (var i = 0; i < length; i++) {
      final result = callback(this[i]);
      if (result is bool) {
        if (result) {
          break;
        }
      }
    }
  }

  /// 遍历字符串, 带索引
  /// [callback] 返回true, 中断遍历
  void forEachIndex(StringIndexEachCallback callback) {
    for (var i = 0; i < length; i++) {
      final result = callback(i, this[i]);
      if (result is bool) {
        if (result) {
          break;
        }
      }
    }
  }

  /// 遍历字符串, 不带索引
  void forEachByChars(StringEachCallback callback) {
    for (final element in characters) {
      final result = callback(element);
      if (result is bool) {
        if (result) {
          break;
        }
      }
    }
  }

  /// 遍历字符串, 带索引
  void forEachIndexByChars(StringIndexEachCallback callback) {
    var index = 0;
    for (var element in characters) {
      callback(index++, element);
    }
  }

  //endregion 遍历

  //region 功能

  ///[GlobalConfigEx.openWebUrl]
  Future<bool> openUrl([BuildContext? context]) => openWebUrl(this, context);

  /// 复制当前的字符串到剪切板
  /// ```
  /// ￼
  /// ```
  /// [getClipboardText]
  @allPlatformFlag
  String copy() {
    Clipboard.setData(ClipboardData(text: this));
    return this;
  }

  /// 将`8000`转换成`8.0.0.0`
  String toVersionString() => split("").join(".");

  /// 首字母大写
  /// 将字符串首字母大写，其余部分保持不变
  /// - [titleCase] : 是否其余部分强制小写（Title Case）
  String capitalize({bool titleCase = false}) {
    if (isEmpty) return this;
    final s = this[0].toUpperCase();
    final e = substring(1);
    return titleCase ? "$s${e.toLowerCase()}" : "$s$e";
  }

  /// 从指定的参数中查找符合国际化的字符串, 如果没有则返回当前字符串
  /// ```
  /// "name": "Other Countries/Regions",
  /// "i18nName": "{\"zh\":\"其他国家/地区\"}",
  /// ````
  /// ```
  /// {
  ///   "zh": "- 修复已知问题",
  ///   "en": "- Fix known issues",
  ///   "de": "- Bekannte Probleme behoben",
  /// }
  /// ```
  String orI18n(String? i18nString, {String? lang}) {
    //debugger();
    if (i18nString == null || i18nString.isEmpty) {
      return this;
    }
    try {
      final i18nMap = json.decode(i18nString);
      if (i18nMap is Map) {
        //globalConfig.locale
        //GlobalConfig.def.locale?.languageCode;
        final locale = GlobalConfig.def.locale ?? platformLocale;
        return i18nMap[lang] ??
            i18nMap[locale.toString()] ??
            i18nMap[locale.languageCode] ??
            this;
      }
    } catch (e) {
      assert(() {
        l.w("无法解析i18nString[$i18nString]->$e");
        return true;
      }());
    }
    return this;
  }

  //endregion 功能
}

/// 字符串正则相关扩展
extension StringRegexEx on String {
  /// 将`{{key}}`正则匹配替换成[value]
  String replaceKeyTemplate(String key, String value) {
    return replaceAll("{{$key}}", value);
  }

  /// 正则匹配字符串
  /// [regex] 正则表达式
  /// [group] 匹配到的分组, 默认为1
  /// [defaultValue] 匹配不到时, 返回的默认值
  String? match(String regex, [int group = 1, String? defaultValue]) {
    final match = RegExp(regex).firstMatch(this);
    if (match == null) {
      return defaultValue;
    }
    return match.group(group);
  }
}

/// 清空剪切板
@allPlatformFlag
Future<void> clearClipboard() => Clipboard.setData(ClipboardData(text: ''));

extension StringBufferEx on StringBuffer {
  /// 如果[StringBuffer]为空, 则追加指定的字符串, 否则不动
  StringBuffer appendIfEmpty([String str = "\n"]) {
    if (isEmpty) {
      write(str);
    }
    return this;
  }

  /// 如果[StringBuffer]不为空, 则追加指定的字符串, 否则不动
  StringBuffer appendIfNotEmpty([String str = "\n"]) {
    if (isNotEmpty) {
      write(str);
    }
    return this;
  }

  /// 数据不为空时, 才写入数据
  StringBuffer writeIf(Object? object) {
    if (object != null) {
      write(object);
    }
    return this;
  }

  /// 数据不为空时, 才写入数据
  StringBuffer writelnIf(Object? object) {
    if (object != null) {
      writeln(object);
    }
    return this;
  }
}

//endregion String 扩展

//region Rect/Offset/Size 扩展

extension OffsetEx on Offset {
  double get x => dx;

  double get y => dy;

  String get log =>
      "Offset(${dx.toStringAsFixed(1)}, ${dy.toStringAsFixed(1)})";

  /// [Offset]的绝对值
  Offset abs() => Offset(dx.abs(), dy.abs());

  /// 平移矩阵
  Matrix4 get translateMatrix =>
      Matrix4.identity()..translateByDouble(dx, dy, 0, 1);

  /// mm单位的offset, 转换成dp单位
  @dp
  Offset toOffsetDp() => Offset(dx.toDpFromMm(), dy.toDpFromMm());

  /// dp单位的offset, 转换成mm单位
  @mm
  Offset toOffsetMm() => Offset(dx.toMmFromDp(), dy.toMmFromDp());
}

Rect rect({double x = 0, double y = 0, double w = 0, double h = 0}) =>
    Rect.fromLTWH(x, y, w, h);

Rect rectLTRB({double l = 0, double t = 0, double r = 0, double b = 0}) =>
    Rect.fromLTRB(l, t, r, b);

extension RectEx on Rect {
  /// copyWith
  Rect copyWith({double? left, double? top, double? width, double? height}) =>
      Rect.fromLTWH(
        left ?? this.left,
        top ?? this.top,
        width ?? this.width,
        height ?? this.height,
      );

  /// [toString]
  String get log =>
      "Rect.LTRB(${left.toDigits(digits: 1)}, ${top.toDigits(digits: 1)}, ${right.toDigits(digits: 1)}, ${bottom.toDigits(digits: 1)})";

  /// [toString]
  String get logSize =>
      "Rect.LTWH(${left.toDigits(digits: 1)}, ${top.toDigits(digits: 1)}, ${width.toDigits(digits: 1)}, ${height.toDigits(digits: 1)})";

  /// 是否是有效有效的值
  /// `0/0`:Nan
  /// `0/1`:1
  /// `1/0`:Infinity
  bool get isValid => !hasNaN && !isInfinite;

  bool get isNotEmpty => !isEmpty;

  /// [Rect]的中心点
  Offset get center =>
      this.center /*Offset.fromDirection(0, width / 2) + topLeft*/;

  double get cx => centerX;

  double get cy => centerY;

  double get centerX => left + width / 2;

  double get centerY => top + height / 2;

  double get x => left;

  double get y => top;

  double get w => width;

  double get h => height;

  /// [Rect]的起点
  Offset get lt => Offset(left, top);

  Offset get rt => Offset(right, top);

  /// [Rect]的右下角
  Offset get rb => Offset(right, bottom);

  Offset get lb => Offset(left, bottom);

  /// 中心点对应的1dp矩形
  Rect get centerRect => center & const Size(1.0, 1.0);

  Rect operator -(Offset offset) =>
      Rect.fromLTWH(left - offset.dx, top - offset.dy, width, height);

  Rect operator +(Offset offset) =>
      Rect.fromLTWH(left + offset.dx, top + offset.dy, width, height);

  Rect offsetToZero() => Rect.fromLTWH(0, 0, width, height);

  ///
  Rect lerp(Rect target, double t) => Rect.lerp(this, target, t)!;

  /// 偏移矩形
  Rect offset(Offset offset) =>
      Rect.fromLTWH(left + offset.dx, top + offset.dy, width, height);

  /// 将当前矩形相对于[container]的位置, 转换成全局坐标的位置
  Rect toGlobalLocationIn(RenderObject? container) {
    if (container == null) {
      return this;
    }
    final offset = container.getGlobalLocation();
    if (offset == null) {
      return this;
    }
    return this + offset;
  }

  /// 转换成[Path]
  Path toPath() => Path()..addRect(this);

  /// 转换成圆角矩形
  /// [RRect]
  RRect toRRect(double radius) =>
      RRect.fromRectAndRadius(this, Radius.circular(radius));

  /// [toRRect]
  RRect toRRectFromRadius(Radius radius) =>
      RRect.fromRectAndRadius(this, radius);

  /// [toRRect]
  RRect toRRectFromXY(double radiusX, double radiusY) =>
      RRect.fromRectXY(this, radiusX, radiusY);

  /// [toRRect]
  RRect toRRectFromCorners({
    Radius topLeft = Radius.zero,
    Radius topRight = Radius.zero,
    Radius bottomRight = Radius.zero,
    Radius bottomLeft = Radius.zero,
  }) => RRect.fromRectAndCorners(
    this,
    topLeft: topLeft,
    topRight: topRight,
    bottomRight: bottomRight,
    bottomLeft: bottomLeft,
  );

  /// [toRRect]
  RRect toRRectTB({double topRadius = 0, double bottomRadius = 0}) =>
      RRect.fromLTRBAndCorners(
        left,
        top,
        right,
        bottom,
        topLeft: Radius.circular(topRadius),
        topRight: Radius.circular(topRadius),
        bottomLeft: Radius.circular(bottomRadius),
        bottomRight: Radius.circular(bottomRadius),
      );

  /// [toRRect]
  RRect toRRectLR({double leftRadius = 0, double rightRadius = 0}) =>
      RRect.fromLTRBAndCorners(
        left,
        top,
        right,
        bottom,
        topLeft: Radius.circular(leftRadius),
        topRight: Radius.circular(rightRadius),
        bottomLeft: Radius.circular(leftRadius),
        bottomRight: Radius.circular(rightRadius),
      );

  /// [toRRect]
  RRect toRRectSymmetric({double vertical = 0, double horizontal = 0}) =>
      RRect.fromLTRBAndCorners(
        left,
        top,
        right,
        bottom,
        topLeft: Radius.circular(vertical),
        topRight: Radius.circular(horizontal),
        bottomLeft: Radius.circular(vertical),
        bottomRight: Radius.circular(horizontal),
      );

  /// 将一个点扩展到矩形中, 返回一个新的矩形
  /// [expandToInclude]
  /// [deflate]
  ui.Rect union(Offset point) {
    return Rect.fromLTRB(
      math.min(left, point.dx),
      math.min(top, point.dy),
      math.max(right, point.dx),
      math.max(bottom, point.dy),
    );
  }

  /// 将一个矩形内缩一定的大小, 返回一个新的矩形
  /// [center] 是否居中缩放
  /// [deflate]
  /// [inflate]
  /// [value] 支持[Offset]和[num]
  ///
  /// [inflateValue]
  ui.Rect deflateValue(dynamic value, [bool center = true]) {
    final l, t, r, b;
    if (value is Rect) {
      l = value.left;
      t = value.top;
      r = value.right;
      b = value.bottom;
    } else if (value is EdgeInsets) {
      l = value.left;
      t = value.top;
      r = value.right;
      b = value.bottom;
    } else if (value is Offset) {
      l = value.dx;
      t = value.dy;
      r = value.dx;
      b = value.dy;
    } else if (value is num) {
      l = value;
      t = value;
      r = value;
      b = value;
    } else {
      l = 0;
      t = 0;
      r = 0;
      b = 0;
    }

    if (center) {
      return Rect.fromLTRB(left + l, top + t, right - r, bottom - b);
    }
    return Rect.fromLTWH(left, top, width - l - r, height - t - b);
  }

  /// 将一个矩形向外扩一定的大小, 返回一个新的矩形
  /// [value] 支持正负数
  /// [deflateValue]
  ui.Rect inflateValue(dynamic value, [bool center = true]) {
    final num l, t, r, b;
    if (value is Rect) {
      l = value.left;
      t = value.top;
      r = value.right;
      b = value.bottom;
    } else if (value is EdgeInsets) {
      l = value.left;
      t = value.top;
      r = value.right;
      b = value.bottom;
    } else if (value is Offset) {
      l = value.dx;
      t = value.dy;
      r = value.dx;
      b = value.dy;
    } else if (value is num) {
      l = value;
      t = value;
      r = value;
      b = value;
    } else {
      l = 0;
      t = 0;
      r = 0;
      b = 0;
    }

    if (center) {
      return Rect.fromLTRB(left - l, top - t, right + r, bottom + b);
    }
    return Rect.fromLTWH(left - l, top - t, width + l + r, height + t + b);
  }

  /// 确保矩形具有最小的宽高大小
  Rect ensureValid({double? minWidth = 1, double? minHeight = 1}) {
    return Rect.fromLTWH(
      left,
      top,
      math.max(width, minWidth ?? width),
      math.max(height, minHeight ?? height),
    );
  }

  /// 创建一个新的矩形
  Rect toRect({
    double? left,
    double? top,
    double? right,
    double? bottom,
    //--
    double? minLeft /*left必须小过此值*/,
    double? minTop /*top必须小过此值*/,
    double? maxRight /*right必须打过此值*/,
    double? maxBottom /*bottom必须打过此值*/,
  }) => Rect.fromLTRB(
    minLeft == null ? (left ?? this.left) : min(minLeft, left ?? this.left),
    minTop == null ? (top ?? this.top) : min(minTop, top ?? this.top),
    maxRight == null
        ? (right ?? this.right)
        : max(maxRight, right ?? this.right),
    maxBottom == null
        ? (bottom ?? this.bottom)
        : max(maxBottom, bottom ?? this.bottom),
  );

  /// dp单位的坐标, 转换成mm单位的坐标
  @mm
  Rect toRectMm({
    double? left,
    double? top,
    double? right,
    double? bottom,
    bool? enable,
  }) => enable != false
      ? Rect.fromLTRB(
          left ?? this.left.toMmFromDp(),
          top ?? this.top.toMmFromDp(),
          right ?? this.right.toMmFromDp(),
          bottom ?? this.bottom.toMmFromDp(),
        )
      : this;

  /// dp单位的坐标, 转换成unit单位的坐标
  @unit
  Rect toRectUnit(
    IUnit? unit, {
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) => Rect.fromLTRB(
    left ?? this.left.toUnitFromDp(unit),
    top ?? this.top.toUnitFromDp(unit),
    right ?? this.right.toUnitFromDp(unit),
    bottom ?? this.bottom.toUnitFromDp(unit),
  );

  /// mm单位的坐标, 转换成dp单位的坐标
  @dp
  Rect toRectDp() => Rect.fromLTRB(
    left.toDpFromMm(),
    top.toDpFromMm(),
    right.toDpFromMm(),
    bottom.toDpFromMm(),
  );

  /// 作用一个矩阵, 并保持某个锚点在作用矩阵后不变
  /// [applyMatrix] 本次需要作用的矩阵, 会叠加在[originMatrix]上
  /// [originMatrix] 原始矩形作用的矩阵
  /// [anchor] 需要保持不动的锚点, 在(0,0)原始矩形中的坐标
  /// [limitContainerRect] 限制操作后的矩形在此矩形范围内, 不指定则不限制
  /// @return 返回保持[anchor]不变的矩形
  Rect applyMatrix(
    Matrix4 applyMatrix, {
    Offset anchor = Offset.zero,
    Matrix4? originMatrix,
    Rect? limitContainerRect,
  }) {
    //基础矩形
    final rect = Rect.fromLTWH(0, 0, width, height);
    final translateMatrix = Matrix4.identity()
      ..translateByDouble(left, top, 0, 1);
    final Matrix4 beforeMatrix;
    if (originMatrix == null) {
      beforeMatrix = translateMatrix;
    } else {
      beforeMatrix = translateMatrix * originMatrix;
    }

    //锚点矩阵后的位置, 用来标识固定的目标位置
    final Offset beforeAnchor = beforeMatrix.mapPoint(anchor);

    final Matrix4 afterMatrix = beforeMatrix * applyMatrix;
    final Offset afterAnchor = afterMatrix.mapPoint(anchor);

    final afterRect = afterMatrix.mapRect(rect);
    final result = afterRect + (beforeAnchor - afterAnchor);

    if (limitContainerRect != null) {
      if (result.left < limitContainerRect.left ||
          result.top < limitContainerRect.top ||
          result.right > limitContainerRect.right ||
          result.bottom > limitContainerRect.bottom) {
        //超出边界, 则直接返回自身
        return this;
      }
    }
    return result;
  }

  /// 扩展一个[EdgeInsets]的距离
  /// @return 返回扩展后的矩形
  Rect expand([EdgeInsets? edgeInsets]) {
    if (edgeInsets == null) {
      return this;
    }
    return Rect.fromLTRB(
      left - edgeInsets.left,
      top - edgeInsets.top,
      right + edgeInsets.right,
      bottom + edgeInsets.bottom,
    );
  }

  /// 填充一个[EdgeInsets]的距离
  /// @return 返回填充后的矩形
  Rect padding([EdgeInsets? edgeInsets]) {
    if (edgeInsets == null) {
      return this;
    }
    return Rect.fromLTRB(
      left + edgeInsets.left,
      top + edgeInsets.top,
      right - edgeInsets.right,
      bottom - edgeInsets.bottom,
    );
  }

  /// 根据[alignment]获取对应的[Rect]锚点
  /// - [Alignment.withinRect] 参考系统方法
  /// @return 返回对应的[Offset]锚点
  Offset alignmentOffset(Alignment alignment) {
    if (alignment == .topLeft) {
      return lt;
    }
    if (alignment == .topRight) {
      return rt;
    }
    if (alignment == .bottomLeft) {
      return lb;
    }
    if (alignment == .bottomRight) {
      return rb;
    }
    return center;
  }

  /// 当前矩形是否完全包含另一个矩形
  /// @return 当前矩形是否完全包含另一个矩形
  bool containsRect(Rect? rect, [double epsilon = precisionErrorTolerance]) {
    if (rect == null) {
      return false;
    }
    return rect.left.greaterThanOrEqualTo(left, epsilon) &&
        rect.right.lessThanOrEqualTo(right, epsilon) &&
        rect.top.greaterThanOrEqualTo(top, epsilon) &&
        rect.bottom.lessThanOrEqualTo(bottom, epsilon);
    /*return rect.left >= left &&
        rect.right <= right &&
        rect.top >= top &&
        rect.bottom <= bottom;*/
  }

  /// 获取旋转后的矩形
  /// - [radians] 旋转弧度
  /// @return 获取旋转后的矩形
  Rect rotate(double radians, {double? anchorX, double? anchorY}) {
    final matrix = createRotateMatrix(
      radians,
      anchorX: anchorX ?? centerX,
      anchorY: anchorY ?? centerY,
    );
    return matrix.mapRect(this);
  }
}

extension SizeEx on Size {
  Rect toRect([Offset? offset]) => (offset ?? Offset.zero) & this;

  /// 确保是一个有效的[Size]
  Size ensureValid({double? width, double? height}) => Size(
    this.width.ensureValid(width ?? this.width),
    this.height.ensureValid(height ?? this.height),
  );
}

extension RectIterableEx on Iterable<Rect> {
  /// 合并成一个大矩形
  Rect get mergedRect =>
      fold<Rect>(firstOrNull ?? Rect.zero, (a, b) => a.expandToInclude(b));
}

//endregion Rect/Offset/Size 扩展

//region bool 扩展

extension BoolEx on bool {
  /// 转换成[true]或[null]
  bool? get trueOrNull => this ? true : null;

  String get dc => toDC();

  /// 转换成对错字符显示
  /// 对错字符  ✅ / ❎
  /// https://manual.toulan.fun/posts/macos-type-right-wrong-symbol/
  /// ❌ / ✖
  /// 红色
  /// ✘ / ✔︎
  /// ✓ / ✗
  /// ✔️ / ❌
  ///
  String toDC() => this ? "✔︎" : "✘"; //if (this == true) "√" else "×"
}

//endregion bool 扩展

//region Num 扩展

/// [abs] 绝对值
/// [floor] 向下取整
/// [ceil] 向上取整
/// [round] 四舍五入
/// [truncate] 截断
extension NumEx on num {
  /// 将一个竖线旋转指定弧度后, 宽度增加的大小
  /// - 旋转后的宽度增量
  double getRotateDelta(double radians) {
    return (this * math.cos(pi / 2 - radians)).abs();
  }

  /// 是否是正数
  bool get isPositive => this > 0;

  /// 是否是负数
  bool get isNegative => this < 0;

  /// 映射
  T map<T>(T Function(num) map) => map(this);

  /// 创建一个圆角[BorderRadius]
  BorderRadius get borderRadius => BorderRadius.circular(toDouble());

  /// 异步循环生成器
  /// 循环[this]的次数
  /// [step] 循环的步长
  /// ```
  /// await for (final _ in loop()) {
  ///   xxx;
  ///   () async {}();
  /// }
  /// ```
  /// [forceLast] 是否强制返回最后一个值
  /// [interval] 延迟间隔毫秒
  Stream<T> loop<T extends num>({
    T? step,
    bool forceLast = true,
    int? interval,
  }) async* {
    try {
      //试探一下数值的类型
      0 as T;
      //int 类型
      T value = 0 as T;
      while (value < this) {
        yield value;
        value = (value + (step ?? 1)) as T;
        if (forceLast && value >= this) {
          yield this as T;
        } else if (interval != null) {
          await Future.delayed(Duration(milliseconds: interval));
        }
      }
    } catch (e) {
      //浮点类型
      T value = 0.0 as T;
      while (value < this) {
        yield value;
        value = (value + (step ?? 1.0)) as T;
        if (forceLast && value >= this) {
          yield this as T;
        } else if (interval != null) {
          await Future.delayed(Duration(milliseconds: interval));
        }
      }
    }
  }

  ///高于60帧时, 保持60帧的刷新率
  ///三星手机会出现24帧率
  ///高刷手机会有120/140帧率
  ///[refreshRate]
  double get rr =>
      refreshRate > 60.0 ? (this / (refreshRate / 60.0)) : toDouble();

  /// [num]->[double]
  double toNumDouble({bool? round, bool? ceil, bool? floor}) {
    if (this is double) {
      return this as double;
    }
    if (ceil == true) {
      return ceilToDouble();
    }
    if (floor == true) {
      return floorToDouble();
    }
    return roundToDouble();
  }

  /// 将一个值[this].[value].[0~1]按照60帧的刷新率在一定时间[timestamp]内变化
  /// [value] 这个当前的值
  /// [timestamp] 多少毫秒变化到1, 用来计算step
  /// [reverse] 是否反向变化, 反向用-step
  /// @return ([0~1], 是否反向)
  (double progress, bool reverse) rrt(int timestamp, bool reverse) {
    num value = this;
    double result = value.toDouble();
    double step = (1000.0 / timestamp) / refreshRate;
    //debugger();
    if (reverse) {
      result -= step.rr;
    } else {
      result += step.rr;
    }
    if (result > 1.0) {
      result = 1.0;
      reverse = true;
    } else if (result < 0) {
      result = 0.0;
      reverse = false;
    }
    return (result, reverse);
  }

  /// 正负取反
  dynamic get inverted => -this;

  /// 是否正负取反
  /// 反转符号
  /// - [sign]
  num invert([bool invert = true]) => invert == true ? -this : this;

  /// 2个数字是否同向, 同正或同负
  bool isSameSign(num other) => this * other > 0;

  //region ---math---

  /// 限制角度在[-360°~360°]
  double get jdm {
    if (this == 0) {
      return 0;
    }
    if (this > 0) {
      final degrees = this % 360;
      if (degrees <= 0) {
        return degrees + 360;
      }
      return degrees.toDouble();
    } else {
      final degrees = this % 360;
      if (degrees >= 0) {
        return degrees - 360;
      }
      return degrees.toDouble();
    }
  }

  /// 限制弧度在[-π~π]
  double get hdm {
    if (this == 0) {
      return 0;
    }
    if (this > 0) {
      final radians = this % (2 * math.pi);
      if (radians <= 0) {
        return radians + 2 * math.pi;
      }
      return radians.toDouble();
    } else {
      final radians = this % (2 * math.pi);
      if (radians >= 0) {
        return radians - 2 * math.pi;
      }
      return radians.toDouble();
    }
  }

  /// 转角度
  double get jd => toDegrees;

  /// [sanitizeDegrees]
  double get jds => toDegrees.sanitizeDegrees;

  /// 转弧度
  double get hd => toRadians;

  /// [sanitizeRadians]
  double get hds => toRadians.sanitizeRadians;

  /// 弧度转角度
  double get toDegrees => this * 180 / math.pi;

  /// 弧度转角度, 并消除多余的角度, 限制角度范围在[0~360]
  /// [sanitizeDegrees]
  double get toSanitizeDegrees => toDegrees.sanitizeDegrees;

  /// 角度转弧度
  /// 0 = 0
  /// 15 = 0.2617993877991494
  /// 30 = 0.5235987755982988
  /// 45 = 0.7853981633974483
  /// 60 = 1.0471975511965976
  /// 90 = 1.5707963267948966
  /// 180 = 3.141592653589793
  /// 270 = 4.71238898038469
  /// 360 = 6.283185307179586
  double get toRadians => this * math.pi / 180;

  /// 消除多余的角度和负数角度, 限制角度范围在[0~360]
  double get sanitizeDegrees {
    if (this == 0) {
      return 0;
    }
    var degrees = this % 360;
    if (degrees <= 0) {
      degrees += 360;
    }
    return degrees.toDouble();
  }

  /// 消除多余的弧度和负数弧度, 限制弧度范围在[0~2π]
  double get sanitizeRadians {
    if (this == 0) {
      return 0;
    }
    var radians = this % (2 * math.pi);
    if (radians <= 0) {
      radians += 2 * math.pi;
    }
    return radians.toDouble();
  }

  /// N次方
  dynamic pow(num exponent) => math.pow(this, exponent);

  /// 开平方
  dynamic get sqrt => math.sqrt(this);

  //endregion ---math---

  /// 保留小数点后几位
  /// [digits] 小数点后几位
  /// [removeZero] 是否移除小数点尾部后面的0
  /// [round] 是否四舍五入
  /// [ensureInt] 如果是整数, 是否优先使用整数格式输出
  /// ```
  /// 8.10 -> 8.1   //removeZero
  /// 8.00 -> 8     //removeZero or ensureInt
  /// 8.10 -> 8.10  //ensureInt
  /// ```
  String toDigits({
    int digits = kDefaultDigits,
    bool removeZero = true,
    bool round = true,
    bool ensureInt = false,
  }) {
    if (ensureInt) {
      if (this is int) {
        return toString();
      } else {
        final int = round ? this.round() : toInt();
        if (this == int) {
          return int.toString();
        }
      }
    } else if (this is int) {
      return toString();
    }

    // 直接转出来的字符串, 会有小数点后面的0. -0.000000
    String value = toStringAsFixed(digits);
    /*if (value.startsWith("-")) {
      debugger();
    }*/
    // 去掉小数点后面的0
    if (removeZero) {
      if (value.toDouble() == 0) {
        return '0';
      }
      if (value.contains('.')) {
        while (value.endsWith('0')) {
          value = value.substring(0, value.length - 1);
        }
        if (value.endsWith('.')) {
          value = value.substring(0, value.length - 1);
        }
      }
    }
    return value;
  }

  /// 在两个数字之间线性插值，通过 b外推因子 t。
  /// [progress] [0~1]
  /// [lerpDouble]
  dynamic lerp(dynamic begin, dynamic end, double progress) {
    return begin + (end - begin) * progress;
  }

  /// 限制数字的范围
  dynamic clamp(dynamic min, dynamic max) {
    return this < min ? min : (this > max ? max : this);
  }

  /// 检查此双精度值是否等于 other，避免浮点错误。
  /// [precisionErrorTolerance] 误差范围
  bool equalTo(double other) => (this - other).abs() < precisionErrorTolerance;
}

extension IntEx on int {
  /// 根据KeyId获取对应的LogicalKeyboardKey
  LogicalKeyboardKey? get logicalKeyboardKey =>
      LogicalKeyboardKey.findKeyByKeyId(this);

  //MARK: byte size
  int get kb => this * 1024;

  int get mb => kb * 1024;

  int get gb => mb * 1024;

  int get tb => gb * 1024;

  int get pb => tb * 1024;

  //--

  /// 保证是奇数
  int get odd => this % 2 == 1 ? this : this + 1;

  /// 保证是偶数
  int get even => this % 2 == 0 ? this : this - 1;

  /// 取2个数的最大值
  int maxOf(int other) => math.max(this, other);

  /// 取2个数的最小值
  int minOf(int other) => math.min(this, other);

  /// ascii 码转成对应的字符
  /// [IntEx.ascii]
  /// [StringEx.ascii]
  String get ascii => String.fromCharCode(this);

  /// [kHorizontal] 横向 0
  bool get isHorizontal => this == kHorizontal;

  /// [kVertical] 纵向 1
  bool get isVertical => this == kVertical;

  /// 获取对应的无符号的整型
  int get uint => this & 0xFFFFFFFF;

  /// 2116779516 -> 7E2B7DFC
  /// 将一个int用ascii字符表示出来
  /// [this] 输入的值
  /// [length] 需要输出多少个ascii字符, 4位一个ascii字符
  /// [StringEx.toAsciiInt]
  /// [IntEx.toAsciiString]
  String toAsciiString([int length = 32 ~/ 4]) {
    final list = <String>[];
    for (var i = 0; i < length; i++) {
      //每4位取一次值
      int char = (this >>> (i * 4)) & 0xF;
      //再转成十六进制, 这样就可以限定值为[0~F]
      final hex = char.toHex();
      list.add(hex.substring(1));
    }
    return list.reversed.join("");
  }

  /// [FileSizeEx.toSizeStr]
  String toSizeStr({int round = 2, String space = "", int divider = 1024}) {
    final result = fileSize(
      this.abs(),
      round: round,
      space: space,
      divider: divider,
    );
    if (this < 0) {
      return "-$result";
    }
    return result;
  }

  /// 从整型数中取第[bit]位的数
  /// [bit] 从右往左, 第几位, 1开始
  int bit(int bit, [Endian endian = Endian.big, int bitCount = 32]) {
    assert(bit >= 1 && bit <= bitCount, 'bit 必须在 1 到 $bitCount 之间');

    int targetBit = bit;
    if (endian == Endian.little) {
      // 如果需要小端按字节翻转，或者简单的全位反转：
      // 此处假设为从左往右/反向提取：
      targetBit = bitCount - bit + 1;
    }

    return (this >> (targetBit - 1)) & 0x1;
    /*=> endian == Endian.little
        ? (this >> math.min(32 - math.max(bit - 1, 1), 31)) & 0x1
        : (this >> (math.max(bit, 1) - 1)) & 0x1;*/
  }

  /// [bit] 从右往左, 第几位, 0开始
  /// ```
  /// endian == Endian.little
  ///       ? (this >> math.min(31 - math.max(bit, 0), 31)) & 0x1
  ///       : (this >> math.max(bit, 1)) & 0x1;
  /// ```
  int bitIndex(int bit, [Endian endian = Endian.big, int bitCount = 32]) =>
      this.bit(bit + 1, endian, bitCount);

  /// 获取从[startBit]开始的[count]个bit
  /// 从右到左, 从0开始, 获取[count]个bit对应的数值
  /// - [startBit]第几位[0~31]
  /// - [count]需要几位[1-32]
  ///
  /// https://pub.dev/packages/bit_array
  int bits(int startBit, int count) {
    if (startBit < 0 || count < 1) {
      return 0;
    }
    // 1. **创建 N 个 1 的掩码** (用于确保 value 不溢出，并用于创建清除掩码)
    // (1 << count) - 1 创建了 count 个 1，例如 count=3 时为 7 (0b111)
    //final int onesMask = (1 << count) - 1;
    return (this >> startBit) & ((1 << count) - 1);
  }

  /// 从右到左, 从1开始数, 在[startBit]开始设置1个bit的数据为[value]
  int setBit(int startBit, int value, [Endian endian = Endian.big]) =>
      setBits(startBit - 1, 1, value, endian);

  /// 从右到左, 从0开始数, 在[startBit]开始设置[count]个bit的数据为[value]
  ///
  /// https://pub.dev/packages/bit_array
  int setBits(
    int startBit,
    int count,
    int value, [
    Endian endian = Endian.big,
  ]) {
    startBit = math.min(startBit, 32);
    count = math.min(count, 32);
    /*count = math.min(count, startBit + 1);
    if (startBit < count || count < 1) {
      return this;
    }*/
    int leftShift = max(0, startBit + 1 - count);
    if (endian == Endian.little) {
      leftShift = max(0, 32 - leftShift - count);
    }
    //创建一个 mask
    int mask = 0;
    while (count > 0) {
      mask |= (1 << (count - 1));
      count--;
    }
    if (value == 0) {
      // 用于清除指定位置的 bit
      return this & ~(mask << leftShift);
    } else {
      // 设置指定位置的 bit
      return this | (mask << leftShift);
      //final leftShift = max(0, startBit + 1 - count);
      //return this | ((value & ((1 << count) - 1)) << leftShift);
    }
  }

  /// 当前字节数, 能表示的最大无符号整数
  int get maxUnsignedInt => (1 << 8 * this) - 1;

  /// 是否有指定的标志位
  bool have(int flag) {
    if (this == 0 && flag == 0) {
      return true;
    } else if (this == 0 || flag == 0) {
      return false;
    } else if ((this > 0 && flag < 0) || (this < 0 && flag > 0)) {
      return false;
    } else {
      return (this & flag) == flag;
    }
  }

  /// 添加一个标志位
  int add(int flag, [bool add = true]) => add ? this | flag : remove(flag);

  /// 移除一个标志位
  int remove(int flag) => this & ~flag;

  /// 转换成颜色
  /// [Color]
  Color toColor() => Color(this);

  /// 获取ARGB颜色中的a, r, g, b
  int get a => this >> 24 & 0xFF;

  int get r => (this >> 16) & 0xFF;

  int get g => (this >> 8) & 0xFF;

  int get b => this & 0xFF;

  /// 转换成十六进制颜色
  String toHexColor({bool leadingHashSign = true, bool a = true}) =>
      toColor().toHexColor(leadingHashSign, a);

  /// 将13位毫秒时间, 拆成对应的
  /// 0:多少毫秒
  /// 1:多少秒
  /// 2:多少分
  /// 3:多少小时
  /// 4:多少天
  /// [IntEx.toPartTimes]
  /// [TimeEx.toTimeAgo]
  List<int> toPartTimes() {
    var list = <int>[];
    var time = this;
    var day = time ~/ kDay;
    time = time % kDay;
    var hour = time ~/ kHour;
    time = time % kHour;
    var minute = time ~/ kMinute;
    time = time % kMinute;
    var second = time ~/ kSecond;
    time = time % kSecond;
    var millisecond = time;
    list.add(millisecond);
    list.add(second);
    list.add(minute);
    list.add(hour);
    list.add(day);
    return list;
  }

  /// 将整型转换u8列表
  /// [length] 需要输出的字节长度
  List<int> toUint8List([int length = 4]) {
    final list = <int>[];
    for (var i = 0; i < length; i++) {
      list.add((this >> (i * 8)) & 0xFF);
    }
    return list.reversed.toList();
  }

  /// 1 .. 100
  /// `this .. to`
  ///
  /// - [sleep] 延迟时间
  Stream<int> to(
    int to, {
    bool includeTo = true,
    int step = 1,
    //--
    int? sleep,
    int? Function(int i)? onGetSleep,
  }) async* {
    for (var i = this; i <= to; i += step) {
      if (includeTo || i < to) {
        yield i;

        sleep ??= onGetSleep?.call(i);
        if (sleep != null) {
          await Future.delayed(Duration(milliseconds: sleep));
        }
      } else if (i >= to) {
        break;
      }
    }
  }

  /// `from .. this`
  /// - [sleep] 延迟时间
  Stream<int> from(
    int from, {
    bool includeFrom = true,
    int step = 1,
    int? sleep,
    int? Function(int i)? onGetSleep,
  }) async* {
    for (var i = includeFrom ? from : from + 1; i <= this; i += step) {
      yield i;

      sleep ??= onGetSleep?.call(i);
      if (sleep != null) {
        await Future.delayed(Duration(milliseconds: sleep));
      }
    }
  }
}

extension DoubleEx on double {
  /// 输出百分比
  String get percent => toPercent(0);

  /// 输出千分之
  String get perMille => toPerMille(0);

  String toPercent([int fractionDigits = 0]) =>
      "${(this * 100).toStringAsFixed(fractionDigits)}%";

  String toPerMille([int fractionDigits = 0]) =>
      "${(this * 1000).toStringAsFixed(fractionDigits)}‰";

  /// 弧度对应的余弦值
  double cos() => math.cos(this);

  /// 弧度对应的正弦值
  double sin() => math.sin(this);

  /// 将当前的数, 与指定的数保持相同的符号
  double keepSign(double? other) => other == null ? this : this * other.sign;

  /// 当[this==other]时, 则返回[or], 否则返回自身
  double equalOr(double other, double or) => equalTo(other) ? or : this;

  /// 避免返回无限大
  double infinityOr(double value) => this == double.infinity ? value : this;

  double? infinityOrNull([double? value]) =>
      this == double.infinity ? value : this;

  /// 取2个数的最大值
  double maxOf(double other) => math.max(this, other);

  double minOf(double other) => math.min(this, other);

  /// 判断2个浮点数是否相等
  /// [notEqualTo]
  /// [precisionErrorTolerance]
  bool equalTo(double other, [double epsilon = precisionErrorTolerance]) =>
      (this - other).abs() < epsilon;

  /// 判断2个浮点数是否不等于
  /// [equalTo]
  bool notEqualTo(double other, [double epsilon = precisionErrorTolerance]) =>
      (this - other).abs() >= epsilon;

  /// this >= other
  bool greaterThanOrEqualTo(
    double other, [
    double epsilon = precisionErrorTolerance,
  ]) => this > other || equalTo(other, epsilon);

  /// this <=  other
  bool lessThanOrEqualTo(
    double other, [
    double epsilon = precisionErrorTolerance,
  ]) => this < other || equalTo(other, epsilon);

  /// 判断浮点数是否是一个有效的数值
  /// `0/0`:Nan
  /// `0/1`:1
  /// `1/0`:Infinity
  bool get isValid => !isNaN && !isInfinite;

  /// 确保浮点数是一个有效的数
  double ensureValid([double def = 0]) => isValid ? this : def;

  /// 四舍五入
  /// - [double.round] 四舍五入
  /// - [double.ceil] 向上取整
  /// - [double.floor] 向下取整
  ///
  /// - [Picture.toImage]
  /// - [Picture.toImageSync]
  int get imageInt => round() /*toInt()*/ /*floor()*/;

  /// 只有顶部具有圆角
  /// [BorderRadius]
  BorderRadius? toTopBorderRadius() => BorderRadius.only(
    topLeft: Radius.circular(this),
    topRight: Radius.circular(this),
  );

  /// 只有底部具有圆角
  /// [BorderRadius]
  BorderRadius? toBottomBorderRadius() => BorderRadius.only(
    bottomLeft: Radius.circular(this),
    bottomRight: Radius.circular(this),
  );

  /// 全部具有圆角
  /// [BorderRadius]
  BorderRadius? toBorderRadius() => BorderRadius.all(Radius.circular(this));
}

//endregion Num 扩展

//region List 扩展

/// [ListIntEx]
/// [ListEx]
/// [IterableEx]
/// [Uint8List]
extension ListIntEx on List<int> {
  /// 转成[utf8]字符串
  /// [toStr]
  String get utf8Str => toStr();

  /// 转成Base64字符串, 无协议头
  /// - [StringEx.fromBase64]
  /// - [ListIntEx.toBase64]
  /// - [StringEx.toBase64Bytes]
  String get toBase64 => base64.encode(this);

  /// [IntEx.toSizeStr]
  String get bytesSizeStr => length.toSizeStr();

  /// [Uint8List]转换成字符串
  /// [String.fromCharCodes]
  String toStr([Encoding codec = utf8, bool allowMalformed = true]) {
    return utf8.decode(this, allowMalformed: allowMalformed);
    //return String.fromCharCodes(this);
  }

  /// [utf8Str]
  /// [UTF-16]格式
  ///
  /// - [StringEx.asciiBytes]
  /// - [ListIntEx.charCodes]
  String get charCodes => String.fromCharCodes(this);

  String toCharCodesStr() => charCodes;

  /// [toStr]
  String decode([Encoding codec = utf8, bool allowMalformed = true]) {
    return utf8.decode(this, allowMalformed: allowMalformed);
  }

  /// [ListIntEx]
  /// hex 40位
  String sha1() => crypto.sha1.convert(this).toString();

  /// [ListIntEx]
  /// hex 64位
  String sha256() => crypto.sha256.convert(this).toString();

  /// [ListIntEx]
  /// hex 32位 小写
  /// `13b2943ce931bd41aec6052bbe37aba0` 32个字符, hex 16字节 128位
  String md5() => crypto.md5.convert(this).toString();

  /// [ListIntEx]
  /// [Uint8List]
  /// `Uint8List implements List<int>, TypedData`
  ///
  /// [ByteDataEx].[ByteDataEx.bytes]
  /// [ByteData].[ByteData.buffer]->[ByteBuffer]
  /// [ByteBuffer].[ByteBuffer.asUint8List]->[List<int>]
  ///
  Uint8List get bytes => Uint8List.fromList(this);

  /// [bytes]->[buffer]->[byteData]
  ByteBuffer get buffer => bytes.buffer;

  /// [bytes]->[buffer]->[byteData]
  ByteData get byteData => ByteData.view(buffer);

  /// 将字节数组转成对应的流
  Stream<List<int>> get stream => Stream.fromIterable([this]);

  /// [Uint8ListImageEx.toImage]
  Future<ui.Image> toImage() => bytes.toImage();

  /// [Uint8ListImageEx.toImageFromPixels]
  Future<ui.Image> toImageFromPixels(
    int width,
    int height, [
    ui.PixelFormat format = ui.PixelFormat.rgba8888,
  ]) => bytes.toImageFromPixels(width, height, format);

  /// 将字节数组转成对应的整型数字
  /// [length] 需要用几个字节来转换
  /// [endian] 大小端, 默认大端:  高位字节存储在低地址。 高位字节在左边. 读取的时候先读取来的在高位
  int toInt([int length = 4, Endian endian = Endian.big]) {
    length = clamp(length, 0, size());
    if (endian == Endian.big) {
      var value = 0;
      for (var i = 0; i < length; i++) {
        value += (this[i] & 0xff) << (8 * (length - i - 1));
      }
      return value;
    } else {
      var value = 0;
      for (var i = 0; i < length; i++) {
        value += (this[i] & 0xff) << (8 * i);
      }
      return value;
    }
  }
}

/// - [IteratorEx]
/// - [IterableEx]
/// - [ListEx]
extension IteratorEx<E> on Iterator<E> {
  List<E> toList() {
    final list = <E>[];
    while (moveNext()) {
      list.add(current);
    }
    return list;
  }
}

/// - [IteratorEx] 迭代器
/// - [IterableEx] 可迭代对象
///   - [ListEx]
extension IterableEx<E> on Iterable<E> {
  /// [length]
  int size() => length;

  /// [Iterable] 转成流, 之后就可以使用
  /// ```
  /// await for (final metric in metrics.stream) {
  ///   ...
  /// }
  /// ```
  ///
  Stream<E> get stream => Stream.fromIterable(this);

  /// [Iterable] 遍历, 支持异步操作
  Future<void> forEachAsync(FutureOr Function(E element) action) async {
    await Future.forEach(this, action);
  }

  /// [Iterable.join]
  String? connect([String? separator = "", String Function(E)? covertString]) {
    Iterator<E> iterator = this.iterator;
    if (!iterator.moveNext()) return null;
    final first =
        covertString?.call(iterator.current) ?? textOf(iterator.current);
    if (!iterator.moveNext()) return first;
    final buffer = StringBuffer(first ?? "");
    do {
      final text =
          covertString?.call(iterator.current) ?? textOf(iterator.current);
      if (separator == null || separator.isEmpty) {
      } else {
        buffer.write(separator);
      }
      if (text != null) {
        buffer.write(text);
      }
    } while (iterator.moveNext());

    return buffer.toString();
  }

  /// [List]
  /// [Iterable]
  E? getOrNull(int? index, [E? nul]) {
    if (index == null) {
      return nul;
    }
    if (index < 0 || index >= length) {
      return nul;
    }
    return elementAt(index);
  }

  /// [List], 支持正负索引
  /// [Iterable]
  E? get(int index, [E? def]) {
    if (index < 0) {
      index = length + index;
    }
    if (index < 0 || index >= length) {
      return def;
    }
    return elementAt(index);
  }

  /// 随机获取一个
  E? get random => isNotEmpty ? elementAt(nextInt(length)) : null;

  /// 最后一个元素的索引
  int get lastIndex => length - 1;

  /// 最后一个元素是否是指定的元素
  bool isLastOf(E? e) => e != null && e == lastOrNull;

  /// 查找第一个
  E? findFirst(bool Function(E element) test) {
    for (final element in this) {
      if (test(element)) {
        return element;
      }
    }
    return null;
  }

  /// 查找最后一个
  E? findLast(bool Function(E element) test) {
    for (var i = lastIndex; i >= 0; i--) {
      var element = elementAt(i);
      if (test(element)) {
        return element;
      }
    }
    return null;
  }

  /// 过滤元素, 返回满足条件的新列表
  /// [test] 返回true, 则保留元素
  /// [where]返回的是[WhereIterable], 必须[toList]否则无法处理成json
  List<E> filter(bool Function(E element) test) => where(test).toList();

  /// 统计满足条件的元素数量
  /// [fold]
  int count(bool Function(E element) test) => fold(0, (int count, E element) {
    return test(element) ? count + 1 : count;
  });

  /// 所有元素求和
  T sum<T extends num>(T Function(E element) test) {
    try {
      0 as T;
      return fold<T>(0 as T, (T count, E element) {
        return (count + test(element)) as T;
      });
    } catch (e) {
      return fold<T>(0.0 as T, (T count, E element) {
        return (count + test(element)) as T;
      });
    }
  }

  /// [filter]顺便转换类型
  List<R> filterCast<R>(bool Function(E element) test) =>
      where(test).cast<R>().toList();

  /// 过滤掉null
  List<R> filterNull<R>() =>
      where((element) => element != null).cast<R>().toList();

  /// 过滤掉null or empty
  List<R> filterNullOrEmpty<R>() =>
      where((element) => !isNil(element)).cast<R>().toList();

  /// 如果列表为空, 则返回新的列表
  List<E> orNull(List<E> r, {bool filterNull = true}) {
    final result = filterNull ? this.filterNull<E>() : toList();
    return result.isEmpty ? r : result;
  }

  /// 过滤debug模式的数据
  List<E> filterDebug() {
    return where((element) {
      if (element != null) {
        try {
          final debug = (element as dynamic).debug;
          if (debug) {
            return isDebug || GlobalConfig.def.isDebugFlagFn?.call() == true;
          }
          return true;
        } catch (e) {
          return true;
        }
      }
      return true;
    }).cast<E>().toList();
  }

  /// 所有的元素是否都满足条件
  /// [every]
  bool all(bool Function(E element) test) => every(test);

  /// 过滤到新的列表中
  /// [WhereIterable]
  /// [List]
  List<E> whereToList(bool Function(E element) test) =>
      where(test).cast<E>().toList();

  /// [Iterable]转换成[Type]的[Iterable]
  Iterable<Type> toTypeIterable<Type>() {
    return map((e) => e as Type);
  }

  /// [List]转换成[Type]的[List]
  List<Type> toTypeList<Type>({bool growable = false}) {
    return map((e) => e as Type).toList(growable: growable);
  }

  /// 映射类型转换成[Type]的[List]
  /// [MappedIterable]
  /// [IterableEx.mapToList]
  /// [ListEx.mapToList]
  List<Type> mapToList<Type>(
    Type Function(E e) toElement, {
    bool growable = false,
  }) {
    return map<Type>((e) {
      //debugger();
      final r = toElement(e);
      return r;
    }).toList(growable: growable);
  }

  /// [map]
  Iterable<R> mapFlat<R>(Iterable<R>? Function(E element) transform) sync* {
    for (final current in this) {
      yield* transform(current) ?? [];
    }
  }

  /// 获取子列表
  /// - [List.sublist]
  List<E> sublist(int start, [int? end]) {
    end ??= length;
    List<E> result = [];
    for (var i = start; i < end; i++) {
      result.add(elementAt(i));
    }
    return result;
  }

  /// 转换成2D 列表, 二维数组
  /// - [cols] 列数, 默认为1
  List<List<E>> to2DList([int cols = 1]) {
    List<List<E>> result = [];
    for (var i = 0; i < length; i += cols) {
      result.add(sublist(i, i + cols));
    }
    return result;
  }

  /// 复制一份, 浅拷贝
  /// [growable] 是否可变, 不可变的列表, 不能操作元素
  /// `Cannot remove from a fixed-length list`
  List<E> clone([bool growable = false]) =>
      growable ? toList() : List.unmodifiable(this);

  /// 将当前的列表和新的列表进行合并, 去除重复的元素, 添加新的元素, 返回新的列表
  List<E> merge(Iterable<E> elements) {
    final result = toList(growable: true);
    for (final element in elements) {
      if (!result.contains(element)) {
        result.add(element);
      }
    }
    return result;
  }

  /// 替换旧元素
  List<E> replaceList(Iterable<E> elements) {
    final result = toList(growable: true);
    for (final element in elements) {
      result.remove(element);
      result.add(element);
    }
    return result;
  }

  /// 带索引的[map]
  Iterable<T> mapIndex<T>(T Function(E element, int index) toElement) {
    var index = 0;
    return map((e) => toElement(e, index++));
  }

  /// 平铺所有元素
  /// 压扁所有元素
  Iterable<Type> flatten<Type>() {
    Iterable<Type> flattenInner(Iterable list) sync* {
      //debugger();
      for (final value in list) {
        if (value is Type) {
          yield value;
        } else if (value is Iterable<Type>) {
          for (final v in value) {
            yield v;
          }
        } else if (value is Iterable) {
          //l.d("flattenInner...2");
          yield* flattenInner(value);
        } else {
          //l.d("flattenInner...!!!");
          yield value;
        }
      }
    }

    return flattenInner(this);
  }

  /// 压扁所有元素
  List<Type> flattenList<Type>() {
    final List<Type> result = [];
    void flattenInner(Iterable list) {
      for (final value in list) {
        if (value is Type) {
          result.add(value);
        } else if (value is Iterable<Type>) {
          result.addAll(value);
        } else if (value is Iterable) {
          flattenInner(value);
        } else {
          result.add(value);
        }
      }
    }

    flattenInner(this);
    return result;
  }

  /// 等待所有异步的结果
  /// [asyncFuture]
  FutureOr<List<R>> asyncForEach<R>(
    R Function(E element, Completer completer) action,
  ) async {
    List<R> result = [];
    for (final item in this) {
      final completer = Completer();
      final r = action(item, completer);
      result.add(r);
      if (!completer.isCompleted) {
        await completer.future;
      }
    }
    return result;
  }
}

/// - [IteratorEx] 迭代器
/// - [IterableEx] 可迭代对象
///   - [ListEx]
extension ListEx<T> on List<T> {
  /// 最后一个元素的索引
  int get lastIndex => length - 1;

  //MARK: - sort

  /// 按照指定的key倒序排序
  /// - [desc] 是否倒序
  ///   - [null] 不排序
  ///   - [true] 倒序
  ///   - [false] 正序
  /// @return [this]
  List<T> sortDescBy<K extends Comparable<K>>(
    K Function(T element) keyOf, {
    bool? desc = true,
  }) {
    if (desc != null) {
      sortBy(keyOf);
    }
    if (desc == true) {
      //倒序
      reverse(this);
    }
    return this;
  }

  /// 确保列表中, 至少有指定个数的元素, 不足时, 循环填充数据
  List<T> ensureLength(int length, [T Function(int index)? create]) {
    if (this.length >= length) {
      return this;
    }
    final result = <T>[];
    for (var i = 0; i < length; i++) {
      result.add(create?.call(i) ?? this[i % this.length]);
    }
    return result;
  }

  /// [StatelessWidget]->[ScrollView]->[BoxScrollView]->[ListView]
  ListView toListView(
    Widget Function(BuildContext context, T element, int index) itemBuilder, {
    Key? key,
    Axis scrollDirection = Axis.vertical,
    ScrollPhysics? physics,
    ScrollController? controller,
    bool? primary,
    bool reverse = false,
    bool shrinkWrap = false,
    //--
    EdgeInsetsGeometry? padding,
  }) {
    return ListView.builder(
      key: key,
      itemCount: length,
      scrollDirection: scrollDirection,
      controller: controller,
      primary: primary,
      physics: physics,
      shrinkWrap: shrinkWrap,
      reverse: reverse,
      padding: padding,
      itemBuilder: (context, index) {
        return itemBuilder(context, this[index], index);
      },
    );
  }

  /// 替换指定的元素
  void replace(T? element, T? newElement) {
    if (element != null && newElement != null) {
      var index = indexOf(element);
      if (index >= 0) {
        this[index] = newElement;
      }
    }
  }

  /// 添加一个元素, 如果为null则不添加
  void addIfNotNull(T? element) {
    if (element != null) {
      add(element);
    }
  }

  /// 映射类型转换成[Type]的[List]
  /// [IterableEx.mapToList]
  /// [ListEx.mapToList]
  List<Type> mapToList<Type>(
    Type Function(T e) toElement, {
    bool growable = false,
  }) {
    return map<Type>((e) {
      //debugger();
      final r = toElement(e);
      return r;
    }).toList(growable: growable);
  }

  List<Type> mapToListIndex<Type>(
    Type Function(T e, int index) toElement, {
    bool growable = false,
  }) {
    int index = 0;
    return map<Type>((e) {
      //debugger();
      final r = toElement(e, index++);
      return r;
    }).toList(growable: growable);
  }

  /// 在列表中查找一组连续的数据
  /// [List]
  /// [indexOf]
  int indexListOf(List<T>? elementList, [int start = 0]) {
    int index = -1;
    if (elementList == null ||
        elementList.isEmpty ||
        length < elementList.length) {
      return index;
    }
    for (var i = start; i < length; i++) {
      final e = this[i];

      if (e == elementList[0]) {
        //第一个匹配成功, 进行后续的匹配
        index = i;
        for (var j = 1; j < elementList.length; j++) {
          final old = getOrNull(i + j);
          if (old == null) {
            return index;
          } else if (old != elementList[j]) {
            //next元素匹配失败
            index = -1;
            break;
          }
        }
        if (index != -1) {
          //找到
          return index;
        }
      }
    }
    return index;
  }

  /// [List]
  int? indexOfOrNull(T? element, [int start = 0]) {
    if (element == null) {
      return null;
    }
    final index = indexOf(element, start);
    if (index < 0) {
      return null;
    }
    return index;
  }

  /// [List]
  /// [getByName]
  /// [getByNameOrNull]
  T getByName(String? name, T def, {bool ignoreCase = true}) {
    if (name == null || name.isEmpty) {
      return def;
    }
    return getByNameOrNull(name, ignoreCase: ignoreCase) ?? def;
  }

  /// [List]
  /// [ignoreCase] 是否忽略大小写
  /// [getByName]
  /// [getByNameOrNull]
  T? getByNameOrNull(String? name, {bool ignoreCase = true}) {
    return findFirst((element) {
      if (element is Enum) {
        return ignoreCase
            ? element.name.toLowerCase() == name?.toLowerCase()
            : element.name == name;
      } else {
        return ignoreCase
            ? "$element".toLowerCase() == name?.toLowerCase()
            : "$element" == name;
      }
    });
  }

  /// [getByNameOrNull]
  T? getByValueOrNull(dynamic value, {bool ignoreCase = true}) {
    return findFirst((dynamic element) {
      try {
        return element?.value == value;
      } catch (e) {
        return false;
      }
    });
  }

  /// 判断2个List是否至少有一个相同的元素
  /// 交叉的数据
  bool hasSameElement(List? list) {
    if (list == null || list.isEmpty || isEmpty) {
      return false;
    }
    return any((element) => list.contains(element));
  }

  ///如果列表不为空时, 则删除第一个元素
  T? removeFirstIfNotEmpty() {
    if (isNotEmpty) {
      return removeAt(0);
    }
    return null;
  }

  ///如果列表不为空时, 则删除最后一个元素
  T? removeLastIfNotEmpty() {
    if (isNotEmpty) {
      return removeLast();
    }
    return null;
  }

  /// 重置列表的元素
  @alias
  void reset(Iterable<T>? elements) {
    resetAll(elements);
  }

  /// 重置列表的元素
  void resetAll(Iterable<T>? elements) {
    if (this != elements) {
      clear();
      if (elements != null) {
        addAll(elements);
      }
    }
  }

  /// 移除所有元素, 并返回移除的元素
  List<T>? removeAll(Iterable<T>? elements) {
    if (elements == null || elements.isEmpty) {
      return null;
    }
    final result = <T>[];
    for (final element in elements) {
      if (contains(element)) {
        if (remove(element)) {
          result.add(element);
        }
      }
    }
    return result;
  }

  /// 填充当前列表元素到指定的数量
  void fillToCount(int count, T Function(int index) create) {
    //超过的元素先清除
    while (length > count) {
      removeLast();
    }
    //不足的元素再添加
    while (length < count) {
      add(create.call(length));
    }
  }

  /// 切片, 保证索引不越界. [start~end)
  /// [sublist] 系统的切片方法
  List<T> subList(int start, [int? end]) {
    start = clamp(start, 0, length);
    if (end == null) {
      return sublist(start);
    }
    end = clamp(end, start, length);
    return sublist(start, end);
  }

  /// [subList]
  List<T> subListCount(int start, int count) => subList(start, start + count);

  /// 获取指定元素的下一个元素
  /// - [defIndex] 未找到时返回索引对应的数据
  /// - [overflowIndex] 索引越界时返回索引对应的数据
  T? nextOf(T element, {int? defIndex, int? overflowIndex}) {
    var index = indexOf(element);
    if (index == -1) {
      return getOrNull(defIndex);
    }
    index++;
    if (index >= length) {
      return getOrNull(overflowIndex);
    }
    return this[index];
  }

  T? afterOf(T element) => nextOf(element);

  /// 获取指定元素的上一个元素
  T? previousOf(T element) {
    var index = indexOf(element);
    if (index == -1) {
      return null;
    }
    index--;
    if (index < 0) {
      return null;
    }
    return this[index];
  }

  T? beforeOf(T element) => previousOf(element);

  /// 每多少个数字, 分一段数据
  /// [count] 每多少个数字, 分一段数据
  List<List<T>> split(int count) {
    if (count <= 0) {
      return [];
    }
    var list = <List<T>>[];
    for (var i = 0; i < length; i += count) {
      list.add(subList(i, i + count));
    }
    return list;
  }

  /// 每多少个数字, 分一段数据
  /// [count] 每多少个数据, 分一段数据, 返回多段数据
  List<List<T>> splitByCount(int count) {
    if (count <= 0) {
      return [this];
    }
    final list = <List<T>>[];
    for (var i = 0; i < length; i += count) {
      list.add(subListCount(i, count));
    }
    return list;
  }

  /// 复制列表, 浅拷贝
  /// [Iterable.toList]
  List<T> copy() => [...this];

  /// 使用Json的方式, 进行深拷贝
  /// 不转换时, 返回的是[List<Map>].
  ///
  /// ```
  ///  List<Bean>? fromJsonBeanList<Bean>(Bean Function(dynamic json) map) =>
  ///  json.decode(this).map<Bean>(map).toList();
  /// ```
  /// [StringEx.fromJsonBeanList]
  List<Bean> copyWithJson<Bean>(Bean Function(dynamic json) map) {
    return jsonDecode(jsonEncode(this)).map<Bean>(map).toList();
  }
}

extension SetEx<E> on Set<E> {
  /// 是否包含其它任意一个元素
  bool containsAny(Set<Object?> other) {
    return intersection(other).isNotEmpty;
  }
}

/// 通过指定行列索引, 计算数组的索引
int arrayIndex(int row, int column, int width) {
  return row * width + column;
}

/// 用一维数组结构 存储二维数组数据
extension ListIndexEx<T> on List<T> {
  /// 转换成唯一数据列表
  List<T> toUniqueList({bool growable = true}) =>
      toSet().toList(growable: growable);

  /// 获取二维数组的指定某一行的所有数据
  /// [row] 二维数组的行, 从0开始
  /// [width] 二维数组的宽度
  List<T> getArrayLineAllData(int row, int width) {
    final result = <T>[];
    for (var column = 0; column < width; column++) {
      final index = arrayIndex(row, column, width);
      result.add(this[index]);
    }
    return result;
  }

  /// 获取二维数组的指定某一列的所有数据
  /// [column] 二维数组的列, 从0开始
  /// [height] 二维数组的高度
  List<T> getArrayColumnAllData(int column, int width, int height) {
    final result = <T>[];
    for (var row = 0; row < height; row++) {
      final index = arrayIndex(row, column, width);
      result.add(this[index]);
    }
    return result;
  }

  /// 获取二维数组中指定开始行/列, 行数量/列数量的一部分数据
  /// [startRow].[startColumn] 需要获取的开始行列,从0开始
  /// [rowCount].[columnCount] 需要获取的行列数量
  /// [width] 二维数组的宽度
  List<T> getArrayPartData(
    int startRow,
    int startColumn,
    int rowCount,
    int columnCount,
    int width,
  ) {
    final result = <T>[];
    for (var row = startRow; row < startRow + rowCount; row++) {
      for (
        var column = startColumn;
        column < startColumn + columnCount;
        column++
      ) {
        final index = arrayIndex(row, column, width);
        result.add(this[index]);
      }
    }
    return result;
  }
}

/// 二维数组扩展
extension ListListEx<T> on List<List<T>> {
  /// 获取某一行的所有数据
  List<T> getArrayLineAllData(int row) {
    return this[row];
  }

  /// 获取某一列的所有数据
  List<T> getArrayColumnAllData(int column) {
    final result = <T>[];
    for (var row = 0; row < length; row++) {
      result.add(this[row][column]);
    }
    return result;
  }

  /// 获取二维数组中指定开始行/列, 行数量/列数量的一部分数据
  List<T> getArrayPartData(
    int startRow,
    int startColumn,
    int rowCount,
    int columnCount,
  ) {
    final result = <T>[];
    for (var row = startRow; row < startRow + rowCount; row++) {
      for (
        var column = startColumn;
        column < startColumn + columnCount;
        column++
      ) {
        result.add(this[row][column]);
      }
    }
    return result;
  }
}

//endregion List 扩展

//region Map 扩展

extension MapEx<K, V> on Map<K, V> {
  /// [addAll]
  void addAllOrNull(Map<K, V>? other) {
    if (other == null) {
      return;
    }
    addAll(other);
  }

  /// 查找元素
  ({K key, V value})? find(bool Function(K key, V value) test) {
    ({K key, V value})? result;
    forEach((key, value) {
      if (test(key, value)) {
        result = (key: key, value: value);
        return;
      }
    });
    return result;
  }

  /// 如果[key]为空, 则移除所有, 否则移除这个key
  void removeAllIfNull(K? key) {
    if (key == null) {
      clear();
    } else {
      remove(key);
    }
  }

  /// 如果value为null, 则移除这个key
  void removeIfNull(K key) {
    if (this[key] == null) {
      remove(key);
    }
  }

  /// 移除所有指定的keys
  void removeAllKey(Iterable<K> keys) {
    keys.forEach(remove);
  }

  /// 遍历移除所有value为null的key
  Map<K, V> removeAllNull([bool copy = false]) {
    final map = copy ? Map.from(this) : this;
    final keys = <K>[];
    map.forEach((key, value) {
      if (value == null) {
        keys.add(key);
      }
    });
    keys.forEach(map.remove);
    return map as Map<K, V>;
  }

  /// 剔除非基础类型的值, 方便[toJsonString]
  Map<K, dynamic> removeAllNonBaseTypeValue([bool copy = true]) =>
      convertValue(copy: copy, remove: true);

  /// 转换所有非基础类型的值, 多用于[jsonEncode]
  /// [remove] 是否移除非基础类型的值
  Map<K, dynamic> convertValue({
    dynamic Function(dynamic value)? test,
    bool copy = false,
    bool remove = false,
  }) {
    final map = copy ? Map<K, dynamic>.from(this) : this;

    test ??= (value) => "$value";

    map.forEach((key, value) {
      if (isBaseType(value)) {
        //no op
      } else if (value is Iterable) {
        if (value.isNotEmpty) {
          if (isBaseType(value.first)) {
            //no op
          } else {
            map[key] = value.map(test!);
          }
        }
      } else if (value is Map) {
        map[key] = value.convertValue(test: test, copy: copy);
      } else if (remove) {
        map.remove(key);
      } else {
        map[key] = test!(value);
      }
    });
    return map;
  }

  /// 从一组key中获取有值的键值对
  /// [noKeyDefValue] 键不存在时返回的默认值
  V? getValue(List<K?>? keys, [V? noKeyDefValue]) {
    if (keys == null || keys.isEmpty) return null;
    bool haveKeys = false;
    for (final key in keys) {
      if (key == null) continue;
      haveKeys = haveKeys || containsKey(key);
      final value = this[key];
      if (value != null) {
        return value;
      }
    }
    return haveKeys ? null : noKeyDefValue;
  }

  /// 获取指定的value自身数据类型值, 如果没有则返回this
  Map<K, V> getValueOrThis(K? key) {
    if (key == null) {
      return this;
    }
    final value = this[key];
    if (value == null) {
      return this;
    }
    if (value is Map) {
      try {
        return value as Map<K, V>;
      } catch (e) {
        assert(() {
          l.e(e);
          return true;
        }());
        return this;
      }
    }
    return this;
  }

  /// 将一个值, put到value中
  Map<K, V> putIn<T>(K? key, T item, V Function() ifAbsent) {
    if (key == null) {
      return this;
    }
    V? value = this[key] ??= putIfAbsent(key, ifAbsent);
    if (value is List<T>) {
      value.add(item);
    } else {
      assert(() {
        l.w("[putIn]无法完成操作, 类型不匹配");
        return true;
      }());
    }
    return this;
  }

  /// 替换key
  /// @return true 替换成功
  bool replaceKey(K oldKey, K newKey) {
    if (containsKey(oldKey)) {
      final value = this[oldKey];
      remove(oldKey);
      if (value != null) {
        this[newKey] = value;
      }
      return true;
    }
    return false;
  }
}

//endregion Map 扩展

extension AxisDirectionEx on AxisDirection {
  /// 是否是水平方向
  bool get isHorizontal =>
      this == AxisDirection.left || this == AxisDirection.right;

  /// 是否是垂直方向
  bool get isVertical => this == AxisDirection.up || this == AxisDirection.down;
}

extension StreamBytesEx on Stream<List<int>> {
  /// 转换成 [List<int>]
  Future<List<int>> toBytes() async {
    final bytes = <int>[];
    await for (final data in this) {
      bytes.addAll(data);
    }
    //return reduce((value, element) => [...value,...element]);
    return bytes;
  }
}

//MARK: - Uri

extension UriEx on Uri {
  /// 获取api host
  /// - `origin` : http://192.168.1.96:9990
  /// - `scheme` : http
  /// - `host` : 192.168.1.96
  /// - `port` : 9990
  /// - `path` : /api/shares
  /// - `query` :
  String get apiHost => origin;
}
