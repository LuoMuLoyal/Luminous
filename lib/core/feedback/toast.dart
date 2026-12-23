import 'dart:async';

import 'package:forui/forui.dart';
import 'package:luminous/core/logger/log_level.dart';
import 'package:material_ui/material_ui.dart';

class Toast {
  const Toast._();

  static FToasterEntry? _currentEntry;
  static Timer? _currentTimer;
  static String? _currentMessage;
  static _ActionConfig? _currentAction;

  static Future<bool?> show(BuildContext context, String message) async {
    return _showInternal(context, message, null);
  }

  /// Shows a toast with an action button (replaces the default close button).
  static Future<bool?> showWithAction(
    BuildContext context,
    String message,
    String actionLabel,
    VoidCallback onAction,
  ) async {
    return _showInternal(
      context,
      message,
      _ActionConfig(actionLabel, onAction),
    );
  }

  static Future<bool?> _showInternal(
    BuildContext context,
    String message,
    _ActionConfig? action,
  ) async {
    // 如果当前正在显示同一条消息，直接按最后一次触发重新计时，避免排队。
    if (_currentMessage == message && _currentEntry?.showing == true) {
      final sameSuffix =
          _currentAction?.label == action?.label &&
          (_currentAction == null) == (action == null);
      if (sameSuffix) {
        // 同消息重放且后缀不变时只替换 action 引用：按钮按下时读取的是最新
        // 回调，因此连续触发同消息时第二次 action 指向最新闭包。
        _currentAction = action;
        _currentTimer?.cancel();
        _currentTimer = Timer(const Duration(milliseconds: 1800), () {
          if (_currentMessage == message) {
            _removeCurrentToast();
          }
        });
        return true;
      }
      // 后缀从无到有、从有到无或按钮文案变化时旧 entry 无法原地重建，
      // 关掉旧 toast 后走下方重建路径。
    }

    _removeCurrentToast();

    _currentMessage = message;
    _currentAction = action;
    _currentTimer = Timer(const Duration(milliseconds: 1800), () {
      if (_currentMessage == message) {
        _removeCurrentToast();
      }
    });

    try {
      _currentEntry = showFToast(
        context: context,
        alignment: FToastAlignment.topCenter,
        duration: null,
        title: Text(message),
        // 纯文本 toast 不带任何后缀：原先的通用「✕」关闭按钮既与 1.8s 自动消失
        // 重复，也让顶部 toast 显得拥挤（真机反馈）。要操作就显式给一个动作按钮
        // （`showWithAction`，如「撤销」/「Undo」），而不是一个通用关闭图标。
        suffixBuilder: _currentAction == null || action == null
            ? null
            : (context, entry) => FButton(
                variant: FButtonVariant.ghost,
                size: .sm,
                onPress: () {
                  entry.dismiss();
                  _currentAction?.callback();
                },
                // label 在展示时捕获（每 entry 稳定），避免旧 toast 重建时读取
                // 已置空的 `_currentAction` 触发空解引用；仅回调按按下时读取最新值。
                child: Text(action.label),
              ),
        onDismiss: () {
          if (_currentMessage == message) {
            _reset();
          }
        },
      );
    } catch (e) {
      appTalker.error('Toast.show: FToaster unavailable: $e');
      _reset();
      return false;
    }

    return true;
  }

  static void _removeCurrentToast() {
    _currentTimer?.cancel();
    _currentTimer = null;
    _currentEntry?.dismiss();
    _currentEntry = null;
    _currentMessage = null;
    _currentAction = null;
  }

  static void _reset() {
    _currentTimer?.cancel();
    _currentTimer = null;
    _currentEntry = null;
    _currentMessage = null;
    _currentAction = null;
  }

  /// 清掉跨用例的残留状态（仅测试使用）。
  ///
  /// `Toast` 的状态是静态的：一个用例里弹出又自动消失的 toast 会把
  /// `_currentMessage` 留在"同消息重放"分支的判定条件里，下一个用例再弹同一
  /// 条消息时就走重放路径——按钮由旧 entry 渲染，回调却指向已卸载的组件，
  /// 点了没反应。测试必须在 `setUp` 里清一次。
  @visibleForTesting
  static void resetForTesting() => _reset();
}

class _ActionConfig {
  const _ActionConfig(this.label, this.callback);

  final String label;
  final VoidCallback callback;
}
