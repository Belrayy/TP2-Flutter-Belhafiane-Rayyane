import 'package:material_ui/material_ui.dart';

import '../models/clothing_model.dart';
import 'clothing_image.dart';

class ClothingCard extends StatelessWidget {
  final Clothing clothing;
  final VoidCallback onTap;

  const ClothingCard({super.key, required this.clothing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 150,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFEAEAE6)),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 128,
                  height: double.infinity,
                  child: clothing.imageUrl.isEmpty
                      ? _imagePlaceholder()
                      : ClothingImage(
                          source: clothing.imageUrl,
                          fit: BoxFit.cover,
                          width: 120,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return _imagePlaceholder();
                          },
                        ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          clothing.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Taille : ${clothing.size}',
                          style: const TextStyle(
                            color: Color(0xFF777772),
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${clothing.price.toStringAsFixed(2)} MAD',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF252525),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Color(0xFFF2F2EF),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 17,
                      color: Color(0xFF252525),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFF0F0F0),
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 35,
          color: Colors.grey,
        ),
      ),
    );
  }
}
