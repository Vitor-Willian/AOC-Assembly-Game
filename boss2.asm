BOSS2_ANDANDO_QUADROS_POR_FRAME equ 8
BOSS2_LASER equ 5
BOSS2_LASER_QUADROS equ 90
BOSS2_LASER_VELOCIDADE equ 5
BOSS2_LASER_COMPRIMENTO equ 100
BOSS2_LASER_ESPESSURA equ 18

section .data
    boss2_rolando_bmp db "assets/sprites/boss2/boss2_rolando.bmp", 0
    boss2_andando_direita_bmp db "assets/sprites/boss2/boss_andando_direita.bmp", 0
    boss2_andando_esquerda_bmp db "assets/sprites/boss2/boss_andando_esquerda.bmp", 0
    boss2_preparando_bmp db "assets/sprites/boss2/boss2_preparando.bmp", 0
    boss2_atirando_bmp db "assets/sprites/boss2/boss2_atirando.bmp", 0
    boss2_parado_bmp db "assets/sprites/boss2/boss2_parado.bmp", 0
    boss2_tonto_direita_bmp db "assets/sprites/boss2/Boss_tonto_direita.bmp", 0
    boss2_tonto_esquerda_bmp db "assets/sprites/boss2/Boss_tonto_esquerda.bmp", 0
    boss2_laser_direita_bmp db "assets/sprites/boss2/boss2_laser_direita.bmp", 0
    boss2_laser_esquerda_bmp db "assets/sprites/boss2/boss2_laser_esquerda.bmp", 0
    boss2_laser_cima_bmp db "assets/sprites/boss2/boss2_laser_cima.bmp", 0
    boss2_laser_baixo_bmp db "assets/sprites/boss2/boss2_laser_baixo.bmp", 0

section .bss
    boss2_rolando_textura resq 1
    boss2_andando_direita_textura resq 1
    boss2_andando_esquerda_textura resq 1
    boss2_preparando_textura resq 1
    boss2_atirando_textura resq 1
    boss2_parado_textura resq 1
    boss2_tonto_direita_textura resq 1
    boss2_tonto_esquerda_textura resq 1
    boss2_laser_direita_textura resq 1
    boss2_laser_esquerda_textura resq 1
    boss2_laser_cima_textura resq 1
    boss2_laser_baixo_textura resq 1
    boss2_desenho_rect resd 4
    boss2_em_movimento resd 1
    boss2_laser_ativo resd 1
    boss2_laser_x resd 1
    boss2_laser_y resd 1
    boss2_laser_direcao resd 1
    boss2_laser_hitbox resd 4
    boss2_laser_desenho_rect resd 4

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
    cmp dword [boss_estado], BOSS2_LASER
    je .atirando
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
.atirando:
    BOSS2_DESENHAR boss2_atirando_textura, 250, 250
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

DesenharLaserBoss2:
    sub rsp, 8
    cmp dword [boss2_laser_ativo], 1
    jne .fim
    mov eax, [boss2_laser_direcao]
    cmp eax, 0
    je .direita
    cmp eax, 1
    je .esquerda
    cmp eax, 2
    je .cima
    mov rsi, [boss2_laser_baixo_textura]
    jmp .desenhar
.direita:
    mov rsi, [boss2_laser_direita_textura]
    jmp .desenhar
.esquerda:
    mov rsi, [boss2_laser_esquerda_textura]
    jmp .desenhar
.cima:
    mov rsi, [boss2_laser_cima_textura]
.desenhar:
    mov eax, [boss2_laser_hitbox]
    mov [boss2_laser_desenho_rect], eax
    mov eax, [boss2_laser_hitbox + 4]
    mov [boss2_laser_desenho_rect + 4], eax
    mov eax, [boss2_laser_hitbox + 8]
    mov [boss2_laser_desenho_rect + 8], eax
    mov eax, [boss2_laser_hitbox + 12]
    mov [boss2_laser_desenho_rect + 12], eax
    mov rdi, r12
    xor edx, edx
    lea rcx, [boss2_laser_desenho_rect]
    call SDL_RenderCopy
.fim:
    add rsp, 8
    ret

