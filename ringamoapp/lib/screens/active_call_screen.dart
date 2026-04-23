import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:twilio_voice/twilio_voice.dart';
import '../services/twilio_service.dart';
import '../theme/app_theme.dart';

class ActiveCallScreen extends StatefulWidget {
  final String phoneNumber;
  final bool isIncoming;

  const ActiveCallScreen({
    super.key, 
    required this.phoneNumber,
    this.isIncoming = false,
  });

  @override
  State<ActiveCallScreen> createState() => _ActiveCallScreenState();
}

class _ActiveCallScreenState extends State<ActiveCallScreen> {
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  String _callState = 'Calling...';
  
  Timer? _timer;
  int _secondsElapsed = 0;
  StreamSubscription<CallEvent>? _callEventSubscription;

  @override
  void initState() {
    super.initState();
    _setupCallListener();
    if (widget.isIncoming) {
      _callState = 'Incoming Call';
    }
  }

  void _setupCallListener() {
    _callEventSubscription = TwilioVoice.instance.callEventsListener.listen((event) {
      if (!mounted) return;
      
      switch (event) {
        case CallEvent.connected:
          setState(() {
            _callState = '00:00';
          });
          _startTimer();
          break;
        case CallEvent.callEnded:
        case CallEvent.missedCall:
        case CallEvent.declined:
          _endCallAndPop();
          break;
        case CallEvent.ringing:
          setState(() {
            _callState = 'Ringing...';
          });
          break;
        default:
          break;
      }
    });

    // Handle case where call might already be connected
    // TwilioVoice plugin state checks...
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _secondsElapsed++;
        _callState = _formatDuration(Duration(seconds: _secondsElapsed));
      });
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    if (duration.inHours > 0) {
      return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
    }
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  void _toggleMute() async {
    final newState = !_isMuted;
    await TwilioService.toggleMute(newState);
    setState(() {
      _isMuted = newState;
    });
  }

  void _toggleSpeaker() async {
    // Requires speaker plugin or TwilioVoice support. twilio_voice has toggleSpeaker
    // Note: older versions might handle this differently, we use our TwilioService method.
    final newState = !_isSpeakerOn;
    await TwilioService.toggleSpeaker(newState);
    setState(() {
      _isSpeakerOn = newState;
    });
  }

  void _hangUp() async {
    // Critical: Hang up immediately to prevent extra billing
    await TwilioService.hangUp();
    _endCallAndPop();
  }

  void _endCallAndPop() {
    _timer?.cancel();
    if (mounted && context.canPop()) {
      context.pop();
    } else if (mounted) {
      context.go('/dialer');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _callEventSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1110), // Pitch dark background
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.keyboard_arrow_down, color: Colors.white54, size: 28),
                  Row(
                    children: [
                      Icon(Icons.shield, color: AppTheme.primary, size: 14),
                      const SizedBox(width: 6),
                      const Text(
                        'SECURE LINE',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 28), // Balance spacing for center alignment
                ],
              ),
            ),
            
            const Spacer(),
            
            // Profile Icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: const Icon(Icons.person, size: 50, color: Colors.white54),
            ),
            
            const SizedBox(height: 32),
            
            // Phone Number Details
            Text(
              widget.phoneNumber,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            // Assume South Africa for now based on UI design
            const Text(
              'Call in progress',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            
            // Timer or State
            Text(
              _callState,
              style: TextStyle(
                color: AppTheme.primary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
              ),
            ),
            
            const Spacer(),
            
            // Call Controls Action Row
            Padding(
              padding: const EdgeInsets.only(bottom: 48.0, left: 40, right: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Mute
                  _buildControlButton(
                    icon: _isMuted ? Icons.mic_off : Icons.mic_none,
                    isActive: _isMuted,
                    onTap: _toggleMute,
                  ),
                  
                  // Hang Up Button (Prominent)
                  GestureDetector(
                    onTap: _hangUp,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.redAccent,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.redAccent.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: const Icon(
                        Icons.call_end,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                  ),
                  
                  // Speaker
                  _buildControlButton(
                    icon: _isSpeakerOn ? Icons.volume_up : Icons.volume_down,
                    isActive: _isSpeakerOn,
                    onTap: _toggleSpeaker,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({required IconData icon, required bool isActive, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? Colors.white : Colors.white.withOpacity(0.1),
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.black : Colors.white,
          size: 28,
        ),
      ),
    );
  }
}
