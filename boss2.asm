BOSS2_ANDANDO_QUADROS_POR_FRAME equ 8

section .data
    boss2_rolando_bmp db "assets/sprites/boss2/boss2_rolando.bmp", 0
    boss2_andando_direita_bmp db "assets/sprites/boss2/boss_andando_direita.bmp", 0
    boss2_andando_esquerda_bmp db "assets/sprites/boss2/boss_andando_esquerda.bmp", 0
    boss2_preparando_bmp db "assets/sprites/boss2/boss2_preparando.bmp", 0
    boss2_atirando_bmp db "assets/sprites/boss2/boss2_atirando.bmp", 0
    boss2_parado_bmp db "assets/sprites/boss2/boss2_parado.bmp", 0
    boss2_tonto_direita_bmp db "assets/sprites/boss2/Boss_tonto_direita.bmp", 0
    boss2_tonto_esquerda_bmp db "assets/sprites/boss2/Boss_tonto_esquerda.bmp", 0

section .bss
    boss2_rolando_textura resq 1
    boss2_andando_direita_textura resq 1
    boss2_andando_esquerda_textura resq 1
    boss2_preparando_textura resq 1
    boss2_atirando_textura resq 1
    boss2_parado_textura resq 1
    boss2_tonto_direita_textura resq 1
    boss2_tonto_esquerda_textura resq 1
    boss2_desenho_rect resd 4
    boss2_em_movimento resd 1

section .text
%macro BOSS2_DESENHAR 3
    mov rax, [%1]
    mov edx, [boss_rect]
    add edx, BOSS_CENTRO_X - (%2 / 2)
    mov [boss2_desenho_rect], edx
    mov edx, [boss_rect + 4]
    add edx, BOSS_CENTRO_Y - (%3 / 2)
    mov [boss2_desenho_rect + 4], edx
    mov dword [boss2_desenho_rect + 8], %2
    mov dword [boss2_desenho_rect + 12], %3
%endmacro

PrepararDesenhoBoss2:
    cmp dword [boss_estado], BOSS_CARREGAR
    je .carregando
    cmp dword [boss_estado], BOSS_VULNERAVEL
    je .tonto
    cmp dword [boss_estado], BOSS_MORTO
    je .parado
    cmp dword [boss_estado], BOSS_DASH
    je .rolando
    cmp dword [intro_ativa], INTRO_BOSS2
    je .rolando
    cmp dword [boss2_em_movimento], 0
    je .parado
    mov eax, [boss_contador]
    xor edx, edx
    mov ecx, BOSS2_ANDANDO_QUADROS_POR_FRAME
    div ecx
    test eax, 1
    jnz .andando_esquerda
    BOSS2_DESENHAR boss2_andando_direita_textura, 200, 200
    ret
.andando_esquerda:
    BOSS2_DESENHAR boss2_andando_esquerda_textura, 200, 200
    ret
.tonto:
    cmp dword [boss_contador], BOSS2_VULNERAVEL_QUADROS / 3
    jb .tonto_direita
    cmp dword [boss_contador], BOSS2_VULNERAVEL_QUADROS * 2 / 3
    jb .tonto_esquerda
.tonto_direita:
    BOSS2_DESENHAR boss2_tonto_direita_textura, 200, 200
    ret
.tonto_esquerda:
    BOSS2_DESENHAR boss2_tonto_esquerda_textura, 200, 200
    ret
.rolando:
    BOSS2_DESENHAR boss2_rolando_textura, 250, 250
    ret
.carregando:
    mov eax, [boss_contador]
    cmp eax, BOSS_CARGA_POR_FRAME * BOSS_CARGA_FRAMES / 2
    jb .preparando
    BOSS2_DESENHAR boss2_atirando_textura, 250, 250
    ret
.preparando:
    BOSS2_DESENHAR boss2_preparando_textura, 300, 300
    ret
.parado:
    BOSS2_DESENHAR boss2_parado_textura, 300, 300
    ret
%undef BOSS2_DESENHAR

AtualizarEntradaBoss2:
    inc dword [intro_contador]
    mov eax, [intro_contador]
    cmp eax, INTRO_BOSS2_TOTAL_QUADROS
    jae .terminar

    mov ecx, BOSS2_ENTRADA_X - BOSS_INICIO_X
    imul eax, ecx
    xor edx, edx
    mov ecx, INTRO_BOSS2_TOTAL_QUADROS
    div ecx
    mov ecx, BOSS2_ENTRADA_X
    sub ecx, eax
    mov [boss_rect], ecx

    mov eax, [intro_contador]
    xor edx, edx
    mov ecx, INTRO_BOSS2_QUADROS_POR_SALTO
    div ecx
    mov r10d, eax
    mov r9d, edx
    cmp r9d, INTRO_BOSS2_QUADROS_POR_SALTO / 2
    jbe .altura
    mov eax, INTRO_BOSS2_QUADROS_POR_SALTO
    sub eax, r9d
    mov r9d, eax
.altura:
    cmp r10d, 0
    je .primeiro_salto
    cmp r10d, 1
    je .segundo_salto
    mov r8d, 24
    jmp .calcular_altura
.primeiro_salto:
    mov r8d, 72
    jmp .calcular_altura
.segundo_salto:
    mov r8d, 48
.calcular_altura:
    imul r9d, r8d
    mov eax, r9d
    xor edx, edx
    mov ecx, INTRO_BOSS2_QUADROS_POR_SALTO / 2
    div ecx
    mov ecx, BOSS_INICIO_Y
    sub ecx, eax
    mov [boss_rect + 4], ecx
    ret

.terminar:
    mov dword [boss_rect], BOSS_INICIO_X
    mov dword [boss_rect + 4], BOSS_INICIO_Y
    mov dword [boss_estado], BOSS_PERSEGUIR
    mov dword [boss_frame], BOSS_FRAME_ANDANDO
    mov dword [boss_contador], 0
    mov dword [boss_meio_passo], 0
    mov dword [intro_ativa], 0
    mov dword [percival_vivo], 1
    jmp AtualizarPercivalHitbox
