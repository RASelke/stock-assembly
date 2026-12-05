.intel_syntax noprefix

# StockScope - coleta CSV via Python; analise, SVG e HTML em Assembly
# GNU Assembler (GAS), x86-64 Linux, sintaxe Intel.
# O Assembly le o CSV, calcula os indicadores e gera SVG/HTML.

.section .rodata
mode_r:             .asciz "r"
mode_w:             .asciz "w"
usage_msg:          .asciz "Uso interno: ./stockscope <arquivo.csv> <TICKER>\nExemplo: ./stockscope data/historico.csv PETR4.SA"
open_error_msg:     .asciz "Erro: nao foi possivel abrir o CSV."
empty_error_msg:    .asciz "Erro: o CSV nao contem registros validos."
limit_error_msg:    .asciz "Erro: limite de 2000 registros excedido."
output_error_msg:   .asciz "Erro: nao foi possivel criar os arquivos em output/."
completed_msg:      .asciz "Concluido! Grafico e dashboard gerados em output/."

fmt_s:              .asciz "%s"
fmt_money:          .asciz "R$ %ld,%02ld"
fmt_percent:        .asciz "%s%ld.%02ld%%"
fmt_html_ticker:    .asciz "<h1>%s</h1>\n"
fmt_html_period:    .asciz "<p class=\"period\">%s ate %s</p>\n"
fmt_svg_point:      .asciz "%ld,%ld "
fmt_svg_max:        .asciz "<text x=\"62\" y=\"30\" class=\"axis\">Maximo: R$ %ld,%02ld</text>\n"
fmt_svg_min:        .asciz "<text x=\"62\" y=\"385\" class=\"axis\">Minimo: R$ %ld,%02ld</text>\n"
fmt_html_volume:    .asciz "<p class=\"value\">%ld</p><p class=\"label\">Volume medio</p></article>\n"

svg_path:           .asciz "output/grafico.svg"
html_path:          .asciz "output/dashboard.html"

percent_plus:       .asciz ""
percent_minus:      .asciz "-"

svg_header: .asciz "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1100\" height=\"430\" viewBox=\"0 0 1100 430\">\n<defs><linearGradient id=\"area\" x1=\"0\" y1=\"0\" x2=\"0\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#16a34a\" stop-opacity=\".28\"/><stop offset=\"100%\" stop-color=\"#16a34a\" stop-opacity=\"0\"/></linearGradient></defs>\n<rect width=\"1100\" height=\"430\" rx=\"18\" fill=\"#101827\"/>\n<style>.axis{fill:#91a0b5;font-family:Arial,sans-serif;font-size:14px}</style>\n<g stroke=\"#344256\" stroke-dasharray=\"5 7\" opacity=\".7\">\n<line x1=\"60\" y1=\"70\" x2=\"1040\" y2=\"70\"/><line x1=\"60\" y1=\"150\" x2=\"1040\" y2=\"150\"/><line x1=\"60\" y1=\"230\" x2=\"1040\" y2=\"230\"/><line x1=\"60\" y1=\"310\" x2=\"1040\" y2=\"310\"/>\n</g>\n<text x=\"60\" y=\"410\" fill=\"#91a0b5\" font-family=\"Arial\" font-size=\"13\">Data inicial</text><text x=\"1040\" y=\"410\" text-anchor=\"end\" fill=\"#91a0b5\" font-family=\"Arial\" font-size=\"13\">Data final</text>\n"
svg_poly_start:     .asciz "<polyline fill=\"none\" stroke=\"#34d399\" stroke-width=\"3.5\" stroke-linecap=\"round\" stroke-linejoin=\"round\" points=\""
svg_poly_end:       .asciz "\"/>\n</svg>\n"

