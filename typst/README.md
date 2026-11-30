# Typst 中、英文 B5 排版

本目录提供两种单语印刷版，与 HTML 共用 `../images/` 的图片，无需其他项目目录或外部 Typst 包。

| 排版入口 | PDF | 页数 |
| --- | --- | --- |
| [chinese-b5.typ](chinese-b5.typ) | [中文 B5](../pdf/chinese-b5.pdf) | 126 |
| [english-b5.typ](english-b5.typ) | [英文 B5](../pdf/english-b5.pdf) | 143 |

## 编译

已在 Typst 0.15.1 上编译验证。须安装 Libertinus Serif、Noto Serif CJK SC（思源宋体）及 KaiTi（楷体）。PDF 已嵌入字体，阅读 PDF 无需安装。

在仓库根目录执行：

```bash
typst compile --root . typst/chinese-b5.typ pdf/chinese-b5.pdf
typst compile --root . typst/english-b5.typ pdf/english-b5.pdf
```

`--root` 必须包含 `images/` 与 `typst/`，不要仅指定 `typst/`。源文件里的路径均相对本仓库，无需原制作工作区。

## 编辑

- `chinese-b5.typ`、`english-b5.typ`：选择语言的入口。
- `book.typ`：封面、目录、诗歌、字体、字号、行距、译注、页眉页脚。
- `flow.typ`：按实际排版高度填充图旁文字，处理窄栏到全宽的续排。
- `book-data.json`：完整中英文正文、七节献诗、40 条译注、斜体与换行位置、图片锚点及比例。可按段落 ID 定位文本；修改英文时，应同步调整该段 `layout.italic` 和 `layout.line_breaks` 的字符区间。
- `../images/`：42 幅原版画及鼠尾诗 SVG。

## 版式

纸张为 ISO B5（176 × 250 mm），页边距内 23、外 21、上 22、下 21 mm。正文中英文均为 14 pt，英文行基线间距 21 pt、中文 25 pt，相邻段末行至下一段首行的基线间距 28 pt。每章首段也缩进。

中文诗歌用 KaiTi，英文诗歌用 Libertinus Serif Italic；单语诗节与右脚地址块整体居中，诗节内部左对齐。诗歌前后留白均为 14 pt。目录只列十二章，目录页无页码；献诗从罗马数字 i 开始，正文另从 1 开始。英文各章有数字序号。

封面文字最小字号为 14 pt。13 幅普通并排图按印刷页码奇右偶左，目标宽度为正文宽的 55%；独占图片目标宽度 80%，过高竖图等比缩小。22、40 号图使用正文全宽，并分别利用原图右下和右上的白区。英文同段文字从图旁接到图下时保持 21 pt 行距。

鼠尾诗使用矢量 SVG，字形为轮廓，可清晰缩放；该部分字形本身无法像普通正文一样搜索或选取。

HTML 文字内嵌在 `../index.html` 中，修改 Typst 数据不会自动改变 HTML；需要同时更新两个版本的相应内容。
