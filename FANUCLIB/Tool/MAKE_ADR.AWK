BEGIN {
    adr = strtonum("0x50000000") + strtonum("0x" ARGV[1])
    printf("%c%c%c%c", rshift(adr,24), and(rshift(adr,16),255), and(rshift(adr,8),255), and(adr,255))
    exit
}
