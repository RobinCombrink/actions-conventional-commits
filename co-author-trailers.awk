{
    colon = index($0, ":")
    if (colon == 0) next
    key = substr($0, 1, colon - 1)
    sub(/[ \t\r]+$/, "", key)
    if (tolower(key) == "co-authored-by") print
}
