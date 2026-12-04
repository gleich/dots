function lab_backup --description 'Back up the lab VPS to iCloud'
    set -l dest ~/Library/Mobile\ Documents/com~apple~CloudDocs/Important/lab\ backups
    set -l name lab-(date +%Y-%m-%d_%H-%M-%S).tar.zst
    set -l tmp (mktemp -d)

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
            . ./boot/efi
        [ $? -le 1 ]
    ' >$tmp/$name
    and zstd -tq $tmp/$name
    if test $status -ne 0
        rm -rf $tmp
        echo "lab_backup: backup failed" >&2
        return 1
    end

    mkdir -p $dest
    mv $tmp/$name $dest/
    rm -rf $tmp

    set -l backups $dest/lab-*.tar.*
    for old in $backups[1..-6]
        rm $old
    end

    echo "Saved "(du -h $dest/$name | cut -f1)" backup to $dest/$name"
end
