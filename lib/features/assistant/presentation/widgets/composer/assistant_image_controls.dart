import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:luminous/core/design/design.dart';
import 'package:luminous/core/feedback/toast.dart';
import 'package:luminous/core/widgets/common/hit_target.dart';
import 'package:luminous/features/assistant/domain/entities/models.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation.dart';
import 'package:luminous/features/assistant/presentation/providers/conversation_sending.dart';
import 'package:luminous/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:super_clipboard/super_clipboard.dart';

/// Picks an image from the given source; overridable in widget tests.
typedef AssistantImagePicker = Future<XFile?> Function(ImageSource source);

final assistantImagePickerProvider = Provider<AssistantImagePicker>((ref) {
  final picker = ImagePicker();
  return (source) =>
      picker.pickImage(source: source, requestFullMetadata: false);
});

/// An image read from the system clipboard, ready to stage.
class AssistantPickedImage {
  const AssistantPickedImage({required this.bytes, required this.contentType});

  final Uint8List bytes;
  final String contentType;
}

/// Reads an image from the system clipboard; overridable in widget tests.
typedef AssistantClipboardImageReader =
    Future<AssistantPickedImage?> Function();

final assistantClipboardImageReaderProvider =
    Provider<AssistantClipboardImageReader>((ref) => readSystemClipboardImage);

/// Reads the first supported image representation on the system clipboard
/// through `super_clipboard`. Returns null when the clipboard has no image or
/// the platform exposes no clipboard reader.
Future<AssistantPickedImage?> readSystemClipboardImage() async {
  final clipboard = SystemClipboard.instance;
  if (clipboard == null) return null;
  final reader = await clipboard.read();
  const candidates = <(FileFormat, String)>[
    (Formats.png, 'image/png'),
    (Formats.jpeg, 'image/jpeg'),
    (Formats.gif, 'image/gif'),
    (Formats.webp, 'image/webp'),
  ];
  for (final (format, contentType) in candidates) {
    if (!reader.canProvide(format)) continue;
    final completer = Completer<AssistantPickedImage?>();
    final progress = reader.getFile(
      format,
      (file) async {
        try {
          final bytes = await file.readAll();
          if (!completer.isCompleted) {
            completer.complete(
              bytes.isEmpty
                  ? null
                  : AssistantPickedImage(
                      bytes: bytes,
                      contentType: contentType,
                    ),
            );
          }
        } catch (_) {
          if (!completer.isCompleted) completer.complete(null);
        }
      },
      onError: (_) {
        if (!completer.isCompleted) completer.complete(null);
      },
    );
    if (progress == null) continue;
    final picked = await completer.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () => null,
    );
    if (picked != null) return picked;
  }
  return null;
}

/// Stages one picked/dropped/pasted file, showing a localized toast when the
/// type is unsupported or the controller rejects it.
Future<void> addAssistantImageFile(
  BuildContext context,
  WidgetRef ref,
  XFile file,
) async {
  final l10n = AppLocalizations.of(context)!;
  final contentType = resolveAssistantImageContentType(file);
  if (contentType == null) {
    await Toast.show(context, l10n.assistantImageUnsupportedToast);
    return;
  }
  final bytes = await file.readAsBytes();
  if (!context.mounted) return;
  await addAssistantImageBytes(
    context,
    ref,
    bytes: bytes,
    contentType: contentType,
  );
}

Future<void> addAssistantImageBytes(
  BuildContext context,
  WidgetRef ref, {
  required Uint8List bytes,
  required String contentType,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final failure = await ref
      .read(assistantControllerProvider.notifier)
      .addPendingImage(bytes: bytes, contentType: contentType);
  if (failure == null || !context.mounted) return;
  final message = switch (failure) {
    AssistantImageAddFailure.unsupportedModel =>
      l10n.assistantImageModelUnsupported,
    AssistantImageAddFailure.tooMany => l10n.assistantImageTooManyToast(
      assistantMaxImagesPerMessage,
    ),
    AssistantImageAddFailure.tooLarge => l10n.assistantImageTooLargeToast,
    AssistantImageAddFailure.unsupportedType =>
      l10n.assistantImageUnsupportedToast,
  };
  await Toast.show(context, message);
}

/// Resolves the MIME type for a picked file from its reported type or name.
String? resolveAssistantImageContentType(XFile image) {
  final mime = image.mimeType?.trim().toLowerCase();
  if (mime != null && assistantAllowedImageTypes.contains(mime)) return mime;
  final name = image.name.toLowerCase();
  if (name.endsWith('.jpg') || name.endsWith('.jpeg')) return 'image/jpeg';
  if (name.endsWith('.png')) return 'image/png';
  if (name.endsWith('.webp')) return 'image/webp';
  if (name.endsWith('.gif')) return 'image/gif';
  return null;
}

bool assistantCameraAvailable() {
  if (kIsWeb) return false;
  return defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
}

/// Compact 44pt gallery / camera actions shown in the composer toolbar.
///
/// The paperclip-style attach menu follows the platform: mobile offers both
/// library and camera, desktop offers the file picker only.
class AssistantImagePickerActions extends ConsumerWidget {
  const AssistantImagePickerActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final capabilities = ref.watch(
      assistantControllerProvider.select((state) => state.capabilities),
    );
    final pending = ref.watch(
      assistantControllerProvider.select((state) => state.pendingImages),
    );
    final enabled =
        capabilities != null &&
        capabilities.canSendMessages &&
        capabilities.supportsImages &&
        pending.length < assistantMaxImagesPerMessage;
    final unsupported = capabilities != null && !capabilities.supportsImages;

    Future<void> pick(ImageSource source) async {
      final l = AppLocalizations.of(context)!;
      final messengerContext = context;
      try {
        final picker = ref.read(assistantImagePickerProvider);
        final file = await picker(source);
        if (file == null || !messengerContext.mounted) return;
        await addAssistantImageFile(messengerContext, ref, file);
      } catch (error) {
        if (messengerContext.mounted) {
          await Toast.show(messengerContext, l.assistantImagePickFailedToast);
        }
      }
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ImageActionButton(
          key: const Key('assistant-image-gallery'),
          icon: FLucideIcons.image,
          label: unsupported
              ? l10n.assistantImageModelUnsupported
              : l10n.assistantImageGalleryAction,
          onPress: enabled ? () => unawaited(pick(ImageSource.gallery)) : null,
        ),
        if (assistantCameraAvailable()) ...[
          const SizedBox(width: Spacing.xs),
          _ImageActionButton(
            key: const Key('assistant-image-camera'),
            icon: FLucideIcons.camera,
            label: unsupported
                ? l10n.assistantImageModelUnsupported
                : l10n.assistantImageCameraAction,
            onPress: enabled ? () => unawaited(pick(ImageSource.camera)) : null,
          ),
        ],
      ],
    );
  }
}

