# Windows 实机直录

适用 Godot 4.8 stable x64。工程内的 TestimonyFilm.x86_64.dll 按同版本 MovieWriter 接口编译，只在本机录制进程传入一次性令牌时注册。普通启动没有开启录制的菜单，模块不会访问用户桌面、其他应用、麦克风或网络。播放器所见的鼠标轨迹来自游戏自己的输入回放，逐条经过 Viewport.push_input。制作端使用单独的测试档案。

## 工程内文件

- source/stream.gdextension 与 tools/recorder/stream.gdextension 内容相同。扩展在游戏启动时加载，随 Windows 导出物一起分发。保留同目录的 EXE、PCK 和 DLL。
- source/TestimonyFilm.x86_64.dll 是已编译版本。工具链使用 Windows x64 Zig 0.13.0 随附的 C 编译器，头文件由相同 Godot 4.8 编辑器导出。依赖按各自许可使用，工程不含完整编译器。
- 如需从 C 源重建，在工程根目录用 PowerShell 7 调用下方命令。输出至独立的新目录。核对版本、导出表和试录后，再把选用的 DLL 置入 source 并重新导出两包。同源校验以本次输入和实际导出文件为准。

```powershell
& .\tools\recorder\build.ps1 -Zig 'D:\tools\zig-0.13.0\zig.exe'
```

## 录制和验证

制作端需要 Python 3.12，tools/footage.py 给出本机 FFmpeg 路径。请使用带 libx264 和 FLAC 的版本。tools/movie_pipe.py 以 1920 × 1080、30 fps 从发行版内的 MovieWriter 读取 RGB8 或 RGBA8 帧，以及 48 kHz 双声道有符号 32 位混音。每帧正好附 1600 个立体声样本。管道使用系统本地随机名，只接受本次启动的游戏进程。普通玩家不需要任何制作工具。

调用前确认制作目录有可用空间。每次试录和正式录制使用新的英文数字名称。命令行直接运行 movie_pipe.py 只做独立小工程的录制器开发试验。正式演示用 tools/capture_edition.py 复核发行目录摘要，从 Windows 游戏启动，不加载替代工程或演示用游戏脚本。连续演示从标题画面正常开始。单独录制的章节可以读一份隔离的游戏档案，入口会写入启动记录。

- capture/场次名/launch.json 保存逐项启动参数，writer.json 记录录制器及编码工具的摘要。
- encoded/stream.json 记录连续帧数、画布格式、原始画面与声音摘要、视频流与无损声音文件摘要。像素摘要指编码前的游戏画面，H.264 是有损编码，二者不可拿来逐字节互验。
- 封装时核对无损音轨解码摘要、画面序号、操作轨迹、游戏版本、章末状态与日志。成片内的视频复用已编码的 H.264，音轨压为 AAC。章节来自界面事件帧。全部解码后核对帧数和声音。
- 两种影片要分开标识。连续演示保留画面原顺序和节奏。宣传剪辑的起止点、字幕和音乐处理另记。固定帧输出不能作为实测硬件帧率。录制器中断、输入失败或未抵达预期终点的文件不列入成片。

录制代码属于本项目。Godot 许可与第三方说明见发行包 Notices 和工程 release/授权/Godot。
