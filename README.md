# 静默证词 · Silent Testimony

单机中文科幻推理游戏，面向 Windows x64 的 0.26.0 内测候选。102 节跨八卷，18 件支案。开发工程含剧透。此处按作者决定准备离线发布，尚未在 Steam 上架。

## 运行与构建

直接游玩请打开独立版目录中的 SilentTestimony.exe，同目录保留数据包、录制扩展和 Notices。二进制发行包单独存放，未塞进 Git 历史。打开 docs/初到望津.md 可读操作指南。

使用 Godot 4.8 stable Windows x64 和同版 Windows 导出模板。将编辑器所在目录加入 PATH，或将下列命令中的 godot 换成编辑器完整路径。建议在克隆的工作目录操作。无需重新生成小说、配乐或台词。导出过程使用 source 内已编译好的游戏数据。

    godot --headless --path source --import
    godot --path source
    godot --headless --path source --script ../tools/performance_check26.gd
    godot --headless --path source --script ../tools/footwork25.gd

若编辑器未解析项目外部的测试脚本，请给 --script 传入对应 .gd 文件的绝对路径。先新建 out 目录，再用 Godot 的项目导出界面选择 Windows Desktop，或运行以下 PowerShell 命令。

    $out = Join-Path (Get-Location) 'out\SilentTestimony.exe'
    godot --headless --path source --export-release "Windows Desktop" $out

请把 LICENSE-MIT.txt、CC-BY-NC-4.0.txt、许可范围.md、release/授权/Godot 下的声明、source/fonts 下四份字体许可和 CC0 文本放入发行包 Notices。录制扩展由本项目 tools/recorder 中的 C 源码构建。常规运行不录屏。重建扩展需要 Zig 0.13.0。录制用 FFmpeg，原画校验用 Python 3.12+ 与 Pillow，均非游玩依赖。发布前请独立核验版权、平台政策及生成内容披露事项。未启用 Steamworks。

## 脚本、演出与保存

剧情原始数据在 writing，运行版章节在 source/data/book。图像、音乐、字体和可选的智核提示语在 source 对应子目录。没有包含停用的演员试音。演出由 world/phrasing26.gd、acting.gd、performer.gd 和 framing25.gd 共同控制。口型时钟不写入存档，读档从静止表情开始，下句恢复说话。旧版存档保留原路径，详见 docs/工程与存档.md。

## 制作历史

默认分支 codex/release-0.26.0 是本次工程。codex/production 在同一提交之上增补可提供的手稿、过程记录、画面提示与审阅修改。历史版本提交从本机备份恢复，日期为归档日期。历史快照供追溯，运行请使用新版。外部模型、机器专用清理工具、个人会话、用户存档及未采用的合成声音没有进入公开工程。资产清单保留试音条目作为历史记录。机器相关工具在其它电脑上可能需调整目录。

## 许可

自有代码使用 MIT。自有剧情、美术、音频使用 CC BY-NC 4.0。第三方组件各循原许可。混合发行包的使用边界详见许可范围.md。