# ==============================================================================
# wt — 极简 git worktree 管理工具（统一约定 <repo>/.worktree/<name>）
# 用法:
#   wt new <name> [base]   新建 worktree + 分支，自动拷贝 .env* 并 cd 进入
#   wt ls                  查看当前仓库所有 worktree
#   wt cd [name]           跳转到指定 worktree（不带参数回主仓库根目录）
#   wt rm <name>           删除 worktree 并尝试清理分支
# ==============================================================================
wt() {
  local cmd="${1:-ls}"
  shift 2>/dev/null || true

  local common_dir root
  common_dir=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || {
    echo "wt: not inside a git repository" >&2
    return 1
  }
  root="${common_dir%/.git}"

  case "$cmd" in
    new|add)
      local name="${1:-}"
      local base="${2:-HEAD}"
      if [[ -z "$name" ]]; then
        echo "usage: wt new <name> [base-ref]" >&2
        return 1
      fi
      local dir_name="${name//\//-}"
      local target="$root/.worktree/$dir_name"
      mkdir -p "$root/.worktree"

      if git -C "$root" show-ref --verify --quiet "refs/heads/$name"; then
        git -C "$root" worktree add "$target" "$name" || return 1
      else
        git -C "$root" worktree add -b "$name" "$target" "$base" || return 1
      fi

      # 自动把主仓库根目录下的未跟踪 .env* 拷贝到新 worktree（不覆盖已有文件）
      local env_file base_env
      for env_file in "$root"/.env*(N); do
        base_env="${env_file:t}"
        [[ -f "$env_file" && ! -e "$target/$base_env" ]] && cp "$env_file" "$target/$base_env"
      done

      cd "$target" || return 1
      echo "wt: ready at $target (branch: $name)"
      ;;

    ls|list)
      git -C "$root" worktree list
      ;;

    cd)
      local name="${1:-}"
      if [[ -z "$name" ]]; then
        cd "$root" || return 1
        return 0
      fi
      local dir_name="${name//\//-}"
      local target="$root/.worktree/$dir_name"
      if [[ -d "$target" ]]; then
        cd "$target" || return 1
      else
        echo "wt: worktree not found: $target" >&2
        return 1
      fi
      ;;

    rm|remove)
      local name="${1:-}"
      if [[ -z "$name" ]]; then
        echo "usage: wt rm <name>" >&2
        return 1
      fi
      local dir_name="${name//\//-}"
      local target="$root/.worktree/$dir_name"
      if [[ "$PWD" == "$target"* ]]; then
        cd "$root" || return 1
      fi
      git -C "$root" worktree remove "$target" || return 1
      git -C "$root" branch -d "$name" 2>/dev/null || echo "wt: worktree removed (branch '$name' kept because it has unmerged commits)"
      ;;

    *)
      echo "usage: wt <new|ls|cd|rm> [args]" >&2
      return 1
      ;;
  esac
}
