; Laufwerk, Zone 3: Abgleich
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Spuren 25-30, 18 Sektoren, 30 Takte je Byte
; Laeuft ab $0300 in den DOS-Puffern, gestartet mit M-E, kehrt mit RTS ins DOS zurueck.
; Die ersten 96 Byte sind in allen Zonen gleich und stehen nur einmal im Programm (floppy-abgleich-kopf.asm),
; hier dienen sie nur den Marken (.virtual).

test_z3 .block
            .virtual $0300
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
            bpl go                          ; 035d  2/3
            .byte $4c                       ; Teil von: jmp quit
            .endv
            .logical $0360
            .byte $87, $05                  ; Teil von: jmp quit
go          sta rows+1                      ; 0362  4
            jsr rx                          ; 0365  6
            sta want+1                      ; 0368  4
            jsr rx                          ; 036b  6
            sta want+2                      ; 036e  4
            ldx #$0f                        ; 0371  2
            lda #$00                        ; 0373  2
cl          sta cells,x                     ; 0375  5
            dex                             ; 0378  2
            bpl cl                          ; 0379  2/3
            lda #$08                        ; 037b  2    CLK low: gleich kommt ein Sektor
            sta $1800                       ; 037d  4    VIA 1: serielle Leitungen
            ldy #$64                        ; 0380  2    500 Takte, solange braucht der C64 dafuer nicht
w0          dey                             ; 0382  2
            bne w0                          ; 0383  2/3
            lda #$02                        ; 0385  2
            sta $1800                       ; 0387  4    VIA 1: serielle Leitungen
            nop                             ; 038a  2
            nop                             ; 038b  2
            nop                             ; 038c  2
            nop                             ; 038d  2
            nop                             ; 038e  2
            nop                             ; 038f  2
            lda #$00                        ; 0390  2
            sta $1800                       ; 0392  4    VIA 1: serielle Leitungen
            nop                             ; 0395  2
            nop                             ; 0396  2
            nop                             ; 0397  2
            nop                             ; 0398  2
            lda #$02                        ; 0399  2
            sta $1800                       ; 039b  4    VIA 1: serielle Leitungen
            nop                             ; 039e  2
            nop                             ; 039f  2
            nop                             ; 03a0  2
            nop                             ; 03a1  2
            lda #$00                        ; 03a2  2
            sta $1800                       ; 03a4  4    VIA 1: serielle Leitungen
            nop                             ; 03a7  2
            nop                             ; 03a8  2
            nop                             ; 03a9  2
            nop                             ; 03aa  2
            lda #$02                        ; 03ab  2
            sta $1800                       ; 03ad  4    VIA 1: serielle Leitungen
            nop                             ; 03b0  2
            nop                             ; 03b1  2
            lda #$00                        ; 03b2  2
            sta $1800                       ; 03b4  4    VIA 1: serielle Leitungen
            bit $24                         ; 03b7  3
            nop                             ; 03b9  2
            nop                             ; 03ba  2
            nop                             ; 03bb  2
            nop                             ; 03bc  2
            nop                             ; 03bd  2
            nop                             ; 03be  2
            nop                             ; 03bf  2
            nop                             ; 03c0  2
            nop                             ; 03c1  2
            nop                             ; 03c2  2
            nop                             ; 03c3  2
            nop                             ; 03c4  2
            ldx #$ff                        ; 03c5  2
rows        ldy #$10                        ; 03c7  2
            jmp entry                       ; 03c9  3

; --- Schreibschleife nach PLAN, im Speicher ab dem Befehl hinter JMP
; Zaehlung der Spalten beginnt am Schleifenanfang hinter BPL
loop        lda $1800                       ; 03cc  4    VIA 1: serielle Leitungen
            asl                             ; 03cf  2
            nop                             ; 03d0  2
            ora $1800                       ; 03d1  4    VIA 1: serielle Leitungen
            asl                             ; 03d4  2
