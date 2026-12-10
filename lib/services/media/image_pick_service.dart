import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class PickedImage {
  const PickedImage({required this.path, required this.fileName});

  final String path;
  final String fileName;
}

class ImagePickService {
  ImagePickService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<PickedImage?> pickFromGallery() async {
    final status = await Permission.photos.request();
    if (status.isDenied || status.isPermanentlyDenied) {
      // Android 13+ / some devices still allow picker via system UI.
    }
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (file == null) return null;
    return PickedImage(path: file.path, fileName: file.name);
  }

  Future<PickedImage?> pickFromCamera() async {
    final status = await Permission.camera.request();
    if (status.isDenied || status.isPermanentlyDenied) {
      return null;
    }
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
      maxWidth: 1600,
    );
    if (file == null) return null;
    return PickedImage(path: file.path, fileName: file.name);
  }
}
