part of flutter3_mcp;

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/08
///
/// 提示词混合
///
/// 模型上下文协议（MCP）为服务器向客户端提供提示模板提供了一种标准化方式。
/// 提示允许服务器提供用于与语言模型交互的结构化消息和指令。
/// 客户端可以发现可用的提示、获取其内容，并提供参数以自定义它们。
///
/// https://modelcontextprotocol.io/specification/2026-07-28/server/prompts
mixin McpPromptMixin {
  /// - 创建一个助手文本消息
  static PromptMessage roleTextMessage(
    String text, {
    PromptMessageRole? role,
    Annotations? annotations,
    Map<String, dynamic>? meta,
  }) {
    return PromptMessage(
      role: role ?? .assistant,
      content: TextContent(text: text, annotations: annotations, meta: meta),
    );
  }

  //MARK: register

  /// 提示词名称, 唯一
  String get promptName;

  /// 提示词标题, 易于理解的标题
  String? get promptTitle => null;

  /// 提示词描述, 详细描述
  String? get promptDescription => null;

  /// 提示词参数定义, 提示符可接受的参数
  Map<String, PromptArgumentDefinition>? get promptArgsSchema => null;

  /// 提示词回调, 提示符的逻辑实现
  FutureOr<GetPromptResult> promptCallback(
    Map<String, dynamic>? args,
    RequestHandlerExtra? extra,
  ) async {
    final messages = promptMessages;
    return GetPromptResult(
      description: promptDescription,
      messages:
          messages ??
          [
            PromptMessage(
              role: .assistant,
              content: TextContent(
                text: promptDescription ?? promptTitle ?? promptName,
              ),
            ),
          ],
    );
  }

  //--

  /// [promptCallback]返回的提示词消息
  /// - [Content]
  ///   - [TextContent]
  ///   - [ImageContent]
  ///   - [AudioContent]
  List<PromptMessage>? get promptMessages => null;

  //MARK: attach

  @output
  String? lastPromptSessionIdMixin;

  @output
  McpServer? lastPromptMcpServer;

  @output
  RegisteredPrompt? lastPromptRegisteredPrompt;

  /// 当前提示词被附加到 MCP 服务器时调用
  void onPromptAttachMcpServer(
    String sessionId,
    McpServer mcpServer,
    RegisteredPrompt registeredPrompt,
  ) {
    lastPromptSessionIdMixin = sessionId;
    lastPromptMcpServer = mcpServer;
    lastPromptRegisteredPrompt = registeredPrompt;
  }
}
