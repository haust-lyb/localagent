# LocalAgent

一个 Spring Boot 桌面应用打包模板项目，提供开箱即用的双平台（macOS / Windows）原生安装包构建能力。

---

## 项目背景

在将 Spring Boot 应用交付给终端用户时，传统的 `java -jar` 启动方式存在以下痛点：

- 需要用户预先安装 JDK/JRE，环境配置门槛高
- 没有原生应用体验，无法通过系统方式启动/停止
- 缺乏平台级集成（Dock、开始菜单、桌面快捷方式等）

本项目基于 JDK 自带的 `jpackage` 工具，将 Spring Boot 可执行 JAR 封装为平台原生安装包（macOS 的 `.dmg` / Windows 的 `.exe`），并解决了 macOS 下无 UI 后端应用常见的 **Dock 图标持续跳动** 等体验问题，可作为后续同类项目的打包基础模板。

---

## 项目功能

| 功能模块 | 说明 |
|---------|------|
| **HTTP 健康检查** | 提供 `/` 端点，返回服务运行状态 |
| **双平台安装包构建** | 自动识别操作系统，分别构建 `.dmg`（macOS）或 `.exe`（Windows） |
| **应用图标集成** | 支持 macOS `.icns` 与 Windows `.ico` 自定义图标 |
| **Dock / 任务栏集成** | macOS 下应用启动后正确注册到系统生命周期，图标正常显示不跳动 |
| **优雅退出** | 支持 `Command+Q` / 窗口关闭事件优雅关闭 Spring Boot 上下文 |

---

## 技术架构

### 技术栈

- **Java 21** — LTS 版本，支持最新 `jpackage` 特性
- **Spring Boot 3.5.13** — 基础 Web 服务框架
- **Maven** — 构建与打包工具
- **jpackage** — JDK 原生打包工具（随 JDK 自带，无需额外依赖）

### 目录结构

```
localagent/
├── src/
│   ├── main/java/com/hsr/localagent/
│   │   ├── LocalagentApplication.java   # 应用入口，含 AWT 初始化与 QuitHandler
│   │   └── HealthCheckController.java   # 健康检查接口
│   ├── test/                            # 单元测试
│   └── main/resources/
│       └── application.properties       # 应用配置
├── images/
│   ├── logo.png                         # 源图标
│   ├── logo.icns                        # macOS 图标
│   └── logo.ico                         # Windows 图标
├── shells/
│   └── jpackage2exe.bat                 # Windows 打包辅助脚本
├── pom.xml                              # Maven 构建配置（含双平台 jpackage Profile）
└── README.md
```

### 打包原理

1. `spring-boot-maven-plugin` 构建可执行 Fat JAR（`localagent.jar`）
2. `exec-maven-plugin` 在 `package` 阶段调用 `jpackage`
3. `jpackage` 将 JAR 与精简版 JRE 封装为平台原生应用包
4. 通过 Maven Profile 的 `<activation><os>` 实现**自动识别当前操作系统**并执行对应打包逻辑

---

## 使用方式

### 前置要求

- JDK 21+（必须包含 `jpackage`，位于 `${java.home}/bin/jpackage`）
- Maven 3.8+
- macOS 打包：需在 macOS 系统上执行
- Windows 打包：需在 Windows 系统上执行（或具备对应交叉编译环境）

### 本地运行

```bash
# 克隆项目后直接运行
mvn spring-boot:run

# 访问健康检查接口
curl http://localhost:8080/
# 输出: OK
```

### 构建原生安装包

```bash
# 清理并构建（自动根据当前操作系统选择打包类型）
mvn clean package
```

构建产物位于：

| 平台 | 输出路径 | 文件类型 |
|-----|---------|---------|
| macOS | `target/installer/localagent-1.0.dmg` | `.dmg` 安装包 |
| Windows | `target/installer/localagent-1.0.exe` | `.exe` 安装包 |

> 版本号跟随 `pom.xml` 中的 `<version>` 配置。

### 安装与运行

- **macOS**：双击 `.dmg` 文件，将应用拖入 `Applications` 文件夹，从启动台或 Dock 运行
- **Windows**：运行 `.exe` 安装程序，按向导完成安装后，通过开始菜单或桌面快捷方式启动

### 自定义配置

#### 1. 修改应用名称 / 版本

编辑 `pom.xml`：

```xml
<artifactId>你的应用名</artifactId>
<version>1.0.0</version>
```

同时修改 `build/finalName` 与 `jpackage` 参数中的 `--name`。

#### 2. 替换应用图标

- **macOS**：准备 1024×1024 的 PNG，转换为 `.icns` 格式后替换 `images/logo.icns`
- **Windows**：准备 `.ico` 格式图标（多分辨率），替换 `images/logo.ico`

macOS 图标转换命令示例：

```bash
# 使用 iconutil 或 sips 转换
sips -z 512 512 logo.png --out logo.iconset/icon_512x512.png
iconutil -c icns logo.iconset -o logo.icns
```

#### 3. 调整 JVM 参数

在 `pom.xml` 的 jpackage profile 中，通过 `--java-options` 追加参数：

```xml
<argument>--java-options</argument>
<argument>-Xmx512m</argument>
```

#### 4. 扩展为实际业务项目

将本项目作为基础模板：

1. 复制项目骨架到新的 Spring Boot 项目
2. 在 `src/main/java` 下开发业务代码
3. 按需调整 `application.properties` 中的服务端口号、日志路径等配置
4. 保持 `LocalagentApplication.java` 中的 AWT 初始化逻辑（macOS 体验关键）

---

## 注意事项

1. **macOS 签名与公证**：如要分发给其他 Mac 用户，需对 `.app` 进行代码签名与公证，否则可能触发 Gatekeeper 拦截。开发阶段可通过 `系统设置 → 隐私与安全性` 手动允许。
2. **Windows 运行时**：目标 Windows 环境无需预装 JDK，`jpackage` 已将最小化 JRE 打包进安装程序。
3. **headless 模式**：`LocalagentApplication.java` 中显式设置了 `application.setHeadless(false)`，用于初始化 AWT 并注册系统生命周期，**请勿在纯服务器/无显示器场景使用此模板**。

---

## License

MIT