html_header: .asciz "<!doctype html>\n<html lang=\"pt-BR\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><title>StockScope</title><style>\n:root{color-scheme:dark}*{box-sizing:border-box}body{margin:0;background:#0b1220;color:#e5edf7;font:15px/1.5 system-ui, sans-serif}.wrap{max-width:1180px;margin:0 auto;padding:34px 22px}.top{display:flex;justify-content:space-between;align-items:center;gap:20px}.brand{color:#6ee7b7;font-weight:800;letter-spacing:.16em;font-size:12px}.period,.muted,.label{color:#91a0b5}.panel,.card{background:#121d2e;border:1px solid #26364c;border-radius:16px}.panel{padding:18px;margin:22px 0}.panel img{display:block;width:100%;height:auto}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:13px}.card{padding:17px}.value{font-size:23px;font-weight:750;margin:5px 0 0}.label{font-size:12px;margin:0}.up{color:#6ee7b7}.down{color:#fda4af}h1{font-size:32px;margin:4px 0}.foot{margin-top:25px;color:#718096;font-size:12px}@media(max-width:600px){.wrap{padding:22px 14px}.top{align-items:flex-start;flex-direction:column}}\n</style></head><body><main class=\"wrap\"><div class=\"top\"><div><div class=\"brand\">STOCKSCOPE / ASSEMBLY ANALYTICS</div>"
html_after_title: .asciz "</div><div class=\"muted\">Analise historica • dados diarios</div></div><section class=\"panel\"><h2>Historico de fechamento</h2><img src=\"grafico.svg\" alt=\"Grafico historico de precos\"></section><section class=\"grid\">\n"
html_card_close: .asciz "<article class=\"card\"><p class=\"label\">Ultimo fechamento</p><p class=\"value\">"
html_card_average: .asciz "</p></article><article class=\"card\"><p class=\"label\">Preco medio</p><p class=\"value\">"
html_card_max: .asciz "</p></article><article class=\"card\"><p class=\"label\">Maior fechamento</p><p class=\"value\">"
html_card_min: .asciz "</p></article><article class=\"card\"><p class=\"label\">Menor fechamento</p><p class=\"value\">"
html_card_return: .asciz "</p></article><article class=\"card\"><p class=\"label\">Retorno total</p><p class=\"value\">"
html_card_ma7: .asciz "</p></article><article class=\"card\"><p class=\"label\">Media movel (7 pregoes)</p><p class=\"value\">"
html_card_ma21: .asciz "</p></article><article class=\"card\"><p class=\"label\">Media movel (21 pregoes)</p><p class=\"value\">"
html_card_volatility: .asciz "</p></article><article class=\"card\"><p class=\"label\">Volatilidade diaria (desvio padrao)</p><p class=\"value\">"
html_card_best: .asciz "</p></article><article class=\"card\"><p class=\"label\">Melhor variacao diaria</p><p class=\"value up\">"
html_card_worst: .asciz "</p></article><article class=\"card\"><p class=\"label\">Pior variacao diaria</p><p class=\"value down\">"
html_card_volume: .asciz "</p></article><article class=\"card\">"
html_end: .asciz "</section><p class=\"foot\">Gerado por StockScope. Os calculos estatisticos e o grafico foram produzidos pelo programa Assembly x86-64. Material educativo; nao constitui recomendacao de investimento.</p></main></body></html>\n"


.section .bss
.align 16
csv_ptr:       .skip 8
ticker_ptr:    .skip 8
linebuf:       .skip 8192
dates:         .skip 32000       # 2000 x 16 bytes
closes:        .skip 16000       # 2000 x 8 bytes
volumes:       .skip 16000
n_records:     .skip 8
min_close:     .skip 8
max_close:     .skip 8
avg_close:     .skip 8
avg_volume:    .skip 8
last_close:    .skip 8
total_return:  .skip 8
ma7_value:     .skip 8
ma21_value:    .skip 8
avg_daily:     .skip 8
best_daily:    .skip 8
worst_daily:   .skip 8
volatility:    .skip 8
io_byte:       .skip 1
num_buf:       .skip 32

.section .text
.global _start
.global main
.type _start, @function
.type main, @function

# Macros expandidas pelo montador: não geram chamadas para funções. Cada
# operação de arquivo e saída termina diretamente em uma syscall do Linux.
.macro OPEN_FILE
    cmp byte ptr [rsi], 'w'
    je .Lopen_write\@
    xor esi, esi                # O_RDONLY
    xor edx, edx
    jmp .Lopen_now\@
