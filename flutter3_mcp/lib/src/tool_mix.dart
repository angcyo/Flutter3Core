part of flutter3_mcp;

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/08
///
/// 工具混合
///
/// 模型上下文协议（MCP）允许服务器暴露可由语言模型调用的工具。
/// 这些工具使模型能够与外部系统交互，例如查询数据库、调用 API 或进行计算。
/// 每个工具都通过名称进行唯一标识，并包含描述其模式的元数据。
///
/// https://modelcontextprotocol.io/specification/2026-07-28/server/tools
mixin McpToolMixin {
  //MARK: register

  /// 工具名称, 唯一标识工具
  String get toolName;

  /// 工具标题
  String? get toolTitle => null;

  /// 工具描述
  String? get toolDescription => null;

  /// 工具输入参数 schema
  ToolInputSchema? get toolInputSchema => null;

  /// 工具输出结果 schema
  ToolOutputSchema? get toolOutputSchema => null;

  /// 工具注释
  ToolAnnotations? get toolAnnotations => null;

  /// 工具元数据
  Map<String, dynamic>? get toolMeta => null;

  /// 工具回调
  FutureOr<CallToolResult> toolCallback(
    Map<String, dynamic> args,
    RequestHandlerExtra extra,
  ) async {
    final contents = toolContents;
    return CallToolResult.fromContent(contents ?? []);
  }

  //--

  /// [toolCallback]返回的工具内容
  /// - [Content]
  ///   - [TextContent]
  ///   - [ImageContent]
  ///   - [AudioContent]
  List<Content>? get toolContents => null;

  //MARK: attach

  @output
  String? lastToolSessionIdMixin;

  @output
  McpServer? lastToolMcpServer;

  @output
  RegisteredTool? lastToolRegisteredTool;

  /// 当前工具被附加到 MCP 服务器时调用
  void onToolAttachMcpServer(
    String sessionId,
    McpServer mcpServer,
    RegisteredTool registeredTool,
  ) {
    lastToolSessionIdMixin = sessionId;
    lastToolMcpServer = mcpServer;
    lastToolRegisteredTool = registeredTool;
  }

  //MARK: method

  /// 创建一个 MCP 工具调用结果
  CallToolResult toolResult(
    String? text, {
    bool isError = false,
    List<Content>? beforeContents,
    List<Content>? contents,
    List<Content>? afterContents,
  }) {
    final result = CallToolResult(
      isError: isError,
      content: [
        ...?beforeContents,
        if (text != null) TextContent(text: text),
        ...?contents,
        ...?afterContents,
      ],
    );
    final log = result.toJsonString();
    "[$lastToolSessionIdMixin]调用工具[$toolName]返回↓\n$log".writeToLog(
      fileName: kMcpFileName,
      level: L.info,
    );
    return result;
  }

  /// 工具日志
  void toolLog(String message) {
    "[$lastToolSessionIdMixin]工具[$toolName]->$message".writeToLog(
      fileName: kMcpFileName,
      level: L.info,
    );
  }
}
