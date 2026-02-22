import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:ui' as ui;
import 'dart:typed_data';

class ImageWithFallback extends StatefulWidget {
  final String imageUrl;
  final String? fallbackAssetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final String? placeholderAsset;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const ImageWithFallback({
    super.key,
    required this.imageUrl,
    this.fallbackAssetPath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholderAsset,
    this.borderRadius,
    this.onTap,
  });

  @override
  State<ImageWithFallback> createState() => _ImageWithFallbackState();
}

class _ImageWithFallbackState extends State<ImageWithFallback> {
  bool _hasError = false;
  bool _isLoading = true;
  ui.Image? _fallbackImage;

  // Base64 decoded fallback image (the ERROR_IMG_SVG from React)
  static const String _errorSvgBase64 = '''
    <svg width="88" height="88" xmlns="http://www.w3.org/2000/svg" stroke="#000" stroke-linejoin="round" opacity=".3" fill="none" stroke-width="3.7">
      <rect x="16" y="16" width="56" height="56" rx="6"/>
      <path d="m16 58 16-18 32 32"/>
      <circle cx="53" cy="35" r="7"/>
    </svg>
  ''';

  @override
  void initState() {
    super.initState();
    _loadFallbackImage();
  }

  Future<void> _loadFallbackImage() async {
    try {
      // Создаем изображение из SVG (упрощенно - в реальном проекте лучше использовать пакет flutter_svg)
      final byteData = await rootBundle.load('assets/error_image.svg');
      final codec = await ui.instantiateImageCodec(byteData.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      setState(() {
        _fallbackImage = frame.image;
        _isLoading = false;
      });
    } catch (e) {
      // Если не удалось загрузить SVG, создаем простое изображение программно
      _createFallbackImageProgrammatically();
    }
  }

  Future<void> _createFallbackImageProgrammatically() async {
    // Создаем изображение размером 88x88 с серым фоном и паттерном
    final pictureRecorder = ui.PictureRecorder();
    final canvas = Canvas(pictureRecorder);

    // Рисуем белый фон
    canvas.drawRect(
      Rect.fromLTWH(0, 0, 88, 88),
      Paint()..color = Colors.grey.shade200,
    );

    // Рисуем границу
    final borderPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.7;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(16, 16, 56, 56),
        const Radius.circular(6),
      ),
      borderPaint,
    );

    // Рисуем путь (линию)
    final pathPaint = Paint()
      ..color = Colors.black.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.7;

    final path = Path()
      ..moveTo(16, 58)
      ..lineTo(32, 40)
      ..lineTo(64, 72);
    canvas.drawPath(path, pathPaint);

    // Рисуем круг
    canvas.drawCircle(
      const Offset(53, 35),
      7,
      Paint()
        ..color = Colors.black.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.7,
    );

    final picture = pictureRecorder.endRecording();
    final image = await picture.toImage(88, 88);

    setState(() {
      _fallbackImage = image;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildPlaceholder();
    }

    if (_hasError) {
      return _buildFallbackImage();
    }

    return GestureDetector(
      onTap: widget.onTap,
      child: ClipRRect(
        borderRadius: widget.borderRadius ?? BorderRadius.zero,
        child: Image.network(
          widget.imageUrl,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
          errorBuilder: (context, error, stackTrace) {
            // При ошибке загрузки показываем fallback
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _hasError = true;
                });
              }
            });
            return _buildFallbackImage();
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return _buildPlaceholder();
          },
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    if (widget.placeholderAsset != null) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: widget.borderRadius,
        ),
        child: Center(
          child: SizedBox(
            width: widget.width ?? 50,
            height: widget.height ?? 50,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.grey.shade400,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: widget.borderRadius,
      ),
      child: Center(
        child: SizedBox(
          width: widget.width ?? 50,
          height: widget.height ?? 50,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              Colors.grey.shade400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackImage() {
    if (widget.fallbackAssetPath != null) {
      return GestureDetector(
        onTap: widget.onTap,
        child: ClipRRect(
          borderRadius: widget.borderRadius ?? BorderRadius.zero,
          child: Image.asset(
            widget.fallbackAssetPath!,
            width: widget.width,
            height: widget.height,
            fit: widget.fit,
          ),
        ),
      );
    }

    if (_fallbackImage != null) {
      return GestureDetector(
        onTap: widget.onTap,
        child: ClipRRect(
          borderRadius: widget.borderRadius ?? BorderRadius.zero,
          child: RawImage(
            image: _fallbackImage,
            width: widget.width ?? 88,
            height: widget.height ?? 88,
            fit: BoxFit.contain,
          ),
        ),
      );
    }

    return _buildErrorPlaceholder();
  }

  Widget _buildErrorPlaceholder() {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: widget.width ?? 88,
        height: widget.height ?? 88,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: widget.borderRadius,
        ),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.broken_image,
              size: (widget.width ?? 40) * 0.5,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 4),
            Text(
              'Ошибка загрузки',
              style: TextStyle(
                fontSize: (widget.width ?? 40) * 0.12,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Упрощенная версия для быстрого использования
class SimpleImageWithFallback extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const SimpleImageWithFallback({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.zero,
        child: Image.network(
          imageUrl,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: width,
              height: height,
              color: Colors.grey.shade200,
              child: Center(
                child: Icon(
                  Icons.broken_image,
                  size: (width ?? 40) * 0.5,
                  color: Colors.grey.shade400,
                ),
              ),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: width,
              height: height,
              color: Colors.grey.shade100,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.grey.shade400,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}