.Lopen_write\@:
    mov esi, 577                # O_WRONLY | O_CREAT | O_TRUNC
    mov edx, 420                # 0644
.Lopen_now\@:
    mov eax, 2                  # sys_open
    syscall
    test rax, rax
    jns .Lopen_ok\@
    xor eax, eax
    jmp .Lopen_done\@
.Lopen_ok\@:
    add rax, 3                  # zero permanece reservado para erro
.Lopen_done\@:
.endm

.macro CLOSE_FILE
    sub rdi, 3
    mov eax, 3                  # sys_close
    syscall
.endm

# rdi=buffer, rsi=tamanho, rdx=descritor codificado; rax=buffer ou zero.
.macro READ_LINE
    mov r8, rdi
    mov r10, rdx
    sub r10, 3
    dec rsi
    push rsi
    xor r9d, r9d
    js .Lread_empty\@
.Lread_loop\@:
    mov rdi, r10
    lea rsi, [rip + io_byte]
    mov edx, 1
    xor eax, eax                # sys_read
    syscall
    test rax, rax
    jle .Lread_finish\@
    mov al, byte ptr [rip + io_byte]
    mov byte ptr [r8 + r9], al
    inc r9
    cmp al, 10
    je .Lread_finish\@
    cmp r9, qword ptr [rsp]
    jb .Lread_loop\@
.Lread_finish\@:
    test r9, r9
    jz .Lread_empty\@
    mov byte ptr [r8 + r9], 0
    mov rax, r8
    jmp .Lread_done\@
.Lread_empty\@:
    xor eax, eax
.Lread_done\@:
    add rsp, 8
.endm

# rdi=descritor codificado, rsi=buffer, rdx=tamanho.
.macro WRITE_BYTES
    sub rdi, 3
.Lwrite_loop\@:
    test rdx, rdx
    jz .Lwrite_done\@
    mov eax, 1                  # sys_write
    syscall
    test rax, rax
    jle .Lwrite_done\@
    add rsi, rax
    sub rdx, rax
    jmp .Lwrite_loop\@
.Lwrite_done\@:
.endm

# rdi=texto terminado em zero, rsi=descritor codificado.
.macro WRITE_TEXT
    mov r8, rdi
    xor edx, edx
.Ltext_len\@:
    cmp byte ptr [r8 + rdx], 0
    je .Ltext_write\@
    inc rdx
    jmp .Ltext_len\@
.Ltext_write\@:
    mov rdi, rsi
    mov rsi, r8
    WRITE_BYTES
.endm

# rdi=descritor codificado, sil=caractere.
.macro WRITE_CHAR
    mov byte ptr [rip + io_byte], sil
    lea rsi, [rip + io_byte]
    mov edx, 1
    WRITE_BYTES
.endm

# rdi=descritor codificado, rsi=valor, rdx=largura mínima.
.macro WRITE_UINT
    lea r8, [rip + num_buf + 31]
    xor ecx, ecx
    mov rax, rsi
    mov r9, rdx
    test rax, rax
    jnz .Luint_digits\@
    dec r8
    mov byte ptr [r8], '0'
    inc ecx
    jmp .Luint_pad\@
.Luint_digits\@:
    mov r10, 10
.Luint_loop\@:
    xor edx, edx
    div r10
    add dl, '0'
    dec r8
    mov byte ptr [r8], dl
    inc ecx
    test rax, rax
    jnz .Luint_loop\@
.Luint_pad\@:
    cmp rcx, r9
    jae .Luint_write\@
    dec r8
    mov byte ptr [r8], '0'
    inc ecx
    jmp .Luint_pad\@
.Luint_write\@:
    mov rsi, r8
    mov rdx, rcx
    WRITE_BYTES
.endm

# rdi=descritor, rsi=formato, rdx/rcx/r8=valores. Suporta %s, %ld, %02ld e %%.
.macro WRITE_FORMAT
    push rbx
    push r12
    push r13
    push r14
    push r15
    push r8
    mov r12, rdi
    mov r13, rsi
    mov rbx, rdx
    mov r15, rcx
    xor r14d, r14d
