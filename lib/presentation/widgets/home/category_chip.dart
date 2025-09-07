// lib/presentation/widgets/category_chip.dart
import 'package:flutter/material.dart';
import '../../../data/models/category.dart';

class CategoryChip extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;
  
  const CategoryChip({
    super.key, 
    required this.category, 
    required this.onTap
    });

  @override
  Widget build(BuildContext context) {
    return InkWell(
        onTap: onTap,
        child: Chip(
          label: Text(category.name),
          avatar: Text(category.icon), // replace with Icon or Image.asset
          labelStyle: const TextStyle(color: Colors.black54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.green),
          ),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
    );
  }
}