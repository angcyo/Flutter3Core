library flutter3_mcp;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter3_core/flutter3_core.dart';
import 'package:mcp_dart/mcp_dart.dart';

export 'package:mcp_dart/mcp_dart.dart';

part 'src/core/protocol_log_sink.dart';

//@formatter:off
part 'src/prompt_mix.dart';
part 'src/resource_mix.dart';
part 'src/server/debug_mcp_server.dart';
part 'src/server/http_streamable_mcp_server.dart';
part 'src/tool_mix.dart';
part 'src/tools/mcp_log_tool.dart';
//@formatter:on

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2025/12/27
///
/// MCP 服务
/// https://modelcontextprotocol.io/specification/2026-07-28/server
///
void _test() async {
  /*l.log;
  "".writeToLog()*/
  await kMcpFileName.logFilePath();
}

class Mcp {
  /// MCP 提示词列表
  @configProperty
  final List<McpPromptMixin> mcpPrompts = [];

  /// MCP 资源列表
  @configProperty
  final List<McpResourceMixin> mcpResources = [];

  /// MCP 工具列表
  @configProperty
  final List<McpToolMixin> mcpTools = [];

  //MARK: - output

  /// 获取 MCP 服务的 URL
  @output
  String? get url => _mcpServer == null
      ? null
      : 'http://${_mcpServer!.host}:${_mcpServer!.port}${_mcpServer!.path}';

  Mcp() {
    //MARK: prompt
    //mcpPrompts.add();
    //MARK: resource
    //mcpResources.add();
    //MARK: tool
    mcpTools.add(McpLogTool());
    mcpTools.add(McpLogAnalysisTool());
  }

  @tempFlag
  StreamableMcpServer? _mcpServer;

  /// 启动一个 MCP 服务
  ///
  /// - 请求头需要包含 `mcp-session-id`
  /// ```
  /// mcp-session-id: <session-id>
  /// ```
  ///
  /// - [StreamableMcpServer]
  ///   - [McpServer]
  ///     - [McpServerOptions]
  ///
  /// https://github.com/leehack/mcp_dart/blob/v2.4.5/doc/server-guide.md
  @api
  Future<StreamableMcpServer> startMcpServer({
    required String name,
    required String version,
    required int port,
    //--
    String? title,
    String? description,
    String? websiteUrl,
    String? iconBase64 /*base64协议图标*/,
    //--
    McpProtocol protocol = .stable,
  }) async {
    final mcpServer = StreamableMcpServer(
      protocol: protocol,
      serverFactory: (sessionId) {
        final server = McpServer(
          Implementation(
            name: name,
            version: version,
            title: title,
            websiteUrl: websiteUrl,
            description: description,
            icons: iconBase64 == null
                ? null
                : [
                    McpIcon(
                      src: iconBase64,
                      mimeType: "image/png",
                      theme: null,
                    ),
                  ],
          ),
          options: McpServerOptions(
            capabilities: ServerCapabilities(
              tools: ServerCapabilitiesTools(),
              resources: ServerCapabilitiesResources(),
              prompts: ServerCapabilitiesPrompts(),
            ),
          ),
        );
        //mcpServer.sendToolListChanged()
        //JsonSchema.object()
        "MCP 服务访问 sessionId -> $sessionId".writeToLog(
          fileName: kMcpFileName,
          level: L.info,
        );
        for (final mcpPrompt in mcpPrompts) {
          final registeredPrompt = server.registerPrompt(
            mcpPrompt.promptName,
            title: mcpPrompt.promptTitle,
            description: mcpPrompt.promptDescription,
            argsSchema: mcpPrompt.promptArgsSchema,
            callback: mcpPrompt.promptCallback,
          );
          mcpPrompt.onPromptAttachMcpServer(
            sessionId,
            server,
            registeredPrompt,
          );
        }
        for (final mcpResource in mcpResources) {
          final registeredResource = server.registerResource(
            mcpResource.resourceName,
            mcpResource.resourceUri,
            mcpResource.resourceMetadata,
            mcpResource.resourceCallback,
            title: mcpResource.resourceTitle,
            meta: mcpResource.resourceMeta,
          );
          mcpResource.onResourceAttachMcpServer(
            sessionId,
            server,
            registeredResource,
          );
        }
        for (final mcpTool in mcpTools) {
          final registeredTool = server.registerTool(
            mcpTool.toolName,
            title: mcpTool.toolTitle,
            description: mcpTool.toolDescription,
            inputSchema: mcpTool.toolInputSchema,
            outputSchema: mcpTool.toolOutputSchema,
            annotations: mcpTool.toolAnnotations,
            meta: mcpTool.toolMeta,
            callback: mcpTool.toolCallback,
          );
          mcpTool.onToolAttachMcpServer(sessionId, server, registeredTool);
        }
        return server;
      },
      port: port,
    );

    // Register capabilities (tools, resources, prompts)

    // Connect transport
    //final transport = StdioServerTransport();
    //await mcpServer.connect(transport);

    await mcpServer.start();
    _mcpServer = mcpServer;

    assert(() {
      l.i("MCP 服务已启动: $name($version) -> $url");
      return true;
    }());

    return mcpServer;
  }

  /// 停止 MCP 服务
  @api
  Future<void> stopMcpServer() async {
    _mcpServer?.stop();
    _mcpServer = null;
  }

  //--

  /// 移除一个 MCP 提示词
  @api
  void removeMcpPrompt({String? name, McpPromptMixin? prompt}) {
    mcpPrompts.removeWhere((p) => p.promptName == name || p == prompt);
  }

  /// 移除一个 MCP 资源
  @api
  void removeMcpResource({String? name, McpResourceMixin? resource}) {
    mcpResources.removeWhere((p) => p.resourceName == name || p == resource);
  }

  /// 移除一个 MCP 工具
  @api
  void removeMcpTool({String? name, McpToolMixin? tool}) {
    mcpTools.removeWhere((p) => p.toolName == name || p == tool);
  }
}

//MARK: method