# 先己 · PaySelf

> 先把时间付给自己。

「先己」是一款极简的个人时间分配记录 App：每天看清自己的时间去了哪里，并确保**先留一部分给自己**。

名字取自《富爸爸穷爸爸》里的「先支付给自己（Pay yourself first）」，也谐音「先机」——先把时间投给自己，才占得先机。

---

## 为什么做它

我们很容易把整块的时间先交给工作、他人和琐事，剩下的才留给自己，而通常已经所剩无几。时间花在哪里，人生就长在哪里。

「先己」只做三件事：

1. **记录不费劲**：三秒记一笔，或点一下开始计时；分类只有「自己 / 工作 / 其他」。
2. **先看见自己**：首页最大、最显眼的位置永远是「今天留给自己的时间」和今日小目标进度。
3. **每周照一次镜子**：回望页直接告诉你——这一周，你把自己排在了第几位。

它不评判你，也不制造焦虑；数据只存在你自己的手机上，不需要账号，不需要联网。

完整的产品思路、交互与设计取舍见 [docs/DESIGN.md](docs/DESIGN.md)。

---

## 界面

| 今天（有记录） | 记一笔 | 回望（本周） | 设置 |
| --- | --- | --- | --- |
| <img src="docs/screenshots/03-today-filled.png" width="230" /> | <img src="docs/screenshots/02-add-sheet.png" width="230" /> | <img src="docs/screenshots/06-review.png" width="230" /> | <img src="docs/screenshots/07-settings.png" width="230" /> |

更多截图（空状态、计时中、停止入账、点选某天、刷新后持久化）在 [docs/screenshots](docs/screenshots)。

---

## 明天验收：Android 安装包

**APK 位置：** [`dist/xianji-v1.0.0.apk`](dist/xianji-v1.0.0.apk)（约 24.2 MB，通用 APK，支持 arm64 / armv7 / x86_64）

- SHA-256：`949afe59243071dc6a18c8a0bb886fcef4f8aeebf90358858ec09745528c466e`（也见 `dist/xianji-v1.0.0.apk.sha256`）
- 包名 `com.xianji.app`，应用名「先己」，版本 `1.0.0 (1)`，`minSdk 21`（Android 5.0+），`targetSdk 34`
- 使用调试签名（v1 + v2 校验通过），个人自用可以直接安装；若以后要长期覆盖升级或上架，请换成自己的发布签名
- 申请权限：`POST_NOTIFICATIONS`（仅在设置里开启「每日提醒」时请求）、`RECEIVE_BOOT_COMPLETED`（重启后恢复提醒）；无网络权限

安装方式任选其一：

```bash
# 方式一：手机连电脑并开启 USB 调试
adb install -r /home/lujianwei/workspace/app/payself/dist/xianji-v1.0.0.apk

# 方式二：把 APK 传到手机（微信/网盘/数据线），在手机上点击安装并允许「安装未知应用」
```

首次打开无需任何配置：默认每日小目标 60 分钟、记录默认分类为「自己」、默认时长 30 分钟。

也可以先在电脑浏览器里看 Web 预览（同一套 Dart 代码；Web 端不支持系统通知）：

```bash
# 仓库里已有构建产物 build/web；也可以重新构建后启动
python3 -m http.server 8123 -d build/web
# 打开 http://127.0.0.1:8123/
```

---

## 已实现的功能

- **今天**
  - 首屏大号「给自己的时间」+ 今日小目标进度条与温和提示（未开始 / 还差多少 / 已达成）
  - 三段式时间去向比例条 + 自己 / 工作 / 其他三行明细（时长、占比）
  - 点分类行 = 带着该分类打开「记一笔」；点右侧 ▶ = 开始 / 停止实时计时
  - 今日记录列表，点任意一条可编辑、删除
  - 跨天或从后台回来会自动按新的一天刷新
- **记一笔（底部弹层）**
  - 分类：自己 / 工作 / 其他，默认「自己」
  - 时长快捷芯片：15 / 30 / 45 分钟，1 / 1.5 / 2 小时，或自定义 1–720 分钟
  - 可选备注（最多 28 字）
  - 新增后 3 秒内可「撤销」；删除后可立即「撤销」恢复
- **计时**
  - 同一时间只允许一个计时器；切换分类时自动把上一段入账
  - 计时状态持久化，杀掉 App 重开继续计时
  - 停止后按分钟向上取整入账（不足 1 分钟按 1 分钟）
- **回望**
  - 周切换（周一至周日，可回看历史周，不能翻到未来）
  - 「这一周你把自己放在了第几位」洞察 + 给自己时间占比 + 达标天数
  - 七日堆叠柱状图（自己 / 工作 / 其他），点某一天查看当天明细
  - 分类汇总与占比条
- **设置**
  - 每日小目标：15 / 30 / 45 / 60 / 90 / 120 分钟
  - 每日提醒：开关 + 时间选择（默认 21:00），本地通知；Android 13+ 首次开启会申请通知权限，被拒绝时保持关闭并说明
  - 清空全部记录（二次确认，保留设置）
  - 关于先己
- **数据**
  - 全部保存在本机 `SharedPreferences`（JSON v1），无需登录、离线可用、无网络请求
  - 存储损坏时安全回退为空数据，不会崩溃