.Lformat_loop\@:
    mov al, byte ptr [r13]
    test al, al
    jz .Lformat_done\@
    inc r13
    cmp al, '%'
    je .Lformat_percent\@
    mov rdi, r12
    mov sil, al
    WRITE_CHAR
    jmp .Lformat_loop\@
.Lformat_percent\@:
    mov dl, byte ptr [r13]
    inc r13
    cmp dl, '%'
    je .Lformat_literal_percent\@
    xor r9d, r9d
    cmp dl, '0'
    jne .Lformat_conversion\@
    mov r9d, 2
    inc r13
    mov dl, byte ptr [r13]
    inc r13
.Lformat_conversion\@:
    cmp dl, 's'
    je .Lformat_select\@
    cmp dl, 'l'
    jne .Lformat_loop\@
    mov dl, byte ptr [r13]
    inc r13
.Lformat_select\@:
    cmp r14d, 0
    jne .Lformat_arg2\@
    mov rsi, rbx
    jmp .Lformat_arg_ready\@
.Lformat_arg2\@:
    cmp r14d, 1
    jne .Lformat_arg3\@
    mov rsi, r15
    jmp .Lformat_arg_ready\@
.Lformat_arg3\@:
    mov rsi, qword ptr [rsp]
.Lformat_arg_ready\@:
    inc r14d
    cmp dl, 's'
    je .Lformat_string\@
    cmp dl, 'd'
    jne .Lformat_loop\@
    mov rdi, r12
    mov rdx, r9
    WRITE_UINT
    jmp .Lformat_loop\@
.Lformat_string\@:
    mov rdi, rsi
    mov rsi, r12
    WRITE_TEXT
    jmp .Lformat_loop\@
.Lformat_literal_percent\@:
    mov rdi, r12
    mov sil, '%'
    WRITE_CHAR
    jmp .Lformat_loop\@
.Lformat_done\@:
    pop r8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
.endm

.macro WRITE_MONEY
    mov rax, rsi
    xor edx, edx
    mov ecx, 100
    div rcx
    mov r8, rdx
    mov rdx, rax
    mov rcx, r8
    lea rsi, [rip + fmt_money]
    WRITE_FORMAT
.endm

.macro WRITE_PERCENT
    lea r10, [rip + percent_plus]
    test rsi, rsi
    jns .Lpercent_abs\@
    neg rsi
    lea r10, [rip + percent_minus]
.Lpercent_abs\@:
    mov rax, rsi
    xor edx, edx
    mov ecx, 100
    div rcx
    mov r8, rdx
    mov rdx, r10
    mov rcx, rax
    lea rsi, [rip + fmt_percent]
    WRITE_FORMAT
.endm

.macro WRITE_MESSAGE
    mov rsi, 4                  # stdout (1) codificado
    WRITE_TEXT
    mov edi, 4
    mov sil, 10
    WRITE_CHAR
.endm

.macro PARSE_CENTS
    xor r8d, r8d
    xor r9d, r9d
    mov r10d, 1
    cmp byte ptr [rdi], '-'
    jne .Lcent_integer\@
    mov r10d, -1
    inc rdi
.Lcent_integer\@:
    movzx ecx, byte ptr [rdi]
    cmp cl, '0'
    jb .Lcent_decimal\@
    cmp cl, '9'
    ja .Lcent_decimal\@
    imul r8, r8, 10
    sub ecx, '0'
    add r8, rcx
    inc rdi
    jmp .Lcent_integer\@
.Lcent_decimal\@:
    cmp byte ptr [rdi], '.'
    jne .Lcent_finish\@
    inc rdi
    movzx ecx, byte ptr [rdi]
    cmp cl, '0'
    jb .Lcent_finish\@
    cmp cl, '9'
    ja .Lcent_finish\@
    sub ecx, '0'
    imul r9, r9, 10
    add r9, rcx
    inc rdi
    movzx ecx, byte ptr [rdi]
    cmp cl, '0'
    jb .Lcent_one_decimal\@
    cmp cl, '9'
    ja .Lcent_one_decimal\@
    sub ecx, '0'
    imul r9, r9, 10
    add r9, rcx
    jmp .Lcent_finish\@
