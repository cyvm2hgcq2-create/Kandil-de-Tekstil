import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ModelImageWidget extends StatelessWidget {
  final String? imagePath;
  final BoxFit fit;

  const ModelImageWidget({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imagePath == null || imagePath!.trim().isEmpty) {
      return Container(
        color: CupertinoColors.systemGrey6,
        child: const Icon(CupertinoIcons.photo, color: CupertinoColors.systemGrey, size: 24),
      );
    }

    final path = imagePath!.trim();

    if (path.startsWith('data:image')) {
      try {
        final commaIndex = path.indexOf(',');
        if (commaIndex != -1) {
          final base64Str = path.substring(commaIndex + 1);
          final bytes = base64Decode(base64Str);
          return Image.memory(
            bytes,
            fit: fit,
            errorBuilder: (context, error, stackTrace) => _errorPlaceholder(),
          );
        }
      } catch (e) {
        debugPrint('Base64 decode error: $e');
      }
    }

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _errorPlaceholder(),
      );
    }

    return Image.asset(
      path,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => _errorPlaceholder(),
    );
  }

  Widget _errorPlaceholder() {
    return Container(
      color: CupertinoColors.systemGrey6,
      child: const Icon(CupertinoIcons.exclamationmark_triangle, color: CupertinoColors.systemRed, size: 20),
    );
  }
}

void showFullscreenImage(BuildContext context, String imagePath, String title, {String? heroTag, VoidCallback? onDelete}) {
  showCupertinoModalPopup(
    context: context,
    builder: (BuildContext ctx) {
      return Container(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: Hero(
                tag: heroTag ?? 'fullscreen_image',
                child: InteractiveViewer(
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: ModelImageWidget(
                    imagePath: imagePath,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 50,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onDelete != null)
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        onDelete();
                      },
                      child: const Icon(CupertinoIcons.trash, color: CupertinoColors.systemRed, size: 24),
                    ),
                  const SizedBox(width: 12),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Icon(CupertinoIcons.xmark_circle_fill, color: Colors.white, size: 28),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
