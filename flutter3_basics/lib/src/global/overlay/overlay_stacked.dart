part of '../../../flutter3_basics.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/24
///
/// 堆叠overlay
///
/// - [ToastWidget]
const _kAnim = Duration(milliseconds: 300);
const _kMaxVisible = 3; // 每个位置最多显示几层

/// - [ToastWidget]
class _Item {
  _Item(
    this.id,
    this.child,
    this.position, {
    this.maxWidth,
    this.background,
    this.bgBlurSigma,
    this.elevation,
    this.margin,
    this.padding,
    this.maintainBottomViewPadding = true,
    this.interactive = false,
  });
  final int id;
  final Widget child;
  final OverlayPosition position;
  Size? size; // 内容实测尺寸
  Size? shownSize; // 卡片显示尺寸:后层跟随最前层
  int depth = 0; // 0 = 最前面
  bool leaving = false;
  Timer? timer;
  //MARK: style

  ///是否包含交互
  final bool interactive;

  /// 最大宽度
  final double? maxWidth;

  /// 背景颜色
  /// `#333333`
  @defInjectMark
  final Color? background;

  /// 背景模糊的伽马值, 非空时, 会添加模糊效果
  final double? bgBlurSigma;

  /// 阴影高度
  final double? elevation;

  /// 整体的内边距, 距离屏幕的内边距
  final EdgeInsetsGeometry? margin;

  /// 内容内边距
  final EdgeInsetsGeometry? padding;

  /// 是否保留底部视图填充
  final bool maintainBottomViewPadding;
}

class StackedToast {
  static final _items = ValueNotifier<List<_Item>>([]);
  static OverlayEntry? _entry;
  static int _nextId = 0;

  /// message 与 child 二选一;返回值可用于手动关闭
  static VoidCallback show(
    OverlayState overlayState,
    Widget child, {
    OverlayPosition position = .top,
    Duration duration = const Duration(seconds: 3),
    //--
    double? maxWidth,
    Color? background,
    double? bgBlurSigma,
    double? elevation,
    EdgeInsetsGeometry? margin,
    EdgeInsetsGeometry? padding,
    bool maintainBottomViewPadding = true,
  }) {
    if (_entry == null) {
      _entry = OverlayEntry(builder: (_) => const _ToastHost());
      overlayState.insert(_entry!);
    }
    final item = _Item(
      _nextId++,
      child,
      position,
      maxWidth: maxWidth,
      background: background,
      bgBlurSigma: bgBlurSigma,
      elevation: elevation,
      margin: margin,
      padding: padding,
      maintainBottomViewPadding: maintainBottomViewPadding,
    );
    item.timer = Timer(duration, () => _dismiss(item));
    _update([..._items.value, item]);

    final alive = _items.value
        .where((e) => !e.leaving && e.position == position)
        .toList();
    if (alive.length > _kMaxVisible) _dismiss(alive.first);
    return () => _dismiss(item);
  }

  static void _resize(_Item item, Size size) {
    if (!_items.value.contains(item) || item.size == size) return;
    item.size = size;
    _update([..._items.value]);
  }

  static void _dismiss(_Item item) {
    if (item.leaving) return;
    item.leaving = true;
    item.timer?.cancel();
    _update([..._items.value]);

    Timer(_kAnim, () {
      _update(_items.value.where((e) => e != item).toList());
      if (_items.value.isEmpty) {
        _entry?.remove();
        _entry?.dispose();
        _entry = null;
      }
    });
  }

  /// 每个位置单独计算层级;退场中的卡片保持原样
  static void _update(List<_Item> list) {
    for (final position in OverlayPosition.values) {
      var depth = 0;
      Size? frontSize;
      for (final item in list.reversed) {
        if (item.leaving || item.position != position) continue;
        if (depth == 0) frontSize = item.size;
        // 新卡片还没测量完时,旧卡片先保持原尺寸
        item.shownSize = frontSize ?? item.shownSize;
        item.depth = depth++;
      }
    }
    _items.value = list;
  }
}

class _ToastHost extends StatelessWidget {
  const _ToastHost();

