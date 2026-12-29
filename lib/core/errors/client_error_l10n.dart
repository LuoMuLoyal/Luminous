import 'package:luminous/l10n/app_localizations.dart';
import 'package:luminous/shared/domain/failure.dart';

/// Maps a [ClientErrorCode] to a localized user-facing string.
///
/// Counterpart of `NetworkErrorL10n` for failures the client detects itself:
/// the failing layer carries the code, and only presentation sites with a
/// [AppLocalizations] handle turn it into copy.
abstract final class ClientErrorL10n {
  static String map(ClientErrorCode code, AppLocalizations l10n) {
    return switch (code) {
      ClientErrorCode.notSignedIn => l10n.authNotSignedIn,
      ClientErrorCode.oauthStateMismatch => l10n.authOAuthStateMismatch,
      ClientErrorCode.refreshTokenUnavailable =>
        l10n.authRefreshTokenUnavailable,
      // 头像预检（`profile.dart` / `avatar_draft.dart`）已用同一批键，上传失败
      // 复用它们，避免同一件事在两条路径上给出不同文案。
      ClientErrorCode.avatarFileEmpty => l10n.profileAvatarEmptyFile,
      ClientErrorCode.avatarFileTypeUnsupported =>
        l10n.profileAvatarUnsupportedType,
      ClientErrorCode.avatarFileTooLarge => l10n.profileAvatarTooLarge,
      ClientErrorCode.reminderCalendarUnavailable =>
        l10n.medicineReminderCalendarUnavailable,
      ClientErrorCode.reminderCalendarWriteFailed =>
        l10n.medicineReminderCalendarFailed,
    };
  }
}
