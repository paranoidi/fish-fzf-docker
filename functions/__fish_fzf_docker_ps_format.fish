function __fish_fzf_docker_ps_format --description "Format docker ps tab output: replace STATUS with emoji, align columns, output ID\tNAMES\tIMAGE\tDISPLAY"
    # Input (stdin): tab-separated docker ps data with a header line.
    # Expected columns: ID  NAMES  IMAGE  STATUS [PORTS]
    # Output: ID\tNAMES\tIMAGE\t<emoji> <aligned columns>
    awk -F'\t' '
BEGIN { w1 = 2; w2 = 5; w3 = 5 }
NR == 1 { has_ports = (NF >= 5); next }
{
    id[NR] = $1; nm[NR] = $2; im[NR] = $3; st[NR] = $4
    if (has_ports) pt[NR] = $5
    if (length($1) > w1) w1 = length($1)
    if (length($2) > w2) w2 = length($2)
    if (length($3) > w3) w3 = length($3)
    rmax = NR
}
END {
    if (has_ports)
        printf "ID\tNAMES\tIMAGE\t   %-" w1 "s  %-" w2 "s  %-" w3 "s  %s\n", "ID", "NAMES", "IMAGE", "PORTS"
    else
        printf "ID\tNAMES\tIMAGE\t   %-" w1 "s  %-" w2 "s  %s\n", "ID", "NAMES", "IMAGE"
    for (r = 2; r <= rmax; r++) {
        if      (st[r] ~ /^Up/)          e = "🟢"
        else if (st[r] ~ /^Exited/)      e = "⚫"
        else if (st[r] ~ /^Paused/)      e = "🟡"
        else if (st[r] ~ /^Restarting/)  e = "🟠"
        else if (st[r] ~ /^Dead/)        e = "🔴"
        else if (st[r] ~ /^Created/)     e = "🔵"
        else                             e = "🟡"
        if (has_ports) {
            vfmt = "%s\t%s\t%s\t" e " %-" w1 "s  %-" w2 "s  %-" w3 "s  %s\n"
            printf vfmt, id[r], nm[r], im[r], id[r], nm[r], im[r], pt[r]
        } else {
            vfmt = "%s\t%s\t%s\t" e " %-" w1 "s  %-" w2 "s  %s\n"
            printf vfmt, id[r], nm[r], im[r], id[r], nm[r], im[r]
        }
    }
}'
end
