class VideosModel {
  final String title;
  final List<VideoItem> videos;

  VideosModel({
    required this.title,
    required this.videos,
  });

  factory VideosModel.fromJson(Map<String, dynamic> json) {
    return VideosModel(
      title: json['title'] ?? '',
      videos: List<VideoItem>.from(
        (json['videos'] ?? []).map((x) => VideoItem.fromJson(x)),
      ),
    );
  }
}



class VideoItem {
  final int id;
  final String title;
  final String description;
  final String status;
  final String videoUrl;
  final bool hasPlayButton;

  final int totalDuration;     
  final int watchedDuration;   
  final double progressPercentage;

  VideoItem({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.videoUrl,
    required this.hasPlayButton,
    required this.totalDuration,
    required this.watchedDuration,
    required this.progressPercentage,
  });

  // Convenience getters
  bool get isCompleted => status == "completed";
  bool get isLocked => status == "locked";

  factory VideoItem.fromJson(Map<String, dynamic> json) {
    return VideoItem(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      status: json['status'],
      videoUrl: json['video_url'],
      hasPlayButton: json['has_play_button'] ?? false,
      totalDuration: json['total_duration'] ?? 0,
      watchedDuration: json['watched_duration'] ?? 0,
      progressPercentage: (json['progress_percentage'] != null)
          ? (json['progress_percentage'] is int
              ? (json['progress_percentage'] as int).toDouble()
              : json['progress_percentage'] as double)
          : 0.0,
    );
  }

  // Optional: convert back to JSON
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'status': status,
        'video_url': videoUrl,
        'has_play_button': hasPlayButton,
        'total_duration': totalDuration,
        'watched_duration': watchedDuration,
        'progress_percentage': progressPercentage,
      };
}