.Lcent_one_decimal\@:
    imul r9, r9, 10
.Lcent_finish\@:
    imul r8, r8, 100
    add r8, r9
    imul r8, r10
    mov rax, r8
.endm

.macro PARSE_UINT
    xor eax, eax
.Luint_parse\@:
    movzx ecx, byte ptr [rdi]
    cmp cl, '0'
    jb .Luint_parse_done\@
    cmp cl, '9'
    ja .Luint_parse_done\@
    imul rax, rax, 10
    sub ecx, '0'
    add rax, rcx
    inc rdi
    jmp .Luint_parse\@
.Luint_parse_done\@:
.endm

.macro MOVING_AVERAGE
    mov r8, rdi
    mov rax, qword ptr [rip + n_records]
    cmp rax, r8
    jae .Laverage_window\@
    mov r8, rax
.Laverage_window\@:
    mov r9, qword ptr [rip + n_records]
    sub r9, r8
    xor r10d, r10d
.Laverage_loop\@:
    test r8, r8
    jz .Laverage_done\@
    add r10, qword ptr [closes + r9*8]
    inc r9
    dec r8
    jmp .Laverage_loop\@
.Laverage_done\@:
    mov rax, r10
    mov rcx, rdi
    cmp qword ptr [rip + n_records], rcx
    jae .Laverage_divide\@
    mov rcx, qword ptr [rip + n_records]
.Laverage_divide\@:
    test rcx, rcx
    jz .Laverage_zero\@
    cqo
    idiv rcx
    jmp .Laverage_finish\@
.Laverage_zero\@:
    xor eax, eax
.Laverage_finish\@:
.endm

.macro INTEGER_SQRT
    mov r9, rdi
    cmp r9, 2
    jb .Lsqrt_small\@
    mov r8, r9
.Lsqrt_loop\@:
    mov rax, r9
    xor edx, edx
    div r8
    add rax, r8
    shr rax, 1
    cmp rax, r8
    jae .Lsqrt_done\@
    mov r8, rax
    jmp .Lsqrt_loop\@
.Lsqrt_done\@:
    mov rax, r8
    jmp .Lsqrt_finish\@
.Lsqrt_small\@:
    mov rax, r9
.Lsqrt_finish\@:
.endm

# Ponto de entrada sem a CRT/libc. O kernel entrega argc e argv na pilha.
_start:
    pop rdi                     # argc
    mov rsi, rsp                # argv
    and rsp, -16
    jmp main

main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8                 # alinhamento de pilha antes de chamadas libc

    cmp edi, 3
    jl .usage
    mov rax, qword ptr [rsi + 8]
    mov qword ptr [rip + csv_ptr], rax
    mov rax, qword ptr [rsi + 16]
    mov qword ptr [rip + ticker_ptr], rax

    # Abre o CSV.
    mov rdi, qword ptr [rip + csv_ptr]
    lea rsi, [rip + mode_r]
    xor eax, eax
    OPEN_FILE
    test rax, rax
    jz .open_error
    mov rbx, rax

    # Descarta o cabecalho.
    lea rdi, [rip + linebuf]
    mov esi, 8192
    mov rdx, rbx
    READ_LINE
    test rax, rax
    jz .empty_after_read

    xor r12d, r12d             # quantidade de registros
.read_loop:
    lea rdi, [rip + linebuf]
    mov esi, 8192
    mov rdx, rbx
    READ_LINE
    test rax, rax
    jz .read_done

    cmp byte ptr [rip + linebuf], 10
    je .read_loop
    cmp byte ptr [rip + linebuf], 0
    je .read_loop

    cmp r12, 2000
    jae .limit_error_close

    # Copia YYYY-MM-DD para dates[indice].
    lea rdi, [rip + dates]
    mov rax, r12
    shl rax, 4
    add rdi, rax
    lea rsi, [rip + linebuf]
    mov ecx, 10
    rep movsb
    mov byte ptr [rdi], 0

    # Procura a quinta coluna (Close): pula quatro virgulas.
    lea rdx, [rip + linebuf]
    xor ecx, ecx