base0       ldx cells,y                     ; 03d5  4/5
            asl                             ; 03d8  2
            asl                             ; 03d9  2
            ora $1800                       ; 03da  4    VIA 1: serielle Leitungen
            nop                             ; 03dd  2
            asl                             ; 03de  2
            ora $1800                       ; 03df  4    VIA 1: serielle Leitungen
            sta cells                       ; 03e2  4
            nop                             ; 03e5  2
            lda $1800                       ; 03e6  4    VIA 1: serielle Leitungen
            nop                             ; 03e9  2
            asl                             ; 03ea  2
            ora $1800                       ; 03eb  4    VIA 1: serielle Leitungen
            asl                             ; 03ee  2
            asl                             ; 03ef  2
            nop                             ; 03f0  2
            asl                             ; 03f1  2
            ora $1800                       ; 03f2  4    VIA 1: serielle Leitungen
            asl                             ; 03f5  2
            stx dummy                       ; 03f6  4
            ora $1800                       ; 03f9  4    VIA 1: serielle Leitungen
            sta cells+1                     ; 03fc  4
            nop                             ; 03ff  2
            lda $1800                       ; 0400  4    VIA 1: serielle Leitungen
            asl                             ; 0403  2
            ora $1800                       ; 0404  4    VIA 1: serielle Leitungen
            asl                             ; 0407  2
            asl                             ; 0408  2
            asl                             ; 0409  2
            ora $1800                       ; 040a  4    VIA 1: serielle Leitungen
            asl                             ; 040d  2
            ora $1800                       ; 040e  4    VIA 1: serielle Leitungen
            sta cells+2                     ; 0411  4
            lda $1800                       ; 0414  4    VIA 1: serielle Leitungen
            asl                             ; 0417  2
            nop                             ; 0418  2
            ora $1800                       ; 0419  4    VIA 1: serielle Leitungen
            asl                             ; 041c  2
            asl                             ; 041d  2
            asl                             ; 041e  2
            ora $1800                       ; 041f  4    VIA 1: serielle Leitungen
            asl                             ; 0422  2
            ora $1800                       ; 0423  4    VIA 1: serielle Leitungen
            sta cells+3                     ; 0426  4
            nop                             ; 0429  2
            nop                             ; 042a  2
            nop                             ; 042b  2
            nop                             ; 042c  2
            lda $1800                       ; 042d  4    VIA 1: serielle Leitungen
            asl                             ; 0430  2
            nop                             ; 0431  2
            ora $1800                       ; 0432  4    VIA 1: serielle Leitungen
            asl                             ; 0435  2
base1       ldx cells,y                     ; 0436  4/5
            asl                             ; 0439  2
            asl                             ; 043a  2
            ora $1800                       ; 043b  4    VIA 1: serielle Leitungen
            nop                             ; 043e  2
            asl                             ; 043f  2
            ora $1800                       ; 0440  4    VIA 1: serielle Leitungen
            sta cells+4                     ; 0443  4
            nop                             ; 0446  2
            lda $1800                       ; 0447  4    VIA 1: serielle Leitungen
            nop                             ; 044a  2
            asl                             ; 044b  2
            ora $1800                       ; 044c  4    VIA 1: serielle Leitungen
            asl                             ; 044f  2
            asl                             ; 0450  2
            nop                             ; 0451  2
            asl                             ; 0452  2
            ora $1800                       ; 0453  4    VIA 1: serielle Leitungen
            asl                             ; 0456  2
            stx dummy                       ; 0457  4
            ora $1800                       ; 045a  4    VIA 1: serielle Leitungen
            sta cells+5                     ; 045d  4
            nop                             ; 0460  2
            lda $1800                       ; 0461  4    VIA 1: serielle Leitungen
            asl                             ; 0464  2
            ora $1800                       ; 0465  4    VIA 1: serielle Leitungen
            asl                             ; 0468  2
            asl                             ; 0469  2
            asl                             ; 046a  2
            ora $1800                       ; 046b  4    VIA 1: serielle Leitungen
            asl                             ; 046e  2
            ora $1800                       ; 046f  4    VIA 1: serielle Leitungen
            sta cells+6                     ; 0472  4
            lda $1800                       ; 0475  4    VIA 1: serielle Leitungen
            asl                             ; 0478  2
            nop                             ; 0479  2
            ora $1800                       ; 047a  4    VIA 1: serielle Leitungen
            asl                             ; 047d  2
            asl                             ; 047e  2
            asl                             ; 047f  2
            ora $1800                       ; 0480  4    VIA 1: serielle Leitungen
            asl                             ; 0483  2
            ora $1800                       ; 0484  4    VIA 1: serielle Leitungen
            sta cells+7                     ; 0487  4
            nop                             ; 048a  2
            nop                             ; 048b  2
            nop                             ; 048c  2
            nop                             ; 048d  2
            lda $1800                       ; 048e  4    VIA 1: serielle Leitungen
            asl                             ; 0491  2
            nop                             ; 0492  2
            ora $1800                       ; 0493  4    VIA 1: serielle Leitungen
            asl                             ; 0496  2
