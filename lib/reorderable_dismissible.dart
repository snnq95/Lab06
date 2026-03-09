import 'package:flutter/material.dart';

class ReorderableDismissibleList extends StatefulWidget {
  const ReorderableDismissibleList({super.key});

  @override
  State<ReorderableDismissibleList> createState() => _ReorderableDismissibleListState();
}

class _ReorderableDismissibleListState extends State<ReorderableDismissibleList> {
  final List<Map<String, dynamic>> _items = [
    {
      'id': '1',
      'title': 'I Wanna Dance with Somebody',
      'artist': 'Whitney Houston',
      'image': 'https://picsum.photos/seed/1/200/200',
      'likes': 1,
    },
    {
      'id': '2',
      'title': 'Blurred Lines',
      'artist': 'Robin Thicke',
      'image': 'https://picsum.photos/seed/2/200/200',
      'likes': 1,
    },
    {
      'id': '3',
      'title': 'Lean On',
      'artist': 'Major Lazer',
      'image': 'https://picsum.photos/seed/3/200/200',
      'likes': 1,
    },
    {
      'id': '4',
      'title': 'Something Just Like This',
      'artist': 'The Chainsmokers & Coldplay',
      'image': 'https://picsum.photos/seed/4/200/200',
      'likes': 1,
    },
    {
      'id': '5',
      'title': 'Uptown Funk',
      'artist': 'Mark Ronson',
      'image': 'https://picsum.photos/seed/5/200/200',
      'likes': 1,
    },
  ];

  Map<String, dynamic>? _recentlyRemoved;
  int? _recentlyRemovedIndex;

  void _addItem() {
    final nextId = (_items.length + 1).toString();
    setState(() {
      _items.add({
        'id': nextId,
        'title': 'New Song $nextId',
        'artist': 'Unknown Artist',
        'image': 'https://picsum.photos/seed/$nextId/200/200',
        'likes': 0,
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Open Dancing Music')),
      body: ReorderableListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (newIndex > oldIndex) newIndex -= 1;
            final item = _items.removeAt(oldIndex);
            _items.insert(newIndex, item);
          });
        },
        children: _items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;

          return Dismissible(
            key: ValueKey(item['id']),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (direction) {
              setState(() {
                _recentlyRemoved = Map<String, dynamic>.from(item);
                _recentlyRemovedIndex = index;
                _items.removeWhere((e) => e['id'] == item['id']);
              });

              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Deleted "${item['title']}"'),
                  action: SnackBarAction(
                    label: 'Undo',
                    onPressed: () {
                      if (_recentlyRemoved != null && _recentlyRemovedIndex != null) {
                        setState(() {
                          _items.insert(_recentlyRemovedIndex!, _recentlyRemoved!);
                          _recentlyRemoved = null;
                          _recentlyRemovedIndex = null;
                        });
                      }
                    },
                  ),
                ),
              );
            },
            child: Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(
                    item['image'],
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 56,
                      height: 56,
                      color: Colors.grey[300],
                      child: const Icon(Icons.music_note, color: Colors.white70),
                    ),
                  ),
                ),
                title: Text(item['title'] ?? ''),
                subtitle: Text(item['artist'] ?? ''),
                trailing: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.favorite_border, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          item['likes'] = (item['likes'] ?? 0) + 1;
                        });
                      },
                    ),
                    Text('${item['likes'] ?? 0}'),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addItem,
        child: const Icon(Icons.add),
      ),
    );
  }
}
 