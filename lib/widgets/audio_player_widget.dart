import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioPlayerWidget extends StatefulWidget {
  final String? audioPath; // relative to assets/ e.g. "part 1/file.mp3"
  final String title;
  final String subtitle;
  final Color accentColor;
  final Color iconColor;
  final bool showRepeatControl; // only for Quran recitation

  const AudioPlayerWidget({
    super.key,
    required this.audioPath,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.iconColor,
    this.showRepeatControl = false,
  });

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget>
    with SingleTickerProviderStateMixin {
  final AudioPlayer _player = AudioPlayer();
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  bool _isLoading = false;
  bool _hasError = false;
  int _repeatCount = 1;
  int _currentRepeat = 1;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  static const List<int> _repeatOptions = [1, 2, 3, 5, 7, 10];

  bool get _isPlaying => _playerState == PlayerState.playing;
  bool get _isPaused => _playerState == PlayerState.paused;
  bool get _isStopped =>
      _playerState == PlayerState.stopped ||
      _playerState == PlayerState.completed;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _player.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _playerState = state);
    });

    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });

    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });

    _player.onPlayerComplete.listen((_) async {
      if (_currentRepeat < _repeatCount) {
        // Play again
        setState(() => _currentRepeat++);
        await Future.delayed(const Duration(milliseconds: 300));
        _playAudio();
      } else {
        setState(() {
          _currentRepeat = 1;
          _position = Duration.zero;
        });
      }
    });
  }

  Future<void> _playAudio() async {
    if (widget.audioPath == null) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      await _player.play(AssetSource(widget.audioPath!));
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  Future<void> _pauseAudio() async {
    await _player.pause();
  }

  Future<void> _resumeAudio() async {
    await _player.resume();
  }

  Future<void> _stopAudio() async {
    await _player.stop();
    setState(() {
      _position = Duration.zero;
      _currentRepeat = 1;
    });
  }

  Future<void> _seekTo(double value) async {
    final newPos = Duration(seconds: value.toInt());
    await _player.seek(newPos);
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (h > 0) return '$h:$m:$s';
    return '$m:$s';
  }

  @override
  void dispose() {
    _player.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.audioPath == null) {
      return _buildNotAvailable();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            widget.accentColor.withOpacity(0.15),
            const Color(0xFF0D1F3C),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.accentColor.withOpacity(0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.accentColor.withOpacity(0.1),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Title section
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.accentColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.showRepeatControl
                      ? Icons.menu_book_rounded
                      : Icons.headphones_rounded,
                  color: widget.accentColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: GoogleFonts.cairo(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      widget.subtitle,
                      style: GoogleFonts.cairo(
                        color: widget.accentColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Error indicator
              if (_hasError)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'الملف غير موجود',
                    style: GoogleFonts.cairo(
                      color: Colors.red,
                      fontSize: 11,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 20),

          // Big play button  
          _buildPlayButton(),

          const SizedBox(height: 16),

          // Progress bar
          _buildProgressBar(),

          const SizedBox(height: 12),

          // Bottom controls row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Stop button
              IconButton(
                onPressed:
                    (_isPlaying || _isPaused) ? _stopAudio : null,
                icon: Icon(
                  Icons.stop_rounded,
                  color: (_isPlaying || _isPaused)
                      ? Colors.white54
                      : Colors.white12,
                ),
                iconSize: 22,
                padding: EdgeInsets.zero,
                constraints:
                    const BoxConstraints(minWidth: 36, minHeight: 36),
              ),

              // Repeat counter (only for Quran)
              if (widget.showRepeatControl)
                _buildRepeatSelector()
              else
                const SizedBox(width: 80),

              // Current repeat indicator (if > 1)
              if (widget.showRepeatControl && _repeatCount > 1 && _isPlaying)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: widget.accentColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$_currentRepeat / $_repeatCount',
                    style: GoogleFonts.cairo(
                      color: widget.accentColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              else
                const SizedBox(width: 60),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayButton() {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (context, child) {
        return Transform.scale(
          scale: _isPlaying ? _pulseAnim.value : 1.0,
          child: child,
        );
      },
      child: GestureDetector(
        onTap: () {
          if (_isLoading) return;
          if (_isPlaying) {
            _pauseAudio();
          } else if (_isPaused) {
            _resumeAudio();
          } else {
            _currentRepeat = 1;
            _playAudio();
          }
        },
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                widget.accentColor,
                widget.accentColor.withOpacity(0.7),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.accentColor.withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: _isLoading
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                )
              : Icon(
                  _isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 44,
                ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    final double maxVal =
        _duration.inSeconds > 0 ? _duration.inSeconds.toDouble() : 1.0;
    final double curVal =
        _position.inSeconds.toDouble().clamp(0.0, maxVal);

    return Column(
      children: [
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: widget.accentColor,
            inactiveTrackColor: widget.accentColor.withOpacity(0.2),
            thumbColor: widget.accentColor,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: SliderComponentShape.noOverlay,
            trackHeight: 4,
          ),
          child: Slider(
            value: curVal,
            min: 0,
            max: maxVal,
            onChanged: _duration.inSeconds > 0
                ? (val) => _seekTo(val)
                : null,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(_position),
                style: GoogleFonts.cairo(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
              Text(
                _formatDuration(_duration),
                style: GoogleFonts.cairo(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRepeatSelector() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.repeat_rounded,
          color: _repeatCount > 1
              ? widget.accentColor
              : Colors.white38,
          size: 18,
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF0A1628),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: widget.accentColor.withOpacity(0.4),
            ),
          ),
          child: DropdownButton<int>(
            value: _repeatCount,
            dropdownColor: const Color(0xFF1E3A5F),
            underline: const SizedBox(),
            isDense: true,
            style: GoogleFonts.cairo(
              color: widget.accentColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: widget.accentColor,
              size: 18,
            ),
            items: _repeatOptions.map((count) {
              return DropdownMenuItem<int>(
                value: count,
                child: Text(
                  count == 1 ? 'مرة واحدة' : '$count مرات',
                  style: GoogleFonts.cairo(
                    color: _repeatCount == count
                        ? widget.accentColor
                        : Colors.white70,
                    fontSize: 13,
                  ),
                ),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  _repeatCount = val;
                  _currentRepeat = 1;
                });
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNotAvailable() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A5F).withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white12,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.hourglass_empty_rounded,
            color: Colors.white30,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: GoogleFonts.cairo(
                    color: Colors.white38,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'قريباً...',
                  style: GoogleFonts.cairo(
                    color: Colors.white24,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
