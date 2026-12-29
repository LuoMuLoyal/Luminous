import 'package:go_router/go_router.dart';
import 'package:luminous/app/router_helpers.dart';
import 'package:luminous/features/auth/domain/entities/provider.dart';
import 'package:luminous/features/auth/presentation/pages/account/change_email.dart';
import 'package:luminous/features/auth/presentation/pages/account/manage/page.dart';
import 'package:luminous/features/auth/presentation/pages/account/security_center.dart';
import 'package:luminous/features/auth/presentation/pages/account/sessions.dart';
import 'package:luminous/features/auth/presentation/pages/login/forgot_password.dart';
import 'package:luminous/features/auth/presentation/pages/login/login.dart';
import 'package:luminous/features/auth/presentation/pages/login/register.dart';
import 'package:material_ui/material_ui.dart';

part 'routes.g.dart';

// -- Auth routes --

@TypedGoRoute<LoginRoute>(path: '/login')
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute({this.returnTo});

  final String? returnTo;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return fadePage(
      key: state.pageKey,
      child: LoginPage(returnTo: returnTo),
    );
  }
}

@TypedGoRoute<LoginOauthLogtoRoute>(path: '/login/oauth/logto')
class LoginOauthLogtoRoute extends GoRouteData with $LoginOauthLogtoRoute {
  const LoginOauthLogtoRoute({this.code, this.state, this.returnTo});

  final String? code;

  final String? state;

  final String? returnTo;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return fadePage(
      key: state.pageKey,
      child: LoginPage(
        oauthProvider: OAuthProviderId.logto,
        oauthCode: code,
        oauthState: this.state,
        returnTo: returnTo,
      ),
    );
  }
}

@TypedGoRoute<LoginOauthPocketIdRoute>(path: '/login/oauth/pocket-id')
class LoginOauthPocketIdRoute extends GoRouteData
    with $LoginOauthPocketIdRoute {
  const LoginOauthPocketIdRoute({this.code, this.state, this.returnTo});

  final String? code;

  final String? state;

  final String? returnTo;

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return fadePage(
      key: state.pageKey,
      child: LoginPage(
        oauthProvider: OAuthProviderId.pocketId,
        oauthCode: code,
        oauthState: this.state,
        returnTo: returnTo,
      ),
    );
  }
}

@TypedGoRoute<ForgotPasswordRoute>(path: '/forgot-password')
class ForgotPasswordRoute extends GoRouteData with $ForgotPasswordRoute {
  const ForgotPasswordRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return fadePage(key: state.pageKey, child: const ForgotPasswordPage());
  }
}

@TypedGoRoute<RegisterRoute>(path: '/register')
class RegisterRoute extends GoRouteData with $RegisterRoute {
  const RegisterRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return fadePage(key: state.pageKey, child: const RegisterPage());
  }
}

// -- Account routes --

@TypedGoRoute<AccountRoute>(path: '/account')
class AccountRoute extends GoRouteData with $AccountRoute {
  const AccountRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const AccountManagePage());
  }
}

@TypedGoRoute<AccountSessionsRoute>(path: '/account/sessions')
class AccountSessionsRoute extends GoRouteData with $AccountSessionsRoute {
  const AccountSessionsRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const AccountSessionsPage());
  }
}

@TypedGoRoute<AccountChangeEmailRoute>(path: '/account/change-email')
class AccountChangeEmailRoute extends GoRouteData
    with $AccountChangeEmailRoute {
  const AccountChangeEmailRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const ChangeEmailPage());
  }
}

@TypedGoRoute<AccountSecurityCenterRoute>(path: '/account/security-center')
class AccountSecurityCenterRoute extends GoRouteData
    with $AccountSecurityCenterRoute {
  const AccountSecurityCenterRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) {
    return slidePage(key: state.pageKey, child: const SecurityCenterPage());
  }
}
