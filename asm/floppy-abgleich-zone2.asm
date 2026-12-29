; Laufwerk, Zone 2: Abgleich
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Spuren 18-24, 19 Sektoren, 28 Takte je Byte
; Laeuft ab $0300 in den DOS-Puffern, gestartet mit M-E, kehrt mit RTS ins DOS zurueck.
; Die ersten 96 Byte sind in allen Zonen gleich und stehen nur einmal im Programm (floppy-abgleich-kopf.asm),
; hier dienen sie nur den Marken (.virtual).

test_z2 .block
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
            .byte $7e, $05                  ; Teil von: jmp quit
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
            ldx #$55                        ; 03d0  2
rows        ldy #$10                        ; 03d2  2
            jmp entry                       ; 03d4  3

; --- Schreibschleife nach PLAN, im Speicher ab dem Befehl hinter JMP
; Zaehlung der Spalten beginnt am Schleifenanfang hinter BPL
loop        lda $1800                       ; 03d7  4    VIA 1: serielle Leitungen
            asl                             ; 03da  2
            ora $1800                       ; 03db  4    VIA 1: serielle Leitungen
            asl                             ; 03de  2
            asl                             ; 03df  2
            asl                             ; 03e0  2
            ora $1800                       ; 03e1  4    VIA 1: serielle Leitungen
            asl                             ; 03e4  2
            ora $1800                       ; 03e5  4    VIA 1: serielle Leitungen
            sta cells                       ; 03e8  4
            lda $1800                       ; 03eb  4    VIA 1: serielle Leitungen
            asl                             ; 03ee  2
base0       ldx cells,y                     ; 03ef  4/5
            ora $1800                       ; 03f2  4    VIA 1: serielle Leitungen
            asl                             ; 03f5  2
            asl                             ; 03f6  2
            asl                             ; 03f7  2
            ora $1800                       ; 03f8  4    VIA 1: serielle Leitungen
            asl                             ; 03fb  2
            ora $1800                       ; 03fc  4    VIA 1: serielle Leitungen
            nop                             ; 03ff  2
            sta cells+1                     ; 0400  4
            lda $1800                       ; 0403  4    VIA 1: serielle Leitungen
            nop                             ; 0406  2
            asl                             ; 0407  2
            ora $1800                       ; 0408  4    VIA 1: serielle Leitungen
            asl                             ; 040b  2
            asl                             ; 040c  2
            asl                             ; 040d  2
            ora $1800                       ; 040e  4    VIA 1: serielle Leitungen
            asl                             ; 0411  2
            stx dummy                       ; 0412  4
            ora $1800                       ; 0415  4    VIA 1: serielle Leitungen
            sta cells+2                     ; 0418  4
            lda $1800                       ; 041b  4    VIA 1: serielle Leitungen
            asl                             ; 041e  2
            ora $1800                       ; 041f  4    VIA 1: serielle Leitungen
            asl                             ; 0422  2
            asl                             ; 0423  2
            asl                             ; 0424  2
            ora $1800                       ; 0425  4    VIA 1: serielle Leitungen
            asl                             ; 0428  2
            ora $1800                       ; 0429  4    VIA 1: serielle Leitungen
            sta cells+3                     ; 042c  4
            nop                             ; 042f  2
            nop                             ; 0430  2
            nop                             ; 0431  2
            nop                             ; 0432  2
            lda $1800                       ; 0433  4    VIA 1: serielle Leitungen
            asl                             ; 0436  2
            ora $1800                       ; 0437  4    VIA 1: serielle Leitungen
            asl                             ; 043a  2
            asl                             ; 043b  2
            asl                             ; 043c  2
            ora $1800                       ; 043d  4    VIA 1: serielle Leitungen
            asl                             ; 0440  2
            ora $1800                       ; 0441  4    VIA 1: serielle Leitungen
            sta cells+4                     ; 0444  4
            lda $1800                       ; 0447  4    VIA 1: serielle Leitungen
            asl                             ; 044a  2
