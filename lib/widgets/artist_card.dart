import '../widgets/artist_card.dart';
import 'package:flutter/material.dart';

class ArtistCard extends StatelessWidget {
  const ArtistCard({
    super.key,
    required this.name,
    required this.songCount,
    required this.isSelected,
    required this.onTap,
    this.imageUrl = '',
  });

  final String name;
  final int songCount;
  final bool isSelected;
  final VoidCallback onTap;
  final String imageUrl;

  static const accent = Color(0xffff7955);
  static const surface = Color(0xff1b1b23);

  Widget placeholder() {
    return Container(
      color: const Color(0xff292936),
      alignment: Alignment.center,
      child: const Icon(
        Icons.person_rounded,
        size: 54,
        color: Colors.white54,
      ),
    );
  }

  Widget artistImage() {
    if (imageUrl.isEmpty) {
      return placeholder();
    }

    // Firebase болон интернетийн зураг
    if (imageUrl.startsWith('https://') ||
        imageUrl.startsWith('http://')) {
      return Image.network(
        imageUrl,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return const Center(
            child: CircularProgressIndicator(
              color: accent,
              strokeWidth: 2,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return placeholder();
        },
      );
    }

    // Assets хавтас дахь зураг
    return Image.asset(
      imageUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return placeholder();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isSelected
                  ? accent
                  : const Color(0xff30303d),
              width: 2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.2),
                      blurRadius: 12,
                    ),
                  ]
                : [],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    artistImage(),

                    // Сонгогдсон үед зургийн өнгө өөрчлөгдөнө
                    AnimatedContainer(
                      duration:
                          const Duration(milliseconds: 200),
                      color: isSelected
                          ? accent.withValues(alpha: 0.15)
                          : Colors.transparent,
                    ),

                    // Check тэмдэг
                    Positioned(
                      top: 8,
                      right: 8,
                      child: AnimatedContainer(
                        duration:
                            const Duration(milliseconds: 200),
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected
                              ? accent
                              : Colors.black54,
                          border: Border.all(
                            color: Colors.white,
                            width: 1.5,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 17,
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),

              // Уран бүтээлчийн мэдээлэл
              Padding(
                padding: const EdgeInsets.all(9),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$songCount дуу',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

