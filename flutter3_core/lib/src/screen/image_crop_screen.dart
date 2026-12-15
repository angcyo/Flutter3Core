part of flutter3_core;

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/15
///
/// 图片裁剪界面
/// @return 返回裁剪后的图片
class ImageCropScreen extends StatefulWidget {
  /// 要裁剪的图片
  final UiImage image;

  //--

  /// [ImageRenderController.cropRatioList]
  final List<double>? cropRatioList;

  /// [ImageRenderController.cropTypeList]
  final List<CropType>? cropTypeList;

  const ImageCropScreen(
    this.image, {
    super.key,
    this.cropRatioList = const [1.0],
    this.cropTypeList = const [CropType.rect],
  });

  @override
  State<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen>
    with DialogMixin, TileMixin, AbsScrollPage {
  final imageRenderController = ImageRenderController(renderCropOverlay: true);

  @override
  void initState() {
    if (widget.cropRatioList != null) {
      imageRenderController.cropRatioList = widget.cropRatioList!;
    }
    if (widget.cropTypeList != null) {
      imageRenderController.cropTypeList = widget.cropTypeList!;
    }
    imageRenderController.resetImage(widget.image);
    super.initState();
  }

  @override
  double? getAppBarElevation(BuildContext context) => 0;

  @override
  Widget build(BuildContext context) {
    final globalTheme = GlobalTheme.of(context);
    imageRenderController.renderBgColor = globalTheme.lineDarkColor;
    return Scaffold(
      backgroundColor: globalTheme.themeWhiteColor,
      body: [
        [
          ImageRenderWidget(imageRenderController).position(all: 0),
        ].stack()?.expanded(),
        CoreDialogBottomTitle(
          onTrailingTap: (context) {
            wrapLoadingTimeout(() async {
              final cropImage = await imageRenderController.cropImage();
              buildContext?.pop(result: cropImage);
            }());
          },
        ),
      ].column()!.safeBottomArea(),
    );
  }
}
