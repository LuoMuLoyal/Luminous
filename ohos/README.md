# HarmonyOS ArkTS 壳

`ohos/` 是 Luminous 的 HarmonyOS 壳工程：ArkTS 页面承载 `Web` 组件（ArkWeb），加载
`flutter build web` 产物。不引入鸿蒙 Flutter SDK，也不在 Dart 侧维护 `TargetPlatform.ohos`
分支；Web 产物按普通手机 Web 端构建后由脚本平铺进 `entry/src/main/resources/rawfile/`。

## 布局

- `entry/src/main/ets/pages/Index.ets`：`Web` 容器、`http://luminous.local` 自定义 origin、
  `onInterceptRequest` rawfile 映射、返回键消费、外链交给系统浏览器、`?shell=ohos` 标记。
- `entry/src/main/resources/rawfile/`：**构建期生成、gitignore** 的 Web 产物与 CJK 回退字体；
  必须平铺在 rawfile 根，不能放子目录（`resource://` 不认 `<base href>`）。
- `AppScope/app.json5`：bundleName `com.devluo.luminous`。
- `scripts/ohos/build_hap.py` / `install_hap.py` / `fetch_fallback_fonts.py`：本机打包、安装、
  字体拉取脚本（需要 DevEco Studio / hvigor / ohpm）。
- `.github/workflows/deploy-harmonyos.yml`：只构建并断言 Web 制品；`ci.yml` 的 `ohos-static`
  job 跑 `python3 scripts/ohos/check_static.py` 静态检查。托管 runner 不跑 `assembleHap`。

## 构建

```bash
python scripts/ohos/fetch_fallback_fonts.py --all   # 首次/字体变更
python scripts/ohos/build_hap.py --release          # 需本机 DevEco 环境
python scripts/ohos/install_hap.py --launch
```

签名材料（`.p12` / `.cer` / `.p7b`）不入库；AGC 签名与真机分发包由发布流程在本机配置。
详见 `docs/howto/build-release-artifacts.md` 的「鸿蒙」一节。

## 登录与能力边界

- 鸿蒙版 v1 只支持邮箱/验证码登录：`lib/core/config/deployment_shell.dart` 通过
  `?shell=ohos` 标识壳运行时，登录页隐藏第三方 OAuth 入口（QQ/微信/Google/Apple，
  OAuth 回调 origin 为 `http://luminous.local`，未加入 Lucent 白名单）。
- Web 端不提供本地通知、推送、原生扫码/OCR 桥、健康数据桥与后台同步；这些入口在 Web
  分支隐藏或降级，回到前台后由既有同步队列与页面缓存刷新承接。
- 真机完整验收矩阵（安全区、localStorage 持久化、drift worker、权限/文件选择器）需在
  HarmonyOS 设备或模拟器上完成；自动化 CI 仅覆盖 Web 制品与静态脚手架。
