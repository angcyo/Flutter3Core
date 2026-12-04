part of '../../flutter3_canvas.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2025/01/10
///
/// 用来实现画布鼠标右键菜单
///
/// [CanvasDelegate] 的成员
///
class CanvasMenuManager
    with DiagnosticableTreeMixin, DiagnosticsMixin, CanvasDelegateManagerMixin {
  @override
  final CanvasDelegate canvasDelegate;

  CanvasMenuManager(this.canvasDelegate);

  /// 构建菜单的[Widget], 返回空则降级到[buildMenuWidget]方法调用
  ///
  /// [CanvasDelegate.showMenus]中显示这些菜单
  ///
  /// [CanvasElementManager.handleElementPointerEvent]驱动
  @callPoint
  List<Widget>? buildMenus({@viewCoordinate Offset? anchorPosition}) => null;

  /// 返回null, 则不显示菜单
  /// - [CanvasDelegate.showWidgetMenu] 通过调用此方法, 显示这些[Widget]菜单
  /// - [CanvasElementManager.handleElementPointerEvent]驱动
  @callPoint
  Widget? buildMenuWidget({@viewCoordinate Offset? anchorPosition}) {
    final elementSelectComponent = canvasDelegate
        .canvasElementManager
        .canvasElementControlManager
        .elementSelectComponent;

    // 是否选中了元素, 并且在选中的元素上右键
    final isSelectedElement =
        elementSelectComponent.isSelectedElement &&
        (anchorPosition == null ||
            elementSelectComponent.elementsBounds?.contains(
                  anchorPosition.toScenePoint(canvasDelegate.canvasViewBox),
                ) ==
                true);
    final selectedElements = isSelectedElement
        ? elementSelectComponent.children
        : null;
    final canvasMenu = isSelectedElement
        ? _buildElementMenuWidget(
            anchorPosition: anchorPosition,
            selectedElements: selectedElements,
          )
        : _buildCanvasMenuWidget(
            anchorPosition: anchorPosition,
            selectedElements: selectedElements,
          );
    return canvasMenu;
  }

  //--

  /// 构建一个菜单项
  Widget buildMenuItem(
    GlobalTheme globalTheme,
    String? text,
    GestureTapCallback? onTap, {
    bool enable = true,
    ShortcutConfigBean? shortcutConfig,
  }) {
    return (text ?? "")
        .text(
          textColor: enable ? null : globalTheme.disableTextColor,
          maxLines: 1,
        )
        .expanded()
        .rowOf(
          ShortcutLabelWidget(configBean: shortcutConfig),
          mainAxisSize: .max,
          mainAxisAlignment: .spaceBetween,
        )
        .menuStyleItem(width: canvasDelegate.canvasStyle.menuItemWidth)
        .inkWell(onTap, enable: enable)
        .popMenu(enable: enable);
  }

  /// 画布菜单, 右键菜单
  /// 构建画布相关菜单, 未选择元素时的菜单
  ///
  /// - [anchorPosition] 菜单锚点位置
  /// - [selectedElements] 选中的元素列表
  ///
  /// - [buildMenuWidget]
  Widget? _buildCanvasMenuWidget({
    @viewCoordinate Offset? anchorPosition,
    List<ElementPainter>? selectedElements,
  }) {
    final globalTheme = GlobalTheme.of(context);
    final enableSelect = !isEmptyElement;
    final enablePaste = !isNil(canvasKeyManager._copyElementList);
    final libRes = context?.libRes;
    //外部菜单
    final otherMenus = canvasDelegate.dispatchBuildCanvasMenu(
      anchorPosition: anchorPosition,
      selectedElements: selectedElements,
    );
    final shortcutConfigManager =
        canvasDelegate.canvasKeyManager.shortcutConfigManager;
    return [
      buildMenuItem(
        globalTheme,
        libRes?.libPaste,
        () {
          canvasKeyManager.pasteSelectedElement();
        },
        enable: enablePaste,
        shortcutConfig: shortcutConfigManager
            ?.findShortcutConfig(id: CanvasIntentActions.pasteElement.id)
            .firstOrNull,
      ),
      buildMenuItem(
        globalTheme,
        libRes?.libSelectAll,
        () {
          canvasKeyManager.selectAllElement();
        },
        enable: enableSelect,
        shortcutConfig: shortcutConfigManager
            ?.findShortcutConfig(id: CanvasIntentActions.selectAllElement.id)
            .firstOrNull,
      ),
      "100%"
          .text()
          .menuStyleItem(width: canvasDelegate.canvasStyle.menuItemWidth)
          .inkWell(() {
            canvasViewBox.scaleTo(sx: 1, sy: 1);
          })
          .popMenu(),
      buildMenuItem(
        globalTheme,
        libRes?.libZoomIn,
        () {
          canvasKeyManager.zoomIn(anchorPosition: anchorPosition);
        },
        shortcutConfig: shortcutConfigManager
            ?.findShortcutConfig(id: CanvasIntentActions.zoomIn.id)
            .firstOrNull,
      ),
      buildMenuItem(
        globalTheme,
        libRes?.libZoomOut,
        () {
          canvasKeyManager.zoomOut(anchorPosition: anchorPosition);
        },
        shortcutConfig: shortcutConfigManager
            ?.findShortcutConfig(id: CanvasIntentActions.zoomOut.id)
            .firstOrNull,
      ),
      (libRes?.libCanvasOptions ?? "画布选项")
          .text()
          .menuStyleItem(width: canvasDelegate.canvasStyle.menuItemWidth)
          .inkWell(() {
            canvasDelegate.showWidgetDialog(
              CanvasOptionsDialog(canvasDelegate),
            );
          })
          .popMenu(),
      hLine(context).size(width: canvasDelegate.canvasStyle.menuItemWidth),
      if (!canvasDelegate.isCurrentCanvasEmpty &&
          !canvasElementManager.isAllElementHidden())
        (libRes?.libHideAllElements ?? "隐藏所有元素")
            .text()
            .menuStyleItem(width: canvasDelegate.canvasStyle.menuItemWidth)
            .inkWell(() {
              canvasElementManager.visibleElementList(
                canvasElementManager.elements,
                visible: false,
              );
            })
            .popMenu(),
      if (!canvasDelegate.isCurrentCanvasEmpty &&
          canvasElementManager.isAnyElementHidden())
        (libRes?.libShowAllElements ?? "显示所有元素")
            .text()
            .menuStyleItem(width: canvasDelegate.canvasStyle.menuItemWidth)
            .inkWell(() {
              canvasElementManager.visibleElementList(
                canvasElementManager.elements,
                visible: true,
              );
            })
            .popMenu(),
      //--
      if (otherMenus.isNotEmpty)
        hLine(context).size(width: canvasDelegate.canvasStyle.menuItemWidth),
      ...otherMenus,
    ].scroll(
      axis: Axis.vertical,
    )! /*.textStyle(TextStyle(color: Colors.white))*/;
  }

  /// 构建元素相关菜单, 选择了元素时的菜单
  ///
  /// - [anchorPosition] 菜单锚点位置
  /// - [selectedElements] 选中的元素列表
  ///
  /// - [buildMenuWidget]
  Widget? _buildElementMenuWidget({
    @viewCoordinate Offset? anchorPosition,
    List<ElementPainter>? selectedElements,
  }) {
    final globalConfig = GlobalConfig.of(context);
    final globalTheme = globalConfig.globalTheme;
    final libRes = context?.libRes;

    final enableSelect = !isEmptyElement;
    final enablePaste = !isNil(canvasKeyManager._copyElementList);

    final enableGroup =
        canvasElementManager.canvasElementControlManager.canGroupElements;
    final enableUngroup =
        canvasElementManager.canvasElementControlManager.canUngroupElements;

    // 选中的元素
    final element = selectedElement;
    //是否仅选中的1个图片元素
    final isSingleImageElement = element is ImageElementPainter;

    //元素菜单
    final elementMenus = element?.buildPainterMenus(
      anchorPosition: anchorPosition,
    );

    //外部菜单
    final otherMenus = canvasDelegate.dispatchBuildCanvasMenu(
      anchorPosition: anchorPosition,
      selectedElements: selectedElements,
    );

    final shortcutConfigManager =
        canvasDelegate.canvasKeyManager.shortcutConfigManager;
    return [
      //复制图片
      if (element != null && globalConfig.writeClipboardFn != null)
        buildMenuItem(globalTheme, libRes?.libCopyAsImage, () {
          final image = element.elementOutputImage;
          /*element.originImage ??
                  element.painterImage ??
                  element.operateImage;*/
          /*image?.toBase64().get((value, error) {
            debugger();
          });*/
          if (image != null) {
            globalConfig.writeClipboardFn?.call(context, image);
          }
        }),
      //导出
      if (isSingleImageElement)
        buildMenuItem(globalTheme, libRes?.libExportOriginal, () {
          final image =
              element.originImage ??
              element.painterImage ??
              element.operateImage;
          if (image != null) {
            $exportImage(
              canvasDelegate.delegateContext,
              image,
              name: "${element.elementName ?? nowTimestamp()}".connect(".png"),
            );
          }
        }),
      buildMenuItem(globalTheme, libRes?.libExportAsImage, () {
        final image = element?.elementOutputImage;
        if (image != null) {
          $exportImage(
            canvasDelegate.delegateContext,
            image,
            name: "${element?.elementName ?? nowTimestamp()}".connect(".png"),
          );
        }
      }),

      //--复制
      buildMenuItem(
        globalTheme,
        libRes?.libCopy,
        () {
          canvasKeyManager.copySelectedElement();
        },
        shortcutConfig: shortcutConfigManager
            ?.findShortcutConfig(id: CanvasIntentActions.copyElement.id)
            .firstOrNull,
      ),
      //粘贴
      buildMenuItem(
        globalTheme,
        libRes?.libPaste,
        () {
          canvasKeyManager.pasteSelectedElement();
        },
        enable: enablePaste,
        shortcutConfig: shortcutConfigManager
            ?.findShortcutConfig(id: CanvasIntentActions.pasteElement.id)
            .firstOrNull,
      ),
      //删除
      buildMenuItem(
        globalTheme,
        libRes?.libDelete,
        () {
          canvasKeyManager.deleteSelectedElement();
        },
        enable: enablePaste,
        shortcutConfig: shortcutConfigManager
            ?.findShortcutConfig(
              id: CanvasIntentActions.deleteSelectedElement.id,
            )
            .firstOrNull,
      ),
      //--组合
      hLine(context).size(width: canvasDelegate.canvasStyle.menuItemWidth),
      buildMenuItem(
        globalTheme,
        libRes?.libGroup,
        () {
          canvasKeyManager.groupSelectedElement();
        },
        enable: enableGroup,
        shortcutConfig: shortcutConfigManager
            ?.findShortcutConfig(id: CanvasIntentActions.groupElement.id)
            .firstOrNull,
      ),
      //--取消组合
      buildMenuItem(
        globalTheme,
        libRes?.libUngroup,
        () {
          canvasKeyManager.ungroupSelectedElement();
        },
        enable: enableUngroup,
        shortcutConfig: shortcutConfigManager
            ?.findShortcutConfig(id: CanvasIntentActions.ungroupElement.id)
            .firstOrNull,
      ),
      //--隐藏元素
      hLine(context).size(width: canvasDelegate.canvasStyle.menuItemWidth),
      libRes?.libHideElement
          .text()
          .menuStyleItem(width: canvasDelegate.canvasStyle.menuItemWidth)
          .inkWell(() {
            canvasElementManager.visibleElementList(
              canvasElementManager.elementSelectComponent?.children,
              visible: false,
            );
          })
          .popMenu(),
      //--
      if (elementMenus?.isNotEmpty == true)
        hLine(context).size(width: canvasDelegate.canvasStyle.menuItemWidth),
      ...?elementMenus,
      //--
      if (otherMenus.isNotEmpty)
        hLine(context).size(width: canvasDelegate.canvasStyle.menuItemWidth),
      ...otherMenus,
    ].scroll(axis: Axis.vertical)!;
  }
}