  @override
  Widget build(BuildContext context) {
    return Padding(
      // 底部弹出时避开键盘
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        minimum: const EdgeInsets.all(16),
        maintainBottomViewPadding:
            StackedToast._items.value.lastOrNull?.maintainBottomViewPadding ==
            true,
        child: ValueListenableBuilder<List<_Item>>(
          valueListenable: StackedToast._items,
          builder: (_, items, _) => Stack(
            fit: .expand,
            children: [
              for (final position in OverlayPosition.values)
                Align(
                  key: ValueKey(position),
                  alignment: _alignmentOf(position),
                  child: Stack(
                    alignment: _alignmentOf(position),
                    clipBehavior: Clip.none,
                    children: [
                      for (final item in items)
                        if (item.position == position)
                          _ToastCard(key: ValueKey(item.id), item: item),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static Alignment _alignmentOf(OverlayPosition p) => switch (p) {
    .top => .topCenter,
    .center => .center,
    .bottom => .bottomCenter,
  };
}

class _ToastCard extends StatefulWidget {
  const _ToastCard({super.key, required this.item});
  final _Item item;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard> {
  bool _sized = false; // 首次拿到尺寸时直接到位,之后才做过渡

  _Item get item => widget.item;

  @override
  Widget build(BuildContext context) {
    final depth = item.depth;
    final isBottom = item.position == .bottom;
    final direction = isBottom ? -1.0 : 1.0; // 底部时向上堆叠
    final enterFrom = switch (item.position) {
      .top => -48.0,
      .center => 16.0,
      .bottom => 48.0,
    };
    final y = direction * depth * 12 - (item.leaving ? direction * 20 : 0);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: _kAnim,
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, enterFrom * (1 - t)),
          child: child,
        ),
      ),
      child: AnimatedContainer(
        duration: _kAnim,
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, y, 0),
        margin: item.margin,
        child: AnimatedScale(
          scale: 1 - depth * 0.05,
          // 以露出的那条边为缩放基准
          alignment: isBottom ? .topCenter : .bottomCenter,
          duration: _kAnim,
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: item.leaving ? 0 : 1,
            duration: _kAnim,
            // 只有最前面的卡片响应点击
            child: IgnorePointer(
              ignoring: depth == 0 ? !item.interactive : true,
              child: _body(depth),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(int depth) {
    final screen = MediaQuery.sizeOf(context);
    final duration = _sized ? _kAnim : Duration.zero;
    if (item.shownSize != null && !_sized) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _sized = true);
    }

    final globalTheme = GlobalConfig.def.globalTheme;
    final background =
        item.background ?? "#333333".toColor().withValues(alpha: 0.6);
    final isLight = background.isLight;
    final textColor = isLight
        ? (GlobalConfig.def.themeData?.textTheme.titleSmall?.color ??
              Colors.black87)
        : context.isThemeDark
        ? globalTheme.whiteColor
        : globalTheme.themeWhiteColor;

    final borderRadius = BorderRadius.circular(kDefaultBorderRadiusXX);

    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      width: item.shownSize?.width ?? 0,
      height: item.shownSize?.height ?? 0,
      /*padding: item.padding,*/
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 24,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: background,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        elevation: item.elevation ?? 0,
        child: AnimatedOpacity(
          opacity: depth == 0 ? 1 : 0,
          duration: _kAnim,
          // 内容按自身尺寸布局,不受卡片当前大小影响 OverflowBox
          child:
              _MeasureSize(
                onChange: (size) => StackedToast._resize(item, size),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: textColor, fontSize: 14),
                  child: IconTheme(
                    data: IconThemeData(color: textColor),
                    child: item.child.insets(insets: item.padding),
                  ),
                ),
              ).overflowBox(
                minWidth: 0,
                minHeight: 0,
                maxWidth:
                    item.maxWidth ??
                    (screen.width -
                        32 -
                        (item.margin?.horizontal ?? 0) -
                        (item.padding?.horizontal ?? 0)),
                maxHeight: screen.height * 0.6,
              ),
        ),
      ).blur(sigma: item.bgBlurSigma),
    );
  }
}

/// 布局完成后回报子组件的实际尺寸
class _MeasureSize extends SingleChildRenderObjectWidget {
  const _MeasureSize({required this.onChange, required super.child});
  final ValueChanged<Size> onChange;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasureSize(onChange);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasureSize object) =>
      object.onChange = onChange;
}

class _RenderMeasureSize extends RenderProxyBox {
  _RenderMeasureSize(this.onChange);
  ValueChanged<Size> onChange;
  Size? _last;

  @override
  void performLayout() {
    super.performLayout();
    if (_last == size) return;
    final current = _last = size;
    // 布局阶段不能触发重建,推迟到本帧结束
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(current));
  }
}
