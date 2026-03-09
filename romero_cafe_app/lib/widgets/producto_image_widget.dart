import 'package:flutter/material.dart';

class ProductoImageWidget extends StatelessWidget {
  final String? imagenUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ProductoImageWidget({
    Key? key,
    this.imagenUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
     if (imagenUrl == null || imagenUrl!.isEmpty) {
      return Container(
        width: width,
        height: height,
        color: Colors.grey[200],
        child: Center(
          child: Icon(
            Icons.coffee,
            size: 64,
            color: Colors.grey[400],
          ),
        ),
      );
    }

     
    if (imagenUrl!.startsWith('assets/')) {
      return SizedBox(
        width: width,
        height: height,
        child: Image.asset(
          imagenUrl!,
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[200],
              child: Center(
                child: Icon(
                  Icons.broken_image,
                  size: 48,
                  color: Colors.grey[400],
                ),
              ),
            );
          },
        ),
      );
    }

     
    return SizedBox(
      width: width,
      height: height,
      child: Image.network(
        imagenUrl!,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: Colors.grey[200],
            child: Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
                color: const Color(0xFF6F4E37),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[200],
            child: Center(
              child: Icon(
                Icons.broken_image,
                size: 48,
                color: Colors.grey[400],
              ),
            ),
          );
        },
      ),
    );
  }
}