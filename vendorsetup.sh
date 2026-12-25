# Sourced by build/envsetup.sh. Keep setup state and traps out of the caller.
(
    cd "${T:-.}/vendor/google/gms" || exit 1

    verify() {
        printf '%s  %s\n' "$1" "$2" | sha256sum --check --status
    }

    assemble() (
        digest=$1
        count=$2
        dest=proprietary/product/$3

        set -- "$dest".part*
        [ "$#" -eq "$count" ] || exit 1
        i=0
        for part do
            [ "$part" = "$dest.part0$i" ] && [ -f "$part" ] || exit 1
            i=$((i + 1))
        done

        if [ -f "$dest" ] && verify "$digest" "$dest"; then
            exit 0
        fi

        tmp=$(mktemp "$dest.tmp.XXXXXX") || exit 1
        trap 'rm -f -- "$tmp"' EXIT
        trap 'exit 1' HUP INT TERM
        cat "$@" > "$tmp" &&
            verify "$digest" "$tmp" &&
            chmod 0644 "$tmp" &&
            mv -fT -- "$tmp" "$dest"
    )

    # source_vendorsetup can ignore a failure. Keep GMS builds blocked until a clean retry.
    while read -r digest count file; do
        if ! assemble "$digest" "$count" "$file"; then
            printf 'GMS: failed to assemble %s. Check the split files and rerun setup.\n' "$file" >&2
            touch .split-packages-failed
            exit 1
        fi
    done <<'PACKAGES'
1631f22820dce289d0bd52a0ca4c3744fca9c657429b5a015f19ae2f3174e7b5 2 apex/com.google.android.gmssystem.prodvic.apex
596aaba9c6a117f6759ce5a071365bd391ce2e117171484b756442c5a5e6c884 2 app/Gmail2/Gmail2.apk
c4fbf66233812941d0457533416db0d4801aeefad7db05eefcb31de1bf0dea0f 2 app/Maps/Maps.apk
4558ca110f24da721971ce5e7af647d6f4d23cd31bd590f84efeb3c0c81cee6a 2 app/Photos/Photos.apk
a2e9a287ce40537e672f4bd9a0b04df4ecdc45154fc21486634d3f5f1b60eb82 2 app/TrichromeLibrary64/TrichromeLibrary64.apk
ef0a58095b677879ff9164ff4a2bd03cbbd28e1734276d0ed7dd6fe171390d06 2 app/WebViewGoogle64/WebViewGoogle64.apk
5a01ddcac946098c594fb37a87802d3bda015535ed08ea98d8e0140c221c3e2a 2 priv-app/Messages/Messages.apk
cdbb848cd0b1e4d9be1aa607449b0bb6955f879a5f859197ca986132a1a78a81 2 priv-app/Phonesky/Phonesky.apk
edf7bcc2c818a529d19cb8c2316fc3c82fec08cd431a1d44c21f68de1085c5d3 3 priv-app/Velvet/Velvet.apk
PACKAGES
    rm -f -- .split-packages-failed
)
