/// cycle feature 展示层的数据接缝。
///
/// 展示层不直接 import `cycle/data/`，这里转出标准接缝。
library;

export 'package:luminous/app/composition/record/health_cycle.dart'
    show cycleRepositoryProvider;
