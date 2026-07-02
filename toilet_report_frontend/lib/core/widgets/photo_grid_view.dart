import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'selected_image_widget.dart';

class PhotoGridView extends StatelessWidget {
  final List<XFile> photos;
  final Function(int) onDelete;
  final VoidCallback onAdd;
  final int maxPhotos;

  const PhotoGridView({
    super.key,
    required this.photos,
    required this.onDelete,
    required this.onAdd,
    this.maxPhotos = 5,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: photos.length < maxPhotos ? photos.length + 1 : photos.length,
      itemBuilder: (context, index) {
        if (index == photos.length) {
          // Show "Add photo" button
          return InkWell(
            onTap: onAdd,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!, width: 1.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_a_photo_outlined, color: Colors.grey),
                  const SizedBox(height: 4),
                  Text(
                    'Tambah (${photos.length}/$maxPhotos)',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }

        // Show photo card with delete button
        final file = photos[index];
        return Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SelectedImageWidget(
                  file: file,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => onDelete(index),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
