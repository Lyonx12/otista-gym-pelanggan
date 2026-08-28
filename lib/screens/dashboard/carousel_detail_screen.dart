import 'package:flutter/material.dart';

class CarouselDetailScreen extends StatelessWidget {
  final Map<String, dynamic> promoData;

  const CarouselDetailScreen({super.key, required this.promoData});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF111415) : const Color(0xFFF9F9FF);
    final onSurface = isDark ? const Color(0xFFE1E3E4) : const Color(0xFF151C27);
    final onSurfaceVariant = isDark ? const Color(0xFFC1C7CE) : const Color(0xFF5F6263);

    final String imageUrl = promoData['image_url'] ?? '';
    final String title = promoData['title'] ?? 'Informasi Gym';
    final String description = promoData['description'] ?? 'Detail informasi promo / kelas';

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: onSurfaceVariant),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('DETAIL INFORMASI',
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.bold,
            color: onSurface,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (imageUrl.isNotEmpty)
              Image.network(
                imageUrl,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 250,
                  color: Colors.grey.shade800,
                  child: const Center(child: Icon(Icons.broken_image, color: Colors.grey, size: 50)),
                ),
              )
            else
              Container(
                height: 250,
                color: Colors.grey.shade800,
                child: const Center(child: Icon(Icons.info, color: Colors.grey, size: 50)),
              ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: onSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    description,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      color: onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

