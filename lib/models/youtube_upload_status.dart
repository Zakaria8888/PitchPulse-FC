enum PublishStage { idle, preparing, uploading, processing, published, failed }

class YouTubeUploadStatus {
  final PublishStage stage;
  final double progress;
  final String? videoId;
  final String? processingStatus;
  final String? errorMessage;

  const YouTubeUploadStatus({
    required this.stage,
    this.progress = 0,
    this.videoId,
    this.processingStatus,
    this.errorMessage,
  });

  YouTubeUploadStatus copyWith({
    PublishStage? stage,
    double? progress,
    String? videoId,
    String? processingStatus,
    String? errorMessage,
  }) {
    return YouTubeUploadStatus(
      stage: stage ?? this.stage,
      progress: progress ?? this.progress,
      videoId: videoId ?? this.videoId,
      processingStatus: processingStatus ?? this.processingStatus,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
