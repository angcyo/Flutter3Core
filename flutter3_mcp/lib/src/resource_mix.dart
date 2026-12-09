part of flutter3_mcp;

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/08
///
/// 资源混合
///
/// 模型上下文协议（MCP）为服务器向客户端暴露资源提供了一种标准化方式。
/// 这些资源使服务器能够共享能够为语言模型提供上下文的数据，
/// 例如文件、数据库模式或特定于应用程序的信息。每个资源都通过 URI 进行唯一标识。
///
/// https://modelcontextprotocol.io/specification/2026-07-28/server/resources
mixin McpResourceMixin {
  //MARK: register

  /// 资源名称, 唯一
  String get resourceName;

  /// 资源 URI
  String get resourceUri;

  /// 资源标题, 易于理解的标题
  String? get resourceTitle => null;

  /// 资源元数据
  ResourceMetadata? get resourceMetadata => null;

  /// 资源元数据
  Map<String, dynamic>? get resourceMeta => null;

  /// 资源回调
  FutureOr<ReadResourceResult> resourceCallback(
    Uri uri,
    RequestHandlerExtra extra,
  ) async {
    final contents = resourceContents;
    return ReadResourceResult(
      contents:
          contents ??
          [UnknownResourceContents(uri: uri.toString(), extra: extra.meta)],
    );
  }

  //--

  /// [resourceCallback] 返回的资源内容
  /// - [ResourceContents]
  ///   - [TextResourceContents]
  ///   - [UnknownResourceContents]
  ///   - [BlobResourceContents]
  /// - [ResourceContents.fromJson]
  List<ResourceContents>? get resourceContents => null;

  //MARK: attach

  @output
  String? lastResourceSessionIdMixin;

  @output
  McpServer? lastResourceMcpServer;

  @output
  RegisteredResource? lastResourceRegisteredResource;

  /// 当前资源被附加到 MCP 服务器时调用
  void onResourceAttachMcpServer(
    String sessionId,
    McpServer mcpServer,
    RegisteredResource registeredResource,
  ) {
    lastResourceSessionIdMixin = sessionId;
    lastResourceMcpServer = mcpServer;
    lastResourceRegisteredResource = registeredResource;
  }
}
