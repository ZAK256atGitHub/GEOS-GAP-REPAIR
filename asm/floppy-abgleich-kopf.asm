; Laufwerk: Anfang des Abgleichs, in allen Zonen gleich
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Laeuft ab $0300 in den DOS-Puffern, gestartet mit M-E, kehrt mit RTS ins DOS zurueck.

test_kopf .block
            .logical $0300
            jmp begin                       ; 0300  3
cells       .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
dummy       .byte $00
; Byte holen wie beim Vorpuffer: Startimpuls auf CLK, 8 Bit auf DATA, Abstand 18 Takte
rx          lda $1800                       ; 0314  4    VIA 1: serielle Leitungen
            and #$04                        ; 0317  2
            beq rx                          ; 0319  2/3
            ldx #$09                        ; 031b  2
            nop                             ; 031d  2
            nop                             ; 031e  2
rxb         lsr                             ; 031f  2
            ror $0f                         ; 0320  5
            nop                             ; 0322  2
            lda $1800                       ; 0323  4    VIA 1: serielle Leitungen
            dex                             ; 0326  2
            bne rxb                         ; 0327  2/3
            lda $0f                         ; 0329  3
            rts                             ; 032b  6
begin       sei                             ; 032c  2    DATA low: bereit
            lda #$02                        ; 032d  2
            sta $1800                       ; 032f  4    VIA 1: serielle Leitungen
b0          lda $1800                       ; 0332  4    VIA 1: serielle Leitungen
            and #$04                        ; 0335  2
            beq b0                          ; 0337  2/3
            lda #$00                        ; 0339  2
            sta $1800                       ; 033b  4    VIA 1: serielle Leitungen
b1          lda $1800                       ; 033e  4    VIA 1: serielle Leitungen
            and #$04                        ; 0341  2
            bne b1                          ; 0343  2/3
t1          jsr rx                          ; 0345  6
dst         sta $05e0                       ; 0348  4
            inc dst+1                       ; 034b  6
            bne t1                          ; 034e  2/3
            inc dst+2                       ; 0350  6
            lda dst+2                       ; 0353  4
            cmp #$08                        ; 0356  2
            bne t1                          ; 0358  2/3

; --- ein Durchlauf: Startwert von Y, Adresse der Sollwerte; $FF = Ende
main        jsr rx                          ; 035a  6
            bpl test_z1.go                  ; 035d  2/3
            .byte $4c                       ; Teil von: jmp test_z1.quit
            .here
            .bend
