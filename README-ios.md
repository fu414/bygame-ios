# 百游 iOS 源码工程（bygame-ios-src-20261215）

本目录就是 Cocos Creator 2.4.13 构建出来的 `build/jsb-default` 目录（已裁掉 Android 工程与 android/mac/win32 引擎外部库，只留 iOS 编译所需），在 macOS 上可用 Xcode 直接编译，不需要再装 Cocos Creator。

## 目录结构

```
README-ios.md                     <- 本文件
build_ios.sh                      <- 一条命令 archive + 导出 ipa
ExportOptions.plist               <- 导出配置模板（ad-hoc / app-store）
main.js  project.json  .cocos-project.json  cocos-project-template.json
assets/                           <- 游戏资源（resources/、main/、internal/…，含 configs.json 与热更清单 ver/）
src/                              <- 编译后的 JS（jsc）
jsb-adapter/                      <- 引擎 JS 适配层
frameworks/
  cocos2d-x/                      <- 引擎源码 + external/ios 预编译库（已去 android/mac/win32/openharmony 目录）
  runtime-src/
    Classes/                      <- AppDelegate.cpp / main.cpp / AppController 等
    proj.ios_mac/                 <- Xcode 工程（HLClient.xcodeproj / HLClient.xcworkspace / Pods / ios/ / mac/）
```

主工程：`frameworks/runtime-src/proj.ios_mac/HLClient.xcworkspace`，目标 scheme：`HLClient-mobile`。

## 工程配置（现状）

| 项 | 值 |
|---|---|
| CFBundleIdentifier | `com.tencent.xin.97Y7AXZY6P` |
| CFBundleDisplayName | 百游 |
| 版本 | CFBundleShortVersionString 1.0.0 / CFBundleVersion 1.1 |
| 最低系统 | IPHONEOS_DEPLOYMENT_TARGET 10.0（Podfile platform :ios,'9.0'） |
| 方向 | 只横屏（LandscapeLeft / LandscapeRight），UIRequiresFullScreen=true |
| ATS | Info.plist 已写 `NSAppTransportSecurity → NSAllowsArbitraryLoads = true`，可直接访问 `http://106.13.30.105:13200`、`ws://106.13.30.105:12200`、`http://106.13.30.105:14224` |
| 定位权限 | `NSLocationWhenInUse/Always(AndWhenInUse)/AlwaysUsageDescription` 已写；UIBackgroundModes 含 location；高德 key 在 `ios/AppController.mm`（`[AMapServices sharedServices].apiKey=@"04b6f904577d7c862f210dff3626f4fa"`） |
| 微信 | `Pods/WechatOpenSDK 2.0.4`（已 pod install 好，在 Pods/ 内）；Info.plist URL scheme `wx765087f9dcfc5f6f` |
| 内购 | `IAPUtil.mm` / `IAPManager.m` + StoreKit 保留（JS：`assets/src/utils/NativeUtil.js` 的 `appleOrder/requestProductInfo/restoreBuyProduct` 调用 `IAPUtil`） |
| 签名（模板原值，需按你的证书改） | `CODE_SIGN_IDENTITY = "iPhone Developer"`，`DEVELOPMENT_TEAM = DF5A9286DA`，`CODE_SIGN_ENTITLEMENTS = HLClient-mobile.entitlements`（含 apple sign in） |

## 2026-12-15 已做的 iOS SDK 清理（与 Android 20261214 对齐）

Android 侧删掉了 游戏盾 / 支付宝 / 腾讯云语音 GCloudVoice（保留同名桩类），iOS 侧本次做了对应处理：