.find_close:
    mov al, byte ptr [rdx]
    test al, al
    jz .bad_line
    cmp al, ','
    jne .find_close_next
    inc ecx
    cmp ecx, 4
    je .close_start
.find_close_next:
    inc rdx
    jmp .find_close
.close_start:
    inc rdx                      # primeiro caractere do Close
    mov rdi, rdx
    PARSE_CENTS
    mov r10, r12
    mov qword ptr [closes + r10*8], rax

    # Avanca ate a coluna Volume.
.find_volume:
    mov al, byte ptr [rdx]
    test al, al
    jz .bad_line
    cmp al, ','
    je .volume_start
    inc rdx
    jmp .find_volume
.volume_start:
    inc rdx
    mov rdi, rdx
    PARSE_UINT
    mov r10, r12
    mov qword ptr [volumes + r10*8], rax

    inc r12
    jmp .read_loop

.bad_line:
    # Linha inesperada: ignora sem incrementar o contador.
    jmp .read_loop

.read_done:
    mov rdi, rbx
    CLOSE_FILE
    mov qword ptr [rip + n_records], r12
    test r12, r12
    jz .empty_error

    # Estatisticas basicas: min, max, soma de fechamento e volume.
    mov rax, qword ptr [rip + closes]
    mov qword ptr [rip + min_close], rax
    mov qword ptr [rip + max_close], rax
    xor r14d, r14d             # soma dos fechamentos
    xor r15d, r15d             # soma do volume
    xor r13d, r13d
.stats_loop:
    cmp r13, r12
    jae .stats_done
    mov rax, qword ptr [closes + r13*8]
    cmp rax, qword ptr [rip + min_close]
    jge .not_new_min
    mov qword ptr [rip + min_close], rax
.not_new_min:
    cmp rax, qword ptr [rip + max_close]
    jle .not_new_max
    mov qword ptr [rip + max_close], rax
.not_new_max:
    add r14, rax
    mov rdx, qword ptr [volumes + r13*8]
    add r15, rdx
    inc r13
    jmp .stats_loop
.stats_done:
    mov rax, r14
    cqo
    mov rcx, r12
    idiv rcx
    mov qword ptr [rip + avg_close], rax
    mov rax, r15
    xor edx, edx
    mov rcx, r12
    div rcx
    mov qword ptr [rip + avg_volume], rax
    mov rax, r12
    dec rax
    mov rax, qword ptr [closes + rax*8]
    mov qword ptr [rip + last_close], rax

    # Retorno total em centesimos de porcentagem (basis points).
    mov rax, qword ptr [rip + last_close]
    mov rcx, qword ptr [rip + closes]
    sub rax, rcx
    imul rax, rax, 10000
    test rcx, rcx
    jz .zero_total_return
    cqo
    idiv rcx
    mov qword ptr [rip + total_return], rax
    jmp .total_return_done
.zero_total_return:
    mov qword ptr [rip + total_return], 0
.total_return_done:

    # Medias moveis dos ultimos 7 e 21 pregoes.
    mov rdi, 7
    MOVING_AVERAGE
    mov qword ptr [rip + ma7_value], rax
    mov rdi, 21
    MOVING_AVERAGE
    mov qword ptr [rip + ma21_value], rax

    # Retornos diarios em bps: ((fechamento atual - anterior) / anterior) * 10000.
    cmp r12, 2
    jb .no_daily_returns
    xor r14d, r14d             # soma dos retornos
    xor r15d, r15d             # soma dos quadrados
    mov r8, -9223372036854775807
    dec r8                     # menor int64
    mov r9, 9223372036854775807 # maior int64
    mov r13, 1
.daily_loop:
    cmp r13, r12
    jae .daily_done
    mov rax, qword ptr [closes + r13*8]
    mov rbx, r13
    dec rbx
    mov rbx, qword ptr [closes + rbx*8]
    test rbx, rbx
    jz .daily_zero
    sub rax, rbx
    imul rax, rax, 10000
    cqo
    idiv rbx
    jmp .daily_calculated
