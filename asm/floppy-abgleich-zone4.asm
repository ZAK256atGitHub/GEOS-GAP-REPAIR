; Laufwerk, Zone 4: Abgleich
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Spuren 31-35, 17 Sektoren, 32 Takte je Byte
; Laeuft ab $0300 in den DOS-Puffern, gestartet mit M-E, kehrt mit RTS ins DOS zurueck.
; Die ersten 96 Byte sind in allen Zonen gleich und stehen nur einmal im Programm (floppy-abgleich-kopf.asm),
; hier dienen sie nur den Marken (.virtual).

test_z4 .block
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
            .byte $b0, $05                  ; Teil von: jmp quit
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
            nop                             ; 03cb  2
            nop                             ; 03cc  2
            nop                             ; 03cd  2
            nop                             ; 03ce  2
            nop                             ; 03cf  2
            nop                             ; 03d0  2
            nop                             ; 03d1  2
            nop                             ; 03d2  2
            nop                             ; 03d3  2
            nop                             ; 03d4  2
            nop                             ; 03d5  2
            nop                             ; 03d6  2
            nop                             ; 03d7  2
            nop                             ; 03d8  2
            nop                             ; 03d9  2
            ldx #$55                        ; 03da  2
rows        ldy #$10                        ; 03dc  2
            jmp entry                       ; 03de  3

; --- Schreibschleife nach PLAN, im Speicher ab dem Befehl hinter JMP
; Zaehlung der Spalten beginnt am Schleifenanfang hinter BPL
loop
base0       ldx cells,y                     ; 03e1  4/5
            lda $1800                       ; 03e4  4    VIA 1: serielle Leitungen
            nop                             ; 03e7  2
            asl                             ; 03e8  2
            ora $1800                       ; 03e9  4    VIA 1: serielle Leitungen
            asl                             ; 03ec  2
            asl                             ; 03ed  2
            asl                             ; 03ee  2
            ora $1800                       ; 03ef  4    VIA 1: serielle Leitungen
            nop                             ; 03f2  2
            asl                             ; 03f3  2
            ora $1800                       ; 03f4  4    VIA 1: serielle Leitungen
            nop                             ; 03f7  2
            sta cells                       ; 03f8  4
            nop                             ; 03fb  2
            lda $1800                       ; 03fc  4    VIA 1: serielle Leitungen
            nop                             ; 03ff  2
            asl                             ; 0400  2
            ora $1800                       ; 0401  4    VIA 1: serielle Leitungen
            asl                             ; 0404  2
            asl                             ; 0405  2
            asl                             ; 0406  2
            ora $1800                       ; 0407  4    VIA 1: serielle Leitungen
            asl                             ; 040a  2
            nop                             ; 040b  2
            ora $1800                       ; 040c  4    VIA 1: serielle Leitungen
            sta cells+1                     ; 040f  4
            lda $1800                       ; 0412  4    VIA 1: serielle Leitungen
            stx dummy                       ; 0415  4
            asl                             ; 0418  2
            ora $1800                       ; 0419  4    VIA 1: serielle Leitungen
            asl                             ; 041c  2
            asl                             ; 041d  2
            nop                             ; 041e  2
            asl                             ; 041f  2
            ora $1800                       ; 0420  4    VIA 1: serielle Leitungen
            asl                             ; 0423  2
            nop                             ; 0424  2
            ora $1800                       ; 0425  4    VIA 1: serielle Leitungen
            nop                             ; 0428  2
            sta cells+2                     ; 0429  4
            lda $1800                       ; 042c  4    VIA 1: serielle Leitungen
            nop                             ; 042f  2
            asl                             ; 0430  2
            ora $1800                       ; 0431  4    VIA 1: serielle Leitungen
            asl                             ; 0434  2
            asl                             ; 0435  2
            nop                             ; 0436  2
            asl                             ; 0437  2
            ora $1800                       ; 0438  4    VIA 1: serielle Leitungen
            asl                             ; 043b  2
            nop                             ; 043c  2
            ora $1800                       ; 043d  4    VIA 1: serielle Leitungen
            sta cells+3                     ; 0440  4
            nop                             ; 0443  2
            nop                             ; 0444  2
            nop                             ; 0445  2
            nop                             ; 0446  2
