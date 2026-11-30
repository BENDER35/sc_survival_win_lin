#!/usr/bin/env bash
# Espejo Git seguro entre GitHub y GitLab.
#
# Empuja ramas y etiquetas sin --force. Si una referencia divergió, se niega a
# sobrescribirla y avisa. Los commits con [mirror-skip] no se replican.
#
# Uso:
#   GITLAB_TOKEN=xxx bash scripts/mirror.sh --to gitlab
#   GH_TOKEN=xxx      bash scripts/mirror.sh --to github
#   bash scripts/mirror.sh --to gitlab --verify
set -euo pipefail

TARGET=""
VERIFY=0

usage() {
  cat <<'EOF'
Uso: mirror.sh --to github|gitlab [--verify] [--help]

  --to github   Empuja desde el repositorio actual hacia GitHub (GH_TOKEN).
  --to gitlab   Empuja desde el repositorio actual hacia GitLab (GITLAB_TOKEN).
  --verify      Solo compara SHA de ramas/etiquetas; no escribe nada.
  --help        Muestra esta ayuda.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --to) TARGET="${2:-}"; shift 2 ;;
    --verify) VERIFY=1; shift ;;
    --help|-h) usage; exit 0 ;;
    *) printf '[error] opción desconocida: %s\n' "$1" >&2; usage; exit 2 ;;
  esac
done

case "$TARGET" in
  gitlab)
    : "${GITLAB_TOKEN:?Define GITLAB_TOKEN (secreto en GitHub) con permiso write_repository}"
    GITLAB_REPO="${GITLAB_REPO:-BENDER_5000/sc_survival_win_lin.git}"
    HOST="gitlab.com"
    REMOTE="https://${HOST}/${GITLAB_REPO}"
    AUTH_USER="oauth2"
    AUTH_SECRET="$GITLAB_TOKEN"
    ;;
  github)
    : "${GH_TOKEN:?Define GH_TOKEN (variable CI/CD en GitLab) con scope repo}"
    GITHUB_REPO="${GITHUB_REPO:-BENDER35/sc_survival_win_lin.git}"
    HOST="github.com"
    REMOTE="https://${HOST}/${GITHUB_REPO}"
    AUTH_USER="x-access-token"
    AUTH_SECRET="$GH_TOKEN"
    ;;
  *)
    usage
    exit 2
    ;;
esac

# GitLab exige Basic auth para git-receive-pack (push), no Bearer. Codificamos
# las credenciales en una cabecera para que el token no aparezca en la URL.
AUTH_B64="$(printf '%s:%s' "$AUTH_USER" "$AUTH_SECRET" | base64 | tr -d '\n')"
AUTH_HEADER="Authorization: Basic ${AUTH_B64}"
unset AUTH_SECRET AUTH_B64

export GIT_TERMINAL_PROMPT=0

# El token se pasa como cabecera HTTP: nunca aparece en la URL ni en los logs.
g() {
  git -c "http.https://${HOST}/.extraheader=${AUTH_HEADER}" \
      -c credential.helper= "$@"
}

printf '[info] origen: %s\n' "$(git remote get-url origin 2>/dev/null || echo '(local)')"
printf '[info] destino: %s\n' "$REMOTE"

# Traer todas las ramas del origen a refs/remotes/source/* sin tocar la checkout.
g fetch --quiet --prune origin \
  '+refs/heads/*:refs/remotes/source/*' \
  '+refs/tags/*:refs/tags/*'

# Traer el estado actual del destino para comparar antes de empujar.
g fetch --quiet --prune --no-tags "$REMOTE" \
  '+refs/heads/*:refs/remotes/target/*' || true

status=0
mismatches=0

ref_has_marker() {
  local sha="$1" msg
  msg="$(git log -1 --format=%B "$sha" 2>/dev/null || true)"
  [[ "$msg" == *'[mirror-skip]'* ]]
}

