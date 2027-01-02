import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:luminous/app/composition/plugins/resolved_services.dart';
import 'package:luminous/features/record/presentation/pages/create.dart';
import 'package:luminous/features/record/presentation/quick_entry/flows/meal_quick_entry.dart';

/// Presentation adapter for the meal camera picker.
///
/// The flow itself (draft → confirmation → write) is the application-layer
/// [MealQuickEntryFlow]; this file only supplies the platform edge (camera /
/// gallery + compression) through a provider the flow can be built from.
final mealQuickImagePickerProvider = Provider<PickMealQuickImage>((ref) {
  final picker = ImagePicker();
  return (source) async {
    final image = await picker.pickImage(
      source: switch (source) {
        MealQuickImageSource.camera => ImageSource.camera,
        MealQuickImageSource.gallery => ImageSource.gallery,
      },
      requestFullMetadata: false,
    );
    if (image == null) return null;

    final contentType = RecordCreatePage.resolveImageContentType(image);
    if (contentType == null) {
      // The picker edge reports "picked, but not uploadable" as the flow's own
      // refusal value; the page maps it to recordImageUnsupportedToast.
      throw const MealQuickImageUnsupportedException();
    }

    final rawBytes = await image.readAsBytes();
    final compressedBytes = await ref
        .read(imageCompressionProvider)
        .compressForUpload(rawBytes);
    return MealQuickImage(
      bytes: compressedBytes,
      fileName: image.name,
      contentType: 'image/jpeg',
    );
  };
});
