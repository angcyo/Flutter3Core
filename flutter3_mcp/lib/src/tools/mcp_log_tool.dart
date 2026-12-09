part of flutter3_mcp;

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/08
///
/// 日志相关工具
class McpLogTool with McpToolMixin {
  @override
  String get toolName => "mcp.tool.lib.log";

  @override
  String? get toolTitle => "日志工具";

  @override
  String? get toolDescription => """
  # 软件日志相关工具, 获取到路径之后, 可以调用本地软件打开
  - 可以获取指定日志的文件路径
  - 可以获取缓存所在的文件夹路径
  - 可以获取文件所在的文件夹路径
  """;

  @override
  ToolInputSchema? get toolInputSchema => JsonSchema.object(
    properties: {
      "folder": JsonSchema.string(
        description:
            """
    # 需要获取文件夹路径的名称
    - cache : 缓存所在的文件夹
    - file : 文件所在的文件夹
    - $kLogPathName : 日志所在的文件夹
    - $kConfigPathName : 配置文件所在的文件夹
    - $kExportPathName : 导出数据所在文件夹
    - $kPrintPathName : 打印数据所在的文件夹
    - $kPluginsPathName : 插件所在的文件夹
    - $kDownloadsPathName : 下载文件所在的文件夹
    """,
      ),
      "name": JsonSchema.string(
        description:
            """
        # 需要获取文件路径的的名称
        - $kLFileName : 常规操作日志的路径
        - $kOperateFileName : 操作日志的路径
        - $kLogFileName : 日志文件的路径
        - $kBleFileName : 蓝牙日志文件的路径
        - $kChannelFileName : 通道日志文件的路径
        - $kWebSocketFileName : WebSocket日志文件的路径
        - $kErrorFileName : 错误日志文件的路径
        - $kHttpFileName : HTTP日志文件的路径
        - $kPerfFileName : 性能日志文件的路径
        - $kMcpFileName : MCP日志文件的路径
        """,
      ),
    },
  );

  @override
  FutureOr<CallToolResult> toolCallback(
    Map<String, dynamic> args,
    RequestHandlerExtra extra,
  ) async {
    final folder = args['folder']?.toString();
    final name = args['name']?.toString();

    final contents = <Content>[];

    if (folder == "cache") {
      contents.add(TextContent(text: (await cacheFolder()).path));
    } else if (folder == "file") {
      contents.add(TextContent(text: (await fileFolder()).path));
    } else if (folder == kLogPathName) {
      contents.add(TextContent(text: (await fileFolder(folder)).path));
    } else if (folder != null &&
        [kLogPathName, kConfigPathName].contains(folder)) {
      contents.add(TextContent(text: (await fileFolder(folder)).path));
    } else if (folder != null &&
        [
          kExportPathName,
          kPrintPathName,
          kPluginsPathName,
          kDownloadsPathName,
        ].contains(folder)) {
      contents.add(TextContent(text: (await cacheFolder(folder)).path));
    }

    if (name != null &&
        [
          kLFileName,
          kOperateFileName,
          kLogFileName,
          kBleFileName,
          kChannelFileName,
          kWebSocketFileName,
          kErrorFileName,
          kHttpFileName,
          kPerfFileName,
          kMcpFileName,
        ].contains(name)) {
      contents.add(TextContent(text: await filePath(name, kLogPathName)));
    }

    if (isNil(folder) && isNil(name)) {
      return CallToolResult(
        isError: true,
        content: [
          TextContent(
            text: "未指定[folder]或[name]参数, 请检查参数, 如需打开文件, 请使用本地软件打开工具返回的路径即可.",
          ),
        ],
      );
    }

    return CallToolResult.fromContent(contents);
  }
}

/// 日志分析工具
class McpLogAnalysisTool with McpToolMixin {
  @override
  String get toolName => "mcp.tool.lib.log.analysis";

  @override
  String? get toolTitle => "日志分析查询工具";

  @override
  String? get toolDescription =>
      """
  # 日志分析查询工具
  - 工具只返回核心日志文件路径, 内容包含时间戳, 都是UTF8格式.
  - 具体分析逻辑请自行实现
  - 日志内容是按照时间戳顺序写入的, 方便对齐时间线
  # 日志文件说明
  - $kLFileName : 常规操作日志
  - $kLogFileName : 常规操作日志2
  - $kChannelFileName : 和设备数据通信底层的日志
  - $kBleFileName : 和设备交互相关的日志
  - $kOperateFileName : 所有和设备操作相关的日志
  - $kErrorFileName : 错误日志
  - $kHttpFileName : 网路请求的日志
  - $kPerfFileName : 一些性能耗时相关的日志
  """;

  @override
  FutureOr<CallToolResult> toolCallback(
    Map<String, dynamic> args,
    RequestHandlerExtra extra,
  ) async {
    final contents = <Content>[];
    for (final name in [
      kLFileName,
      kLogFileName,
      kChannelFileName,
      kBleFileName,
      kOperateFileName,
      kErrorFileName,
      kHttpFileName,
      kPerfFileName,
    ]) {
      contents.add(TextContent(text: await filePath(name, kLogPathName)));
    }
    return CallToolResult.fromContent(contents);
  }
}
