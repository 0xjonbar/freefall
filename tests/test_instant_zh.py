"""中文版：中文即时命令映射到同一套英文规则。"""

import pytest

from freefall.instant import from_chinese, match


@pytest.mark.parametrize(
    "zh,en",
    [
        ("向下滚动", "scroll down"),
        ("往上滑", "scroll up"),
        ("请向上滚动一点。", "scroll up a little"),
        ("往下滚 3 次", "scroll down 3"),
        ("下一页", "page down"),
        ("向上翻页", "page up"),
        ("下一个标签页", "next tab"),
        ("放大", "zoom in"),
        ("缩小", "zoom out"),
        ("刷新页面", "reload"),
        ("返回", "go back"),
        ("撤销", "undo"),
        ("双击", "double click"),
        ("右键", "right click"),
        ("再来一次", "again"),
        ("打开微信", "open 微信"),
        ("打开 Safari", "open Safari"),
        ("输入“你好”", 'type "你好"'),
        ("按 cmd+t", "press cmd+t"),
    ],
)
def test_short_chinese_commands(zh, en):
    assert from_chinese(zh) == en


@pytest.mark.parametrize(
    "text",
    ["帮我写一封邮件", "打开邮件并回复 Anna", "向下滚动然后点击发送", "scroll down", "", "删除这个文件"],
)
def test_tasks_and_english_are_not_rewritten(text):
    assert from_chinese(text) is None


def test_chinese_matches_like_english():
    assert match("向下滚动") == match("scroll down")
    assert match("打开微信").text == "微信"
    # 浏览器专用快捷键在非浏览器里同样不匹配
    assert match("刷新", app="Xcode") is None
    assert match("刷新", app="Safari").keys == ("cmd", "r")
    assert match("帮我把这个文件删了") is None
