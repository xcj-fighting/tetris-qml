# tetris-qml

使用 **Qt Quick / QML 与 C++17** 实现的俄罗斯方块练习项目，界面模拟经典黄色掌机。QML 负责界面和交互，C++ 负责棋盘、方块及游戏流程。

## 演示视频

[点击观看演示视频](%E6%BC%94%E7%A4%BA.mp4)（MP4，约 6.31 MiB）

## 当前功能

- 10 列 × 20 行棋盘，七种方块及顺时针旋转。
- 自动下落、左右移动、手动下移和直接落底。
- 碰撞检测、方块固定、消行与计分。
- 六个难度等级，每累计消除 20 行提升一级，最高为 6 级。
- 待机时可选择开局等级与初始行数，初始行包含随机空缺。
- 下一块预览、得分、消行数、等级、时钟和进程内最高分展示。
- 暂停、重置动画、待机小恐龙动画和游戏音效。
- 鼠标按钮与键盘操作。

项目仍在完善中，已知限制见文末。

## 环境要求

| 依赖 | 要求 |
| --- | --- |
| Qt | 6.4 或更新版本，包含 Quick、QuickControls2、Multimedia |
| CMake | 3.16 或更新版本 |
| C++ 编译器 | 支持 C++17，且与所选 Qt Kit 匹配 |
| Ninja | 仅下方命令行构建示例需要 |
| Python | 可选，Python 3，用于重新切分原始音效，无需额外安装 Python 包 |

## 构建与运行

### 使用 Qt Creator

1. 打开项目根目录的 `CMakeLists.txt`。
2. 选择包含上述 Qt 模块的桌面 Kit。
3. 将构建目录设为独立目录，例如 `build`。
4. 配置、构建并运行目标 `apptetris-qml`。

### 使用命令行

下面以 Windows、Ninja 和 MinGW 版 Qt 为例。将 Qt 路径替换为本机安装路径，并在配置好 Qt、MinGW、CMake 和 Ninja 的终端中执行：

```powershell
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="C:/Qt/6.6.1/mingw_64"
cmake --build build --parallel
.\build\apptetris-qml.exe
```

运行时需要能够找到所选 Kit 的 Qt 动态库。建议先在 Qt Creator 或对应 Kit 的开发环境中运行。若提示找不到 `Qt6Multimedia`，请通过 Qt 安装器为所用 Qt 版本和 Kit 安装 Multimedia 组件。

构建目录请与源码目录分开；更换生成器或编译器时使用新的构建目录。

## 一键打包（Windows / MinGW）

在项目根目录打开 PowerShell，执行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\package.ps1
```

脚本会自动查找已有 CMake 构建缓存或 `PATH` 中的 Qt、MinGW，并依次完成：

1. 在独立的 `build-package` 目录中配置、编译 Release 版本。
2. 创建 `out/Tetris-时间戳` 发布文件夹。
3. 使用 `windeployqt --qmldir` 收集 Qt 库、QML 模块、插件和编译器运行库。
4. 复制 README、LICENSE，并生成 `out/Tetris-时间戳.zip`。

以后每次代码修改后，再执行同一条命令即可。编译目录会复用，每次发布文件夹和 ZIP 都是新的一份；`build-package` 和 `out` 已被 `.gitignore` 忽略。

### 第一次使用或换电脑

需要安装 MinGW 版 Qt（包含 Quick、QuickControls2、Multimedia）、CMake 和 Ninja，且 CMake、Ninja 可从终端运行。若自动查找不到 Qt / MinGW，可以手动指定一次安装路径：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\package.ps1 `
    -QtDir "D:\Qt6.6.1\6.6.1\mingw_64" `
    -MinGWDir "D:\Qt6.6.1\Tools\mingw1120_64"
```

请按本机安装位置调整路径。首次成功打包后，脚本可从 `build-package` 缓存中找到这套工具，后续通常无需重复指定。更换 Qt Kit 时，应使用新的构建缓存，避免混用不同编译器或 Qt 版本。

### 打包后检查

打开脚本末尾输出的发布目录，运行其中的 `apptetris-qml.exe`，检查界面、按键、图片和音效。发布前最好再在未安装 Qt 的电脑或 Windows 沙箱中测试。

将生成的 ZIP 发给别人，对方解压后运行其中的 EXE。需要保留整个发布目录及其子目录。图片和音效已作为 Qt 资源打包，不需要另行复制源码中的 `resources` 文件夹。

