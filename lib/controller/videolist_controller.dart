
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:trogontask/model/video_item.dart';
import 'package:trogontask/services/api_services.dart';

class VideolistController extends GetxController {
  final ApiService apiService = ApiService();

  var isLoading = true.obs;
  var errorMessage = ''.obs;
  var subjectData = Rxn<VideosModel>();

  VideoPlayerController? videoController;

  var isVideoInitializing = false.obs;
  var isPlaying = false.obs;
  var currentVideoIndex = (-1).obs;
  var videoDuration = Duration.zero.obs;
  var videoPosition = Duration.zero.obs;

  int _lastCalledSecond = 0;
  final Map<int, Duration> resumePositions = {};

  RxDouble totalProgression = 0.0.obs;

  @override
  void onInit() {
    fetchVideos();
    super.onInit();
  }

  @override
  void onClose() {
    videoController?.dispose();
    super.onClose();
  }

  void fetchVideos() async {
    try {
      isLoading(true);
      errorMessage('');

      final data = await apiService.fetchVideoDetails();

      final videos = data.videos.map((video) {
        if (video.watchedDuration > 0) {
          resumePositions[video.id] = Duration(seconds: video.watchedDuration);
        }
        return video;
      }).toList();

      subjectData.value = VideosModel(title: data.title, videos: videos);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading(false);
    }
  }

  void retry() => fetchVideos();