base1       ldx cells,y                     ; 0447  4/5
            lda $1800                       ; 044a  4    VIA 1: serielle Leitungen
            nop                             ; 044d  2
            asl                             ; 044e  2
            ora $1800                       ; 044f  4    VIA 1: serielle Leitungen
            asl                             ; 0452  2
            asl                             ; 0453  2
            asl                             ; 0454  2
            ora $1800                       ; 0455  4    VIA 1: serielle Leitungen
            nop                             ; 0458  2
            asl                             ; 0459  2
            ora $1800                       ; 045a  4    VIA 1: serielle Leitungen
            nop                             ; 045d  2
            sta cells+4                     ; 045e  4
            nop                             ; 0461  2
            lda $1800                       ; 0462  4    VIA 1: serielle Leitungen
            nop                             ; 0465  2
            asl                             ; 0466  2
            ora $1800                       ; 0467  4    VIA 1: serielle Leitungen
            asl                             ; 046a  2
            asl                             ; 046b  2
            asl                             ; 046c  2
            ora $1800                       ; 046d  4    VIA 1: serielle Leitungen
            asl                             ; 0470  2
            nop                             ; 0471  2
            ora $1800                       ; 0472  4    VIA 1: serielle Leitungen
            sta cells+5                     ; 0475  4
            lda $1800                       ; 0478  4    VIA 1: serielle Leitungen
            stx dummy                       ; 047b  4
            asl                             ; 047e  2
            ora $1800                       ; 047f  4    VIA 1: serielle Leitungen
            asl                             ; 0482  2
            asl                             ; 0483  2
            nop                             ; 0484  2
            asl                             ; 0485  2
            ora $1800                       ; 0486  4    VIA 1: serielle Leitungen
            asl                             ; 0489  2
            nop                             ; 048a  2
            ora $1800                       ; 048b  4    VIA 1: serielle Leitungen
            nop                             ; 048e  2
            sta cells+6                     ; 048f  4
            lda $1800                       ; 0492  4    VIA 1: serielle Leitungen
            nop                             ; 0495  2
            asl                             ; 0496  2
            ora $1800                       ; 0497  4    VIA 1: serielle Leitungen
            asl                             ; 049a  2
            asl                             ; 049b  2
            nop                             ; 049c  2
            asl                             ; 049d  2
            ora $1800                       ; 049e  4    VIA 1: serielle Leitungen
            asl                             ; 04a1  2
            nop                             ; 04a2  2
            ora $1800                       ; 04a3  4    VIA 1: serielle Leitungen
            sta cells+7                     ; 04a6  4
            nop                             ; 04a9  2
            nop                             ; 04aa  2
            nop                             ; 04ab  2
            nop                             ; 04ac  2
base2       ldx cells,y                     ; 04ad  4/5
            lda $1800                       ; 04b0  4    VIA 1: serielle Leitungen
            nop                             ; 04b3  2
            asl                             ; 04b4  2
            ora $1800                       ; 04b5  4    VIA 1: serielle Leitungen
            asl                             ; 04b8  2
            asl                             ; 04b9  2
            asl                             ; 04ba  2
            ora $1800                       ; 04bb  4    VIA 1: serielle Leitungen
            nop                             ; 04be  2
            asl                             ; 04bf  2
            ora $1800                       ; 04c0  4    VIA 1: serielle Leitungen
            nop                             ; 04c3  2
            sta cells+8                     ; 04c4  4
            nop                             ; 04c7  2
            lda $1800                       ; 04c8  4    VIA 1: serielle Leitungen
            nop                             ; 04cb  2
            asl                             ; 04cc  2
            ora $1800                       ; 04cd  4    VIA 1: serielle Leitungen
            asl                             ; 04d0  2
            asl                             ; 04d1  2
            asl                             ; 04d2  2
            ora $1800                       ; 04d3  4    VIA 1: serielle Leitungen
            asl                             ; 04d6  2
            nop                             ; 04d7  2
            ora $1800                       ; 04d8  4    VIA 1: serielle Leitungen
            sta cells+9                     ; 04db  4
            lda $1800                       ; 04de  4    VIA 1: serielle Leitungen
            stx dummy                       ; 04e1  4
            asl                             ; 04e4  2
            ora $1800                       ; 04e5  4    VIA 1: serielle Leitungen
            asl                             ; 04e8  2
            asl                             ; 04e9  2
            nop                             ; 04ea  2
            asl                             ; 04eb  2
            ora $1800                       ; 04ec  4    VIA 1: serielle Leitungen
            asl                             ; 04ef  2
            nop                             ; 04f0  2
            ora $1800                       ; 04f1  4    VIA 1: serielle Leitungen
            nop                             ; 04f4  2
            sta cells+10                    ; 04f5  4
            lda $1800                       ; 04f8  4    VIA 1: serielle Leitungen
            nop                             ; 04fb  2
            asl                             ; 04fc  2
            ora $1800                       ; 04fd  4    VIA 1: serielle Leitungen
            asl                             ; 0500  2
            asl                             ; 0501  2
            nop                             ; 0502  2
            asl                             ; 0503  2
            ora $1800                       ; 0504  4    VIA 1: serielle Leitungen
            asl                             ; 0507  2
            nop                             ; 0508  2
            ora $1800                       ; 0509  4    VIA 1: serielle Leitungen
            sta cells+11                    ; 050c  4
            nop                             ; 050f  2
            nop                             ; 0510  2
            nop                             ; 0511  2
            nop                             ; 0512  2
