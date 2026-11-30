# 爱丽丝梦游奇境记

《Alice’s Adventures in Wonderland》中英对照 HTML 电子书，以及中文、英文PDF版（B5）。

[开始阅读](index.html) · [中文 PDF](pdf/chinese-b5.pdf) · [English PDF](pdf/english-b5.pdf) · [Typst 排版源文件](typst/README.md)

HTML 收录卷首献诗、十二章全文、40 条译注与 42 幅约翰·坦尼尔版画。支持中英对照、仅中文、仅英文三种阅读模式，以及明暗主题、字号调整、插图开关和阅读位置保存。

桌面对照模式采用中文 41%、英文 59% 的栏宽，以接近两种语言的段落高度；手机端上下排列。作者与译者署名集中在书名页及版本说明，各章不重复标注。

## 文件

```text
index.html              电子书首页
pdf/
  chinese-b5.pdf        中文 B5，126 页
  english-b5.pdf        英文 B5，143 页
typst/
  chinese-b5.typ        中文排版入口
  english-b5.typ        英文排版入口
  book.typ              共用版式
  flow.typ              图文续排
  book-data.json        正文、献诗、译注和图片位置
  README.md             编译说明
images/
  00.jpg … 41.jpg       共用版画，00 为封面
  mouse-tail.svg        鼠尾诗矢量排版
.nojekyll               直接发布静态文件
```

`index.html` 是静态网站首页，也可在本地直接打开 `index.html` 阅读。样式、脚本已内嵌。

## 排版

两份 PDF 均为 ISO B5（176 × 250 mm），中英文正文 14 pt，英文行距 21 pt、中文 25 pt，段际基线 28 pt。中文诗歌采用楷体，英文诗歌采用斜体。目录页无页码，献诗从 i 开始，正文从 1 开始。PDF 已嵌入字体。

重新编译只需要本仓库中的源文件、图片、本机 Typst 和相应字体，详见 [Typst 编译说明](typst/README.md)。

## 版本与来源

- 原著：Lewis Carroll（刘易斯·卡罗尔），1865 年。
- 英文以 Princeton University Press 2015 年 150 周年版所收的 1897 年 Macmillan 定本为校订依据，参照 Project Gutenberg 电子文本，保留旧式拼写与标点。
- 中文：GPT-6.1-Sol 译；Grok-4.6、DeepSeek-v4.1-flash-1017 参与审校。主要参考日暮译本（人民邮电出版社，2018）及吴钧陶译本（安徽人民出版社，2013）。
- 版画：John Tenniel（约翰·坦尼尔），来自 [Alice-in-wonderland.net 插图集](https://www.alice-in-wonderland.net/resources/pictures/alices-adventures-in-wonderland/)。HTML 与 PDF 共用原图。

2026 年 11 月底制作。
