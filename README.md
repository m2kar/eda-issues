## GitHub Issue/PR 导出与转换

本目录下提供两个脚本，用于从 GitHub 仓库导出 Issue/PR，并将结果转为便于阅读的 Markdown。

---

## 一、导出 GitHub Issue/PR 为 JSONL

脚本：`issues/export_gh_issues.sh`

- **功能**：使用 `gh` CLI 调用 GitHub API，导出指定仓库的所有 Issue/PR（`state=all`），保存为 JSONL 文本。
- **输出格式**：每行  
  `number<TAB>{...完整 JSON...}`

### 依赖

- 已登录的 `gh`（`gh auth login`）
- `jq`

### 用法

在项目根目录执行：

```bash
bash issues/export_gh_issues.sh owner/repo 输出文件路径
```

示例：

```bash
bash issues/export_gh_issues.sh YosysHQ/yosys issues/yosys.jsonl
```

执行完成后，将在指定路径生成 JSONL 文件（如 `issues/yosys.jsonl`）。

---

## 二、将 JSONL 转换为 Markdown

脚本：`jsonl_to_md.sh`

- **功能**：读取由 `export_gh_issues.sh` 生成的 JSONL 文件，按 Issue/PR 的 `number` 生成对应的 Markdown 文件。
- **输出目录**：自动使用仓库名作为目录名，例如：
  - `REPO = YosysHQ/yosys` → 输出目录 `yosys/`
- **输出文件**：在该目录下生成一系列 `<number>.md`，每个文件对应一个 Issue/PR。

### 依赖

- `jq`

### 用法

在项目根目录执行：

```bash
bash jsonl_to_md.sh owner/repo path/to/issues.jsonl
```

示例：

```bash
# 先导出
bash issues/export_gh_issues.sh YosysHQ/yosys issues/yosys.jsonl

# 再转换为 Markdown
bash jsonl_to_md.sh YosysHQ/yosys issues/yosys.jsonl
```

执行完成后，将在 `yosys/` 目录下生成：

- 每个 Issue/PR 一个文件：`<number>.md`
- 文件内容包括：
  - 顶部 YAML Front Matter：`title, number, author, state, created_at, updated_at, url`
  - 一行 `# 标题`
  - 原始正文 `body`

