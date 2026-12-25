/// habit feature 展示层的数据接缝。
///
/// 展示层不直接 import `habit/data/`，这里转出标准接缝。
library;

export 'package:luminous/app/composition/record/habit/health_habit.dart'
    show habitRepositoryProvider;
