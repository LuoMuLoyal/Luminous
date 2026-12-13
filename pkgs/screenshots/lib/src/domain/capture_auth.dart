/// Auth session a page is captured under.
enum CaptureAuth {
  /// Signed in — required for most guarded routes.
  signedIn,

  /// Signed out — shell tabs / public preview routes in the e2e harness.
  signedOut,
}

CaptureAuth captureAuthFromYaml(String? value) => switch (value) {
  'signedOut' => CaptureAuth.signedOut,
  _ => CaptureAuth.signedIn,
};
