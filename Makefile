export C_INCLUDE_PATH := /opt/homebrew/include
export LIBRARY_PATH   := /opt/homebrew/lib
export PATH           := $(CURDIR)/.venv/bin:$(PATH)

CC      := clang
CFLAGS  := -fsanitize=signed-integer-overflow -fsanitize=undefined -fsanitize=address \
           -ferror-limit=1 -gdwarf-4 -ggdb3 -O0 -std=c23 -Wall -Werror -Wextra \
           -Wno-gnu-folding-constant -Wno-sign-compare -Wno-unused-parameter \
           -Wno-unused-variable -Wno-unused-but-set-variable -Wshadow
LDLIBS  := -lcs50
YEAR    ?= 2026

ACTIONS := b r s c sub build run style check submit
ifeq ($(filter $(firstword $(MAKECMDGOALS)),$(ACTIONS)),$(firstword $(MAKECMDGOALS)))
  NAME := $(word 2,$(MAKECMDGOALS))
  ifneq ($(NAME),)
    $(eval .PHONY: $(NAME))
    $(eval $(NAME):;@:)
  endif
  ifeq ($(filter $(firstword $(MAKECMDGOALS)),r run),$(firstword $(MAKECMDGOALS)))
    RUN_ARGS := $(wordlist 3,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
    $(foreach a,$(filter-out $(ACTIONS) $(NAME) help clean,$(sort $(RUN_ARGS))),$(eval .PHONY: $(a))$(eval $(a):;@:))
  endif
endif

DIR        := $(firstword $(wildcard $(NAME) $(if $(findstring /,$(NAME)),0$(subst /,-*/,$(NAME))) 0*-*/$(NAME)))
C_SRCS     := $(wildcard $(DIR)/*.c)
PY_SRCS    := $(wildcard $(DIR)/*.py)
SQL_SRCS   := $(wildcard $(DIR)/*.sql)
DB_FILE    := $(firstword $(wildcard $(DIR)/*.db))
FLASK_APP  := $(wildcard $(DIR)/app.py)
WEB_ENTRY  := $(wildcard $(DIR)/index.html)
SRC        := $(firstword $(C_SRCS) $(PY_SRCS))
BIN        := $(basename $(SRC))
BASE_NAME  := $(notdir $(patsubst %/,%,$(or $(DIR),$(NAME))))
RAW_SLUG   := $(subst -less,/less,$(subst -more,/more,$(BASE_NAME)))
IS_SENTIMENTAL := $(and $(findstring 06-python/,$(DIR)),$(filter-out dna,$(BASE_NAME)))
SLUG       := $(if $(S),$(S),$(if $(IS_SENTIMENTAL),sentimental/)$(RAW_SLUG))
CHECK_MODE = $(if $(REMOTE),,$(if $(UPDATE),--local,--offline))

.DEFAULT_GOAL := help
.PHONY: help b build r run s style c check sub submit clean

help:
	@echo "Usage:"
	@echo "  make r <name> [args...]   编译/运行（例：make r caesar 13；Week 6 加 6/；SQL 如 make r movies 5；Flask/Web 可传端口）"
	@echo "  make s <name>             运行 style50 风格检查"
	@echo "  make c <name>             离线运行 check50（-less/-more 与 6/ 自动映射）"
	@echo "  make c <name> UPDATE=1    联网刷新用例库后运行"
	@echo "  make c <name> REMOTE=1    上传云端运行（需要 valgrind 时使用）"
	@echo "  make sub <name>           提交到 CS50（submit50）"
	@echo "  make clean                清理编译产物、.dSYM 与 __pycache__"

b:
	@test -n "$(NAME)" || { echo "Usage: make r <name> (e.g. make r me)"; exit 1; }
	@test -n "$(DIR)" || { echo "Error: '$(NAME)' not found under $(NAME)/ or 0*-*/$(NAME)/"; exit 1; }
	@if [ -f "$(DIR)/Makefile" ]; then $(MAKE) -C "$(DIR)"; \
	elif [ -n "$(C_SRCS)" ]; then $(CC) $(CFLAGS) $(firstword $(C_SRCS)) -o $(BIN) $(LDLIBS); \
	elif [ -n "$(PY_SRCS)" ]; then python3 -c "import ast, sys; [ast.parse(open(f).read(), f) for f in sys.argv[1:]]" $(PY_SRCS); \
	elif [ -n "$(DB_FILE)$(SQL_SRCS)$(WEB_ENTRY)" ]; then true; \
	else echo "Error: no .c, .py, .sql, or index.html found in $(DIR)"; exit 1; fi

build: b

r: b
	@if [ -n "$(C_SRCS)" ]; then ./$(BIN)$(if $(RUN_ARGS), $(RUN_ARGS))$(if $(ARGS), $(ARGS)); \
	elif [ -n "$(FLASK_APP)" ]; then cd $(DIR) && flask --debug run --host 127.0.0.1 --port $(or $(firstword $(RUN_ARGS) $(ARGS)),8000); \
	elif [ -n "$(PY_SRCS)" ]; then cd $(DIR) && python3 $(notdir $(firstword $(PY_SRCS)))$(if $(RUN_ARGS), $(RUN_ARGS))$(if $(ARGS), $(ARGS)); \
	elif [ -n "$(DB_FILE)$(SQL_SRCS)" ]; then cd $(DIR) && if [ -n "$(strip $(RUN_ARGS) $(ARGS))" ]; then \
		f="$(firstword $(RUN_ARGS) $(ARGS))"; \
		[ -f "$$f" ] || f="$${f%.sql}.sql"; \
		sqlite3 -box $(notdir $(DB_FILE)) < "$$f"; \
	else \
		sqlite3 -box $(notdir $(DB_FILE)); \
	fi; \
	else cd $(DIR) && python3 -m http.server -b 127.0.0.1 $(or $(firstword $(RUN_ARGS) $(ARGS)),8000); fi

run: r

s:
	@test -n "$(NAME)" || { echo "Usage: make s <name> (e.g. make s me)"; exit 1; }
	@test -n "$(DIR)" || { echo "Error: '$(NAME)' not found under $(NAME)/ or 0*-*/$(NAME)/"; exit 1; }
	style50 $(C_SRCS) $(PY_SRCS) $(SQL_SRCS)

style: s

c:
	@test -n "$(NAME)" || { echo "Usage: make c <name> (e.g. make c me)"; exit 1; }
	@test -n "$(DIR)" || { echo "Error: '$(NAME)' not found under $(NAME)/ or 0*-*/$(NAME)/"; exit 1; }
	cd $(DIR) && check50 $(CHECK_MODE) cs50/problems/$(YEAR)/x/$(SLUG)

check: c

sub:
	@test -n "$(NAME)" || { echo "Usage: make sub <name> (e.g. make sub me)"; exit 1; }
	@test -n "$(DIR)" || { echo "Error: '$(NAME)' not found under $(NAME)/ or 0*-*/$(NAME)/"; exit 1; }
	cd $(DIR) && submit50 cs50/problems/$(YEAR)/x/$(SLUG)

submit: sub

clean:
	@find . -maxdepth 4 -name '*.c' -exec sh -c 'for f; do rm -f "$${f%.c}"; rm -rf "$${f%.c}.dSYM"; done' _ {} +
	@find . -maxdepth 4 -type d -name '__pycache__' -exec rm -rf {} +
	@find . -maxdepth 4 -type d -name 'flask_session' -exec rm -rf {} +
	@find . -maxdepth 4 -name '*.pyc' -delete
