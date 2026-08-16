import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ImageHelper {
  static final _cloudinary = CloudinaryPublic('dt3xbaji1', 'plantx_upload', cache: false);

  static Future<String?> uploadToCloudinary(File file) async {
    try {
      final response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(file.path, resourceType: CloudinaryResourceType.Image),
      );
      return response.secureUrl;
    } catch (_) {
      return null;
    }
  }
}

/// استخدمي الـ widget ده بدل Image.file في كل الأب
/// هيشتغل على Web و Mobile
Widget buildImageWidget({
  required String imagePath,
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  BorderRadius? borderRadius,
}) {
  Widget image;

  if (kIsWeb) {
    // على Web مش بيشتغل Image.file
    // نعرض placeholder بدلها
    image = Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.image_outlined,
        size: 40,
        color: Color(0xFF97B647),
      ),
    );
  } else {
    // على Mobile بيشتغل عادي
    image = kIsWeb ? Image.network('https://via.placeholder.com/300') : Image.file(
      File(imagePath),
      width: width,
      height: height,
      fit: fit,
    );
  }

  if (borderRadius != null) {
    return ClipRRect(borderRadius: borderRadius, child: image);
  }

  return image;
}


