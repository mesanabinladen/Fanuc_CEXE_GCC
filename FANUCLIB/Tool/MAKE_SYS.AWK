$2 ~ /^\.(ver_data|romheada2|romheada3|cexe_env|jmp_table|romfoot|comm_end|dram_end)$/ {
    sec = $2
    sz  = $3
    off = substr($4, 2)
    fn  = substr(sec, 2) ".bn1"
    printf("%s -O binary --only-section=%s %s %s\n", ENVIRON["OBJCOPY"], sec, ENVIRON["BASE_ELF"], fn)
    printf("%s cexe.bn1 %s %s 0 %s\n", ENVIRON["BMG"], off, fn, sz)
}
