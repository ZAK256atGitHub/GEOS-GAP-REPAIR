; Laufwerk, Zone 1: Abgleich
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Spuren 1-17, 21 Sektoren, 26 Takte je Byte
; Laeuft ab $0300 in den DOS-Puffern, gestartet mit M-E, kehrt mit RTS ins DOS zurueck.
; Die ersten 96 Byte sind in allen Zonen gleich und stehen nur einmal im Programm (floppy-abgleich-kopf.asm),
; hier dienen sie nur den Marken (.virtual).

test_z1 .block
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
            .byte $65, $05                  ; Teil von: jmp quit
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
            nop                             ; 03c5  2
            nop                             ; 03c6  2
            nop                             ; 03c7  2
            nop                             ; 03c8  2
            nop                             ; 03c9  2
            nop                             ; 03ca  2
            ldx #$55                        ; 03cb  2
rows        ldy #$10                        ; 03cd  2
            jmp entry                       ; 03cf  3

; --- Schreibschleife nach PLAN, im Speicher ab dem Befehl hinter JMP
; Zaehlung der Spalten beginnt am Schleifenanfang hinter BPL
loop        asl                             ; 03d2  2
            ora $1800                       ; 03d3  4    VIA 1: serielle Leitungen
            sta cells+10                    ; 03d6  4
            lda $1800                       ; 03d9  4    VIA 1: serielle Leitungen
            asl                             ; 03dc  2
            ora $1800                       ; 03dd  4    VIA 1: serielle Leitungen
            asl                             ; 03e0  2
            asl                             ; 03e1  2
            asl                             ; 03e2  2
            ora $1800                       ; 03e3  4    VIA 1: serielle Leitungen
            asl                             ; 03e6  2
            ora $1800                       ; 03e7  4    VIA 1: serielle Leitungen
            sta cells+11                    ; 03ea  4
            lda $1800                       ; 03ed  4    VIA 1: serielle Leitungen
            asl                             ; 03f0  2
            ora $1800                       ; 03f1  4    VIA 1: serielle Leitungen
            asl                             ; 03f4  2
            asl                             ; 03f5  2
            asl                             ; 03f6  2
            ora $1800                       ; 03f7  4    VIA 1: serielle Leitungen
            asl                             ; 03fa  2
            ora $1800                       ; 03fb  4    VIA 1: serielle Leitungen
            sta cells+12                    ; 03fe  4
            lda $1800                       ; 0401  4    VIA 1: serielle Leitungen
base3       ldx cells,y                     ; 0404  4/5
            asl                             ; 0407  2
            ora $1800                       ; 0408  4    VIA 1: serielle Leitungen
            asl                             ; 040b  2
            asl                             ; 040c  2
            asl                             ; 040d  2
            ora $1800                       ; 040e  4    VIA 1: serielle Leitungen
            asl                             ; 0411  2
            ora $1800                       ; 0412  4    VIA 1: serielle Leitungen
            sta cells+13                    ; 0415  4
entry       lda $1800                       ; 0418  4    VIA 1: serielle Leitungen
            stx dummy                       ; 041b  4
            asl                             ; 041e  2
            ora $1800                       ; 041f  4    VIA 1: serielle Leitungen
            asl                             ; 0422  2
            asl                             ; 0423  2
            asl                             ; 0424  2
            ora $1800                       ; 0425  4    VIA 1: serielle Leitungen
            asl                             ; 0428  2
            ora $1800                       ; 0429  4    VIA 1: serielle Leitungen
            sta cells+14                    ; 042c  4
            lda $1800                       ; 042f  4    VIA 1: serielle Leitungen
            asl                             ; 0432  2
            ora $1800                       ; 0433  4    VIA 1: serielle Leitungen
            asl                             ; 0436  2
            asl                             ; 0437  2
            asl                             ; 0438  2
            ora $1800                       ; 0439  4    VIA 1: serielle Leitungen
            asl                             ; 043c  2
            ora $1800                       ; 043d  4    VIA 1: serielle Leitungen
            sta cells+15                    ; 0440  4
            dey                             ; 0443  2
            bpl cont                        ; 0444  2/3
            jmp exit                        ; 0446  3
cont        lda $1800                       ; 0449  4    VIA 1: serielle Leitungen
            asl                             ; 044c  2
            ora $1800                       ; 044d  4    VIA 1: serielle Leitungen
            asl                             ; 0450  2
            asl                             ; 0451  2
            asl                             ; 0452  2
            ora $1800                       ; 0453  4    VIA 1: serielle Leitungen
            asl                             ; 0456  2
            ora $1800                       ; 0457  4    VIA 1: serielle Leitungen
            sta cells                       ; 045a  4
            lda $1800                       ; 045d  4    VIA 1: serielle Leitungen
            asl                             ; 0460  2
            ora $1800                       ; 0461  4    VIA 1: serielle Leitungen
            asl                             ; 0464  2
            asl                             ; 0465  2
            asl                             ; 0466  2
            ora $1800                       ; 0467  4    VIA 1: serielle Leitungen
            asl                             ; 046a  2
            ora $1800                       ; 046b  4    VIA 1: serielle Leitungen
            sta cells+1                     ; 046e  4