| 项目 | 处理 | 隔离原件 |
|---|---|---|
| 腾讯云语音 GCloudVoice(iOS) | 删除 `proj.ios_mac/GVoice/`（203MB，含 `libGCloudVoice.a`、`GCloudVoice.bundle`、include）；`project.pbxproj` 移除 `libGCloudVoice.a`（Frameworks 阶段 + 文件引用 + 搜索路径 `$(PROJECT_DIR)/GVoice/libs`）、`GVoice` 目录资源、`GCloudVoice.bundle` 资源（共 14 行）；`GVController.h/.mm` 改写为同名桩类（`gvInit:` 只打日志；`applyMsgKey:/startRecord:/stopRecord:/stopRecodeAndUploadVoice:/downloadAndPlayVoice:/uploadVoice:/downloadVoice:/stopPlay:` 返回 `@"voice sdk removed"`；不再 `#import GVoice.h`、不再实现 GVGCloudVoiceDelegate）；`ios/AppController.mm` 的 `[GVController gvInit:@"腾讯语音"];` 注释 | `E:\bygame\.local\quarantine\20261215-ios-sdk-removal\dirs\GVoice`、`files\GVController.*` |
| 游戏盾 CloudClink(iOS) | 删除 `proj.ios_mac/anyun/`（9.5MB，含 `ClinkAPI.hpp`、`libclinkAPI.a`）；`project.pbxproj` 移除 `libclinkAPI.a`（Frameworks 阶段 + 文件引用 + 搜索路径 `$(PROJECT_DIR)/anyun`）、`anyun` 目录资源（共 10 行）；`CloudClinkUtil.mm` 改写为同名桩（`clinkInit:` 打日志返回 0；`clinkRelease:` 空）；`ios/AppController.mm` 的 `[CloudClinkUtil clinkInit:@"游戏盾"];` 注释 | `quarantine\dirs\anyun`、`files\CloudClinkUtil.*` |
| 保留 | 微信（WeChatUtil.mm + Pods WechatOpenSDK）、高德定位（Pods AMapLocation/AMapFoundation + AppController.mm）、内购（IAPUtil/IAPManager/StoreKit）、CCCUtil、AppController、RootViewController、SDKWrapper | — |
| 未改 | `Info.plist`（只读校验过，未修改）、`Podfile` / `Podfile.lock` / `Pods/`、`Classes/`、`assets/`、`src/` | — |

> 说明：iOS 侧原本就没有支付宝代码（支付宝只在 Android 工程里），本次只删 游戏盾 + GCloudVoice 两个 iOS SDK。
> JS 侧 `NativeUtil.js` 对所有 iOS 类的 `jsb.reflection.callStaticMethod`（CCCUtil / AppController / RootViewController / WeChatUtil / GVController / IAPUtil）都有对应类与方法；桩类保留同名方法是为了不抛异常，语音消息功能在 iOS 上和对 Android 一样处于停用状态。

### 注意（重要）

1. **本机是 Windows，没有 Xcode，以上改动没有做过 mac 编译验证**（只做了文本/工程结构检查：pbxproj 删行后括号配平、`GVoice/GCloudVoice/anyun/clinkAPI` 在工程内 0 引用；桩类方法签名与 JS 调用选择器逐一比对一致）。
2. 如果之后在 Cocos Creator 里重新"构建原生工程"，Creator 会重新生成 `proj.ios_mac`，把本次改动覆盖掉 —— 要么直接用本包，不要重走 Creator 原生构建；要么重走后把本包的 `GVController`/`CloudClinkUtil` 桩 + `project.pbxproj` 的删行重做一遍（比对原包 `E:\bygame\.local\quarantine\20261215-ios-sdk-removal\files\project.pbxproj` 与当前）。
3. 包里 `assets/resources/json/configs.json` 与 `assets/resources/ver/*.manifest` 里服务器地址当前是 `106.13.30.105`（`ver/*.manifest` 还是 `192.168.1.88`，打包前按需统一改）。
4. 上架 App Store 时：`NSAllowsArbitraryLoads` 需要在审核说明里写理由（或改成 https/wss）；工程保留 Creator 的 JS 热更新（AssetsManager），上架前需自行评估 App Store 4.7/3.1.2 风险。

## 在 macOS 上构建

环境：macOS + Xcode（Xcode 14 或 15 均可）+ 命令行工具；签名需要 Apple 开发者账号的 Team ID、证书（.p12 导入钥匙串）和描述文件（.mobileprovision 双击安装，或 Xcode 自动管理）。

