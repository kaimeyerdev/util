#!/bin/bash

source_dir=$(dirname $0)
repo=

while [[ $# -gt 0 ]]; do
    case $1 in
        --repo)
            repo=$2
            shift 2
            ;;
        --action)
            action=$2
            shift 2
            ;;
        *)
            break
            ;;
    esac
done

if [ -z "$repo" ]; then
    echo "Usage: $0 --repo user/repo --action [clone|devcontainer|cmake]"
    exit 1
fi

dest_dir=$(readlink -f $source_dir/..)/$(basename $repo)

_clone() {
    if [ -d "$dest_dir" ]; then
        echo "Error: Destination directory '$dest_dir' already exists."
        exit 1
    fi

    repo_url=git@github-kmd:$repo.git
    git clone $repo_url $dest_dir
}

_devcontainer() {
    if [ -d "$dest_dir/.devcontainer" ]; then
        echo "Error: Destination directory '$dest_dir/.devcontainer' already exists."
        exit 1
    fi

    cp -r $source_dir/template/.devcontainer $dest_dir/.devcontainer
    devcontainer build $dest_dir
    devcontainer open $dest_dir
}

_cmake() {
    if [ ! -e "$dest_dir/CMakeLists.txt" ]; then
        cp $source_dir/template/CMakeLists.txt $dest_dir
        cp $source_dir/template/CMakePresets.json $dest_dir
        echo "build" >> $dest_dir/.gitignore
    fi
}

_reset() {
    needle=$(basename $repo)
    storage_root="$HOME/.config/Code/User/workspaceStorage"

    ws_storage=($(find "$storage_root" -name state.vscdb -print0 |
                while IFS= read -r -d '' db; do
                sqlite3 "$db" "SELECT 1 FROM ItemTable WHERE value LIKE '%$needle%' LIMIT 1;" | grep -q 1 && echo $(dirname "$db")
            done
    ))
    container=$(docker ps -aq --filter "label=devcontainer.local_folder=$dest_dir")
    images=($(docker image ls -q -f "reference=vsc-libfixmatrix*"))

    if [ ${#ws_storage[@]} -gt 0 ]; then
        rm -fr "${ws_storage[@]}"
    fi
    if [ -n "$container" ]; then
        docker rm -f $container
    fi
    if [ ${#images[@]} -gt 0 ]; then
        docker rmi -f "${images[@]}"
    fi
    git -C $dest_dir clean -xdf
}

_$action
