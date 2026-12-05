# 文献 PPT 可移植运行时

本目录补齐旧部署中缺失的外部文献 PPT 脚本，复用项目已有 PyMuPDF、Pillow 和 python-pptx 依赖。

`document_parser.py --input paper.pdf --output literature.evidence.json` 按原 PDF 页码提取正文块、可见嵌入图片和实际识别到的表格。图片输出到 JSON 同目录的 `.assets` 子目录。扫描 PDF 需先完成 OCR；矢量绘图会随正文保留，其完整图形可在原 PDF 中复核。

`ppt_builder.py --evidence literature.evidence.json --output report.pptx --slides 10` 生成 16:9 可编辑汇报。正文和表格可编辑，原图以图片嵌入；每页标注来源页码，完整分组证据保存在演讲者备注中。较长内容在可见页摘录，完整内容仍在备注和 JSON 中。

本版本为**证据提取式编排**：采用原文摘录和规则分组，沿用服务已有命令行接口；旧外部脚本的 AI 规划能力尚无可核对源码。`--focus` 按关键词优先安排原文证据；`--audience` 显示在封面。`--tone`、`--requirements` 保存到备注供后续编辑使用。`--language en` 调整导航标签为英文，原文证据保持原语言。指定页数为上限，有效证据较少时生成更少页数。

部署配置：

```dotenv
LITERATURE_PPT_RUNTIME_ROOT=/opt/zhiyan/backend/runtimes/literature-ppt
LITERATURE_PPT_PYTHON=/opt/zhiyan/.venv/bin/python
```

无需模型 API Key。内容来自上传的 PDF，文献结论以原文及人工复核为准。
