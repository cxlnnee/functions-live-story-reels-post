import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/story_model.dart';
import '../services/story_service.dart';
import '../providers/user_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class StoryViewerScreen extends StatefulWidget {
  final List<String> userIds;
  final String initialUserId;

  StoryViewerScreen({required this.userIds, required this.initialUserId});

  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen> {
  final StoryService _storyService = StoryService();
  final PageController _pageController = PageController();
  Timer? _timer;
  double _progress = 0;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final startIndex = widget.userIds.indexOf(widget.initialUserId);
    _currentIndex = startIndex >= 0 ? startIndex : 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pageController.jumpToPage(_currentIndex);
      _startTimer();
    });
  }

  void _startTimer() {
    _timer?.cancel();
    _progress = 0;
    _timer = Timer.periodic(Duration(milliseconds: 50), (t) {
      if (!mounted) return;
      setState(() {
        _progress += 0.02; // ~2.5s to auto-advance
        if (_progress >= 1) {
          _progress = 1;
          _goNext();
        }
      });
    });
  }

  void _goNext() {
    if (_currentIndex < widget.userIds.length - 1) {
      _currentIndex += 1;
      _pageController.animateToPage(
        _currentIndex,
        duration: Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
      _startTimer();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _goPrev() {
    if (_currentIndex > 0) {
      _currentIndex -= 1;
      _pageController.animateToPage(
        _currentIndex,
        duration: Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
      _startTimer();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = Provider.of<UserProvider>(context).user;
    final ids = List<String>.from(widget.userIds);
    if (currentUser != null && !ids.contains(currentUser.id)) {
      ids.insert(0, currentUser.id);
    }
    return Scaffold(
      backgroundColor: Colors.black,
      body: StreamBuilder<List<StoryModel>>(
        stream: _storyService.fetchStories(ids),
        builder: (context, snapshot) {
          final storiesByUser = <String, StoryModel>{};
          if (snapshot.hasData) {
            for (final s in snapshot.data!) {
              if (DateTime.now().difference(s.timestamp).inHours < 24) {
                storiesByUser[s.userId] = s;
              }
            }
          }
          final ordered = ids
              .where((id) => storiesByUser.containsKey(id))
              .toList();
          if (ordered.isEmpty) {
            return Center(
              child: Text(
                'No stories',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }
          return Stack(
            children: [
              PageView.builder(
                controller: _pageController,
                onPageChanged: (i) {
                  _currentIndex = i;
                  _startTimer();
                },
                itemCount: ordered.length,
                itemBuilder: (context, index) {
                  final story = storiesByUser[ordered[index]]!;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) {
                      final w = MediaQuery.of(context).size.width;
                      if (d.localPosition.dx < w * 0.4) {
                        _goPrev();
                      } else {
                        _goNext();
                      }
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: story.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (c, u) => Container(color: Colors.black),
                          errorWidget: (c, u, e) => Center(
                            child: Icon(
                              Icons.broken_image,
                              color: Colors.white54,
                              size: 64,
                            ),
                          ),
                        ),
                        SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: _progress,
                                    backgroundColor: Colors.white24,
                                    color: Colors.white,
                                    minHeight: 3,
                                  ),
                                ),
                                SizedBox(height: 12),
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Colors.white24,
                                      child: Text(
                                        story.username.isNotEmpty
                                            ? story.username[0].toUpperCase()
                                            : '?',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      story.username,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Spacer(),
                                    IconButton(
                                      icon: Icon(
                                        Icons.close,
                                        color: Colors.white,
                                      ),
                                      onPressed: () =>
                                          Navigator.of(context).maybePop(),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