; Persegue o centro do jogador, orienta o sprite e testa a hitbox do feixe.
AtualizarLaserBoss2:
    sub rsp, 8
    mov eax, [rei_x]
    add eax, BOXREI_L / 2
    cvtsi2ss xmm0, eax
    subss xmm0, [boss2_laser_x]
    mov eax, [rei_y]
    add eax, BOXREI_A / 2
    cvtsi2ss xmm1, eax
    subss xmm1, [boss2_laser_y]

    movaps xmm2, xmm0
    mulss xmm2, xmm0
    movaps xmm3, xmm1
    mulss xmm3, xmm1
    addss xmm2, xmm3
    xorps xmm3, xmm3
    ucomiss xmm2, xmm3
    je .calcular_hitbox
    sqrtss xmm2, xmm2

    ; A orientacao acompanha o eixo predominante da perseguicao.
    cvttss2si eax, xmm0
    test eax, eax
    jns .abs_dx
    neg eax
.abs_dx:
    cvttss2si ecx, xmm1
    test ecx, ecx
    jns .abs_dy
    neg ecx
.abs_dy:
    cmp eax, ecx
    jb .vertical
    ucomiss xmm0, xmm3
    jb .esquerda
    mov dword [boss2_laser_direcao], 0
    jmp .avancar
.esquerda:
    mov dword [boss2_laser_direcao], 1
    jmp .avancar
.vertical:
    ucomiss xmm1, xmm3
    jb .cima
    mov dword [boss2_laser_direcao], 3
    jmp .avancar
.cima:
    mov dword [boss2_laser_direcao], 2

.avancar:
    mov eax, BOSS2_LASER_VELOCIDADE
    cvtsi2ss xmm3, eax
    ucomiss xmm2, xmm3
    jbe .alvo
    divss xmm3, xmm2
    mulss xmm0, xmm3
    mulss xmm1, xmm3
    addss xmm0, [boss2_laser_x]
    addss xmm1, [boss2_laser_y]
    movss [boss2_laser_x], xmm0
    movss [boss2_laser_y], xmm1
    jmp .calcular_hitbox
.alvo:
    mov eax, [rei_x]
    add eax, BOXREI_L / 2
    cvtsi2ss xmm0, eax
    movss [boss2_laser_x], xmm0
    mov eax, [rei_y]
    add eax, BOXREI_A / 2
    cvtsi2ss xmm0, eax
    movss [boss2_laser_y], xmm0

.calcular_hitbox:
    mov eax, [boss2_laser_direcao]
    cmp eax, 2
    jae .vertical_hitbox
    movss xmm0, [boss2_laser_x]
    cvtss2si eax, xmm0
    cmp dword [boss2_laser_direcao], 1
    je .horizontal_x
    sub eax, BOSS2_LASER_COMPRIMENTO
.horizontal_x:
    mov [boss2_laser_hitbox], eax
    movss xmm0, [boss2_laser_y]
    cvtss2si eax, xmm0
    sub eax, BOSS2_LASER_ESPESSURA / 2
    mov [boss2_laser_hitbox + 4], eax
    mov dword [boss2_laser_hitbox + 8], BOSS2_LASER_COMPRIMENTO
    mov dword [boss2_laser_hitbox + 12], BOSS2_LASER_ESPESSURA
    jmp .testar_colisao
.vertical_hitbox:
    movss xmm0, [boss2_laser_x]
    cvtss2si eax, xmm0
    sub eax, BOSS2_LASER_ESPESSURA / 2
    mov [boss2_laser_hitbox], eax
    movss xmm0, [boss2_laser_y]
    cvtss2si eax, xmm0
    cmp dword [boss2_laser_direcao], 2
    je .vertical_cima
    sub eax, BOSS2_LASER_COMPRIMENTO
.vertical_cima:
    mov [boss2_laser_hitbox + 4], eax
    mov dword [boss2_laser_hitbox + 8], BOSS2_LASER_ESPESSURA
    mov dword [boss2_laser_hitbox + 12], BOSS2_LASER_COMPRIMENTO
.testar_colisao:
    mov edi, [boss2_laser_hitbox]
    mov esi, [boss2_laser_hitbox + 4]
    mov edx, [boss2_laser_hitbox + 8]
    mov ecx, [boss2_laser_hitbox + 12]
    call TestaContatoBoss
    add rsp, 8
    ret