base0       ldx cells,y                     ; 0471  4/5
            lda $1800                       ; 0474  4    VIA 1: serielle Leitungen
            asl                             ; 0477  2
            ora $1800                       ; 0478  4    VIA 1: serielle Leitungen
            asl                             ; 047b  2
            asl                             ; 047c  2
            asl                             ; 047d  2
            ora $1800                       ; 047e  4    VIA 1: serielle Leitungen
            stx dummy                       ; 0481  4
            asl                             ; 0484  2
            ora $1800                       ; 0485  4    VIA 1: serielle Leitungen
            sta cells+2                     ; 0488  4
            lda $1800                       ; 048b  4    VIA 1: serielle Leitungen
            asl                             ; 048e  2
            ora $1800                       ; 048f  4    VIA 1: serielle Leitungen
            asl                             ; 0492  2
            asl                             ; 0493  2
            asl                             ; 0494  2
            ora $1800                       ; 0495  4    VIA 1: serielle Leitungen
            asl                             ; 0498  2
            ora $1800                       ; 0499  4    VIA 1: serielle Leitungen
            sta cells+3                     ; 049c  4
            lda $1800                       ; 049f  4    VIA 1: serielle Leitungen
            asl                             ; 04a2  2
            ora $1800                       ; 04a3  4    VIA 1: serielle Leitungen
            asl                             ; 04a6  2
            asl                             ; 04a7  2
            asl                             ; 04a8  2
            ora $1800                       ; 04a9  4    VIA 1: serielle Leitungen
base1       ldx cells,y                     ; 04ac  4/5
            asl                             ; 04af  2
            ora $1800                       ; 04b0  4    VIA 1: serielle Leitungen
            sta cells+4                     ; 04b3  4
            lda $1800                       ; 04b6  4    VIA 1: serielle Leitungen
            asl                             ; 04b9  2
            ora $1800                       ; 04ba  4    VIA 1: serielle Leitungen
            asl                             ; 04bd  2
            asl                             ; 04be  2
            asl                             ; 04bf  2
            ora $1800                       ; 04c0  4    VIA 1: serielle Leitungen
            asl                             ; 04c3  2
            ora $1800                       ; 04c4  4    VIA 1: serielle Leitungen
            sta cells+5                     ; 04c7  4
            lda $1800                       ; 04ca  4    VIA 1: serielle Leitungen
            stx dummy                       ; 04cd  4
            asl                             ; 04d0  2
            ora $1800                       ; 04d1  4    VIA 1: serielle Leitungen
            asl                             ; 04d4  2
            asl                             ; 04d5  2
            asl                             ; 04d6  2
            ora $1800                       ; 04d7  4    VIA 1: serielle Leitungen
            asl                             ; 04da  2
            ora $1800                       ; 04db  4    VIA 1: serielle Leitungen
            sta cells+6                     ; 04de  4
            lda $1800                       ; 04e1  4    VIA 1: serielle Leitungen
            asl                             ; 04e4  2
            ora $1800                       ; 04e5  4    VIA 1: serielle Leitungen
            asl                             ; 04e8  2
            asl                             ; 04e9  2
            asl                             ; 04ea  2
            ora $1800                       ; 04eb  4    VIA 1: serielle Leitungen
base2       ldx cells,y                     ; 04ee  4/5
            asl                             ; 04f1  2
            ora $1800                       ; 04f2  4    VIA 1: serielle Leitungen
            sta cells+7                     ; 04f5  4
            lda $1800                       ; 04f8  4    VIA 1: serielle Leitungen
            asl                             ; 04fb  2
            ora $1800                       ; 04fc  4    VIA 1: serielle Leitungen
            asl                             ; 04ff  2
            asl                             ; 0500  2
            asl                             ; 0501  2
            ora $1800                       ; 0502  4    VIA 1: serielle Leitungen
            asl                             ; 0505  2
            ora $1800                       ; 0506  4    VIA 1: serielle Leitungen
            sta cells+8                     ; 0509  4
            lda $1800                       ; 050c  4    VIA 1: serielle Leitungen
            asl                             ; 050f  2
            ora $1800                       ; 0510  4    VIA 1: serielle Leitungen
            asl                             ; 0513  2
            asl                             ; 0514  2
            asl                             ; 0515  2
            ora $1800                       ; 0516  4    VIA 1: serielle Leitungen
            asl                             ; 0519  2
            ora $1800                       ; 051a  4    VIA 1: serielle Leitungen
            sta cells+9                     ; 051d  4
            lda $1800                       ; 0520  4    VIA 1: serielle Leitungen
            asl                             ; 0523  2
            stx dummy                       ; 0524  4
            ora $1800                       ; 0527  4    VIA 1: serielle Leitungen
            asl                             ; 052a  2
            asl                             ; 052b  2
            asl                             ; 052c  2
            ora $1800                       ; 052d  4    VIA 1: serielle Leitungen
            jmp loop                        ; 0530  3
exit        lda #$11                        ; 0533  2    kurzer Lauf: warten, bis der C64 fertig ist
            sec                             ; 0535  2
            sbc rows+1                      ; 0536  4
            tax                             ; 0539  2
x1          ldy #$6a                        ; 053a  2
x2          dey                             ; 053c  2
            bne x2                          ; 053d  2/3
            dex                             ; 053f  2
            bne x1                          ; 0540  2/3
            ldx #$0f                        ; 0542  2
c1          lda cells,x                     ; 0544  4/5
want        cmp @w $00,x                    ; 0547  4/5
            bne bad                         ; 054a  2/3
            dex                             ; 054c  2
            bpl c1                          ; 054d  2/3
            lda #$08                        ; 054f  2
            bne res                         ; 0551  2/3
bad         lda #$0a                        ; 0553  2
res         sta $1800                       ; 0555  4    CLK low: fertig, DATA low: falsch
            ldy #$50                        ; 0558  2
r1          dey                             ; 055a  2
            bne r1                          ; 055b  2/3
            lda #$00                        ; 055d  2
            sta $1800                       ; 055f  4    VIA 1: serielle Leitungen
            jmp main                        ; 0562  3
quit        cli                             ; 0565  2
            rts                             ; 0566  6
            .here
            .bend
