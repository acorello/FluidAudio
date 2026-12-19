#!/usr/bin/env -S fish --no-config

cd (status dirname)/..; or exit 1

set -l repository (git remote get-url origin); or exit 1
# Do not embed HTTP credentials or URL parameters in a redistributable binary.
if string match --quiet --regex -- '^https?://' "$repository"
    set repository (string replace --regex -- '^(https?://)[^/]*@' '$1' "$repository")
    set repository (string replace --regex -- '[?#].*$' '' "$repository")
end

set -l commit (git rev-parse --verify HEAD); or exit 1
set -l release_tags (git tag --points-at "$commit" --list 'v[0-9]*' --sort=-version:refname); or exit 1
set -l changes (git status --porcelain --untracked-files=normal); or exit 1
set -l dirty false
if set -q changes[1]
    set dirty true
end

set -l temp_dir (mktemp -d); or exit 1
trap "rm -rf -- "(string escape -- "$temp_dir") EXIT
set -l plist "$temp_dir/Info.plist"

/usr/bin/plutil -create xml1 "$plist"; or exit 1
/usr/bin/plutil -insert FluidAudioSourceRepository -string "$repository" "$plist"; or exit 1
/usr/bin/plutil -insert FluidAudioSourceCommit -string "$commit" "$plist"; or exit 1
/usr/bin/plutil -insert FluidAudioSourceDirty -bool "$dirty" "$plist"; or exit 1
if set -q release_tags[1]
    /usr/bin/plutil -insert FluidAudioSourceTag -string "$release_tags[1]" "$plist"; or exit 1
end

swift build -c release --product fluidaudiocli \
    -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __info_plist -Xlinker "$plist"