.daily_zero:
    xor eax, eax
.daily_calculated:
    mov rdx, r13
    dec rdx
    add r14, rax
    mov rdx, rax
    imul rdx, rax
    add r15, rdx
    cmp rax, r8
    jle .check_worst
    mov r8, rax
.check_worst:
    cmp rax, r9
    jge .daily_next
    mov r9, rax
.daily_next:
    inc r13
    jmp .daily_loop
.daily_done:
    mov qword ptr [rip + best_daily], r8
    mov qword ptr [rip + worst_daily], r9
    mov rax, r12
    dec rax                    # quantidade de retornos diarios
    mov rcx, rax
    mov rax, r14
    cqo
    idiv rcx
    mov qword ptr [rip + avg_daily], rax

    # Desvio padrao amostral: sqrt((sum(x^2)-sum(x)^2/n)/(n-1)).
    cmp rcx, 2
    jb .volatility_zero
    mov rax, r14
    imul rax, rax
    cqo
    idiv rcx
    mov rdx, r15
    sub rdx, rax
    mov rax, rdx
    cqo
    mov rbx, rcx
    dec rbx
    idiv rbx
    test rax, rax
    jns .variance_ok
    xor eax, eax
.variance_ok:
    mov rdi, rax
    INTEGER_SQRT
    mov qword ptr [rip + volatility], rax
    jmp .daily_stats_done
.volatility_zero:
    mov qword ptr [rip + volatility], 0
.daily_stats_done:
    jmp .generate_svg

.no_daily_returns:
    mov qword ptr [rip + best_daily], 0
    mov qword ptr [rip + worst_daily], 0
    mov qword ptr [rip + avg_daily], 0
    mov qword ptr [rip + volatility], 0

.generate_svg:
    # Cria o grafico SVG. As coordenadas sao calculadas aqui, em Assembly.
    lea rdi, [rip + svg_path]
    lea rsi, [rip + mode_w]
    xor eax, eax
    OPEN_FILE
    test rax, rax
    jz .output_error
    mov r15, rax
    lea rdi, [rip + svg_header]
    mov rsi, r15
    WRITE_TEXT

    mov rax, qword ptr [rip + max_close]
    xor edx, edx
    mov ecx, 100
    div rcx
    mov r8, rdx
    mov rdi, r15
    lea rsi, [rip + fmt_svg_max]
    mov rdx, rax
    mov rcx, r8
    xor eax, eax
    WRITE_FORMAT

    mov rax, qword ptr [rip + min_close]
    xor edx, edx
    mov ecx, 100
    div rcx
    mov r8, rdx
    mov rdi, r15
    lea rsi, [rip + fmt_svg_min]
    mov rdx, rax
    mov rcx, r8
    xor eax, eax
    WRITE_FORMAT

    lea rdi, [rip + svg_poly_start]
    mov rsi, r15
    WRITE_TEXT

    xor r13d, r13d
.svg_points_loop:
    cmp r13, r12
    jae .svg_points_done
    # x = 60 + i*980/(n-1); para um unico ponto, centraliza.
    cmp r12, 1
    je .svg_single_x
    mov rax, r13
    imul rax, rax, 980
    mov rcx, r12
    dec rcx
    xor edx, edx
    div rcx
    add rax, 60
    mov rbx, rax
    jmp .svg_calc_y
.svg_single_x:
    mov rbx, 550
.svg_calc_y:
    # y = 350 - ((preco-min)*280)/(max-min).
    mov rax, qword ptr [closes + r13*8]
    sub rax, qword ptr [rip + min_close]
    mov rcx, qword ptr [rip + max_close]
    sub rcx, qword ptr [rip + min_close]
    test rcx, rcx
    jz .svg_flat_line
    imul rax, rax, 280
    xor edx, edx
    div rcx
    mov r14, 350
    sub r14, rax
    jmp .svg_emit_point
