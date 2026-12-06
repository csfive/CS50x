# Harvard CS50x

中文 · [English](./README.en.md)

哈佛 [CS50x](https://cs50.harvard.edu/x/) 个人作业代码，less / more 题目全刷，配套笔记见 [CS Five](https://csfive.netlify.app/cs50x/)。

2022 年的旧记录归档在 [`2022`](https://github.com/csfive/CS50x/tree/2022) 分支。

## 进度

| 周 | 主题 | 作业 | 代码 | 状态 |
| --- | --- | --- | --- | --- |
| 0 | [Scratch](https://cs50.harvard.edu/x/weeks/0/) | [Pset 0](https://cs50.harvard.edu/x/psets/0/) | — | ⏭️ |
| 1 | [C](https://cs50.harvard.edu/x/weeks/1/) | [Pset 1](https://cs50.harvard.edu/x/psets/1/) | [01-c](./01-c) | ✅ |
| 2 | [Arrays](https://cs50.harvard.edu/x/weeks/2/) | [Pset 2](https://cs50.harvard.edu/x/psets/2/) | [02-arrays](./02-arrays) | ✅ |
| 3 | [Algorithms](https://cs50.harvard.edu/x/weeks/3/) | [Pset 3](https://cs50.harvard.edu/x/psets/3/) | [03-algorithms](./03-algorithms) | ✅ |
| 4 | [Memory](https://cs50.harvard.edu/x/weeks/4/) | [Pset 4](https://cs50.harvard.edu/x/psets/4/) | [04-memory](./04-memory) | ✅ |
| 5 | [Data Structures](https://cs50.harvard.edu/x/weeks/5/) | [Pset 5](https://cs50.harvard.edu/x/psets/5/) | [05-data-structures](./05-data-structures) | ✅ |
| 6 | [Python](https://cs50.harvard.edu/x/weeks/6/) | [Pset 6](https://cs50.harvard.edu/x/psets/6/) | [06-python](./06-python) | ✅ |
| 7 | [SQL](https://cs50.harvard.edu/x/weeks/7/) | [Pset 7](https://cs50.harvard.edu/x/psets/7/) | [07-sql](./07-sql) | ✅ |
| 8 | [HTML, CSS, JavaScript](https://cs50.harvard.edu/x/weeks/8/) | [Pset 8](https://cs50.harvard.edu/x/psets/8/) | [08-web](./08-web) | ✅ |
| 9 | [Flask](https://cs50.harvard.edu/x/weeks/9/) | [Pset 9](https://cs50.harvard.edu/x/psets/9/) | [09-flask](./09-flask) | ✅ |
| 10 | [The End](https://cs50.harvard.edu/x/weeks/10/) | — | — | ✅ |
| ✦ | [Final Project](https://cs50.harvard.edu/x/project/) | — | — | ⏸️ |

## 本地运行

macOS 本地通过根目录 [`Makefile`](./Makefile) 统一管理 C（Homebrew `libcs50`）、Python / Flask（`uv` `.venv`）、SQL（`sqlite3`）与静态网页预览的运行、自检与提交。

首次拉取后先准备环境：

```bash
brew install libcs50   # C 依赖库（需已安装 Xcode Command Line Tools）
uv sync                # 按 .python-version + pyproject.toml + uv.lock 安装 Python 3.15.2 与依赖到 .venv
```

如需本地跑 `check50` / `style50` / `submit50`，额外安装全局 CLI：

```bash
uv tool install check50 --with cs50 --with flask-session --with pytz --with requests --with pip
uv tool install style50
uv tool install submit50
```

常用命令（直接运行 `make` 查看帮助）：

```bash
make r <name> [args...]   # 运行/预览（例：make r caesar 13、make r 6/cash、make r movies 5、make r homepage、make r finance）
make s <name>             # 运行 style50 风格检查
make c <name>             # 离线运行 check50（-less/-more 与 6/ 自动映射）
make c <name> UPDATE=1    # 联网刷新用例库后运行
make c <name> REMOTE=1    # 上传云端运行（需要 valgrind 时使用）
make sub <name>           # 提交到 CS50（submit50）
make clean                # 清理编译产物、.dSYM、__pycache__ 与 flask_session
```

## 资源

- [课程主页](https://cs50.harvard.edu/x/) · [官方 GitHub](https://github.com/cs50)
- [CS50 Manual](https://manual.cs50.io/) · [CS50 Docs](https://cs50.readthedocs.io/)

课程材料由 David J. Malan 讲授，遵循 [CC BY-NC-SA 4.0](https://cs50.harvard.edu/x/license/)，本仓库仅含个人作业代码。
