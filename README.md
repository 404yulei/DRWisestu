# DRWisestu（DR智慧学工）-东软智慧学工-HarmonyOS版

### 不想用卓易通，随便开发的，基本纯AI编写，目前复刻了主页，消息通知，未读消息，个人信息，以及最重要的请假，“请假详情”界面尽可能按照原版Android端界面编写，其他界面使用HarmonyOS原生控件并适配沉浸光感组件。

### 声明：应用非官方，使用本应用出现的任何后果，与开发者无关

### 暂未测试请假提交是否能正常使用（我也不咋请假，有机会再测试），其他功能。。。反正用的也很少。。。以后再说。

基于 HarmonyOS（ArkTS / ArkUI）开发的学生学工端应用，包名为 `com.nodr.wisestu`。项目采用 Stage 模型，使用 `HdsNavigation` / `HdsNavDestination` 与沉浸光感材质，提供登录、首页功能宫格、请假、通知、活动报名、未读消息、个人信息与账号安全等能力。

![image1](jpg/1.jpg)
![image2](jpg/2.png)
![image3](jpg/3.png)
![image4](jpg/4.png)
![image5](jpg/5.png)
![image6](jpg/6.png)
![image7](jpg/7.png)



## 功能概览

- **登录与会话**
  - 学校代码查询服务器、验证码、学生登录
  - 使用 Preferences 持久化服务器、JWT、用户信息、菜单、登录历史
  - 会话过期（401）与版本更新（901）统一错误处理
- **首页**
  - 按菜单权限展示功能宫格（请假、通知、活动报名等）
  - 沉浸光感悬浮顶栏、侧边抽屉、未读消息角标、退出登录
- **请假**
  - 请假记录列表（沉浸光感标题栏、下拉刷新、分页加载、进入详情、新增入口）
  - 请假详情与多级审批记录展示
  - 新建请假：类型选择、起止时间、离校/出市/出省联动、原因、紧急联系人、图片附件上传、定位、提交
  - 新增按钮适配智感握姿（根据握持手自动切换左右位置）
- **通知**
  - 通知列表（沉浸光感标题栏、下拉刷新、分页加载）
  - 通知详情与附件展示
- **活动报名**
  - 活动列表与报名详情
- **未读消息**
  - 未读消息列表（沉浸光感标题栏、下拉刷新、分页加载、清除确认）
  - 消息查看与标记已读
- **我的信息与账号安全**
  - 学生基本信息展示
  - 账号安全相关入口

> 部分首页菜单及抽屉入口（如我的二维码、入校/离校通行卡等）当前提示“功能开发中”。

## 技术栈

- 语言：ArkTS（严格类型检查）
- UI 框架：ArkUI，V1 状态管理（`@State` / `@StorageLink` / `@StorageProp` 等）
- 设计套件：`@kit.UIDesignKit`
  - `HdsNavigation` / `HdsNavDestination`
  - `ScrollEffectType.GRADIENT_BLUR` 滚动渐变模糊
  - `hdsMaterial` 自适应材质
  - `uiMaterial.ImmersiveMaterial` 沉浸光感材质
- 能力套件：
  - `@kit.NetworkKit`（HTTP 请求、图片上传）
  - `@kit.ArkData`（Preferences 持久化）
  - `@kit.LocationKit`（定位与地址解析）
  - `@kit.MediaLibraryKit`（图片选择）
  - `@kit.CoreFileKit`（文件信息）
  - `@kit.MultimodalAwarenessKit`（智感握姿 `motion`）
  - `@kit.PerformanceAnalysisKit`（HiLog）

## 工程结构

