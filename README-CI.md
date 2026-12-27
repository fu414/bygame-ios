# GitHub Actions 云端打 iOS 包（方案 B）

本目录（`E:\bygame\ios-repo`）= 方案 C 的 iOS 源码工程（已清理 游戏盾/GCloudVoice，含引擎 iOS 源码与预编译库、Pods、jsb-default 资源）+ 一个 GitHub Actions workflow：`.github/workflows/ios-build.yml`。

在 GitHub 的 macOS runner 上执行：导入证书/描述文件 → `xcodebuild archive` → `xcodebuild -exportArchive` → 产物 IPA 作为 artifact 上传。**不需要本地 Mac。**

## 1. 建仓库并推送（在装了 git 的机器上，需能访问 github.com）

```bash
cd E:/bygame/ios-repo
git init -b main
git config user.name "<你的名字>"
git config user.email "<你的邮箱>"
git add -A
git commit -m "bygame ios source (cleaned sdk) + ios build workflow"
git remote add origin git@github.com:<你的账号>/<仓库名>.git   # 或 https://github.com/<账号>/<仓库名>.git
git push -u origin main
```

- 必须是**私有仓库**（里面有完整引擎源码 + 游戏资源 + 高德 key）。
- 体积：274MB / 5605 个文件，最大文件 `libjs_static.a` 71.8MB、`libv8_monolith.a` 57.9MB（都 < 100MB 单文件限制；>50MB 的文件 GitHub 会警告但不阻止）。国内直连 GitHub 慢的话，push 用代理或改用 Gitee 镜像后同步到 GitHub。
- 推之前在 GitHub 新建空仓库（不要勾 README/.gitignore）。

## 2. 配置 Secrets（仓库 Settings → Secrets and variables → Actions → New repository secret）

| Secret 名 | 内容 | 获取方式 |
|---|---|---|
| `BUILD_CERTIFICATE_BASE64` | 签名证书 `.p12` 的 base64（单行） | 钥匙串导出 .p12 后：`base64 -i Certificates.p12 \| tr -d '\n' \| pbcopy` |
| `P12_PASSWORD` | 导出 .p12 时设的密码 | — |
| `PROVISIONING_PROFILE_BASE64` | 描述文件 `.mobileprovision` 的 base64 | `base64 -i xxx.mobileprovision \| tr -d '\n' \| pbcopy` |
| `PROFILE_SPECIFIER` | 描述文件的**名字**（Provisioning Profiles 列表里显示的名称，不是 UUID） | Xcode → Preferences → Accounts → 查看，或 workflow 日志会打印 Name/UUID |
| `TEAM_ID` | Apple 开发者 Team ID（工程模板里原值 `DF5A9286DA`，按你的账号改） | Apple Developer 后台 Membership |
| `CODE_SIGN_IDENTITY` | `Apple Distribution`（App Store/ad-hoc/enterprise）或 `iPhone Distribution` / `iPhone Developer`（development） | 钥匙串里的证书名称 |
| `KEYCHAIN_PASSWORD` | 随便一个临时密码（导入证书的临时 keychain 用） | 自定 |

描述文件必须：App ID = `com.tencent.xin.97Y7AXZY6P`（或你想用的 Bundle ID，触发时在 `bundle_id` 输入框填同一个），类型与导出方式匹配（ad-hoc 需把测试机 UDID 加进设备列表；App Store 用 App Store 型描述文件）。

## 3. 触发

GitHub → 你的仓库 → **Actions** → 左侧 `iOS Build (Cocos Creator 2.4.13 / HLClient-mobile)` → **Run workflow**：

- `method`：`ad-hoc`（默认）/ `app-store` / `development` / `enterprise`
- `bundle_id`：默认 `com.tencent.xin.97Y7AXZY6P`

也可以 push 到 `main`（改动不在 .md / .github 下时）自动触发。一次构建约 10–25 分钟（依赖 runner 缓存与 Pods；Pods 已随仓库提交，正常情况下不跑 `pod install`）。

## 4. 取产物

Actions → 该次 run → 页面底部 **Artifacts** → 下载 `HLClient-mobile-ipa-<run_number>`，解压得到：
- `build/ios/ipa/HLClient-mobile.ipa`（或 `.app`，取决于 method）
- `ios-archive.log` / `ios-export.log`（失败时看这两个日志的 `error:`）

## 5. 注意与排错

- macOS runner 规格：`macos-15-intel`（Intel，Xcode 16 系列，避开 arm64 runner 排队），免费额度私有仓库 2000 分钟/月；单次 120 分钟超时已设。
- 报 `No signing certificate "iOS Distribution" found` → `CODE_SIGN_IDENTITY` 与 p12 里的证书名称不一致，用 `security find-identity -v -p codesigning` 看准确名字。
- 报 `Provisioning profile "xxx" doesn't include signing certificate` → 描述文件没包含这张证书，回 Apple 后台重生成描述文件。
- 报 `The app ID "com.tencent.xin.97Y7AXZY6P" cannot be registered` / `doesn't match the provisioning profile` → 触发时 `bundle_id` 改成描述文件里的那个，或重新生成描述文件。
- 报架构错误（arm64/x86_64）→ 确认 workflow 用 `-sdk iphoneos`（已设），没误选模拟器。
- 需要重装 Pods 时（比如你改了 Podfile）：workflow 里 Pods 目录存在就跳过 `pod install`，可删掉仓库里的 `frameworks/runtime-src/proj.ios_mac/Pods` 再触发，或在本机 Mac 上 `pod install` 后提交。
- 上架审核注意：ATS 的 `NSAllowsArbitraryLoads=true` 与 Creator 的 JS 热更新需自行评估（见 `README-ios.md`）。
- 仓库已含 `.github/workflows/ios-build.yml`；若你在 GitHub 网页上手工创建 workflow，内容直接拷这个文件即可。