if [[ $VERIFY -eq 1 ]]; then
  printf '[info] modo verificación: comparando referencias...\n'
  while IFS= read -r ref; do
    branch="${ref#refs/remotes/source/}"
    target_ref="refs/remotes/target/$branch"
    src_sha="$(g rev-parse "$ref")"
    if g show-ref --verify --quiet "$target_ref"; then
      dst_sha="$(g rev-parse "$target_ref")"
      if [[ "$src_sha" == "$dst_sha" ]]; then
        printf '[ok]   rama %s (%s)\n' "$branch" "${src_sha:0:8}"
      else
        printf '[FAIL] rama %s: origen %s / destino %s\n' "$branch" "${src_sha:0:8}" "${dst_sha:0:8}"
        mismatches=$((mismatches + 1))
      fi
    else
      printf '[FAIL] rama %s no existe en el destino\n' "$branch"
      mismatches=$((mismatches + 1))
    fi
  done < <(git for-each-ref --format='%(refname)' refs/remotes/source/)

  while IFS= read -r ref; do
    tag="${ref#refs/tags/}"
    src_sha="$(g rev-parse "$ref")"
    dst_sha="$(g ls-remote --tags "$REMOTE" "refs/tags/$tag" | awk '{print $1}' | head -n1 || true)"
    if [[ "$src_sha" == "$dst_sha" ]]; then
      printf '[ok]   etiqueta %s (%s)\n' "$tag" "${src_sha:0:8}"
    else
      printf '[FAIL] etiqueta %s no está sincronizada\n' "$tag"
      mismatches=$((mismatches + 1))
    fi
  done < <(git for-each-ref --format='%(refname)' refs/tags/)

  if (( mismatches > 0 )); then
    printf '[error] %s referencia(s) desincronizada(s)\n' "$mismatches" >&2
    exit 1
  fi
  printf '[ok] espejo sincronizado\n'
  exit 0
fi

while IFS= read -r ref; do
  branch="${ref#refs/remotes/source/}"
  target_ref="refs/remotes/target/$branch"
  src_sha="$(g rev-parse "$ref")"

  if ref_has_marker "$src_sha"; then
    printf '[skip] %s contiene [mirror-skip]\n' "$branch"
    continue
  fi

  if g show-ref --verify --quiet "$target_ref"; then
    dst_sha="$(g rev-parse "$target_ref")"
    if [[ "$src_sha" == "$dst_sha" ]]; then
      printf '[skip] %s ya está sincronizada (%s)\n' "$branch" "${src_sha:0:8}"
      continue
    fi
    if ! git merge-base --is-ancestor "$dst_sha" "$src_sha"; then
      printf '[error] %s divergió; se rechaza force-push. Resuélvelo manualmente.\n' "$branch" >&2
      status=1
      continue
    fi
  fi

  printf '[push] rama %s -> %s\n' "$branch" "$TARGET"
  g push --quiet "$REMOTE" "$ref:refs/heads/$branch"
done < <(git for-each-ref --format='%(refname)' refs/remotes/source/)

while IFS= read -r ref; do
  tag="${ref#refs/tags/}"
  src_sha="$(g rev-parse "$ref")"
  dst_sha="$(g ls-remote --tags "$REMOTE" "refs/tags/$tag" | awk '{print $1}' | head -n1 || true)"

  if [[ "$src_sha" == "$dst_sha" ]]; then
    printf '[skip] etiqueta %s ya está sincronizada\n' "$tag"
    continue
  fi
  if [[ -n "$dst_sha" ]]; then
    printf '[error] la etiqueta %s ya existe en el destino con otro SHA; no se sobrescribe.\n' "$tag" >&2
    status=1
    continue
  fi
  printf '[push] etiqueta %s -> %s\n' "$tag" "$TARGET"
  g push --quiet "$REMOTE" "$ref:refs/tags/$tag"
done < <(git for-each-ref --format='%(refname)' refs/tags/)

if [[ $status -eq 0 ]]; then
  printf '[ok] espejo hacia %s actualizado\n' "$TARGET"
else
  printf '[error] el espejo hacia %s terminó con incidencias\n' "$TARGET" >&2
fi
exit "$status"
