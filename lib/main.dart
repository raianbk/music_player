import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  runApp(const MusicPlayer());
}

class MusicPlayer extends StatelessWidget {
  const MusicPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioPlayer player = AudioPlayer();

  List<Song> songs = [
    Song(
      name: "Track 1",
      artist: "Artist A",
      url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3",
      duration: 0,
    ),
    Song(
      name: "Track 2",
      artist: "Artist B",
      url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3",
      duration: 0,
    ),
    Song(
      name: "Track 3",
      artist: "Artist C",
      url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3",
      duration: 0,
    ),
    Song(
      name: "Track 4",
      artist: "Artist D",
      url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3",
      duration: 0,
    ),
    Song(
      name: "Track 5",
      artist: "Artist E",
      url: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3",
      duration: 0,
    ),
  ];

  Song? currentSong;
  Duration currentPosition = Duration.zero;
  Duration totalDuration = Duration.zero;
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();

    player.onDurationChanged.listen((d) {
      setState(() => totalDuration = d);
    });

    player.onPositionChanged.listen((p) {
      setState(() => currentPosition = p);
    });

    player.onPlayerComplete.listen((event) {
      playNextSong(); // auto-next circular
    });
  }

  Future<void> playSong(Song song) async {
    await player.stop();
    await player.play(UrlSource(song.url));

    setState(() {
      currentSong = song;
      isPlaying = true;
    });
  }

  void togglePlayPause() {
    if (isPlaying) {
      player.pause();
    } else {
      player.resume();
    }

    setState(() => isPlaying = !isPlaying);
  }

  void playNextSong() {
    if (songs.isEmpty) return;

    int index = currentSong == null ? -1 : songs.indexOf(currentSong!);
    int nextIndex = (index + 1) % songs.length;

    playSong(songs[nextIndex]);
  }

  void playPreviousSong() {
    if (songs.isEmpty) return;

    int index = currentSong == null ? 0 : songs.indexOf(currentSong!);
    int prevIndex = (index - 1 + songs.length) % songs.length;

    playSong(songs[prevIndex]);
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Music Player')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // PLAYER PANEL
          Card(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                children: [
                  Text(
                    currentSong?.name ?? "No Song Playing",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(currentSong?.artist ?? ""),

                  Slider(
                    value: currentPosition.inSeconds.toDouble(),
                    min: 0,
                    max: totalDuration.inSeconds.toDouble() == 0
                        ? 1
                        : totalDuration.inSeconds.toDouble(),
                    onChanged: (value) {
                      player.seek(Duration(seconds: value.toInt()));
                    },
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(formatTime(currentPosition)),
                      Text(formatTime(totalDuration)),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.skip_previous, size: 35),
                        onPressed: playPreviousSong,
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: Icon(
                          isPlaying ? Icons.pause_circle : Icons.play_circle,
                          size: 50,
                        ),
                        onPressed: currentSong == null ? null : togglePlayPause,
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: const Icon(Icons.skip_next, size: 35),
                        onPressed: playNextSong,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 10),

          // SONG LIST
          Expanded(
            child: ListView.builder(
              itemCount: songs.length,
              itemBuilder: (context, index) {
                final song = songs[index];
                bool isCurrent = currentSong == song;

                return Container(
                  margin: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isCurrent ? Colors.blue.shade50 : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 4,
                        color: Colors.black.withOpacity(0.05),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    title: Text(
                      song.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(song.artist),

                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade100,
                      child: Icon(
                        isCurrent ? Icons.music_note : Icons.audiotrack,
                        color: Colors.blue.shade700,
                      ),
                    ),

                    trailing: IconButton(
                      icon: Icon(
                        isCurrent && isPlaying ? Icons.pause : Icons.play_arrow,
                        size: 30,
                      ),
                      onPressed: () {
                        if (isCurrent && isPlaying) {
                          togglePlayPause();
                        } else {
                          playSong(song);
                        }
                      },
                    ),

                    onTap: () => playSong(song),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String formatTime(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return "${two(d.inMinutes)}:${two(d.inSeconds % 60)}";
  }
}

class Song {
  final String name;
  final String artist;
  final String url;
  final double duration;

  Song({
    required this.name,
    required this.artist,
    required this.url,
    required this.duration,
  });
}
