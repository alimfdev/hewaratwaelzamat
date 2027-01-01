import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Full-screen zoomable image viewer dialog with pinch-to-zoom, pan, close controls,
/// and visible bottom navigation bar.
class ImageViewerDialog extends StatelessWidget {
  const ImageViewerDialog({super.key, required this.imageUrl, this.caption});

  final String imageUrl;
  final String? caption;

  static void show(
    BuildContext context, {
    required String imageUrl,
    String? caption,
  }) {
    showDialog(
      context: context,
      useRootNavigator: true,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (_) => ImageViewerDialog(imageUrl: imageUrl, caption: caption),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Zoomable / pannable viewer
          Center(
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 6.0,
              child: Hero(
                tag: imageUrl,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  cacheWidth: 1440,
                  filterQuality: FilterQuality.high,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  },
                  errorBuilder: (_, _, _) => const Center(
                    child: Text(
                      'تعذر تحميل الصورة',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Top action bar (close button)
          Positioned(
            top: 20,
            right: 20,
            child: SafeArea(
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  tooltip: 'إغلاق',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ),

          // Bottom caption if available
          if (caption != null && caption!.isNotEmpty)
            Positioned(
              bottom: 12,
              left: 24,
              right: 24,
              child: SafeArea(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    caption!,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 64,
        color: Colors.black87,
        child: SafeArea(
          top: false,
          child: Center(
            child: InkWell(
              onTap: () => Navigator.of(context).pop(),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppPalette.of(context).primaryBrown,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppPalette.of(context).goldAccent
                        .withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'إغلاق والعودة للمقال',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
