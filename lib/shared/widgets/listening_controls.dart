import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class ListeningControls extends StatelessWidget {
  const ListeningControls(
      {super.key,
      required this.player,
      required this.progress,
      required this.duration});
  final AudioPlayer player;
  final double progress;
  final Duration duration;

  @override
  Widget build(BuildContext context) => Row(children: [
        StreamBuilder<LoopMode>(
            stream: player.loopModeStream,
            initialData: player.loopMode,
            builder: (_, snapshot) {
              final repeat = snapshot.data == LoopMode.one;
              return IconButton(
                tooltip: repeat ? 'خاموش کردن تکرار' : 'تکرار از اول',
                onPressed: () =>
                    player.setLoopMode(repeat ? LoopMode.off : LoopMode.one),
                icon: Icon(
                    repeat
                        ? Icons.repeat_one_on_rounded
                        : Icons.repeat_one_rounded,
                    color: repeat ? Colors.amber : Colors.white),
              );
            }),
        Expanded(
            child: Slider(
          activeColor: Colors.white,
          inactiveColor: Colors.white30,
          value: progress,
          onChanged: duration > Duration.zero
              ? (v) => player.seek(duration * v)
              : null,
        )),
      ]);
}