### 方式 1：脚本（推荐）

```bash
# ad-hoc（注册过 UDID 的设备可装）
TEAM_ID=你的TeamID \
CODE_SIGN_IDENTITY="Apple Distribution" \
PROFILE_SPECIFIER="你的描述文件名" \
METHOD=ad-hoc ./build_ios.sh

# App Store / TestFlight
TEAM_ID=你的TeamID CODE_SIGN_IDENTITY="Apple Distribution" PROFILE_SPECIFIER="你的AppStore描述文件名" METHOD=app-store ./build_ios.sh
```

产物：`build/ios/archive/HLClient-mobile.xcarchive`，`build/ios/ipa/HLClient-mobile.ipa`（或 `*.app` 目录，取决于 METHOD）。

### 方式 2：Xcode 图形界面

1. 打开 `frameworks/runtime-src/proj.ios_mac/HLClient.xcworkspace`
2. 选 scheme `HLClient-mobile`，Signing & Capabilities 里选你的 Team（Automatically manage signing），Bundle Identifier 保持 `com.tencent.xin.97Y7AXZY6P` 或改成你自己的。
3. Product → Archive → Distribute App → Ad Hoc / App Store Connect → Export 得到 `.ipa`。

### 方式 3：纯命令行（自己控制参数）

```bash
WS=frameworks/runtime-src/proj.ios_mac/HLClient.xcworkspace
xcodebuild -workspace "$WS" -scheme HLClient-mobile -configuration Release -sdk iphoneos \
  -archivePath build/ios/archive/HLClient-mobile.xcarchive archive \
  DEVELOPMENT_TEAM="$TEAM_ID" CODE_SIGN_STYLE=Manual \
  CODE_SIGN_IDENTITY="$CODE_SIGN_IDENTITY" PROVISIONING_PROFILE_SPECIFIER="$PROFILE_SPECIFIER"
xcodebuild -exportArchive -archivePath build/ios/archive/HLClient-mobile.xcarchive \
  -exportPath build/ios/ipa -exportOptionsPlist ExportOptions.plist
```

常见问题：
- Apple Silicon 上如果 simulator/链接报架构错误，确认用真机 scheme（iphoneos，arm64），不要选 Simulator；引擎预编译库在 `frameworks/cocos2d-x/external/ios/libs`。
- 报找不到 Pods 头文件：在 Mac 上 `cd frameworks/runtime-src/proj.ios_mac && pod install`（Podfile 已配 tuna 镜像源，需要网络；Pods 目录已随包带，一般不用重装）。
- 微信分享/登录回调不回来：检查 Info.plist 的 URL scheme 与 `APPController` 的 `application:openURL:` 转发（原有代码，未动）。
- 装在真机上白屏：先看设备日志 `xcrun simctl` 或 Xcode console，确认 `assets/` 资源是否被拷贝进 .app（Xcode 的 Resources 阶段）。

## 2026-12-16 补充

- 本包（`bygame-ios-src-20261215.tar.gz`，124MB 原始版）已在 `E:\bygame\ios-repo` 里同步更新：
  - `assets/resources/import/23/239fadd7-….json`（编译后的 configs）：license/server/ftps/ws 四处的 `192.168.1.88` 改为 `106.13.30.105`（备份 `*.bak-*-before-105ip` 在 `E:\im\.local\soft\backups`，同时改了源仓库 `assets/resources/ver/{project,version}.manifest` 与 `build/jsb-default` 下同名产物，避免以后 Creator 重新构建又指回 .88）；
  - 增加 `README-CI.md` 与 `.github/workflows/ios-build.yml`（GitHub Actions macOS runner 云端出 IPA 的方案与步骤）。
- 重新打出的包：`E:\bygame\dist\bygame-ios-src-20261215.tar.gz`（含上述改动与 CI 文件），sha256 见 `E:\bygame\dist\sha256.txt`。
- 本机没有 git 全局身份、没有 gh CLI，也没有你的 GitHub 仓库地址，所以 `git init / commit / push` 没替你执行（见 `README-CI.md` 第 1 节命令）。
