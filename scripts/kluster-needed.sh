#!/usr/bin/env sh
# Say whether the branch checked out changes anything the kluster deploy reads.
# Stories in progress share the kluster's few agent namespaces, so a story with
# nothing to deploy asks for none (I-0027). The rule that uses the answer is in
# design/conventions/work-management.md.
#
#   scripts/kluster-needed.sh
#
#   exit 0  a deploy is needed; the paths that call for it are listed
#   exit 1  no deploy is needed
#   exit 2  it could not tell
#
# It compares the working tree, committed or not, with the commit where the
# branch left the local main. It writes nothing. The deploy reads:
#
#   server/                    the signetd image's build context, with the Helm
#                              chart. Markdown and _test.go files are left out:
#                              the build puts neither into the image.
#   scripts/kluster-{env,build,deploy,teardown}.sh
#   kluster.yaml
#   system-flow.yaml           its kluster: block only
#
# It cannot see what an acceptance criterion needs: a criterion that only a
# running system can verify calls for a deploy whatever this answers.
set -eu

# Any exit before an answer is reached, a failing git command among them, is 2,
# so a failure never reads as "no deploy needed".
answer=2
trap 'exit "${answer}"' EXIT
trap 'exit 2' INT TERM

die() {
  echo "kluster-needed: $*" >&2
  exit 2
}

[ $# -eq 0 ] || die "takes no argument; usage: scripts/kluster-needed.sh"
cd "$(dirname "$0")/.."

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "$(pwd) is not a git checkout"
git rev-parse --verify -q refs/heads/main >/dev/null || die "there is no local main branch to compare with"
base="$(git merge-base refs/heads/main HEAD)" || die "HEAD shares no history with main"

# --no-renames lists a moved file at both ends, so one moved out of server/ counts.
tracked="$(git -c core.quotePath=false diff --name-only --no-renames "${base}" --)"
untracked="$(git -c core.quotePath=false ls-files --others --exclude-standard)"

# kluster_block — the top-level kluster: block of the manifest on stdin, without
# its blank and comment lines.
kluster_block() {
  awk '
    /^[[:space:]]*(#|$)/ { next }
    /^[^[:space:]]/ { in_block = /^kluster:/ }
    in_block
  '
}

# kluster_block_changed — whether the manifest's kluster: block differs from base.
kluster_block_changed() {
  before=""
  if git cat-file -e "${base}:system-flow.yaml" 2>/dev/null; then
    # set -e does not reach into a function an `if` calls.
    manifest="$(git show "${base}:system-flow.yaml")" || die "cannot read system-flow.yaml at ${base}"
    before="$(printf '%s\n' "${manifest}" | kluster_block)"
  fi
  after=""
  if [ -f system-flow.yaml ]; then
    after="$(kluster_block <system-flow.yaml)"
  fi
  [ "${before}" != "${after}" ]
}

needed=""
add() {
  needed="${needed}  $1
"
}

while IFS= read -r path; do
  case "${path}" in
    server/*.md | server/*_test.go) ;;
    server/* | kluster.yaml) add "${path}" ;;
    scripts/kluster-env.sh | scripts/kluster-build.sh) add "${path}" ;;
    scripts/kluster-deploy.sh | scripts/kluster-teardown.sh) add "${path}" ;;
    system-flow.yaml)
      if kluster_block_changed; then
        add "system-flow.yaml (kluster: block)"
      fi
      ;;
  esac
done <<EOF
${tracked}
${untracked}
EOF

if [ -n "${needed}" ]; then
  echo "kluster-needed: a deploy is needed; this branch changes what it reads:"
  printf '%s' "${needed}"
  answer=0
else
  echo "kluster-needed: no deploy needed; this branch changes nothing the deploy reads."
  echo "Ask for one only if an acceptance criterion needs a running system."
  answer=1
fi
exit "${answer}"
