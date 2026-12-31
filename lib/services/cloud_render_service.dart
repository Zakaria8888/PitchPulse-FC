import 'dart:convert';
import 'package:http/http.dart' as http;

class CloudRenderService {
  final String owner;
  final String repo;
  final String workflowFile;

  const CloudRenderService({
    required this.owner,
    required this.repo,
    this.workflowFile = 'cloud_render_30s.yml',
  });

  Future<bool> triggerRender30s({
    required String githubToken,
    required String text,
    int durationSeconds = 30,
    String ref = 'main',
  }) async {
    final clampedDuration = durationSeconds.clamp(1, 30);
    final uri = Uri.parse(
      'https://api.github.com/repos/$owner/$repo/actions/workflows/$workflowFile/dispatches',
    );

    final res = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $githubToken',
        'Accept': 'application/vnd.github+json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'ref': ref,
        'inputs': {
          'text': text,
          'duration': '$clampedDuration',
        },
      }),
    );

    return res.statusCode == 204;
  }
}
