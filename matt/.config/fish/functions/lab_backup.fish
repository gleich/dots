function lab_backup --description 'Back up the lab VPS to iCloud'
    # Streams a compressed tar of the lab's root filesystem over ssh, checks that it
    # is intact, encrypts it with age, and moves it to iCloud. Keeps the newest 5.
    # Caches, the systemd journal, and docker registry images are left out.
    #
    # The public key below can only encrypt. The private key is in Bitwarden.
    # To restore on Linux, save the private key to a file and run:
    #   age -d -i <key file> <backup> | zstd -d |
    #       sudo tar -xpf - -C <target> --numeric-owner --acls --xattrs --xattrs-include="*"

    set -l dest ~/Library/Mobile\ Documents/com~apple~CloudDocs/Important/lab\ backups
    set -l name lab-(date +%Y-%m-%d_%H-%M-%S).tar.zst.age
    set -l recipient 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDQJjBzk6KdiyD8wUE8cnLNAWL5c2ZEZYHDieQM+chPQ'
    set -l tmp (mktemp -d)
    set -l archive $tmp/lab.tar.zst

    echo "Backing up lab..."
    ssh -p 2021 matt@lab.mattglei.ch '
        sudo nice -n 19 tar -cf - -C / \
            --use-compress-program="zstd -T0 --progress" \
            --one-file-system --numeric-owner --acls --xattrs --xattrs-include="*" \
            --warning=no-file-changed \
            --warning=no-file-removed \
            --warning=no-file-ignored \
            --exclude=./root/.vscode-server \
            --exclude=./home/matt/.cache \
            --exclude=./home/matt/.local/share/claude \
            --exclude=./var/cache/apt \
            --exclude="./var/log/journal/*" \
            --exclude="./mnt/registry/*" \
            . ./boot/efi
        [ $? -le 1 ]
    ' >$archive
    and zstd -tq $archive
    and age -r $recipient -o $tmp/$name $archive
    if test $status -ne 0
        rm -rf $tmp
        echo "lab_backup: backup failed" >&2
        return 1
    end

    mkdir -p $dest
    and mv $tmp/$name $dest/
    if test $status -ne 0
        echo "lab_backup: move failed, backup is still at $tmp/$name" >&2
        return 1
    end
    rm -rf $tmp

    set -l backups $dest/lab-*.tar.*
    for old in $backups[1..-6]
        rm $old
    end

    echo "Saved "(du -h $dest/$name | cut -f1)" backup to $dest/$name"
end
