import 'dart:async';
import 'package:flutter/material.dart';

class LiveScreen extends StatefulWidget {
  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  bool _live = false;
  int _seconds = 0;
  Timer? _timer;
  final List<String> _chat = [];
  final ScrollController _scroll = ScrollController();

  void _startLive() {
    setState(() {
      _live = true;
      _seconds = 0;
      _chat.clear();
    });
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _seconds++;
        if (_seconds % 5 == 0) {
          _chat.add('user${_seconds ~/ 5}: Nice stream!');
          _scrollToEnd();
        }
      });
    });
  }

  void _endLive() {
    _timer?.cancel();
    setState(() {
      _live = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Live ended')),
    );
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 48,
          duration: Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  String _formatDuration(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('Live', style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: _live
          ? Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black87, Colors.black54],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Center(
                      child: Icon(Icons.videocam, color: Colors.white24, size: 120),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                        SizedBox(width: 8),
                        Text(_formatDuration(_seconds), style: TextStyle(color: Colors.white)),
                        Spacer(),
                        Icon(Icons.remove_red_eye, color: Colors.white70, size: 18),
                        SizedBox(width: 4),
                        Text('24', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Colors.black54, Colors.transparent],
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 180,
                          child: ListView.builder(
                            controller: _scroll,
                            itemCount: _chat.length,
                            itemBuilder: (context, idx) => Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.white24,
                                    child: Icon(Icons.person, size: 14, color: Colors.white),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _chat[idx],
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white12,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Text('Say something...', style: TextStyle(color: Colors.white54)),
                              ),
                            ),
                            SizedBox(width: 12),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                shape: StadiumBorder(),
                              ),
                              onPressed: _endLive,
                              child: Text('End'),
                            ),
                            SizedBox(width: 12),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : Center(
              child: ElevatedButton.icon(
                onPressed: _startLive,
                icon: Icon(Icons.videocam),
                label: Text('Go Live'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF0095F6),
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),
    );
  }
}