class _ImageActionButton extends StatelessWidget {
  const _ImageActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPress,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    return FTooltip(
      tipBuilder: (context, controller) => Text(label),
      child: HitTarget(
        child: FButton(
          variant: FButtonVariant.ghost,
          size: FButtonSizeVariant.sm,
          semanticsLabel: label,
          onPress: onPress,
          child: Icon(
            icon,
            size: 18,
            color: onPress == null
                ? SemanticColor.neutral.solid(context).withValues(alpha: 0.4)
                : SemanticColor.neutral.solid(context),
          ),
        ),
      ),
    );
  }
}

/// Thumbnail strip above the text field: uploading spinner, retryable failure,
/// remove action, and a warning when the current model no longer accepts
/// images.
class AssistantPendingImagesPreview extends ConsumerWidget {
  const AssistantPendingImagesPreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final pending = ref.watch(
      assistantControllerProvider.select((state) => state.pendingImages),
    );
    final capabilities = ref.watch(
      assistantControllerProvider.select((state) => state.capabilities),
    );
    if (pending.isEmpty) return const SizedBox.shrink();
    final modelSupportsImages = capabilities?.supportsImages ?? false;
    final controller = ref.read(assistantControllerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.xs,
            children: [
              for (final image in pending)
                _PendingImageTile(
                  key: Key('assistant-pending-image-${image.localId}'),
                  image: image,
                  onRemove: () => controller.removePendingImage(image.localId),
                  onRetry: () =>
                      unawaited(controller.retryPendingImage(image.localId)),
                ),
            ],
          ),
          if (!modelSupportsImages)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: Text(
                l10n.assistantImageSwitchModelHint,
                key: const Key('assistant-image-model-warning'),
                style: context.theme.typography.body.xs.copyWith(
                  color: SemanticColor.warning.solid(context),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PendingImageTile extends StatelessWidget {
  const _PendingImageTile({
    super.key,
    required this.image,
    required this.onRemove,
    required this.onRetry,
  });

  final AssistantPendingImage image;
  final VoidCallback onRemove;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isUploading = image.status == AssistantPendingImageStatus.uploading;
    final isFailed = image.status == AssistantPendingImageStatus.failed;
    return Semantics(
      label: isUploading
          ? l10n.assistantImageUploadingLabel
          : isFailed
          ? l10n.assistantImageUploadFailed
          : l10n.assistantImageGalleryAction,
      image: true,
      child: SizedBox(
        width: 72,
        height: 72,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Opacity(
                  opacity: isFailed ? 0.45 : 1,
                  child: Image.memory(
                    image.bytes,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    errorBuilder: (context, error, stackTrace) => ColoredBox(
                      color: context.theme.colors.secondary,
                      child: Icon(
                        FLucideIcons.imageOff,
                        size: 20,
                        color: SemanticColor.neutral.solid(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (isUploading)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              ),
            if (isFailed)
              Positioned.fill(
                child: Center(
                  child: _OverlayIconButton(
                    key: Key('assistant-image-retry-${image.localId}'),
                    icon: FLucideIcons.refreshCw,
                    label: l10n.assistantImageRetryAction,
                    onPress: onRetry,
                  ),
                ),
              ),
            Positioned(
              top: -10,
              right: -10,
              child: _OverlayIconButton(
                key: Key('assistant-image-remove-${image.localId}'),
                icon: FLucideIcons.x,
                label: l10n.assistantImageRemoveAction,
                onPress: onRemove,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverlayIconButton extends StatelessWidget {
  const _OverlayIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPress,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Align(
          alignment: Alignment.center,
          child: FTooltip(
            tipBuilder: (context, controller) => Text(label),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPress,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: context.theme.colors.background,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.theme.colors.border),
                ),
                child: Icon(
                  icon,
                  size: 14,
                  color: SemanticColor.neutral.solid(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
