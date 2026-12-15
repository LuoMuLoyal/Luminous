/// Presentation-side access to the onboarding repository.
///
/// Presentation must not import `data/`; this provider is the feature's
/// public seam for reading/writing the first-launch completion flag.
library;

export 'package:luminous/features/onboarding/data/repositories/local_onboarding.dart'
    show onboardingRepositoryProvider;
