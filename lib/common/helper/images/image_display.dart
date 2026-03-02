import '../../../core/constants/app_urls.dart';

class ImageDisplayHelper {
  static const storageBase =
      'https://firebasestorage.googleapis.com/v0/b/tiktok-app-d34ea.firebasestorage.app/o/';

  static String generateCategoryImageURL(String title) {
    final path = Uri.encodeComponent('Categories/Images/$title');
    return '$storageBase$path?alt=media';
  }

  static String generateProductImageURL(String title) {
    return AppUrl.productImage + Uri.encodeComponent(title) + AppUrl.alt;
  }
}
