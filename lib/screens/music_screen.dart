import 'package:flutter/material.dart';
import '../data/sample_songs.dart';
import '../models/song_item.dart';
import '../widgets/song_card.dart';

class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});

  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<SongItem> songs;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    songs = List<SongItem>.from(sampleSongs);
  }

  void onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }

      final SongItem item = songs.removeAt(oldIndex);
      songs.insert(newIndex, item);
    });
  }

  void deleteSongById(String songId) {
    final int index = songs.indexWhere((song) => song.id == songId);
    if (index == -1) return;

    final SongItem removedSong = songs[index];

    setState(() {
      songs.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${removedSong.title} ถูกลบแล้ว'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              songs.insert(index, removedSong);
            });
          },
        ),
      ),
    );
  }

  void addSong() {
    setState(() {
      songs.add(
        SongItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: 'New Song ${songs.length + 1}',
          artist: 'Unknown Artist',
          imageUrl: 'https://via.placeholder.com/150',
          likes: 0,
          isFavorite: false,
        ),
      );
    });
  }

  Widget buildSongsTab() {
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(top: 12, bottom: 100),
      itemCount: songs.length,
      buildDefaultDragHandles: false,
      onReorder: onReorder,
      itemBuilder: (context, index) {
        final song = songs[index];

        return Dismissible(
          key: ValueKey(song.id),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.delete,
              color: Colors.white,
              size: 30,
            ),
          ),
          confirmDismiss: (direction) async {
            return await showDialog<bool>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text('ยืนยันการลบ'),
                      content: Text('ต้องการลบ "${song.title}" ใช่หรือไม่'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('ยกเลิก'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('ลบ'),
                        ),
                      ],
                    );
                  },
                ) ??
                false;
          },
          onDismissed: (direction) {
            deleteSongById(song.id);
          },
          child: Container(
            key: ValueKey('reorder_${song.id}'),
            child: SongCard(
              song: song,
              index: index,
              dragHandle: ReorderableDragStartListener(
                index: index,
                child: const Icon(
                  Icons.drag_handle,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildCenterText(String text) {
    return Center(
      child: Text(
        text,
        style: const TextStyle(fontSize: 18),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.blue),
          onPressed: () {},
        ),
        centerTitle: true,
        title: const Text(
          'Open Dancing Music',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.tune, color: Colors.blue),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blue,
          tabs: [
            Tab(text: 'Songs (${songs.length})'),
            const Tab(text: 'Questions (0%)'),
            const Tab(text: 'Notes'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          buildSongsTab(),
          buildCenterText('Questions Page'),
          buildCenterText('Notes Page'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addSong,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 34),
      ),
    );
  }
}