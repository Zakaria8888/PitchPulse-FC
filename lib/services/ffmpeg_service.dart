import 'dart:io';

class FfmpegService {
  Future<bool> isAvailable() async {
    try {
      final res = await Process.run('ffmpeg', ['-version']);
      return res.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  Future<String> mergeClipsWithAudio({
    required List<String> clipPaths,
    required String audioPath,
    required String outputPath,
    bool verticalShorts = true,
  }) async {
    if (clipPaths.isEmpty) {
      throw ArgumentError('clipPaths cannot be empty');
    }

    final width = verticalShorts ? 1080 : 1920;
    final height = verticalShorts ? 1920 : 1080;

    final args = <String>['-y'];
    for (final path in clipPaths) {
      args.addAll(['-i', path]);
    }
    final audioIndex = clipPaths.length;
    args.addAll(['-i', audioPath]);

    final filterParts = <String>[];
    final concatInputs = StringBuffer();

    for (var i = 0; i < clipPaths.length; i++) {
      filterParts.add(
        '[$i:v]scale=$width:$height:force_original_aspect_ratio=decrease,'
        'pad=$width:$height:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=30[v$i]',
      );
      concatInputs.write('[v$i]');
    }

    filterParts.add('${concatInputs}concat=n=${clipPaths.length}:v=1:a=0[vout]');
    filterParts.add('[$audioIndex:a]volume=1.0[aout]');

    args.addAll([
      '-filter_complex',
      filterParts.join(';'),
      '-map',
      '[vout]',
      '-map',
      '[aout]',
      '-c:v',
      'libx264',
      '-preset',
      'veryfast',
      '-crf',
      '23',
      '-c:a',
      'aac',
      '-b:a',
      '128k',
      outputPath,
    ]);

    final result = await Process.run('ffmpeg', args);
    if (result.exitCode != 0) {
      throw ProcessException(
        'ffmpeg',
        args,
        result.stderr.toString(),
        result.exitCode,
      );
    }

    final outFile = File(outputPath);
    if (!await outFile.exists()) {
      throw StateError('FFmpeg finished without creating output file');
    }
    return outFile.path;
  }
}
