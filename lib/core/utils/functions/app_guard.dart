import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stronger_muscles/core/auth/auth_state_provider.dart';
import 'package:stronger_muscles/core/network/internet_connection_controller.dart';
import 'package:stronger_muscles/l10n/generated/app_localizations.dart';

/// Delegate triggered when user needs to authenticate.
typedef UnauthenticatedHandler = void Function(WidgetRef ref);

UnauthenticatedHandler? _onUnauthenticated;

/// Registers the global navigation action to perform when authentication is required.
void registerUnauthenticatedHandler(UnauthenticatedHandler? handler) {
  _onUnauthenticated = handler;
}

class AppGuard {
  static Future<void> runSafe(
    WidgetRef ref,
    Future<void> Function() action, {
    bool requireAuth = true,
    bool requireInternet = true,
    VoidCallback? onUnauthenticated,
  }) async {
    final l10n = AppLocalizations.of(ref.context);
    if (requireInternet) {
      final isOnline = ref.read(internetConnectionControllerProvider);
      if (!isOnline) {
        _showError(
          ref.context,
          title: l10n?.noInternetConnectionTitle ?? "لا يوجد اتصال",
          message:
              l10n?.noInternetConnectionMessage ??
              "يرجى التحقق من اتصالك بالإنترنت للمتابعة",
          icon: Icons.wifi_off_rounded,
          isCritical: true,
        );
        return;
      }
    }

    if (requireAuth) {
      final isLoggedIn = ref.read(authStateProvider);
      if (!isLoggedIn) {
        _showError(
          ref.context,
          title: l10n?.alert ?? "تنبيه",
          message: l10n?.pleaseLoginToContinue ?? "يرجى تسجيل الدخول للمتابعة",
          icon: Icons.lock_person_rounded,
          isCritical: false,
        );
        if (onUnauthenticated != null) {
          onUnauthenticated();
        } else {
          _onUnauthenticated?.call(ref);
        }
        return;
      }
    }

    await action();
  }

  static void _showError(
    BuildContext context, {
    required String title,
    required String message,
    required IconData icon,
    required bool isCritical,
  }) {
    final l10n = AppLocalizations.of(context);
    if (isCritical) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(icon, color: Colors.redAccent),
              const SizedBox(width: 10),
              Text(title),
            ],
          ),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n?.ok ?? 'حسناً'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.amber, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          backgroundColor: Colors.black87,
          margin: const EdgeInsets.all(15),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  static Future<void> runSafeInternet(
    WidgetRef ref,
    Future<void> Function() action, {
    bool requireInternet = true,
  }) async {
    final l10n = AppLocalizations.of(ref.context);
    if (requireInternet) {
      final isOnline = ref.read(internetConnectionControllerProvider);
      if (!isOnline) {
        _showError(
          ref.context,
          title: l10n?.noInternetConnectionTitle ?? "لا يوجد اتصال",
          message:
              l10n?.noInternetConnectionMessage ??
              "يرجى التحقق من اتصالك بالإنترنت للمتابعة",
          icon: Icons.wifi_off_rounded,
          isCritical: true,
        );
        return;
      }
    }

    await action();
  }

  static Future<void> runSafeAuth(
    WidgetRef ref,
    Future<void> Function() action, {
    bool requireAuth = true,
    VoidCallback? onUnauthenticated,
  }) async {
    final l10n = AppLocalizations.of(ref.context);
    if (requireAuth) {
      final isLoggedIn = ref.read(authStateProvider);
      if (!isLoggedIn) {
        _showError(
          ref.context,
          title: l10n?.alert ?? "تنبيه",
          message: l10n?.pleaseLoginToContinue ?? "يرجى تسجيل الدخول للمتابعة",
          icon: Icons.lock_person_rounded,
          isCritical: false,
        );
        if (onUnauthenticated != null) {
          onUnauthenticated();
        } else {
          _onUnauthenticated?.call(ref);
        }
        return;
      }
    }

    await action();
  }
}