  Future<void> playVideo(int index) async {
    final data = subjectData.value;
    if (data == null || index >= data.videos.length) return;

    final video = data.videos[index];
    if (video.isLocked || video.videoUrl.isEmpty) return;

    isVideoInitializing.value = true;
    currentVideoIndex.value = index;

    await videoController?.dispose();

    videoController = VideoPlayerController.networkUrl(
      Uri.parse(video.videoUrl),
    );
    await videoController!.initialize();

    final totalDurationSec = videoController!.value.duration.inSeconds;

    if (video.totalDuration == 0) {
      final updatedVideos = List<VideoItem>.from(data.videos);
      updatedVideos[index] = VideoItem(
        id: video.id,
        title: video.title,
        description: video.description,
        status: video.status,
        videoUrl: video.videoUrl,
        hasPlayButton: video.hasPlayButton,
        totalDuration: totalDurationSec,
        watchedDuration: 0,
        progressPercentage: 0,
      );
      subjectData.value = VideosModel(title: data.title, videos: updatedVideos);
    }

    videoDuration.value = videoController!.value.duration;

    if (resumePositions.containsKey(video.id)) {
      await videoController!.seekTo(resumePositions[video.id]!);
    }

    videoController!.play();
    isPlaying.value = true;
    isVideoInitializing.value = false;

    _lastCalledSecond = videoController!.value.position.inSeconds;

    videoController!.addListener(() {
      final value = videoController!.value;

      isPlaying.value = value.isPlaying;
      videoPosition.value = value.position;
      resumePositions[video.id] = value.position;

      final currentSecond = value.position.inSeconds;
      double progress = 0;

      if (value.duration.inSeconds > 0) {
        progress = (currentSecond / value.duration.inSeconds) * 100;
      }

      if (value.isPlaying && currentSecond >= _lastCalledSecond + 5) {
        _lastCalledSecond = currentSecond;

        apiService.saveVideoProgress(
          userId: 9,
          videoId: video.id,
          totalDuration: totalDurationSec,
          userProgress: currentSecond,
        );

        final updatedVideos = List<VideoItem>.from(data.videos);
        updatedVideos[index] = VideoItem(
          id: video.id,
          title: video.title,
          description: video.description,
          status: video.status,
          videoUrl: video.videoUrl,
          hasPlayButton: video.hasPlayButton,
          totalDuration: totalDurationSec,
          watchedDuration: currentSecond,
          progressPercentage: progress,
        );

        double totalProgress = 0;
        for (var v in updatedVideos) {
          if (v.totalDuration > 0) {
            totalProgress +=
                (v.watchedDuration / v.totalDuration).clamp(0, 1) * 100;
          }
        }
        totalProgression.value = totalProgress / updatedVideos.length;

        subjectData.value = VideosModel(
          title: data.title,
          videos: updatedVideos,
        );
      }

      // Unlock next video if 70% completed
      if (progress >= 70 && index + 1 < data.videos.length) {
        final nextVideo = data.videos[index + 1];
        if (nextVideo.isLocked) {
          final updatedVideos = List<VideoItem>.from(subjectData.value!.videos);
          updatedVideos[index + 1] = VideoItem(
            id: nextVideo.id,
            title: nextVideo.title,
            description: nextVideo.description,
            status: "unlocked",
            videoUrl: nextVideo.videoUrl,
            hasPlayButton: nextVideo.hasPlayButton,
            totalDuration: nextVideo.totalDuration,
            watchedDuration: nextVideo.watchedDuration,
            progressPercentage: nextVideo.progressPercentage,
          );
          subjectData.value = VideosModel(
            title: subjectData.value!.title,
            videos: updatedVideos,
          );
        }
      }

      if (value.position >= value.duration &&
          !value.isPlaying &&
          value.duration != Duration.zero) {
        final updatedVideos = List<VideoItem>.from(subjectData.value!.videos);
        updatedVideos[index] = VideoItem(
          id: video.id,
          title: video.title,
          description: video.description,
          status: "completed",
          videoUrl: video.videoUrl,
          hasPlayButton: video.hasPlayButton,
          totalDuration: totalDurationSec,
          watchedDuration: totalDurationSec,
          progressPercentage: 100,
        );

        if (index + 1 < data.videos.length) {
          final nextVideo = updatedVideos[index + 1];
          if (nextVideo.isLocked) {
            updatedVideos[index + 1] = VideoItem(
              id: nextVideo.id,
              title: nextVideo.title,
              description: nextVideo.description,
              status: "unlocked",
              videoUrl: nextVideo.videoUrl,
              hasPlayButton: nextVideo.hasPlayButton,
              totalDuration: nextVideo.totalDuration,
              watchedDuration: nextVideo.watchedDuration,
              progressPercentage: nextVideo.progressPercentage,
            );
          }
        }

        double totalProgress = 0;
        for (var v in updatedVideos) {
          if (v.totalDuration > 0) {
            totalProgress +=
                (v.watchedDuration / v.totalDuration).clamp(0, 1) * 100;
          }
        }
        totalProgression.value = totalProgress / updatedVideos.length;

        subjectData.value = VideosModel(
          title: subjectData.value!.title,
          videos: updatedVideos,
        );
      }
    });
  }

  void togglePlayPause() {
    if (videoController == null) return;

    if (videoController!.value.isPlaying) {
      videoController!.pause();
    } else {
      videoController!.play();
    }
  }

  void markVideoCompleted(int index) {
    final data = subjectData.value;
    if (data == null) return;

    final updatedVideos = data.videos.asMap().entries.map((entry) {
      final i = entry.key;
      final video = entry.value;

      if (i == index && !video.isCompleted) {
        return VideoItem(
          id: video.id,
          title: video.title,
          description: video.description,
          status: "completed",
          videoUrl: video.videoUrl,
          hasPlayButton: video.hasPlayButton,
          totalDuration: video.totalDuration,
          watchedDuration: video.totalDuration,
          progressPercentage: 100,
        );
      } else if (i == index + 1 && video.isLocked) {
        return VideoItem(
          id: video.id,
          title: video.title,
          description: video.description,
          status: "unlocked",
          videoUrl: video.videoUrl,
          hasPlayButton: video.hasPlayButton,
          totalDuration: video.totalDuration,
          watchedDuration: 0,
          progressPercentage: 0,
        );
      }
      return video;
    }).toList();

    subjectData.value = VideosModel(title: data.title, videos: updatedVideos);
  }
}