base1       ldx cells,y                     ; 044b  4/5
            ora $1800                       ; 044e  4    VIA 1: serielle Leitungen
            asl                             ; 0451  2
            asl                             ; 0452  2
            asl                             ; 0453  2
            ora $1800                       ; 0454  4    VIA 1: serielle Leitungen
            asl                             ; 0457  2
            ora $1800                       ; 0458  4    VIA 1: serielle Leitungen
            nop                             ; 045b  2
            sta cells+5                     ; 045c  4
            lda $1800                       ; 045f  4    VIA 1: serielle Leitungen
            nop                             ; 0462  2
            asl                             ; 0463  2
            ora $1800                       ; 0464  4    VIA 1: serielle Leitungen
            asl                             ; 0467  2
            asl                             ; 0468  2
            asl                             ; 0469  2
            ora $1800                       ; 046a  4    VIA 1: serielle Leitungen
            asl                             ; 046d  2
            stx dummy                       ; 046e  4
            ora $1800                       ; 0471  4    VIA 1: serielle Leitungen
            sta cells+6                     ; 0474  4
            lda $1800                       ; 0477  4    VIA 1: serielle Leitungen
            asl                             ; 047a  2
            ora $1800                       ; 047b  4    VIA 1: serielle Leitungen
            asl                             ; 047e  2
            asl                             ; 047f  2
            asl                             ; 0480  2
            ora $1800                       ; 0481  4    VIA 1: serielle Leitungen
            asl                             ; 0484  2
            ora $1800                       ; 0485  4    VIA 1: serielle Leitungen
            sta cells+7                     ; 0488  4
            nop                             ; 048b  2
            nop                             ; 048c  2
            nop                             ; 048d  2
            nop                             ; 048e  2
            lda $1800                       ; 048f  4    VIA 1: serielle Leitungen
            asl                             ; 0492  2
            ora $1800                       ; 0493  4    VIA 1: serielle Leitungen
            asl                             ; 0496  2
            asl                             ; 0497  2
            asl                             ; 0498  2
            ora $1800                       ; 0499  4    VIA 1: serielle Leitungen
            asl                             ; 049c  2
            ora $1800                       ; 049d  4    VIA 1: serielle Leitungen
            sta cells+8                     ; 04a0  4
            lda $1800                       ; 04a3  4    VIA 1: serielle Leitungen
            asl                             ; 04a6  2
base2       ldx cells,y                     ; 04a7  4/5
            ora $1800                       ; 04aa  4    VIA 1: serielle Leitungen
            asl                             ; 04ad  2
            asl                             ; 04ae  2
            asl                             ; 04af  2
            ora $1800                       ; 04b0  4    VIA 1: serielle Leitungen
            asl                             ; 04b3  2
            ora $1800                       ; 04b4  4    VIA 1: serielle Leitungen
            nop                             ; 04b7  2
            sta cells+9                     ; 04b8  4
            lda $1800                       ; 04bb  4    VIA 1: serielle Leitungen
            nop                             ; 04be  2
            asl                             ; 04bf  2
            ora $1800                       ; 04c0  4    VIA 1: serielle Leitungen
            asl                             ; 04c3  2
            asl                             ; 04c4  2
            asl                             ; 04c5  2
            ora $1800                       ; 04c6  4    VIA 1: serielle Leitungen
            asl                             ; 04c9  2
            stx dummy                       ; 04ca  4
            ora $1800                       ; 04cd  4    VIA 1: serielle Leitungen
            sta cells+10                    ; 04d0  4
            lda $1800                       ; 04d3  4    VIA 1: serielle Leitungen
            asl                             ; 04d6  2
            ora $1800                       ; 04d7  4    VIA 1: serielle Leitungen
            asl                             ; 04da  2
            asl                             ; 04db  2
            asl                             ; 04dc  2
            ora $1800                       ; 04dd  4    VIA 1: serielle Leitungen
            asl                             ; 04e0  2
            ora $1800                       ; 04e1  4    VIA 1: serielle Leitungen
            sta cells+11                    ; 04e4  4
            nop                             ; 04e7  2
            nop                             ; 04e8  2
            nop                             ; 04e9  2
            nop                             ; 04ea  2
            lda $1800                       ; 04eb  4    VIA 1: serielle Leitungen
            asl                             ; 04ee  2
            ora $1800                       ; 04ef  4    VIA 1: serielle Leitungen
            asl                             ; 04f2  2
            asl                             ; 04f3  2
            asl                             ; 04f4  2
            ora $1800                       ; 04f5  4    VIA 1: serielle Leitungen
            asl                             ; 04f8  2
            ora $1800                       ; 04f9  4    VIA 1: serielle Leitungen
            sta cells+12                    ; 04fc  4
            lda $1800                       ; 04ff  4    VIA 1: serielle Leitungen
            asl                             ; 0502  2
