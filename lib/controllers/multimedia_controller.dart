
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';

class MultimediaController extends GetxController {
  final ImagePicker picker = ImagePicker();

  final Rxn<XFile> foto = Rxn<XFile>();
  final alamat = ''.obs;
  final latitude = 0.0.obs;
  final longitude = 0.0.obs;
  final isLoading = false.obs;

  // Memilih foto dari kamera
  Future<void> ambilFotoKameramu() async {
    try {
      final hasil = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (hasil != null) {
        foto.value = hasil;
      }
    } catch (e) {
      Get.snackbar('Gagal', 'Kamera tidak dapat dibuka: $e');
    }
  }

  // Memilih foto dari galeri
  Future<void> ambilFotoGaleri() async {
    try {
      final hasil = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (hasil != null) {
        foto.value = hasil;
      }
    } catch (e) {
      Get.snackbar('Gagal', 'Galeri tidak dapat dibuka: $e');
    }
  }

  // Mengambil koordinat lokasi
  Future<void> ambilLokasi() async {
    try {
      isLoading.value = true;

      final aktif = await Geolocator.isLocationServiceEnabled();

      if (!aktif) {
        Get.snackbar('GPS Mati', 'Aktifkan layanan lokasi terlebih dahulu');
        return;
      }

      LocationPermission izin = await Geolocator.checkPermission();

      if (izin == LocationPermission.denied) {
        izin = await Geolocator.requestPermission();
      }

      if (izin == LocationPermission.denied ||
          izin == LocationPermission.deniedForever) {
        Get.snackbar('Izin Ditolak', 'Akses lokasi belum diberikan');
        return;
      }

      final posisi = await Geolocator.getCurrentPosition();

      latitude.value = posisi.latitude;
      longitude.value = posisi.longitude;

      alamat.value =
          'Latitude: ${posisi.latitude}, Longitude: ${posisi.longitude}';
    } catch (e) {
      Get.snackbar('Gagal Mengambil Lokasi', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void hapusFoto() {
    foto.value = null;
  }
}

