# Harvard CS50x

[中文](./README.md) · English

Personal solutions for Harvard [CS50x](https://cs50.harvard.edu/x/), covering both less and more comfortable tracks. Notes live at [CS Five](https://csfive.netlify.app/cs50x/).

My 2022 attempt is archived on the [`2022`](https://github.com/csfive/CS50x/tree/2022) branch.

## Progress

| Week | Topic | Pset | Code | Status |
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

## Usage

Local builds/runs, `style50` / `check50` checks, Flask / static web previews, and submissions for C (`libcs50`), Python (`uv` `.venv`), SQL (`sqlite3`), and Web on macOS are handled by the root [`Makefile`](./Makefile).

Initial setup after cloning:

```bash
brew install libcs50   # C library (requires Xcode Command Line Tools)
uv sync                # Install Python 3.15.2 and dependencies into .venv from .python-version + pyproject.toml + uv.lock
```

Optional global CLI tools for `check50`, `style50`, and `submit50`:

```bash
uv tool install check50 --with cs50 --with flask-session --with pytz --with requests --with pip
uv tool install style50
uv tool install submit50
```

Common commands (run `make` for help):

```bash
make r <name> [args...]   # Run/preview (e.g. make r caesar 13, 6/cash, movies 5, homepage, finance)
make s <name>             # Run style50 style check
make c <name>             # Run check50 offline (-less/-more and 6/ mapped automatically)
make c <name> UPDATE=1    # Refresh checks online and run locally
make c <name> REMOTE=1    # Run remotely on CS50 (needed for valgrind)
make sub <name>           # Submit to CS50 (submit50)
make clean                # Remove compiled binaries, .dSYM bundles, __pycache__, and flask_session
```

## Resources

- [Course Home](https://cs50.harvard.edu/x/) · [Official GitHub](https://github.com/cs50)
- [CS50 Manual](https://manual.cs50.io/) · [CS50 Docs](https://cs50.readthedocs.io/)

Course materials by David J. Malan ([CC BY-NC-SA 4.0](https://cs50.harvard.edu/x/license/)). This repository contains personal solutions only.
