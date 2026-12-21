// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class LibRes {
  LibRes();

  static LibRes? _current;

  static LibRes get current {
    assert(
      _current != null,
      'No instance of LibRes was loaded. Try to initialize the LibRes delegate before accessing LibRes.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<LibRes> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = LibRes();
      LibRes._current = instance;

      return instance;
    });
  }

  static LibRes of(BuildContext context) {
    final instance = LibRes.maybeOf(context);
    assert(
      instance != null,
      'No instance of LibRes present in the widget tree. Did you add LibRes.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static LibRes? maybeOf(BuildContext context) {
    return Localizations.of<LibRes>(context, LibRes);
  }

  /// `只有中文[zh]翻译资源`
  String get testOnlyZhKey {
    return Intl.message(
      '只有中文[zh]翻译资源',
      name: 'testOnlyZhKey',
      desc: '当前key[testOnlyZhKey]只有中文[zh]资源',
      args: [],
    );
  }

  /// `testResKey翻译资源`
  String get testResKey {
    return Intl.message(
      'testResKey翻译资源',
      name: 'testResKey',
      desc: '当前key[testResKey]都有',
      args: [],
    );
  }

  /// `占位资源{value}`
  String testPlaceholderKey(String value) {
    return Intl.message(
      '占位资源$value',
      name: 'testPlaceholderKey',
      desc: '',
      args: [value],
    );
  }

  /// `暂无数据`
  String get libAdapterNoData {
    return Intl.message(
      '暂无数据',
      name: 'libAdapterNoData',
      desc: '列表加载暂无数据',
      args: [],
    );
  }

  /// `~已经到底啦~`
  String get libAdapterNoMoreData {
    return Intl.message(
      '~已经到底啦~',
      name: 'libAdapterNoMoreData',
      desc: '列表无更多数据加载',
      args: [],
    );
  }

  /// `点击后加载`
  String get libAdapterManual {
    return Intl.message('点击后加载', name: 'libAdapterManual', desc: '', args: []);
  }

  /// `加载失败, 点击重试`
  String get libAdapterLoadMoreError {
    return Intl.message(
      '加载失败, 点击重试',
      name: 'libAdapterLoadMoreError',
      desc: '列表加载更多数据失败',
      args: [],
    );
  }

  /// `刚刚`
  String get libJustNow {
    return Intl.message('刚刚', name: 'libJustNow', desc: '', args: []);
  }

  /// `秒前`
  String get libSecondsAgo {
    return Intl.message('秒前', name: 'libSecondsAgo', desc: '', args: []);
  }

  /// `分钟前`
  String get libMinutesAgo {
    return Intl.message('分钟前', name: 'libMinutesAgo', desc: '', args: []);
  }

  /// `小时前`
  String get libHoursAgo {
    return Intl.message('小时前', name: 'libHoursAgo', desc: '', args: []);
  }

  /// `天前`
  String get libDaysAgo {
    return Intl.message('天前', name: 'libDaysAgo', desc: '', args: []);
  }

  /// `昨天`
  String get libYesterday {
    return Intl.message('昨天', name: 'libYesterday', desc: '', args: []);
  }

  /// `前天`
  String get libTheDayBeforeYesterday {
    return Intl.message(
      '前天',
      name: 'libTheDayBeforeYesterday',
      desc: '',
      args: [],
    );
  }

  /// `刷新`
  String get libRefresh {
    return Intl.message('刷新', name: 'libRefresh', desc: '', args: []);
  }

  /// `完成`
  String get libFinish {
    return Intl.message('完成', name: 'libFinish', desc: '', args: []);
  }

  /// `返回`
  String get libBack {
    return Intl.message('返回', name: 'libBack', desc: '', args: []);
  }

  /// `添加`
  String get libAdd {
    return Intl.message('添加', name: 'libAdd', desc: '', args: []);
  }

  /// `编辑`
  String get libEdit {
    return Intl.message('编辑', name: 'libEdit', desc: '', args: []);
  }

  /// `确定`
  String get libConfirm {
    return Intl.message('确定', name: 'libConfirm', desc: '', args: []);
  }

  /// `取消`
  String get libCancel {
    return Intl.message('取消', name: 'libCancel', desc: '', args: []);
  }

  /// `继续`
  String get libContinue {
    return Intl.message('继续', name: 'libContinue', desc: '', args: []);
  }

  /// `请选择`
  String get libChoose {
    return Intl.message('请选择', name: 'libChoose', desc: '', args: []);
  }

  /// `警告`
  String get libWarn {
    return Intl.message('警告', name: 'libWarn', desc: '', args: []);
  }

  /// `提示`
  String get libTips {
    return Intl.message('提示', name: 'libTips', desc: '', args: []);
  }

  /// `删除`
  String get libDelete {
    return Intl.message('删除', name: 'libDelete', desc: '', args: []);
  }

  /// `删除后无法恢复，确认删除吗？`
  String get libDeleteTip {
    return Intl.message(
      '删除后无法恢复，确认删除吗？',
      name: 'libDeleteTip',
      desc: '',
      args: [],
    );
  }

  /// `下一步`
  String get libNext {
    return Intl.message('下一步', name: 'libNext', desc: '', args: []);
  }

  /// `打开`
  String get libOpen {
    return Intl.message('打开', name: 'libOpen', desc: '', args: []);
  }

  /// `分享`
  String get libShare {
    return Intl.message('分享', name: 'libShare', desc: '', args: []);
  }

  /// `请稍等...`
  String get libWaitTip {
    return Intl.message('请稍等...', name: 'libWaitTip', desc: '', args: []);
  }

  /// `有效范围`
  String get libValidRangeTip {
    return Intl.message('有效范围', name: 'libValidRangeTip', desc: '', args: []);
  }

  /// `我知道了`
  String get libKnown {
    return Intl.message('我知道了', name: 'libKnown', desc: '', args: []);
  }

  /// `保存`
  String get libSave {
    return Intl.message('保存', name: 'libSave', desc: '', args: []);
  }

  /// `保存成功`
  String get libSaveSuccessful {
    return Intl.message('保存成功', name: 'libSaveSuccessful', desc: '', args: []);
  }

  /// `保存失败`
  String get libSaveFailure {
    return Intl.message('保存失败', name: 'libSaveFailure', desc: '', args: []);
  }

  /// `是`
  String get libYes {
    return Intl.message('是', name: 'libYes', desc: '', args: []);
  }

  /// `否`
  String get libNo {
    return Intl.message('否', name: 'libNo', desc: '', args: []);
  }

  /// `确定要关闭程序?`
  String get libCloseWindowTip {
    return Intl.message(
      '确定要关闭程序?',
      name: 'libCloseWindowTip',
      desc: '',
      args: [],
    );
  }

  /// `暂存`
  String get libTempSave {
    return Intl.message('暂存', name: 'libTempSave', desc: '', args: []);
  }

  /// `重命名`
  String get libRename {
    return Intl.message('重命名', name: 'libRename', desc: '', args: []);
  }

  /// `复制`
  String get libCopy {
    return Intl.message('复制', name: 'libCopy', desc: '', args: []);
  }

  /// `导出为图片`
  String get libExportAsImage {
    return Intl.message('导出为图片', name: 'libExportAsImage', desc: '', args: []);
  }

  /// `导出原图`
  String get libExportOriginal {
    return Intl.message('导出原图', name: 'libExportOriginal', desc: '', args: []);
  }

  /// `复制图片`
  String get libCopyImage {
    return Intl.message('复制图片', name: 'libCopyImage', desc: '', args: []);
  }

  /// `复制为图片`
  String get libCopyAsImage {
    return Intl.message('复制为图片', name: 'libCopyAsImage', desc: '', args: []);
  }

  /// `外部分享`
  String get libExternalShare {
    return Intl.message('外部分享', name: 'libExternalShare', desc: '', args: []);
  }

  /// `加载中...`
  String get libLoading {
    return Intl.message('加载中...', name: 'libLoading', desc: '', args: []);
  }

  /// `下载中...`
  String get libDownloading {
    return Intl.message('下载中...', name: 'libDownloading', desc: '', args: []);
  }

  /// `后台下载`
  String get libBackgroundDownload {
    return Intl.message(
      '后台下载',
      name: 'libBackgroundDownload',
      desc: '',
      args: [],
    );
  }

  /// `发现新版本`
  String get libNewReleases {
    return Intl.message('发现新版本', name: 'libNewReleases', desc: '', args: []);
  }

  /// `已是最新版本`
  String get libLatestVersion {
    return Intl.message('已是最新版本', name: 'libLatestVersion', desc: '', args: []);
  }

  /// `下次再说`
  String get libNextTime {
    return Intl.message('下次再说', name: 'libNextTime', desc: '', args: []);
  }

  /// `前往下载`
  String get libGoDownload {
    return Intl.message('前往下载', name: 'libGoDownload', desc: '', args: []);
  }

  /// `立即下载`
  String get libDownloadNow {
    return Intl.message('立即下载', name: 'libDownloadNow', desc: '', args: []);
  }

  /// `点击重试`
  String get libClickRetry {
    return Intl.message('点击重试', name: 'libClickRetry', desc: '', args: []);
  }

  /// `立即安装`
  String get libInstallNow {
    return Intl.message('立即安装', name: 'libInstallNow', desc: '', args: []);
  }

  /// `更新`
  String get libUpdate {
    return Intl.message('更新', name: 'libUpdate', desc: '', args: []);
  }

  /// `开始升级`
  String get libUpgradeNow {
    return Intl.message('开始升级', name: 'libUpgradeNow', desc: '', args: []);
  }

  /// `开始降级`
  String get libDowngradeNow {
    return Intl.message('开始降级', name: 'libDowngradeNow', desc: '', args: []);
  }

  /// `更新失败`
  String get libUpgradeFailure {
    return Intl.message('更新失败', name: 'libUpgradeFailure', desc: '', args: []);
  }

  /// `升级成功`
  String get libUpgradeSuccess {
    return Intl.message('升级成功', name: 'libUpgradeSuccess', desc: '', args: []);
  }

  /// `降级成功`
  String get libDowngradeSuccess {
    return Intl.message(
      '降级成功',
      name: 'libDowngradeSuccess',
      desc: '',
      args: [],
    );
  }

  /// `自适应`
  String get libCanvasAdaptive {
    return Intl.message('自适应', name: 'libCanvasAdaptive', desc: '', args: []);
  }

  /// `粘贴`
  String get libPaste {
    return Intl.message('粘贴', name: 'libPaste', desc: '', args: []);
  }

  /// `全选`
  String get libSelectAll {
    return Intl.message('全选', name: 'libSelectAll', desc: '', args: []);
  }

  /// `放大`
  String get libZoomIn {
    return Intl.message('放大', name: 'libZoomIn', desc: '', args: []);
  }

  /// `缩小`
  String get libZoomOut {
    return Intl.message('缩小', name: 'libZoomOut', desc: '', args: []);
  }

  /// `画布选项`
  String get libCanvasOptions {
    return Intl.message('画布选项', name: 'libCanvasOptions', desc: '', args: []);
  }

  /// `隐藏所有元素`
  String get libHideAllElements {
    return Intl.message(
      '隐藏所有元素',
      name: 'libHideAllElements',
      desc: '',
      args: [],
    );
  }

  /// `显示所有元素`
  String get libShowAllElements {
    return Intl.message(
      '显示所有元素',
      name: 'libShowAllElements',
      desc: '',
      args: [],
    );
  }

  /// `清除`
  String get libClear {
    return Intl.message('清除', name: 'libClear', desc: '', args: []);
  }

  /// `关闭`
  String get libClose {
    return Intl.message('关闭', name: 'libClose', desc: '', args: []);
  }

  /// `查找`
  String get libFind {
    return Intl.message('查找', name: 'libFind', desc: '', args: []);
  }

  /// `显示密码`
  String get libShowPassword {
    return Intl.message('显示密码', name: 'libShowPassword', desc: '', args: []);
  }

  /// `隐藏密码`
  String get libHidePassword {
    return Intl.message('隐藏密码', name: 'libHidePassword', desc: '', args: []);
  }

  /// `匹配大小写`
  String get libMatchCase {
    return Intl.message('匹配大小写', name: 'libMatchCase', desc: '', args: []);
  }

  /// `匹配单词`
  String get libMatchWord {
    return Intl.message('匹配单词', name: 'libMatchWord', desc: '', args: []);
  }

  /// `显示网格`
  String get libShowGrid {
    return Intl.message('显示网格', name: 'libShowGrid', desc: '', args: []);
  }

  /// `显示中心线`
  String get libShowCenterLine {
    return Intl.message('显示中心线', name: 'libShowCenterLine', desc: '', args: []);
  }

  /// `显示坐标系`
  String get libShowCoordinateSystem {
    return Intl.message(
      '显示坐标系',
      name: 'libShowCoordinateSystem',
      desc: '',
      args: [],
    );
  }

  /// `激活参考线`
  String get libActivateGuideLines {
    return Intl.message(
      '激活参考线',
      name: 'libActivateGuideLines',
      desc: '',
      args: [],
    );
  }

  /// `显示参考线`
  String get libShowGuideLines {
    return Intl.message('显示参考线', name: 'libShowGuideLines', desc: '', args: []);
  }

  /// `智能吸附`
  String get libSmartSnap {
    return Intl.message('智能吸附', name: 'libSmartSnap', desc: '', args: []);
  }

  /// `使用公制单位`
  String get libUseMetricUnits {
    return Intl.message(
      '使用公制单位',
      name: 'libUseMetricUnits',
      desc: '',
      args: [],
    );
  }

  /// `使用英制单位`
  String get libUseImperialUnits {
    return Intl.message(
      '使用英制单位',
      name: 'libUseImperialUnits',
      desc: '',
      args: [],
    );
  }

  /// `点击设置`
  String get libSetHotkeys {
    return Intl.message('点击设置', name: 'libSetHotkeys', desc: '', args: []);
  }

  /// `恢复默认`
  String get libDefaultHotkeys {
    return Intl.message('恢复默认', name: 'libDefaultHotkeys', desc: '', args: []);
  }

  /// `按住`
  String get libHold {
    return Intl.message('按住', name: 'libHold', desc: '', args: []);
  }

  /// `快捷键已存在`
  String get libHotkeysConflict {
    return Intl.message(
      '快捷键已存在',
      name: 'libHotkeysConflict',
      desc: '',
      args: [],
    );
  }

  /// `鼠标`
  String get libMouse {
    return Intl.message('鼠标', name: 'libMouse', desc: '', args: []);
  }

  /// `滚轮`
  String get libWheel {
    return Intl.message('滚轮', name: 'libWheel', desc: '', args: []);
  }

  /// `组合`
  String get libGroup {
    return Intl.message('组合', name: 'libGroup', desc: '', args: []);
  }

  /// `取消组合`
  String get libUngroup {
    return Intl.message('取消组合', name: 'libUngroup', desc: '', args: []);
  }

  /// `隐藏元素`
  String get libHideElement {
    return Intl.message('隐藏元素', name: 'libHideElement', desc: '', args: []);
  }

  /// `暂不支持`
  String get libNotSupported {
    return Intl.message('暂不支持', name: 'libNotSupported', desc: '', args: []);
  }

  /// `拖拽画布`
  String get libDragCanvas {
    return Intl.message('拖拽画布', name: 'libDragCanvas', desc: '', args: []);
  }

  /// `缩放画布`
  String get libScaleCanvas {
    return Intl.message('缩放画布', name: 'libScaleCanvas', desc: '', args: []);
  }

  /// `多选元素`
  String get libMultiSelectElement {
    return Intl.message(
      '多选元素',
      name: 'libMultiSelectElement',
      desc: '',
      args: [],
    );
  }

  /// `忽略锁定比例`
  String get libIgnoreLockRatio {
    return Intl.message(
      '忽略锁定比例',
      name: 'libIgnoreLockRatio',
      desc: '',
      args: [],
    );
  }

  /// `画布测距`
  String get libCanvasMeasureDistance {
    return Intl.message(
      '画布测距',
      name: 'libCanvasMeasureDistance',
      desc: '',
      args: [],
    );
  }

  /// `忽略智能吸附`
  String get libIgnoreSmartAdsorption {
    return Intl.message(
      '忽略智能吸附',
      name: 'libIgnoreSmartAdsorption',
      desc: '',
      args: [],
    );
  }

  /// `删除选中的元素`
  String get libDeleteSelectedElem {
    return Intl.message(
      '删除选中的元素',
      name: 'libDeleteSelectedElem',
      desc: '',
      args: [],
    );
  }

  /// `向上移动元素`
  String get libMoveElemUp {
    return Intl.message('向上移动元素', name: 'libMoveElemUp', desc: '', args: []);
  }

  /// `向下移动元素`
  String get libMoveElemDown {
    return Intl.message('向下移动元素', name: 'libMoveElemDown', desc: '', args: []);
  }

  /// `向左移动元素`
  String get libMoveElemLeft {
    return Intl.message('向左移动元素', name: 'libMoveElemLeft', desc: '', args: []);
  }

  /// `向右移动元素`
  String get libMoveElemRight {
    return Intl.message('向右移动元素', name: 'libMoveElemRight', desc: '', args: []);
  }

  /// `向上快速移动元素`
  String get libMoveFastElemUp {
    return Intl.message(
      '向上快速移动元素',
      name: 'libMoveFastElemUp',
      desc: '',
      args: [],
    );
  }

  /// `向下快速移动元素`
  String get libMoveFastElemDown {
    return Intl.message(
      '向下快速移动元素',
      name: 'libMoveFastElemDown',
      desc: '',
      args: [],
    );
  }

  /// `向左快速移动元素`
  String get libMoveFastElemLeft {
    return Intl.message(
      '向左快速移动元素',
      name: 'libMoveFastElemLeft',
      desc: '',
      args: [],
    );
  }

  /// `向右快速移动元素`
  String get libMoveFastElemRight {
    return Intl.message(
      '向右快速移动元素',
      name: 'libMoveFastElemRight',
      desc: '',
      args: [],
    );
  }

  /// `撤销`
  String get libUndo {
    return Intl.message('撤销', name: 'libUndo', desc: '', args: []);
  }

  /// `重做`
  String get libRedo {
    return Intl.message('重做', name: 'libRedo', desc: '', args: []);
  }

  /// `复制选中元素`
  String get libCopySelectedElem {
    return Intl.message(
      '复制选中元素',
      name: 'libCopySelectedElem',
      desc: '',
      args: [],
    );
  }

  /// `粘贴选中元素`
  String get libPasteSelectedElem {
    return Intl.message(
      '粘贴选中元素',
      name: 'libPasteSelectedElem',
      desc: '',
      args: [],
    );
  }

  /// `放大画布`
  String get libZoomInCanvas {
    return Intl.message('放大画布', name: 'libZoomInCanvas', desc: '', args: []);
  }

  /// `缩小画布`
  String get libZoomOutCanvas {
    return Intl.message('缩小画布', name: 'libZoomOutCanvas', desc: '', args: []);
  }

  /// `组合元素`
  String get libGroupElements {
    return Intl.message('组合元素', name: 'libGroupElements', desc: '', args: []);
  }

  /// `解组元素`
  String get libUngroupElements {
    return Intl.message('解组元素', name: 'libUngroupElements', desc: '', args: []);
  }

  /// `快捷键`
  String get libHotkeySettings {
    return Intl.message('快捷键', name: 'libHotkeySettings', desc: '', args: []);
  }

  /// `快捷键列表`
  String get libHotkeyList {
    return Intl.message('快捷键列表', name: 'libHotkeyList', desc: '', args: []);
  }

  /// `发送`
  String get libAiSend {
    return Intl.message('发送', name: 'libAiSend', desc: '', args: []);
  }

  /// `提供商`
  String get libAiProvider {
    return Intl.message('提供商', name: 'libAiProvider', desc: '', args: []);
  }

  /// `模型`
  String get libAiModel {
    return Intl.message('模型', name: 'libAiModel', desc: '', args: []);
  }

  /// `提示词`
  String get libAiPrompt {
    return Intl.message('提示词', name: 'libAiPrompt', desc: '', args: []);
  }

  /// `请输入AI接口地址`
  String get libAiBaseUrlHint {
    return Intl.message(
      '请输入AI接口地址',
      name: 'libAiBaseUrlHint',
      desc: '',
      args: [],
    );
  }

  /// `请输入提示词`
  String get libAiPromptHint {
    return Intl.message('请输入提示词', name: 'libAiPromptHint', desc: '', args: []);
  }

  /// `请输入API Key`
  String get libAiApiKeyHint {
    return Intl.message(
      '请输入API Key',
      name: 'libAiApiKeyHint',
      desc: '',
      args: [],
    );
  }

  /// `当前操作需要模型具有「多模态」的能力`
  String get libAiGeneralTip {
    return Intl.message(
      '当前操作需要模型具有「多模态」的能力',
      name: 'libAiGeneralTip',
      desc: '',
      args: [],
    );
  }

  /// `当前操作需要模型具有「图片编辑」的能力`
  String get libAiImageEditTip {
    return Intl.message(
      '当前操作需要模型具有「图片编辑」的能力',
      name: 'libAiImageEditTip',
      desc: '',
      args: [],
    );
  }

  /// `当前操作需要模型具有「图片生成」的能力`
  String get libAiImageGenerateTip {
    return Intl.message(
      '当前操作需要模型具有「图片生成」的能力',
      name: 'libAiImageGenerateTip',
      desc: '',
      args: [],
    );
  }

  /// `返回顶部`
  String get libBackToTop {
    return Intl.message('返回顶部', name: 'libBackToTop', desc: '', args: []);
  }

  /// `首页`
  String get libFirstPage {
    return Intl.message('首页', name: 'libFirstPage', desc: '', args: []);
  }

  /// `末页`
  String get libLastPage {
    return Intl.message('末页', name: 'libLastPage', desc: '', args: []);
  }

  /// `上一页`
  String get libPrevPage {
    return Intl.message('上一页', name: 'libPrevPage', desc: '', args: []);
  }

  /// `下一页`
  String get libNextPage {
    return Intl.message('下一页', name: 'libNextPage', desc: '', args: []);
  }

  /// `忽略此版本`
  String get libIgnoreVersion {
    return Intl.message('忽略此版本', name: 'libIgnoreVersion', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<LibRes> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'zh'),
      Locale.fromSubtags(languageCode: 'en'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<LibRes> load(Locale locale) => LibRes.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