base2       ldx cells,y                     ; 0497  4/5
            asl                             ; 049a  2
            asl                             ; 049b  2
            ora $1800                       ; 049c  4    VIA 1: serielle Leitungen
            nop                             ; 049f  2
            asl                             ; 04a0  2
            ora $1800                       ; 04a1  4    VIA 1: serielle Leitungen
            sta cells+8                     ; 04a4  4
            nop                             ; 04a7  2
            lda $1800                       ; 04a8  4    VIA 1: serielle Leitungen
            nop                             ; 04ab  2
            asl                             ; 04ac  2
            ora $1800                       ; 04ad  4    VIA 1: serielle Leitungen
            asl                             ; 04b0  2
            asl                             ; 04b1  2
            nop                             ; 04b2  2
            asl                             ; 04b3  2
            ora $1800                       ; 04b4  4    VIA 1: serielle Leitungen
            asl                             ; 04b7  2
            stx dummy                       ; 04b8  4
            ora $1800                       ; 04bb  4    VIA 1: serielle Leitungen
            sta cells+9                     ; 04be  4
            nop                             ; 04c1  2
            lda $1800                       ; 04c2  4    VIA 1: serielle Leitungen
            asl                             ; 04c5  2
            ora $1800                       ; 04c6  4    VIA 1: serielle Leitungen
            asl                             ; 04c9  2
            asl                             ; 04ca  2
            asl                             ; 04cb  2
            ora $1800                       ; 04cc  4    VIA 1: serielle Leitungen
            asl                             ; 04cf  2
            ora $1800                       ; 04d0  4    VIA 1: serielle Leitungen
            sta cells+10                    ; 04d3  4
            lda $1800                       ; 04d6  4    VIA 1: serielle Leitungen
            asl                             ; 04d9  2
            nop                             ; 04da  2
            ora $1800                       ; 04db  4    VIA 1: serielle Leitungen
            asl                             ; 04de  2
            asl                             ; 04df  2
            asl                             ; 04e0  2
            ora $1800                       ; 04e1  4    VIA 1: serielle Leitungen
            asl                             ; 04e4  2
            ora $1800                       ; 04e5  4    VIA 1: serielle Leitungen
            sta cells+11                    ; 04e8  4
            nop                             ; 04eb  2
            nop                             ; 04ec  2
            nop                             ; 04ed  2
            nop                             ; 04ee  2
            lda $1800                       ; 04ef  4    VIA 1: serielle Leitungen
            asl                             ; 04f2  2
            nop                             ; 04f3  2
            ora $1800                       ; 04f4  4    VIA 1: serielle Leitungen
            asl                             ; 04f7  2
base3       ldx cells,y                     ; 04f8  4/5
            asl                             ; 04fb  2
            asl                             ; 04fc  2
            ora $1800                       ; 04fd  4    VIA 1: serielle Leitungen
            nop                             ; 0500  2
            asl                             ; 0501  2
            ora $1800                       ; 0502  4    VIA 1: serielle Leitungen
            sta cells+12                    ; 0505  4
entry       nop                             ; 0508  2
            lda $1800                       ; 0509  4    VIA 1: serielle Leitungen
            nop                             ; 050c  2
            asl                             ; 050d  2
            ora $1800                       ; 050e  4    VIA 1: serielle Leitungen
            asl                             ; 0511  2
            asl                             ; 0512  2
            nop                             ; 0513  2
            asl                             ; 0514  2
            ora $1800                       ; 0515  4    VIA 1: serielle Leitungen
            asl                             ; 0518  2
            stx dummy                       ; 0519  4
            ora $1800                       ; 051c  4    VIA 1: serielle Leitungen
            sta cells+13                    ; 051f  4
            nop                             ; 0522  2
            lda $1800                       ; 0523  4    VIA 1: serielle Leitungen
            asl                             ; 0526  2
            ora $1800                       ; 0527  4    VIA 1: serielle Leitungen
            asl                             ; 052a  2
            asl                             ; 052b  2
            asl                             ; 052c  2
            ora $1800                       ; 052d  4    VIA 1: serielle Leitungen
            asl                             ; 0530  2
            ora $1800                       ; 0531  4    VIA 1: serielle Leitungen
            sta cells+14                    ; 0534  4
            lda $1800                       ; 0537  4    VIA 1: serielle Leitungen
            asl                             ; 053a  2
            nop                             ; 053b  2
            ora $1800                       ; 053c  4    VIA 1: serielle Leitungen
            asl                             ; 053f  2
            asl                             ; 0540  2
            asl                             ; 0541  2
            ora $1800                       ; 0542  4    VIA 1: serielle Leitungen
            asl                             ; 0545  2
            ora $1800                       ; 0546  4    VIA 1: serielle Leitungen
            sta cells+15                    ; 0549  4
            dey                             ; 054c  2
            bpl cont                        ; 054d  2/3
            jmp exit                        ; 054f  3
cont        jmp loop                        ; 0552  3
exit        lda #$11                        ; 0555  2    kurzer Lauf: warten, bis der C64 fertig ist
            sec                             ; 0557  2
            sbc rows+1                      ; 0558  4
            tax                             ; 055b  2
x1          ldy #$7a                        ; 055c  2
x2          dey                             ; 055e  2
            bne x2                          ; 055f  2/3
            dex                             ; 0561  2
            bne x1                          ; 0562  2/3
            ldx #$0f                        ; 0564  2
c1          lda cells,x                     ; 0566  4/5
want        cmp @w $00,x                    ; 0569  4/5
            bne bad                         ; 056c  2/3
            dex                             ; 056e  2
            bpl c1                          ; 056f  2/3
            lda #$08                        ; 0571  2
            bne res                         ; 0573  2/3
bad         lda #$0a                        ; 0575  2
res         sta $1800                       ; 0577  4    CLK low: fertig, DATA low: falsch
            ldy #$50                        ; 057a  2
r1          dey                             ; 057c  2
            bne r1                          ; 057d  2/3
            lda #$00                        ; 057f  2
            sta $1800                       ; 0581  4    VIA 1: serielle Leitungen
            jmp main                        ; 0584  3
quit        cli                             ; 0587  2
            rts                             ; 0588  6
            .here
            .bend
