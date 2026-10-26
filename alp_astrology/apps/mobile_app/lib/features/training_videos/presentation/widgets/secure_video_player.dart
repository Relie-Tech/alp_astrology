import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class SecureVideoPlayer extends StatefulWidget {
  const SecureVideoPlayer({
    super.key,
    required this.videoId,
    required this.lessonTitle,
  });

  final String videoId;
  final String lessonTitle;

  @override
  State<SecureVideoPlayer> createState() => _SecureVideoPlayerState();
}

class _SecureVideoPlayerState extends State<SecureVideoPlayer> {
  late YoutubePlayerController _controller;
  StreamSubscription<YoutubePlayerValue>? _sub;

  bool _isPlaying = true;
  bool _isMuted = false;
  double _playbackSpeed = 1.0;
  double _totalDurationSeconds = 0.0;
  bool _isDraggingSlider = false;
  double _dragValue = 0.0;

  bool _showFeedbackIcon = false;
  double _feedbackOpacity = 0.0;
  Timer? _feedbackTimer;

  @override
  void initState() {
    super.initState();
    _initController(widget.videoId);
  }

  void _initController(String videoId) {
    _controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: false, // Physically disable YouTube's built-in controls & links
        showFullscreenButton: false,
        strictRelatedVideos: true,
        showVideoAnnotations: false,
        enableCaption: false,
      ),
    );

    _sub = _controller.listen((value) {
      if (!mounted) return;
      final isPlayingNow = value.playerState == PlayerState.playing;
      final dur = value.metaData.duration.inSeconds.toDouble();

      setState(() {
        _isPlaying = isPlayingNow;
        if (dur > 0) {
          _totalDurationSeconds = dur;
        }
      });
    });

    _controller.duration.then((d) {
      if (mounted && d > 0) {
        setState(() => _totalDurationSeconds = d);
      }
    });
  }

  @override
  void didUpdateWidget(covariant SecureVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId) {
      _controller.loadVideoById(videoId: widget.videoId);
      _controller.duration.then((d) {
        if (mounted && d > 0) {
          setState(() => _totalDurationSeconds = d);
        }
      });
    }
  }

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    _sub?.cancel();
    _controller.close();
    super.dispose();
  }

  void _triggerFeedback() {
    _feedbackTimer?.cancel();
    setState(() {
      _showFeedbackIcon = true;
      _feedbackOpacity = 1.0;
    });
    _feedbackTimer = Timer(const Duration(milliseconds: 650), () {
      if (mounted) {
        setState(() {
          _feedbackOpacity = 0.0;
        });
        Timer(const Duration(milliseconds: 300), () {
          if (mounted && _feedbackOpacity == 0.0) {
            setState(() => _showFeedbackIcon = false);
          }
        });
      }
    });
  }

  void _togglePlayPause() {
    if (_isPlaying) {
      _controller.pauseVideo();
    } else {
      _controller.playVideo();
    }
    _triggerFeedback();
  }

  Future<void> _seekRelative(double deltaSeconds) async {
    final current = await _controller.currentTime;
    final maxSec = _totalDurationSeconds > 0 ? _totalDurationSeconds : double.infinity;
    final target = (current + deltaSeconds).clamp(0.0, maxSec);
    _controller.seekTo(seconds: target, allowSeekAhead: true);
  }

  void _toggleMute() {
    setState(() => _isMuted = !_isMuted);
    if (_isMuted) {
      _controller.mute();
    } else {
      _controller.unMute();
    }
  }

  void _changeSpeed(double speed) {
    setState(() => _playbackSpeed = speed);
    _controller.setPlaybackRate(speed);
  }

  String _formatDuration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF64748B).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. TOP VIDEO PLAYER WITH 100% TRANSPARENT SHIELD OVERLAY
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                children: [
                  // Underlying YouTube Video Frame
                  Positioned.fill(
                    child: YoutubePlayer(
                      controller: _controller,
                      aspectRatio: 16 / 9,
                    ),
                  ),

                  // 100% COMPLETE TRANSPARENT INTERCEPTOR SHIELD
                  // Completely blankets the entire YouTube player so no clicks or right-clicks
                  // can ever touch YouTube or display YouTube's context menu.
                  Positioned.fill(
                    child: PointerInterceptor(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _togglePlayPause,
                        onSecondaryTap: () {}, // Swallows right-clicks/secondary clicks
                        onLongPress: () {}, // Swallows touch long presses
                        child: Container(
                          color: const Color(0x01000000), // Invisible hit blocker
                          child: Stack(
                            children: [
                              // Center Play/Pause feedback animation
                              if (_showFeedbackIcon)
                                Center(
                                  child: AnimatedOpacity(
                                    opacity: _feedbackOpacity,
                                    duration: const Duration(milliseconds: 300),
                                    child: Container(
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.65),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        _isPlaying ? Icons.play_arrow_rounded : Icons.pause_rounded,
                                        color: Colors.white,
                                        size: 46,
                                      ),
                                    ),
                                  ),
                                ),

                              // Pinned ALP LIVE verified watermark at bottom-right
                              Positioned(
                                bottom: 10,
                                right: 10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0F172A).withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFF7C3AED), width: 1.2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.6),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF7C3AED).withValues(alpha: 0.4),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'ALP LIVE',
                                          style: TextStyle(
                                            color: Color(0xFFDDD6FE),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(Icons.verified_rounded, color: Color(0xFFFDC64F), size: 16),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. CUSTOM FLUTTER VIDEO CONTROLS BAR (Half-White / Light Luxury Theme)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            decoration: const BoxDecoration(
              color: Color(0xFFFAFAFC), // Half-white / premium pearl surface
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
              border: Border(
                top: BorderSide(color: Color(0xFFE2E8F0), width: 1),
              ),
            ),
            child: StreamBuilder<YoutubeVideoState>(
              stream: _controller.videoStateStream,
              initialData: const YoutubeVideoState(),
              builder: (context, snapshot) {
                final pos = snapshot.data?.position ?? Duration.zero;
                final totalSec = _totalDurationSeconds > 0
                    ? _totalDurationSeconds
                    : (_controller.metadata.duration.inSeconds > 0
                        ? _controller.metadata.duration.inSeconds.toDouble()
                        : 1.0);
                final currentSec = pos.inSeconds.toDouble().clamp(0.0, totalSec);
                final progress = totalSec > 0 ? (currentSec / totalSec).clamp(0.0, 1.0) : 0.0;

                final displayCurrentSec = (_isDraggingSlider ? _dragValue * totalSec : currentSec).toInt();

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // A. Timeline Seeker & Timestamps
                    Row(
                      children: [
                        Text(
                          _formatDuration(Duration(seconds: displayCurrentSec)),
                          style: const TextStyle(
                            color: Color(0xFF334155),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Expanded(
                          child: SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              trackHeight: 4,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                              activeTrackColor: const Color(0xFF7C3AED),
                              inactiveTrackColor: const Color(0xFFE2E8F0),
                              thumbColor: const Color(0xFF7C3AED),
                              overlayColor: const Color(0x227C3AED),
                            ),
                            child: Slider(
                              value: _isDraggingSlider ? _dragValue : progress,
                              onChanged: (val) {
                                setState(() {
                                  _isDraggingSlider = true;
                                  _dragValue = val;
                                });
                              },
                              onChangeEnd: (val) {
                                setState(() {
                                  _isDraggingSlider = false;
                                });
                                _controller.seekTo(
                                  seconds: val * totalSec,
                                  allowSeekAhead: true,
                                );
                              },
                            ),
                          ),
                        ),
                        Text(
                          _formatDuration(Duration(seconds: totalSec.toInt())),
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 2),

                    // B. Buttons Row: Rewind, Play/Pause, Forward, Speed, Mute
                    Row(
                      children: [
                        // Rewind 10s
                        IconButton(
                          icon: const Icon(Icons.replay_10_rounded, color: Color(0xFF334155), size: 24),
                          tooltip: '10s Rewind',
                          hoverColor: const Color(0xFFE2E8F0),
                          splashRadius: 20,
                          onPressed: () => _seekRelative(-10),
                        ),

                        const SizedBox(width: 4),

                        // Play / Pause Button
                        Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF7C3AED), Color(0xFF9333EA)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF7C3AED).withValues(alpha: 0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: Icon(
                              _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                            tooltip: _isPlaying ? 'Pause' : 'Play',
                            onPressed: _togglePlayPause,
                          ),
                        ),

                        const SizedBox(width: 4),

                        // Forward 10s
                        IconButton(
                          icon: const Icon(Icons.forward_10_rounded, color: Color(0xFF334155), size: 24),
                          tooltip: '10s Forward',
                          hoverColor: const Color(0xFFE2E8F0),
                          splashRadius: 20,
                          onPressed: () => _seekRelative(10),
                        ),

                        const Spacer(),

                        // Playback Speed Selector
                        PopupMenuButton<double>(
                          tooltip: 'Speed',
                          initialValue: _playbackSpeed,
                          onSelected: _changeSpeed,
                          color: Colors.white,
                          elevation: 6,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          itemBuilder: (context) => [
                            0.75, 1.0, 1.25, 1.5, 2.0,
                          ].map((s) => PopupMenuItem<double>(
                            value: s,
                            child: Text(
                              s == 1.0 ? '1.0x (Normal)' : '${s}x',
                              style: TextStyle(
                                color: s == _playbackSpeed ? const Color(0xFF7C3AED) : const Color(0xFF1E293B),
                                fontWeight: s == _playbackSpeed ? FontWeight.bold : FontWeight.normal,
                                fontSize: 13,
                              ),
                            ),
                          )).toList(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${_playbackSpeed}x',
                                  style: const TextStyle(
                                    color: Color(0xFF1E293B),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(Icons.arrow_drop_down, color: Color(0xFF64748B), size: 16),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Mute / Unmute Button
                        IconButton(
                          icon: Icon(
                            _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                            color: _isMuted ? const Color(0xFFEF4444) : const Color(0xFF334155),
                            size: 22,
                          ),
                          tooltip: _isMuted ? 'Unmute' : 'Mute',
                          hoverColor: const Color(0xFFE2E8F0),
                          splashRadius: 20,
                          onPressed: _toggleMute,
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
