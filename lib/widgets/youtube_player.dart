import 'package:flutter/material.dart';
// import 'package:webview_flutter_platform_interface/src/webview_platform.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart' as yt;
// import 'package:youtube_player_iframe_web/src/web_youtube_player_iframe_platform.dart';

class YoutubePlayer extends StatelessWidget {
  const YoutubePlayer({super.key});

  @override
  Widget build(BuildContext context) {
    // WebViewPlatform.instance = WebYoutubePlayerIframePlatform();
    final controller = yt.YoutubePlayerController.fromVideoId(
      videoId: 'dJ0Xcu0vJNU',
      params: const yt.YoutubePlayerParams(
        mute: false,
        showControls: true,
        showFullscreenButton: true,
        showVideoAnnotations: false,
      ),
    );

    return Padding(
      padding: const EdgeInsets.all(64),
      child: yt.YoutubePlayer(
        aspectRatio: MediaQuery.of(context).size.aspectRatio,
        controller: controller,
      ),
    );
  }
}
