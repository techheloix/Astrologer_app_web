import 'dart:async';
import 'package:flutter/material.dart';

/// Reveals [text] one word at a time, matching the website's AI-chat typing
/// effect (website types word-by-word, not the character-by-character
/// `TyperAnimatedText` used elsewhere in this app).
class WordByWordText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Duration wordDelay;

  const WordByWordText({
    super.key,
    required this.text,
    this.style,
    this.wordDelay = const Duration(milliseconds: 80),
  });

  @override
  State<WordByWordText> createState() => _WordByWordTextState();
}

class _WordByWordTextState extends State<WordByWordText> {
  Timer? _timer;
  int _visibleWords = 0;
  late List<String> _words;

  @override
  void initState() {
    super.initState();
    _words = widget.text.split(RegExp(r'\s+'));
    _timer = Timer.periodic(widget.wordDelay, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _visibleWords++;
        if (_visibleWords >= _words.length) {
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleText = _words.take(_visibleWords).join(' ');
    return Text(visibleText, style: widget.style);
  }
}
