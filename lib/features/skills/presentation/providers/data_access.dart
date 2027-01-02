/// skills feature 展示层的数据接缝。
///
/// 展示层不直接 import `skills/data/`，这里转出标准接缝。
library;

import 'package:luminous/core/plugins/runtime.dart';
import 'package:luminous/features/skills/domain/repositories/skills.dart';

export 'package:luminous/features/skills/data/repositories/skills.dart';
export 'package:luminous/features/skills/data/services/skill_package_loader.dart';
export 'package:luminous/features/skills/data/services/skill_roots.dart';

/// Typed capability token for the skills repository.
const PluginServiceToken<SkillsRepository> skillsRepositoryToken =
    PluginServiceToken<SkillsRepository>('skills.repository');
