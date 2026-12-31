import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/youtube_upload_status.dart';

class YouTubeUploadService {
  static const int _chunkSize = 256 * 1024 * 4; // 1MB chunks

  Stream<YouTubeUploadStatus> uploadVideo({
    required String accessToken,
    required File videoFile,
    required String title,
    required String description,
    List<String> tags = const [],
    String privacyStatus = 'private',
  }) async* {
    yield const YouTubeUploadStatus(
      stage: PublishStage.preparing,
      progress: 0,
    );

    final fileSize = await videoFile.length();
    final initUri = Uri.parse(
      'https://www.googleapis.com/upload/youtube/v3/videos'
      '?part=snippet,status&uploadType=resumable',
    );

    final metadata = jsonEncode({
      'snippet': {
        'title': title,
        'description': description,
        'tags': tags,
      },
      'status': {
        'privacyStatus': privacyStatus,
        'selfDeclaredMadeForKids': false,
      },
    });

    final initRes = await http.post(
      initUri,
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json; charset=UTF-8',
        'X-Upload-Content-Length': '$fileSize',
        'X-Upload-Content-Type': 'video/*',
      },
      body: metadata,
    );

    if (initRes.statusCode < 200 || initRes.statusCode >= 300) {
      yield YouTubeUploadStatus(
        stage: PublishStage.failed,
        errorMessage: 'Init failed (${initRes.statusCode}): ${initRes.body}',
      );
      return;
    }

    final uploadLocation = initRes.headers['location'];
    if (uploadLocation == null || uploadLocation.isEmpty) {
      yield const YouTubeUploadStatus(
        stage: PublishStage.failed,
        errorMessage: 'Missing resumable upload Location header',
      );
      return;
    }

    final raf = await videoFile.open(mode: FileMode.read);
    var offset = 0;
    String? videoId;

    try {
      while (offset < fileSize) {
        final end = (offset + _chunkSize < fileSize) ? offset + _chunkSize : fileSize;
        final chunk = await raf.read(end - offset);

        final putRes = await http.put(
          Uri.parse(uploadLocation),
          headers: {
            'Content-Length': '${chunk.length}',
            'Content-Range': 'bytes $offset-${end - 1}/$fileSize',
          },
          body: chunk,
        );

        if (putRes.statusCode == 308) {
          offset = end;
          yield YouTubeUploadStatus(
            stage: PublishStage.uploading,
            progress: offset / fileSize,
          );
        } else if (putRes.statusCode == 200 || putRes.statusCode == 201) {
          offset = fileSize;
          final body = jsonDecode(putRes.body) as Map<String, dynamic>;
          videoId = body['id'] as String?;
          yield YouTubeUploadStatus(
            stage: PublishStage.processing,
            progress: 1.0,
            videoId: videoId,
            processingStatus: 'processing',
          );
        } else {
          yield YouTubeUploadStatus(
            stage: PublishStage.failed,
            progress: offset / fileSize,
            errorMessage: 'Chunk failed (${putRes.statusCode}): ${putRes.body}',
          );
          return;
        }
      }
    } finally {
      await raf.close();
    }

    if (videoId == null) {
      yield const YouTubeUploadStatus(
        stage: PublishStage.failed,
        errorMessage: 'Upload completed without videoId',
      );
      return;
    }

    // Poll YouTube processing status
    for (var i = 0; i < 30; i++) {
      await Future<void>.delayed(const Duration(seconds: 6));
      final statusUri = Uri.parse(
        'https://www.googleapis.com/youtube/v3/videos'
        '?part=status,processingDetails&id=$videoId',
      );
      final res = await http.get(
        statusUri,
        headers: {'Authorization': 'Bearer $accessToken'},
      );
      if (res.statusCode != 200) continue;

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final items = (data['items'] as List?) ?? const [];
      if (items.isEmpty) continue;

      final item = items.first as Map<String, dynamic>;
      final status = (item['status'] as Map<String, dynamic>?) ?? const {};
      final uploadStatus = status['uploadStatus'] as String? ?? 'processing';

      if (uploadStatus == 'processed') {
        yield YouTubeUploadStatus(
          stage: PublishStage.published,
          progress: 1.0,
          videoId: videoId,
          processingStatus: uploadStatus,
        );
        return;
      }

      if (uploadStatus == 'failed' || uploadStatus == 'rejected') {
        yield YouTubeUploadStatus(
          stage: PublishStage.failed,
          progress: 1.0,
          videoId: videoId,
          processingStatus: uploadStatus,
          errorMessage: status['rejectionReason'] as String? ?? 'YouTube processing failed',
        );
        return;
      }

      yield YouTubeUploadStatus(
        stage: PublishStage.processing,
        progress: 1.0,
        videoId: videoId,
        processingStatus: uploadStatus,
      );
    }
  }
}