base3       ldx cells,y                     ; 0513  4/5
            lda $1800                       ; 0516  4    VIA 1: serielle Leitungen
            nop                             ; 0519  2
            asl                             ; 051a  2
            ora $1800                       ; 051b  4    VIA 1: serielle Leitungen
            asl                             ; 051e  2
            asl                             ; 051f  2
            asl                             ; 0520  2
            ora $1800                       ; 0521  4    VIA 1: serielle Leitungen
            nop                             ; 0524  2
            asl                             ; 0525  2
            ora $1800                       ; 0526  4    VIA 1: serielle Leitungen
            nop                             ; 0529  2
            sta cells+12                    ; 052a  4
            nop                             ; 052d  2
            lda $1800                       ; 052e  4    VIA 1: serielle Leitungen
            nop                             ; 0531  2
            asl                             ; 0532  2
            ora $1800                       ; 0533  4    VIA 1: serielle Leitungen
            asl                             ; 0536  2
            asl                             ; 0537  2
            asl                             ; 0538  2
            ora $1800                       ; 0539  4    VIA 1: serielle Leitungen
            asl                             ; 053c  2
            nop                             ; 053d  2
            ora $1800                       ; 053e  4    VIA 1: serielle Leitungen
            sta cells+13                    ; 0541  4
entry       lda $1800                       ; 0544  4    VIA 1: serielle Leitungen
            stx dummy                       ; 0547  4
            asl                             ; 054a  2
            ora $1800                       ; 054b  4    VIA 1: serielle Leitungen
            asl                             ; 054e  2
            asl                             ; 054f  2
            nop                             ; 0550  2
            asl                             ; 0551  2
            ora $1800                       ; 0552  4    VIA 1: serielle Leitungen
            asl                             ; 0555  2
            nop                             ; 0556  2
            ora $1800                       ; 0557  4    VIA 1: serielle Leitungen
            nop                             ; 055a  2
            sta cells+14                    ; 055b  4
            lda $1800                       ; 055e  4    VIA 1: serielle Leitungen
            nop                             ; 0561  2
            asl                             ; 0562  2
            ora $1800                       ; 0563  4    VIA 1: serielle Leitungen
            asl                             ; 0566  2
            asl                             ; 0567  2
            nop                             ; 0568  2
            asl                             ; 0569  2
            ora $1800                       ; 056a  4    VIA 1: serielle Leitungen
            asl                             ; 056d  2
            nop                             ; 056e  2
            ora $1800                       ; 056f  4    VIA 1: serielle Leitungen
            sta cells+15                    ; 0572  4
            dey                             ; 0575  2
            bpl cont                        ; 0576  2/3
            jmp exit                        ; 0578  3
cont        jmp loop                        ; 057b  3
exit        lda #$11                        ; 057e  2    kurzer Lauf: warten, bis der C64 fertig ist
            sec                             ; 0580  2
            sbc rows+1                      ; 0581  4
            tax                             ; 0584  2
x1          ldy #$82                        ; 0585  2
x2          dey                             ; 0587  2
            bne x2                          ; 0588  2/3
            dex                             ; 058a  2
            bne x1                          ; 058b  2/3
            ldx #$0f                        ; 058d  2
c1          lda cells,x                     ; 058f  4/5
want        cmp @w $00,x                    ; 0592  4/5
            bne bad                         ; 0595  2/3
            dex                             ; 0597  2
            bpl c1                          ; 0598  2/3
            lda #$08                        ; 059a  2
            bne res                         ; 059c  2/3
bad         lda #$0a                        ; 059e  2
res         sta $1800                       ; 05a0  4    CLK low: fertig, DATA low: falsch
            ldy #$50                        ; 05a3  2
r1          dey                             ; 05a5  2
            bne r1                          ; 05a6  2/3
            lda #$00                        ; 05a8  2
            sta $1800                       ; 05aa  4    VIA 1: serielle Leitungen
            jmp main                        ; 05ad  3
quit        cli                             ; 05b0  2
            rts                             ; 05b1  6
            .here
            .bend