```text
DRWisestu/
├── AppScope/
│   ├── app.json5                 # 应用包名、版本、图标、名称
│   └── resources/
├── entry/
│   ├── src/main/
│   │   ├── module.json5          # 模块配置、权限声明
│   │   ├── resources/            # 颜色、字符串、rawfile SVG 图标等
│   │   └── ets/
│   │       ├── entryability/     # EntryAbility（全屏窗口、加载 pages/Index）
│   │       ├── entrybackupability/
│   │       ├── common/           # 网络、配置、会话、工具类
│   │       │   ├── ApiClient.ets
│   │       │   ├── AppConfig.ets
│   │       │   ├── SessionStore.ets
│   │       │   ├── NavHolder.ets
│   │       │   ├── SystemBar.ets
│   │       │   ├── UiStyle.ets
│   │       │   ├── MockServer.ets
│   │       │   └── utils/        # Toast、日期、HTML、坐标转换工具
│   │       ├── model/            # 数据模型
│   │       │   ├── ApiResponse.ets
│   │       │   ├── UserModels.ets
│   │       │   ├── LeaveModels.ets
│   │       │   └── ModuleModels.ets
│   │       ├── service/          # 业务接口封装
│   │       │   ├── AuthService.ets
│   │       │   ├── HomeService.ets
│   │       │   ├── LeaveService.ets
│   │       │   ├── NoticeService.ets
│   │       │   ├── ApplyService.ets
│   │       │   ├── StuInfoService.ets
│   │       │   ├── LocationService.ets
│   │       │   └── UploadService.ets
│   │       ├── components/       # 公共组件
│   │       │   ├── AmbientBackdrop.ets
│   │       │   ├── ImmersiveTitleBar.ets
│   │       │   ├── LoadingView.ets
│   │       │   └── EmptyView.ets
│   │       └── pages/            # 页面
│   │           ├── Index.ets     # 根页面（HdsNavigation 路由容器）
│   │           ├── LoginPage.ets
│   │           ├── HomePage.ets
│   │           ├── LeaveIndexPage.ets
│   │           ├── LeaveNewPage.ets
│   │           ├── LeaveDetailPage.ets
│   │           ├── NoticeListPage.ets
│   │           ├── NoticeDetailPage.ets
│   │           ├── TodoListPage.ets
│   │           ├── SignupListPage.ets
│   │           ├── SignupDetailPage.ets
│   │           ├── MyInfoPage.ets
│   │           └── AccountPage.ets
│   ├── build-profile.json5
│   └── oh-package.json5
├── build-profile.json5           # 应用签名、SDK 版本与模块配置
├── oh-package.json5
└── hvigor/
```

## 路由与页面

根页面为 `pages/Index.ets`，使用 `HdsNavigation` 栈式路由并通过 `pageMap` 注册页面：

| 路由名 | 页面 |
| --- | --- |
| `leaveIndex` | 请假列表 |
| `leaveNew` | 新增请假 |
| `leaveDetail` | 请假详情 |
| `noticeList` | 通知列表 |
| `noticeDetail` | 通知详情 |
| `todoList` | 未读消息 |
| `signupList` | 活动报名列表 |
| `signupDetail` | 活动报名详情 |
| `myInfo` | 我的信息 |
| `account` | 账号安全 |

## 配置说明

应用配置位于 `entry/src/main/ets/common/AppConfig.ets`：

| 配置 | 说明 | 当前值 |
| --- | --- | --- |
| `PORTAL_URL` | 门户服务地址 | `https://wisestu.neumooc.com/portal` |
| `MOCK_ENABLED` | 是否启用本地 Mock 数据 | `false` |
| `READ_ONLY` | 只读联调模式，开启后仅允许白名单查询接口，写操作与真实上传会被拦截 | `false` |
| `APP_VERSION` | 应用版本号（随请求头 `App-Version` 发送） | `2.0.1` |
| `APP_TITLE` | 应用标题 | `DR智慧学工` |
| `FILE_UPLOADER` | 附件上传接口 | `/api/file_uploader.jsp` |
| `MAX_PICTURE_COUNT` | 单次请假最多上传图片数 | `4` |
| `MAX_PICTURE_SIZE` | 单张图片大小限制（字节） | `5242880`（5MB） |
| `BAIDU_AK` | 百度地图坐标转换 AK（开源仓库不包含真实 AK，请自行填写） | `''` |

