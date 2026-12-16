<h1 align="center">
  <img src="assets/freefall-logo-light.png" alt="Freefall" width="320">
</h1>

<p align="center"><b>Freefall 中文版：你说话，它来点。</b></p>

<p align="center"><a href="README.md">English</a> · 简体中文</p>

这是 [walidboulanouar/freefall](https://github.com/walidboulanouar/freefall) 的中文化分支。Freefall 是一个 macOS 上的语音 + 屏幕智能体：你用语音或文字告诉它要做什么，它看着你的屏幕，用鼠标和键盘替你操作。它可以接入 OpenAI、Anthropic、Google Gemini、OpenRouter，也可以使用你本机运行的模型（Ollama 等）。

## 中文版改了什么

- **界面中文化**：菜单栏弹出窗口、设置、首次运行引导、历史记录、确认提示、更新提示、错误和通知等界面文字都翻译成了简体中文；应用的开发区域设为 `zh_CN`，macOS 权限弹窗的说明也是中文。
- **默认中文语音和回答**：「设置 > 语音 > 语言」默认是“中文”。识别会按中文进行，模型也会用中文回答、标注和说明。
- **默认推荐支持中文的本地语音模型**：原版推荐的 Parakeet v3 只支持 25 种欧洲语言，不支持中文。中文版改为推荐 **Whisper Turbo**（支持中文，准确度高）；机器较旧可以选 Whisper Small。
- **中文即时命令**：下面这些短句不经过模型，在本机直接执行（同样经过安全检查）：
  - 滚动：`向下滚动`、`往上滑`、`向下滚动一点`、`往下滚 3 次`、`下一页`、`向上翻页`、`再来一次`、`再多一点`、`再翻一页`
  - 浏览器：`下一个标签页`、`上一个标签页`、`新标签页`、`刷新`、`返回`、`前进`、`查找`（这些只在浏览器中生效，与原版规则一致）
  - 通用：`放大`、`缩小`、`撤销`、`点击`、`双击`、`右键`、`打开微信`、`打开 Safari`、`输入“你好”`、`按 cmd+t`

  更长的句子（如“打开邮件然后回复 Anna”）照旧交给模型处理。
- **中文记忆**：开启“记住我最近的任务和偏好”后，`记住……`、`我喜欢……`、`我总是……`、`叫我……` 这类话会被记成偏好；含“密码”“密钥”“验证码”的内容不会被记住。
- 安全机制没有改动。原版的安全检查本来就识别中文的“发送、删除、购买、付款、支付、转账、登录、密码”等词，遇到这些操作会先询问你。

## 安装（从源码构建）

要求：macOS 14 或更高版本，Apple 芯片（不支持 Intel Mac）；需要命令行工具（`xcode-select --install`，不需要完整的 Xcode）和 Python 3.11+。想用本地语音识别，请用 Python 3.12 或 3.13。

```bash
git clone https://github.com/0xjonbar/freefall && cd freefall
git checkout zh-cn            # 中文版所在的分支
make app                      # 安装 Python“大脑”到 .venv，并构建 Freefall.app
open app/build/Freefall.app
```

> 注意：原版发布页上的 DMG 和一行安装命令装的是**英文原版**，不是这个中文版。

首次打开后，引导流程会请你：

1. 选择一个模型并粘贴 API 密钥（保存在登录钥匙串中）。没有密钥可以先选**演示**模型，它不联网、不点击任何东西。
2. 确认会发送哪些数据、发给谁。
3. 在系统设置中允许三项权限：辅助功能、屏幕录制、麦克风。
4. 选择语音模型：中文请选 **Whisper Turbo**（或 Whisper Small），也可以用云端识别。

之后按住 **⌃空格**（Control + 空格）说话即可。注意：如果你的 Mac 有多个输入法，macOS 默认也用 ⌃空格 切换输入法。Freefall 会提示冲突，你可以在「设置 > 快捷键」中换一个说话快捷键。

**随时按两下 Esc 可以停止一切。** 你一动鼠标，它也会停下。

## 关于更新

「设置 > 通用 > 每天检查一次更新」默认关闭。更新来自英文原版项目，安装后会覆盖这个中文版，所以建议保持关闭，需要时在这个仓库中拉取最新代码重新 `make app`。

## 与上游同步

```bash
git remote add upstream https://github.com/walidboulanouar/freefall
git fetch upstream
git merge upstream/main       # 有冲突时，保留中文文案
```

## 许可证

与原项目相同，使用 MIT 许可证。详见 [LICENSE](LICENSE)。原版英文说明见 [README.md](README.md)。
