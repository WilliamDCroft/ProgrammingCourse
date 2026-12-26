.model tiny
.stack; 1024

ifdef IS_CRT
    if @CodeSize EQ 0
        extrn main:near
    else
        extrn main:far
    endif
else
    if @CodeSize EQ 0
        extrn memcpy:near
        extrn strlen:near
        extrn fputs :near
        extrn atoi  :near
        extrn itoa_s:near
    else
        extrn memcpy:far
        extrn strlen:far
        extrn fputs :far
        extrn atoi  :far
        extrn itoa_s:far
    endif
    public main
    extrn stdout:word
    extrn stdin :word
    extrn stderr:word
endif

FILE struc
    _handle dw ?
    _flags  dw ?
FILE ends