### 只读联调模式

`AppConfig.READ_ONLY = true` 时，`ApiClient` 会拦截不在只读白名单中的 `action`，`UploadService` 也会拦截真实附件上传，避免联调时误写真实数据。需要提交真实数据时将其改为 `false`。

本地演示数据可开启 `AppConfig.MOCK_ENABLED = true`，由 `MockServer.ets` 返回模拟数据。

## 接口约定

- 接口以 `POST` + JSON 请求，业务接口通过 `action` 字段区分操作。
- 认证令牌放在请求头 `Authorization` 中，服务端返回的 `token` 响应头会自动更新至 `SessionStore`。
- 统一响应结构：

```json
{
  "code": 0,
  "message": "",
  "result": {}
}
```

`code` 为 `0` 表示成功，`401` 表示会话过期，`901` 表示需要更新版本。

## 权限说明

在 `entry/src/main/module.json5` 中声明：

| 权限 | 用途 |
| --- | --- |
| `ohos.permission.INTERNET` | 访问后端接口与上传附件 |
| `ohos.permission.APPROXIMATELY_LOCATION` | 请假申请获取大致位置 |
| `ohos.permission.LOCATION` | 请假申请获取精确位置 |
| `ohos.permission.DETECT_GESTURE` | 智感握姿，识别握持手并调整新增按钮位置 |

## 环境与运行

### 环境要求

- DevEco Studio（支持 API 26 / HarmonyOS 6 及以上）
- HarmonyOS 真机或模拟器
- `compileSdkVersion` / `targetSdkVersion` / `compatibleSdkVersion`：`26.0.0`
- 使用 DevEco Studio 配置自己的调试签名

### 构建与运行

使用 DevEco Studio 打开 `DRWisestu` 工程后直接构建运行，或使用命令行：

```powershell
# 静态检查单个 ArkTS 文件
devecocli check arkts entry/src/main/ets/pages/HomePage.ets

# 构建
devecocli build

# 在已连接设备上运行
devecocli run --skip-build --device <设备名或序列号>
```

开源仓库不包含任何签名证书与本地路径。首次运行请在 DevEco Studio 中打开工程，进入 **File > Project Structure > Signing Configs**，使用自己的调试证书完成自动签名配置。

## 开发约定

- 页面导航统一使用 `NavPathStack`（通过 `NavHolder` 或 `ctx.pathStack`），避免全局共享同一页面栈状态引发渲染异常。
- 列表/表单页使用 `Scroller` 绑定 `HdsNavDestination.bindToScrollable`，以启用标题栏滚动渐变模糊。
- 沉浸光感列表页统一使用 `HdsNavDestination` + `ScrollEffectType.GRADIENT_BLUR` + `hdsMaterial` 自适应材质，下拉刷新使用自定义 `LoadingProgress` 指示器避免与标题栏/状态栏重叠。
- 页面底部操作区与列表底部统一考虑 `safeBottom` 安全区，避免与系统导航条重叠。
- 新增页面需在 `pages/Index.ets` 的 `pageMap` 中注册，并在 `NavHolder.push` / `navStack.pushPathByName` 时使用对应路由名。
- 敏感写操作需保留 `AppConfig.READ_ONLY` 拦截保护。

## 常见问题

- **登录后提示网络错误**：检查 `AppConfig.PORTAL_URL` 与学校服务器地址是否可访问。
- **提交请假/上传附件被阻止**：当前处于只读联调模式（`AppConfig.READ_ONLY = true`），确认后再关闭。
- **定位一直失败**：检查系统定位开关与位置权限授权状态，页面内可点击“重新定位”重试。
- **新增按钮未随握持手移动**：部分设备不支持 `SystemCapability.MultimodalAwareness.Motion`，此时保持默认右下角位置。