## 操作说明

| 按键 / 按钮 | 待机时 | 游戏中 |
| --- | --- | --- |
| `Space` / Drop | 开始游戏 | 当前方块直接落底并固定 |
| `←` / Left | 降低开局等级 | 向左移动 |
| `→` / Right | 提高开局等级 | 向右移动 |
| `↑` / Rotation | 增加初始行数 | 顺时针旋转 |
| `↓` / Down | 减少初始行数 | 向下移动 |
| `P` / Pause | 无操作 | 暂停 / 继续 |
| `S` / Sound | 切换音效开关 | 切换音效开关 |
| `R` / Reset | 播放重置动画 | 重置并返回待机 |

初始行数在 `0～10` 之间循环，开局等级在 `1～6` 之间循环。自动升级达到 6 级后保持不变。

### 速度与计分

| 等级 | 自动下降一格的间隔 |
| --- | --- |
| 1 | 800 ms |
| 2 | 650 ms |
| 3 | 500 ms |
| 4 | 370 ms |
| 5 | 250 ms |
| 6 | 160 ms |

当前等级按 `min(开局等级 + 累计消行数 / 20, 6)` 计算，其中除法为整数除法。

每固定一个方块获得 `10 + (当前等级 - 1) × 2` 分；一次消除 1、2、3、4 行，分别额外获得 100、300、700、1500 分。触发升级的方块按升级前的等级计分。

## 项目结构

```text
core/
  Board.h / Board.cpp              棋盘存储、格子读写和消行
  Piece.h / Piece.cpp              方块形状、坐标和旋转
  GameManager.h / GameManager.cpp  游戏流程、计时器、计分和音效
qml/
  Main.qml                         窗口、按钮、键盘事件及数据绑定
  GameBoard.qml                    棋盘显示，接收父组件传入的数据
  GameInfoPanel.qml                得分、等级、预览和时钟
  GameButton.qml                   圆形按钮
  Block.qml                        单个格子
  Dinologo.qml                     待机小恐龙动画
  BackgroundGenerator.qml         掌机背景图片生成工具
resources/
  images/                          运行时使用的图片
  sounds/                          运行时使用的六段独立 WAV 音效
  music/                           原始 WAV 文件和音效切分脚本
main.cpp                           应用入口和 C++ / QML 连接
CMakeLists.txt                     构建配置及资源声明
scripts/package.ps1                Windows / MinGW 一键打包脚本
```

## 资源维护

图片和独立音效通过 `qt_add_qml_module()` 的 `RESOURCES` 打包。新增运行时资源后，需要更新 `CMakeLists.txt` 并重新配置、构建。

### 重新切分音效

运行时所需音效已放在 `resources/sounds`，正常构建无需执行切分脚本。

如需重新生成，在项目根目录执行：

```powershell
python .\resources\music\split_music.py
Copy-Item -Path .\resources\music\sounds\*.wav -Destination .\resources\sounds\
```

当前脚本读取同目录的 `music.wav`，要求输入为 32 位 PCM WAV，并导出为 16 位 PCM WAV。脚本生成目录是 `resources/music/sounds`，需要复制到实际打包的 `resources/sounds`。前者作为中间产物被 Git 忽略，后者应随源码提交。

### 背景生成工具

`BackgroundGenerator.qml` 用于开发时生成背景，不是游戏的默认入口。单独运行该窗口后，按 `Ctrl+S` 可导出背景到 `resources/images/background.png`；保存路径相对于程序工作目录，因此应将工作目录设为项目根目录。

## 已知限制与待完善功能

- 最高分仅在本次进程内保留，并在游戏结束时更新；尚未实现存档、跨启动保存和中途重置时的纪录更新。
- 消行目前直接删除满行，尚未加入满行闪烁动画。
- 窗口失去焦点时只清除按键外观，尚未实现后台自动暂停。
- 暂停尚未完整覆盖方块锁定计时阶段，锁定期间可能继续完成消行和换块。
- 音效开关目前阻止后续播放，尚未立即静音已经播放中的音效。

## 参考与许可

界面、玩法和素材参考 [react-tetris](https://github.com/chvin/react-tetris)。原始音效的分段依据可见其 [music.js](https://github.com/chvin/react-tetris/blob/master/src/unit/music.js)。

本项目许可证为 **BSD 2-Clause**，详见 [LICENSE](LICENSE)。第三方素材的来源及许可应单独核对，不能仅依据本项目许可证推定其授权范围。
