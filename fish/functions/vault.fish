function vault --description 'Open/close the LUKS vault'
    set -l img  $HOME/.vault.img
    set -l name vault
    set -l mnt  $HOME/vault

    switch "$argv[1]"
        case open unlock
            test -e /dev/mapper/$name; or sudo cryptsetup open $img $name; or return 1
            mountpoint -q $mnt; or sudo mount /dev/mapper/$name $mnt; or return 1
            echo "unlocked -> $mnt"

        case close lock
            string match -q "$mnt*" $PWD; and cd $HOME
            while mountpoint -q $mnt
                sudo umount $mnt; or return 1
            end
            test -e /dev/mapper/$name; and sudo cryptsetup close $name; or true
            echo "locked"

        case status
            test -e /dev/mapper/$name; and echo "unlocked"; or echo "locked"
            mountpoint -q $mnt; and echo "mounted at $mnt"; or echo "not mounted"

        case '*'
            echo "usage: vault {open|close|status}"
            return 1
    end
end