base3       ldx cells,y                     ; 0503  4/5
            ora $1800                       ; 0506  4    VIA 1: serielle Leitungen
            asl                             ; 0509  2
            asl                             ; 050a  2
            asl                             ; 050b  2
            ora $1800                       ; 050c  4    VIA 1: serielle Leitungen
            asl                             ; 050f  2
            ora $1800                       ; 0510  4    VIA 1: serielle Leitungen
            nop                             ; 0513  2
            sta cells+13                    ; 0514  4
entry       lda $1800                       ; 0517  4    VIA 1: serielle Leitungen
            nop                             ; 051a  2
            asl                             ; 051b  2
            ora $1800                       ; 051c  4    VIA 1: serielle Leitungen
            asl                             ; 051f  2
            asl                             ; 0520  2
            asl                             ; 0521  2
            ora $1800                       ; 0522  4    VIA 1: serielle Leitungen
            asl                             ; 0525  2
            stx dummy                       ; 0526  4
            ora $1800                       ; 0529  4    VIA 1: serielle Leitungen
            sta cells+14                    ; 052c  4
            lda $1800                       ; 052f  4    VIA 1: serielle Leitungen
            asl                             ; 0532  2
            ora $1800                       ; 0533  4    VIA 1: serielle Leitungen
            asl                             ; 0536  2
            asl                             ; 0537  2
            asl                             ; 0538  2
            ora $1800                       ; 0539  4    VIA 1: serielle Leitungen
            asl                             ; 053c  2
            ora $1800                       ; 053d  4    VIA 1: serielle Leitungen
            sta cells+15                    ; 0540  4
            dey                             ; 0543  2
            bpl cont                        ; 0544  2/3
            jmp exit                        ; 0546  3
cont        jmp loop                        ; 0549  3
exit        lda #$11                        ; 054c  2    kurzer Lauf: warten, bis der C64 fertig ist
            sec                             ; 054e  2
            sbc rows+1                      ; 054f  4
            tax                             ; 0552  2
x1          ldy #$72                        ; 0553  2
x2          dey                             ; 0555  2
            bne x2                          ; 0556  2/3
            dex                             ; 0558  2
            bne x1                          ; 0559  2/3
            ldx #$0f                        ; 055b  2
c1          lda cells,x                     ; 055d  4/5
want        cmp @w $00,x                    ; 0560  4/5
            bne bad                         ; 0563  2/3
            dex                             ; 0565  2
            bpl c1                          ; 0566  2/3
            lda #$08                        ; 0568  2
            bne res                         ; 056a  2/3
bad         lda #$0a                        ; 056c  2
res         sta $1800                       ; 056e  4    CLK low: fertig, DATA low: falsch
            ldy #$50                        ; 0571  2
r1          dey                             ; 0573  2
            bne r1                          ; 0574  2/3
            lda #$00                        ; 0576  2
            sta $1800                       ; 0578  4    VIA 1: serielle Leitungen
            jmp main                        ; 057b  3
quit        cli                             ; 057e  2
            rts                             ; 057f  6
            .here
            .bend
