import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadMealImage(File imageFile) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('Kullanıcı giriş yapmamış');
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = path.basename(imageFile.path);
    final extension = path.extension(fileName);
    final storagePath =
        'meals/${user.uid}/$timestamp$extension';

    try {
      final ref = _storage.ref(storagePath);
      await ref.putFile(imageFile);
      final downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Fotoğraf yükleme hatası: $e');
    }
  }

  Future<void> deleteMealImage(String photoUrl) async {
    try {
      final ref = _storage.refFromURL(photoUrl);
      await ref.delete();
    } catch (e) {
      // Silme hatası kritik değil, sessizce geç
    }
  }
}

