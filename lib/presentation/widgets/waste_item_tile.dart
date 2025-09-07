// lib/presentation/widgets/waste_item_tile.dart
import 'package:flutter/material.dart';
import '../../data/models/waste_item.dart';

class WasteItemTile extends StatelessWidget {
  final WasteItem item;
  const WasteItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: (item.imageUrl.isNotEmpty)
          ? Image.network(
              item.imageUrl,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const CircleAvatar(child: Icon(Icons.broken_image)),
            )
          : const CircleAvatar(child: Icon(Icons.recycling)),
      title: Text(item.name),
      subtitle: Text(item.description),
      trailing: Text('${item.points} pts'),
    );
  }
}
