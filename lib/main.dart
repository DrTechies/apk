import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';

const signalUrl = String.fromEnvironment(
  'SIGNALING_URL',
  defaultValue: 'ws://localhost:8080/ws',
);
const bg = Color(0xFF0D0E11);
const surface = Color(0xFF181A20);
const purple = Color(0xFF9B8CFF);

void main() => runApp(const DialApp());

class DialApp extends StatelessWidget {
  const DialApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Dial',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(primary: purple, surface: surface),
      useMaterial3: true,
    ),
    home: const DialHome(),
  );
}

class DialHome extends StatefulWidget {
  const DialHome({super.key});
  @override
  State<DialHome> createState() => _DialHomeState();
}

class _DialHomeState extends State<DialHome> {
  final codeController = TextEditingController();
  final introController = TextEditingController();
  bool automaticMode = false;
  int titleTaps = 0;
  String status = 'Ready when you are';
  String? error;
  VoiceCall? call;
  bool inCall = false;

  @override
  void dispose() {
    codeController.dispose();
    introController.dispose();
    call?.close();
    super.dispose();
  }

  void tapTitle() {
    titleTaps++;
    if (titleTaps >= 7) {
      titleTaps = 0;
      setState(() => automaticMode = !automaticMode);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(automaticMode ? 'Automatic speech mode enabled' : 'Automatic speech mode disabled'),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<void> dial() async {
    final room = codeController.text.trim().toUpperCase();
    if (room.length < 4) {
      setState(() => error = 'Enter the private call code shared by your friend.');
      return;
    }
    setState(() { error = null; status = 'Connecting…'; });
    try {
      final mic = await Permission.microphone.request();
      if (!mic.isGranted) throw Exception('Microphone permission is required to call.');
      final next = VoiceCall(
        room: room,
        onStatus: (s) { if (mounted) setState(() => status = s); },
        onConnected: () { if (mounted) setState(() => inCall = true); },
        onEnded: () { if (mounted) setState(() { inCall = false; call = null; }); },
      );
      call = next;
      await next.connect();
      if (mounted) setState(() => inCall = true);
    } catch (e) {
      await call?.close();
      call = null;
      if (mounted) setState(() { status = 'Could not connect'; error = e.toString().replaceFirst('Exception: ', ''); });
    }
  }

  Future<void> endCall() async {
    await call?.close();
    if (mounted) setState(() { call = null; inCall = false; status = 'Call ended'; });
  }

  @override
  Widget build(BuildContext context) {
    if (inCall) {
      return CallScreen(
        status: status,
        automaticMode: automaticMode,
        onHangUp: endCall,
        onBackground: () => SystemNavigator.pop(),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(26, 24, 26, 28),
              children: [
                GestureDetector(
                  onTap: tapTitle,
                  child: const Text('DIAL', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, letterSpacing: 8, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 70),
                Container(
                  width: 92, height: 92,
                  decoration: BoxDecoration(color: purple.withValues(alpha: .12), shape: BoxShape.circle),
                  child: const Icon(Icons.call_rounded, size: 38, color: purple),
                ),
                const SizedBox(height: 28),
                const Text('A call without
phone numbers.', textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 34, height: 1.13, fontWeight: FontWeight.w700, letterSpacing: -.8)),
                const SizedBox(height: 12),
                const Text('You and your friend enter the same private code, then tap Dial to connect.',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, height: 1.5)),
                const SizedBox(height: 36),
                TextField(
                  controller: codeController,
                  textCapitalization: TextCapitalization.characters,
                  textAlign: TextAlign.center,
                  maxLength: 12,
                  style: const TextStyle(fontSize: 22, letterSpacing: 5, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'CALL CODE',
                    filled: true, fillColor: surface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
                  ),
                ),
                if (automaticMode) ...[
                  const SizedBox(height: 16),
                  TextField(
                    controller: introController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Automatic opening message',
                      hintText: 'This message will be spoken after the call connects.',
                      filled: true, fillColor: surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                ],
                if (error != null) Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)),
                ),
                const SizedBox(height: 22),
                SizedBox(height: 58, child: FilledButton.icon(
                  onPressed: dial,
                  icon: const Icon(Icons.call),
                  label: const Text('Dial', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  style: FilledButton.styleFrom(backgroundColor: purple, foregroundColor: const Color(0xFF101014),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                )),
                const SizedBox(height: 14),
                Text(status, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white38, fontSize: 12)),
                const SizedBox(height: 34),
                const Text('Share your call code privately. Only people with the same code can join that call room.',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white30, fontSize: 11, height: 1.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CallScreen extends StatefulWidget {
  final String status;
  final bool automaticMode;
  final VoidCallback onHangUp;
  final VoidCallback onBackground;
  const CallScreen({super.key, required this.status, required this.automaticMode,
    required this.onHangUp, required this.onBackground});
  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final speechController = TextEditingController();
  bool keypad = false;
  bool muted = false;

  @override
  void dispose() { speechController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Padding(
      padding: const EdgeInsets.all(26),
      child: Column(children: [
        const Spacer(),
        const CircleAvatar(radius: 54, backgroundColor: surface,
          child: Icon(Icons.person_rounded, size: 56, color: purple)),
        const SizedBox(height: 24),
        const Text('Connected call', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(widget.status, style: const TextStyle(color: Colors.white54)),
        const Spacer(),
        if (widget.automaticMode && !keypad) ...[
          TextField(controller: speechController,
            decoration: InputDecoration(hintText: 'Type to speak to the other person',
              filled: true, fillColor: surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
            onSubmitted: (value) {
              // TTS transport is intentionally not sent until the peer is informed and speech is enabled.
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Speech messaging will be enabled with the call service.')));
              speechController.clear();
            }),
          const SizedBox(height: 12),
        ],
        if (keypad) _Keypad(onDigit: (digit) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Key $digit')));
        }),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _CallAction(icon: muted ? Icons.mic_off : Icons.mic, label: muted ? 'Unmute' : 'Mute',
            onTap: () => setState(() => muted = !muted)),
          _CallAction(icon: Icons.dialpad, label: 'Number pad',
            onTap: () => setState(() => keypad = !keypad)),
          _CallAction(icon: Icons.call_end, label: 'Close call', color: Colors.redAccent,
            onTap: widget.onHangUp),
        ]),
        const SizedBox(height: 18),
        TextButton.icon(onPressed: widget.onBackground,
          icon: const Icon(Icons.keyboard_arrow_down), label: const Text('Leave call screen')),
        const SizedBox(height: 10),
      ]),
    )),
  );
}

class _CallAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;
  const _CallAction({required this.icon, required this.label, required this.onTap, this.color});
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18),
    child: SizedBox(width: 92, child: Column(children: [
      Container(width: 58, height: 58, decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(20)),
        child: Icon(icon, color: color ?? Colors.white)),
      const SizedBox(height: 8),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
    ])));
}

class _Keypad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  const _Keypad({required this.onDigit});
  @override
  Widget build(BuildContext context) {
    const digits = ['1','2','3','4','5','6','7','8','9','*','0','#'];
    return Padding(padding: const EdgeInsets.only(bottom: 18),
      child: Wrap(alignment: WrapAlignment.center, children: digits.map((d) =>
        SizedBox(width: 76, height: 54, child: TextButton(
          onPressed: () => onDigit(d), child: Text(d, style: const TextStyle(fontSize: 20)),
        ))).toList()));
  }
}

class VoiceCall {
  final String room;
  final ValueChanged<String> onStatus;
  final VoidCallback onConnected;
  final VoidCallback onEnded;
  WebSocket? socket;
  RTCPeerConnection? peer;
  MediaStream? localStream;
  final List<RTCIceCandidate> pendingCandidates = [];
  bool closed = false;

