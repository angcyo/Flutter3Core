part of '../../../flutter3_widgets.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/21
///
/// 分页控件组件
class PagePaginationWidget extends StatefulWidget {
  /// 分页信息
  final RequestPage requestPage;

  /// 显示的分页数
  /// - 一次性显示最多多少个分页数字按钮
  final int showPageCount;

  /// 页面改变回调
  final VoidAction? onPageChanged;

  const PagePaginationWidget({
    super.key,
    required this.requestPage,
    this.showPageCount = 5,
    this.onPageChanged,
  });

  @override
  State<PagePaginationWidget> createState() => _PagePaginationWidgetState();
}

class _PagePaginationWidgetState extends State<PagePaginationWidget> {
  @override
  Widget build(BuildContext context) {
    final globalTheme = GlobalTheme.of(context);
    final page = widget.requestPage;
    final requestPageIndex = page.requestPageIndex;
    final showPageCount = widget.showPageCount.minOf(page.pageCount);

    int startIndex = requestPageIndex - showPageCount ~/ 2;
    startIndex = startIndex.clamp(
      page.firstPageIndex,
      page.pageCount - showPageCount + 1,
    );

    return [
          //首页
          Icon(Icons.first_page, color: globalTheme.icoNormalColor)
              .insets(all: kX)
              .tooltip(context.libRes?.libFirstPage)
              .inkWellCircle(
                () {
                  page.pageRefresh();
                  widget.onPageChanged?.call();
                },
                enable: !page.isFirstPage,
                disableColor: globalTheme.icoDisableColor,
              ),
          Icon(Icons.keyboard_arrow_left, color: globalTheme.icoNormalColor)
              .insets(all: kX)
              .tooltip(context.libRes?.libPrevPage)
              .inkWellCircle(
                () {
                  page.pagePrev();
                  widget.onPageChanged?.call();
                },
                enable: !page.isFirstPage,
                disableColor: globalTheme.icoDisableColor,
              ),
          //页码
          for (var index = 0; index < showPageCount; index++)
            buildPageButton(
              globalTheme,
              startIndex + index,
              requestPageIndex == startIndex + index,
            ),
          //末页
          Icon(Icons.keyboard_arrow_right, color: globalTheme.icoNormalColor)
              .insets(all: kX)
              .tooltip(context.libRes?.libNextPage)
              .inkWellCircle(
                () {
                  page.pageNext();
                  widget.onPageChanged?.call();
                },
                enable: !page.isLastPage,
                disableColor: globalTheme.icoDisableColor,
              ),
          Icon(Icons.last_page, color: globalTheme.icoNormalColor)
              .insets(all: kX)
              .tooltip(context.libRes?.libLastPage)
              .inkWellCircle(
                () {
                  page.pageLast();
                  widget.onPageChanged?.call();
                },
                enable: !page.isLastPage,
                disableColor: globalTheme.icoDisableColor,
              ),
        ].row() ??
        empty;
  }

  /// 构建页面按钮
  Widget buildPageButton(
    GlobalTheme globalTheme,
    int pageIndex,
    bool isSelected,
  ) {
    return "$pageIndex"
        .text(
          textColor: isSelected ? globalTheme.accentColor : null,
          bold: true,
        )
        .center()
        .constrainedMin(minSize: 18)
        .insets(all: kX)
        .inkWellCircle(
          () {
            widget.requestPage.pageTo(pageIndex);
            widget.onPageChanged?.call();
          },
          enable: !isSelected,
          /*enable: !page.isLastPage,
          disableColor: globalTheme.icoDisableColor,*/
        );
  }
}