.svg_flat_line:
    mov r14, 210
.svg_emit_point:
    mov rdi, r15
    lea rsi, [rip + fmt_svg_point]
    mov rdx, rbx
    mov rcx, r14
    xor eax, eax
    WRITE_FORMAT
    inc r13
    jmp .svg_points_loop
.svg_points_done:
    lea rdi, [rip + svg_poly_end]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    CLOSE_FILE

    # Gera dashboard HTML (somente apresentacao; sem recalcular indicadores).
    lea rdi, [rip + html_path]
    lea rsi, [rip + mode_w]
    xor eax, eax
    OPEN_FILE
    test rax, rax
    jz .output_error
    mov r15, rax
    lea rdi, [rip + html_header]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    lea rsi, [rip + fmt_html_ticker]
    mov rdx, qword ptr [rip + ticker_ptr]
    xor eax, eax
    WRITE_FORMAT
    mov rdi, r15
    lea rsi, [rip + fmt_html_period]
    lea rdx, [rip + dates]
    mov rax, qword ptr [rip + n_records]
    dec rax
    shl rax, 4
    lea rcx, [rip + dates]
    add rcx, rax
    xor eax, eax
    WRITE_FORMAT
    lea rdi, [rip + html_after_title]
    mov rsi, r15
    WRITE_TEXT

    # Card: fechamento
    lea rdi, [rip + html_card_close]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    mov rsi, qword ptr [rip + last_close]
    WRITE_MONEY
    lea rdi, [rip + html_card_average]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    mov rsi, qword ptr [rip + avg_close]
    WRITE_MONEY
    lea rdi, [rip + html_card_max]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    mov rsi, qword ptr [rip + max_close]
    WRITE_MONEY
    lea rdi, [rip + html_card_min]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    mov rsi, qword ptr [rip + min_close]
    WRITE_MONEY
    lea rdi, [rip + html_card_return]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    mov rsi, qword ptr [rip + total_return]
    WRITE_PERCENT
    lea rdi, [rip + html_card_ma7]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    mov rsi, qword ptr [rip + ma7_value]
    WRITE_MONEY
    lea rdi, [rip + html_card_ma21]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    mov rsi, qword ptr [rip + ma21_value]
    WRITE_MONEY
    lea rdi, [rip + html_card_volatility]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    mov rsi, qword ptr [rip + volatility]
    WRITE_PERCENT
    lea rdi, [rip + html_card_best]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    mov rsi, qword ptr [rip + best_daily]
    WRITE_PERCENT
    lea rdi, [rip + html_card_worst]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    mov rsi, qword ptr [rip + worst_daily]
    WRITE_PERCENT
    lea rdi, [rip + html_card_volume]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    lea rsi, [rip + fmt_html_volume]
    mov rdx, qword ptr [rip + avg_volume]
    xor eax, eax
    WRITE_FORMAT
    lea rdi, [rip + html_end]
    mov rsi, r15
    WRITE_TEXT
    mov rdi, r15
    CLOSE_FILE

    lea rdi, [rip + completed_msg]
    WRITE_MESSAGE
    xor eax, eax
    jmp .exit

.empty_after_read:
    mov rdi, rbx
    CLOSE_FILE
.empty_error:
    lea rdi, [rip + empty_error_msg]
    WRITE_MESSAGE
    mov eax, 1
    jmp .exit
.limit_error_close:
    mov rdi, rbx
    CLOSE_FILE
    lea rdi, [rip + limit_error_msg]
    WRITE_MESSAGE
    mov eax, 1
    jmp .exit
.usage:
    lea rdi, [rip + usage_msg]
    WRITE_MESSAGE
    mov eax, 1
    jmp .exit
.open_error:
    lea rdi, [rip + open_error_msg]
    WRITE_MESSAGE
    mov eax, 1
    jmp .exit
.output_error:
    lea rdi, [rip + output_error_msg]
    WRITE_MESSAGE
    mov eax, 1
.exit:
    mov edi, eax
    mov eax, 60                 # sys_exit
    syscall
.size main, .-main

.section .note.GNU-stack,"",@progbits