  VoiceCall({required this.room, required this.onStatus, required this.onConnected, required this.onEnded});

  Future<void> connect() async {
    onStatus('Finding your friend…');
    socket = await WebSocket.connect(signalUrl).timeout(const Duration(seconds: 12));
    socket!.listen(_onMessage, onDone: _socketEnded, onError: (_) => _socketEnded());
    socket!.add(jsonEncode({'type':'join','room':room}));
    localStream = await navigator.mediaDevices.getUserMedia({'audio':true,'video':false});
    peer = await createPeerConnection({
      'iceServers': [
        {'urls':'stun:stun.l.google.com:19302'},
      ],
    });
    for (final track in localStream!.getAudioTracks()) {
      await peer!.addTrack(track, localStream!);
    }
    peer!.onIceCandidate = (candidate) {
      if (candidate.candidate != null) _send({'type':'signal','data':{
        'kind':'candidate','candidate':candidate.toMap(),
      }});
    };
    peer!.onConnectionState = (state) {
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
        onStatus('Connected'); onConnected();
      } else if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
        onStatus('Connection failed');
      }
    };
  }

  void _onMessage(dynamic raw) async {
    final message = jsonDecode(raw as String) as Map<String,dynamic>;
    switch (message['type']) {
      case 'waiting': onStatus('Waiting for your friend to dial…'); break;
      case 'paired':
        onStatus('Friend found. Starting call…');
        if (message['initiator'] == true) {
          final offer = await peer!.createOffer();
          await peer!.setLocalDescription(offer);
          _send({'type':'signal','data':{'kind':'offer','sdp':offer.sdp}});
        }
        break;
      case 'signal':
        final data = message['data'] as Map<String,dynamic>;
        if (data['kind'] == 'offer') {
          await peer!.setRemoteDescription(RTCSessionDescription(data['sdp'] as String,'offer'));
          final answer = await peer!.createAnswer();
          await peer!.setLocalDescription(answer);
          _send({'type':'signal','data':{'kind':'answer','sdp':answer.sdp}});
          for (final c in pendingCandidates) { await peer!.addCandidate(c); }
          pendingCandidates.clear();
        } else if (data['kind'] == 'answer') {
          await peer!.setRemoteDescription(RTCSessionDescription(data['sdp'] as String,'answer'));
          for (final c in pendingCandidates) { await peer!.addCandidate(c); }
          pendingCandidates.clear();
        } else if (data['kind'] == 'candidate') {
          final c = RTCIceCandidate.fromMap(Map<String,dynamic>.from(data['candidate']));
          final description = await peer!.getRemoteDescription();
          if (description == null) { pendingCandidates.add(c); } else { await peer!.addCandidate(c); }
        }
        break;
      case 'room_full': onStatus('That call room already has two people.'); await close(); break;
      case 'peer_left': onStatus('The other person left the call.'); await close(); break;
      case 'error': onStatus('Call service error: ${message['message']}'); await close(); break;
    }
  }

  void _send(Map<String,dynamic> data) {
    if (socket?.readyState == WebSocket.open) socket!.add(jsonEncode(data));
  }

  void _socketEnded() {
    if (!closed) { onStatus('Call connection ended'); onEnded(); }
  }

  Future<void> close() async {
    if (closed) return;
    closed = true;
    try { _send({'type':'leave'}); } catch (_) {}
    await peer?.close();
    await localStream?.dispose();
    await socket?.close();
    onEnded();
  }
}
