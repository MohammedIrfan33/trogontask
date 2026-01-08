import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trogontask/controller/videolist_controller.dart';
import 'package:trogontask/model/video_item.dart';
import 'package:video_player/video_player.dart';

class VideosListScreen extends StatelessWidget {
  VideosListScreen({super.key});

  final VideolistController controller = Get.put(VideolistController());

  String formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Videos"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(controller.errorMessage.value),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.retry,
                  child: const Text("Retry"),
                ),
              ],
            ),
          );
        }

        final data = controller.subjectData.value;
        if (data == null || data.videos.isEmpty) {
          return const Center(child: Text("No videos available"));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- VIDEO PLAYER ---
            Container(
              height: 220,
              width: double.infinity,
              color: Colors.black,
              child: Obx(() {
                if (controller.isVideoInitializing.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                if (controller.videoController == null ||
                    !controller.videoController!.value.isInitialized) {
                  return const Center(
                    child: Icon(
                      Icons.play_circle_outline,
                      color: Colors.white,
                      size: 48,
                    ),
                  );
                }

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    AspectRatio(
                      aspectRatio:
                          controller.videoController!.value.aspectRatio,
                      child: VideoPlayer(controller.videoController!),
                    ),
                    GestureDetector(
                      onTap: controller.togglePlayPause,
                      child: Icon(
                        controller.isPlaying.value ? null : Icons.play_arrow,
                        size: 50,
                        color: Colors.white70,
                      ),
                    ),

                    // TOTAL DURATION
                    Positioned(
                      bottom: 30,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          formatDuration(controller.videoDuration.value),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),

                    // VIDEO PROGRESS
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: VideoProgressIndicator(
                        controller.videoController!,
                        allowScrubbing: true,
                        colors: const VideoProgressColors(
                          playedColor: Colors.red,
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),

            // PLAY / PAUSE BUTTON
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: controller.togglePlayPause,
                    icon: Icon(
                      controller.isPlaying.value
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_fill,
                      size: 24,
                    ),
                    label: Text(controller.isPlaying.value ? "Pause" : "Play"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // VIDEO LIST TITLE
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                data.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // VIDEO LIST
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: data.videos.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final video = data.videos[index];
                  return _videoTile(video, index);
                },
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _videoTile(VideoItem video, int index) {
    final bool isLocked = video.isLocked;

    return InkWell(
      onTap: isLocked ? null : () => controller.playVideo(index),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: isLocked
                      ? Colors.grey[200]
                      : Colors.blue[50],
                  child: Icon(
                    isLocked ? Icons.lock : Icons.play_arrow,
                    color: isLocked ? Colors.grey : Colors.blue,
                  ),
                ),
                if (video.isCompleted)
                  const Positioned(
                    right: 0,
                    bottom: 0,
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 16,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    video.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isLocked ? Colors.grey : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    video.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),

            // Progress percentage
            Text(
              "${video.progressPercentage.toStringAsFixed(0)}%",
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
