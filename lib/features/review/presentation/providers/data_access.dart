/// review feature 展示层的数据接缝。
///
/// 展示层不应直接 import `review/data/`。这里把它再导出一次，作为展示层唯一入口。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/review/domain/repositories/dashboard.dart';
import 'package:luminous/features/review/domain/repositories/digest.dart';
import 'package:luminous/features/review/domain/repositories/review.dart';

export 'package:luminous/app/composition/review/review.dart';

export 'package:luminous/features/review/data/repositories/lucent_digest.dart';

/// Typed capability token for the health-event review repository.
const PluginServiceToken<ReviewRepository> reviewRepositoryToken =
    PluginServiceToken<ReviewRepository>('review.repository');

/// Typed capability token for the review dashboard repository.
const PluginServiceToken<ReviewDashboardRepository>
reviewDashboardRepositoryToken = PluginServiceToken<ReviewDashboardRepository>(
  'review.dashboard_repository',
);

/// Typed capability token for the review digest repository.
const PluginServiceToken<ReviewDigestRepository> reviewDigestRepositoryToken =
    PluginServiceToken<ReviewDigestRepository>('review.digest_repository');
