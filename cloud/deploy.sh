#!/usr/bin/env bash
# Provision the locked ChipMind SSH execution toolchain on Ubuntu Server 26.04.
set -Eeuo pipefail

version=1.10.14
registry=docker.io/ericyexuanzhe/chipmind-toolchain
runtime_sha=e8cf453d53d4d6c5cab910a0d8189ad0b578fd67ba853e902bf43bee20e48ef3
orfs_id=sha256:ee88641037a1c8e3403203bdca2b6256bf44a7957fa26719c8463ba638d76f9d
simulation=chipmind/orfs-simulation:nangate45-v1
simulation_id=sha256:3d37842e9b5137ebcdc54f0d8a91d438fd40014b13977bb57912c9a372421777
install_root=/usr/local/lib/chipmind
docker_shim=/usr/local/bin/docker

usage() {
    echo 'Usage: sudo bash deploy.sh [--ssh-user LOGIN] [--version 1.10.14]'
}

fail() {
    echo "$*" >&2
    exit 1
}

ssh_user=
while (($#)); do
    case "$1" in
        --ssh-user)
            (($# >= 2)) || fail 'Missing SSH user'
            ssh_user=$2
            shift 2
            ;;
        --version) (($# >= 2)) || fail 'Missing version'; version=$2; shift 2 ;;
        --help|-h) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done

[[ $EUID == 0 ]] || fail 'Run with sudo to install host dependencies and load the local Docker images.'
source /etc/os-release
[[ $ID == ubuntu && $VERSION_ID == 26.04 && $(uname -m) == x86_64 ]] ||
    fail 'This toolchain requires Ubuntu 26.04 LTS on x86_64.'
if [[ -n $ssh_user ]]; then
    [[ $ssh_user =~ ^[a-z_][a-z0-9_-]*$ ]] || fail 'Specify an existing non-root SSH login.'
    uid=$(id -u -- "$ssh_user") || fail 'Specify an existing non-root SSH login.'
    [[ $uid != 0 ]] || fail 'Specify an existing non-root SSH login.'
fi
if [[ -e $docker_shim || -L $docker_shim ]]; then
    [[ -f $docker_shim && ! -L $docker_shim ]] && grep -Fxq '# ChipMind Toolchain Docker shim' "$docker_shim" ||
        fail "An unrelated Docker command already exists at $docker_shim."
fi

[[ $version == 1.10.14 ]] || fail 'Use the deploy script for the requested toolchain version.'

exec 9>/run/lock/chipmind-cloud-toolchain.lock
flock 9
export DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=l
packages=(ca-certificates openssl python3 libcrypt1 libffi8 libgmp10 libssl3t64 libyaml-0-2
    libqt5printsupport5t64 libqt5xml5t64 libqt5network5t64 libqt5svg5
    libqt5multimedia5 libqt5multimediawidgets5)
if ! command -v dockerd >/dev/null || [[ ! -x /usr/bin/docker ]]; then
    packages+=(docker.io)
fi
apt-get -q -o Acquire::Retries=3 update
apt-get -q -y -o Acquire::Retries=3 --no-install-recommends install "${packages[@]}"
systemctl enable --now docker.service

scratch=$(mktemp -d /var/tmp/chipmind-cloud.XXXXXXXX)
staged=
container=
cleanup() {
    if [[ -n $container ]]; then docker_local rm "$container" >/dev/null || true; fi
    rm -rf -- "$scratch"
    if [[ -n $staged ]]; then rm -rf -- "$staged"; fi
}
trap cleanup EXIT

docker_local() {
    env -u DOCKER_CONTEXT -u DOCKER_HOST /usr/bin/docker --host unix:///var/run/docker.sock "$@"
}

for digest in "$orfs_id" "$simulation_id"; do
    docker_local pull "$registry@$digest"
done
docker_local tag "$registry@$simulation_id" "$simulation"
bootstrap="$registry:sha256-$runtime_sha"
docker_local pull "$bootstrap"
# Use the pulled immutable ID for the copy, even if another process moves the tag.
bootstrap_id=$(docker_local image inspect --format '{{.Id}}' "$bootstrap")
container=$(docker_local create "$bootstrap_id" /unused)
docker_local cp "$container:/payload" "$scratch/ubuntu-runtime.tar"
printf '%s  %s\n' "$runtime_sha" "$scratch/ubuntu-runtime.tar" | sha256sum --check --status

install -d -m 755 "$install_root"
staged=$(mktemp -d "$install_root/.stage.XXXXXXXX")
tar --extract --file "$scratch/ubuntu-runtime.tar" --directory "$staged" --no-same-owner ./klayout
klayout=$staged/klayout
compat=$klayout/compat/usr
env QT_QPA_PLATFORM=offscreen LD_LIBRARY_PATH="$klayout:$compat/lib/x86_64-linux-gnu" \
    KLAYOUT_PYTHONHOME="$compat" RUBYLIB="$compat/lib/ruby/3.2.0:$compat/lib/x86_64-linux-gnu/ruby/3.2.0:$compat/lib/ruby/vendor_ruby" \
    "$klayout/klayout" -b -v

check_image() {
    [[ $(docker_local image inspect "$1" --format '{{.Id}} {{.Os}}/{{.Architecture}}') == "$2 linux/amd64" ]] ||
        fail "Unexpected image identity for $1"
}
check_image "$orfs_id" "$orfs_id"
check_image "$simulation" "$simulation_id"
docker_local run --rm --pull=never --network none --entrypoint bash "$orfs_id" -ec \
    'source /OpenROAD-flow-scripts/env.sh; yosys -V; openroad -version; test -s /OpenROAD-flow-scripts/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib; test -s /OpenROAD-flow-scripts/flow/platforms/nangate45/drc/FreePDK45.lydrc'
docker_local run --rm --pull=never --network none --entrypoint sh "$simulation_id" -ec 'iverilog -V >/dev/null 2>&1; vvp -V >/dev/null 2>&1'

target=$install_root/klayout-$version
link=$install_root/klayout
if [[ -e $link && ! -L $link ]]; then
    fail "The existing $link is a directory. Move it to a backup path before deploying."
fi
if [[ -e $target || -L $target ]]; then
    [[ -d $target && ! -L $target ]] && diff --recursive --no-dereference "$target" "$klayout" ||
        fail "The existing $target differs from the verified bundle."
else
    mv -T -- "$klayout" "$target"
fi
ln -s "klayout-$version" "$staged/link"
mv -Tf -- "$staged/link" "$link"

# Rootful Docker with all capabilities dropped cannot read a private bind mount
# as container UID 0. Match the SSH account only for the pinned ChipMind jobs.
cat > "$staged/docker" <<'DOCKER'
#!/usr/bin/env bash
# ChipMind Toolchain Docker shim
if [[ ${1:-} == run && $EUID != 0 ]]; then
    locked_image=false
    chipmind_run=false
    drops_capabilities=false
    explicit_user=false
    for arg in "$@"; do
        case "$arg" in
            sha256:ee88641037a1c8e3403203bdca2b6256bf44a7957fa26719c8463ba638d76f9d|chipmind/orfs-simulation:nangate45-v1) locked_image=true ;;
            *:/eda-container-watch.py:ro) chipmind_run=true ;;
            --cap-drop=ALL) drops_capabilities=true ;;
            --user|--user=*|-u|-u=*) explicit_user=true ;;
        esac
    done
    if $locked_image && $chipmind_run && $drops_capabilities && ! $explicit_user; then
        shift
        exec /usr/bin/docker run --user "$(id -u):$(id -g)" --env HOME=/tmp "$@"
    fi
fi
exec /usr/bin/docker "$@"
DOCKER
install -m 755 "$staged/docker" "$docker_shim"

if [[ -n $ssh_user ]]; then
    usermod -aG docker "$ssh_user"
    runuser -u "$ssh_user" -- env -u DOCKER_CONTEXT -u DOCKER_HOST \
        "$docker_shim" --host unix:///var/run/docker.sock image inspect "$orfs_id" >/dev/null
    home=$(getent passwd "$ssh_user" | cut -d: -f6)
    echo "Start a new SSH session as $ssh_user and use $home/chipmind-workspace as the remote workspace."
fi
echo "ChipMind Toolchain $version is ready. KLayout: $link"