### 交互上的几个刻意选择

- 只分三类，不做自定义标签/项目——越少越容易坚持。
- 默认分类是「自己」、默认 30 分钟——打开就能两步记完，最短路径偏向「先己」。
- 不做过去日期补记、不做积分排行榜——避免把提醒工具做成记账本或压力源。
- 图表颜色经过色盲区分度与对比度校验，并且始终配合文字、图例、分隔缝与点选明细，不靠颜色单一表达。

---

## 开发与构建

本机工具链已安装在 `/home/lujianwei/tools/sdk`（Flutter 3.24.5 / Dart 3.5.4、Temurin JDK 17、Android SDK Platform 35 与 Build-Tools 35.0.0 / 34 / 33）。每次新开终端先加载环境：

```bash
cd /home/lujianwei/workspace/app/payself
source tool/env.sh

flutter pub get
flutter analyze          # 结果：No issues found
flutter test             # 结果：39 项全部通过
flutter build apk --release
flutter build web --release --web-renderer html
```

构建产物：

- Android：`build/app/outputs/flutter-apk/app-release.apk`（已复制为 `dist/xianji-v1.0.0.apk`）
- Web 预览：`build/web/`

说明：

- `android/gradle/wrapper/gradle-wrapper.properties` 指向华为云 Gradle 8.3 镜像；`android/settings.gradle` 和 `android/build.gradle` 优先使用阿里云 Maven 镜像、官方仓库兜底，方便国内网络构建。
- 字体是思源黑体 / 思源宋体按界面用字裁剪后的子集（共约 1.2 MB）；用户备注中出现的子集外字符由系统字体兜底。重新生成：
  ```bash
  python3 tool/build_fonts.py      # 需要本机有 fonttools；源字体在 /home/lujianwei/tools/fonts
  python3 tool/build_icons.py      # 生成应用图标与通知栏小图标
  dart run flutter_launcher_icons  # 生成 Android / iOS / Web 各尺寸图标
  ```
- 提醒使用 `flutter_local_notifications` + `timezone` + `flutter_timezone`，本地每日提醒，`AndroidScheduleMode.inexactAllowWhileIdle`（无需精确闹钟权限）。

### 目录结构

```
lib/
  main.dart / app.dart / app_scope.dart
  domain/        分类、记录模型、格式化、日/周统计与洞察（纯函数）
  data/          本地存储、设置模型、AppController（ChangeNotifier）
  services/      每日提醒服务（可替换接口）
  theme/         纸感配色、字体、主题
  screens/       今天 / 回望 / 设置 / 底部导航壳
  widgets/       记一笔弹层、时长大字、分配条、计时条、记录卡片等
test/            39 项单元与 Widget 测试
tool/            字体子集、图标生成、本机构建环境脚本
docs/            DESIGN.md 与验收截图
android/ ios/ web/  Flutter 平台工程
dist/            可直接安装的 APK
```

### 测试与走查记录

- `flutter analyze`：`No issues found`
- `flutter test`：`39 tests passed`
  - 统计与格式化：日/周汇总、周一起始、达标天数、排名洞察、并列第一、JSON 校验
  - 控制器：增删改查与撤销、计时取整、切分类自动入账、计时与数据跨重启恢复、损坏数据回退、清空保留设置
  - Widget：三步记一笔、自定义分钟校验、编辑/删除/撤销、计时开始停止、设置目标与提醒权限拒绝、清空确认、跨天刷新、分配条与图表色段可见性、360×800 窄屏无溢出、回望点选与切周
- Web 预览 Playwright 走查（390×844）：空状态 → 记「自己 45 分钟 · 读书」→ 记「工作 1.5 小时」→ 记「其他 30 分钟 · 整理房间」→ 开始/停止计时 → 回望（第 2 位洞察、柱状图、点选周二）→ 设置 → 刷新页面数据仍在；截图见 `docs/screenshots/`
- APK 校验：`apksigner verify` 通过（v1/v2），`aapt dump badging` 确认包名、应用名「先己」、权限与 Activity；通知栏图标资源名 `ic_stat_xianji` 在资源表中保留

### 尚未验证 / 已知边界

- **未在 Android 实体机或模拟器上安装走查**：当前环境没有连接设备（`adb devices` 为空）。APK 的构建与静态校验已完成，但真机上的安装、触感反馈、键盘弹层表现与每日提醒定时触发仍需你明天上手确认。
- **iOS / iPad 未构建**：工程与显示名（先己）已就绪，需在 macOS + Xcode 上配置签名与通知权限后验证。
- 修改每日目标后，历史周的「达标天数」会按当前目标重算（v1 不保存目标历史）。
- 不支持补记过去日期、云同步、导出导入、桌面小组件（见设计文档「v1 不做」）。

### 后续可做

1. 在你的 Android 手机上验收并反馈手感/文案/配色；确认通知是否按时到达。
2. 生成正式发布签名并保管 keystore，方便以后直接覆盖升级。
3. 在 Mac 上构建 iOS / iPad 版本（重点适配 iPad 宽屏与通知权限）。
4. 数据导出/导入（JSON 备份），为换机和未来多端同步留出口。
5. 桌面小组件：一键记一笔 / 查看今天留给自己的时间。
