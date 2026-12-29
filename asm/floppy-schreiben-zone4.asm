; Laufwerk, Zone 4: Spur schreiben
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Spuren 31-35, 17 Sektoren, 32 Takte je Byte

; Schreibcode ab $0000:
; Alles, was waehrend des Schreibens im Laufwerk steht. Der Kopf ist hier schon an und
; schreibt laufend $55, solange der Puffer empfangen wird: Das loescht die Spur.

schreiben_z4 .block
            .logical $00
str1        .byte $ff, $67, $55, $55, $67, $55, $4a
str2        .byte $ff, $67, $55, $55, $67, $55, $55, $55, $55, $55, $00, $00, $00, $00, $00, $00
            .byte $00, $00, $00, $52
hvar        .fill 51, $00
tmp         .byte $00
sec_        .byte $00
lo          .byte $80
hi          .byte $03

; --- Pufferbyte: Startimpuls auf CLK, dann 8 Bit auf DATA im festen Abstand von 18 Takten
rx          lda $1800                       ; 0052  4    VIA 1: serielle Leitungen
            and #$04                        ; 0055  2
            beq rx                          ; 0057  2/3
            ldx #$09                        ; 0059  2
            nop                             ; 005b  2
            nop                             ; 005c  2
rxb         lsr                             ; 005d  2
            ror tmp                         ; 005e  5
            nop                             ; 0060  2
            lda $1800                       ; 0061  4    VIA 1: serielle Leitungen
            dex                             ; 0064  2
            bne rxb                         ; 0065  2/3
            lda tmp                         ; 0067  3
dest        sta $03c0                       ; 0069  4
            inc dest+1                      ; 006c  5
            bne rx                          ; 006e  2/3
            inc dest+2                      ; 0070  5
            lda dest+2                      ; 0072  3
            and #$08                        ; 0074  2
            beq rx                          ; 0076  2/3
            clv                             ; 0078  2    erste Luecke: $55 laufen schon, es fehlt das Ende
            ldy #$04                        ; 0079  2
            bne s1                          ; 007b  2/3

; --- Sektorende: Timing der letzten zwei Datenbyte siehe unten, dann Luecke und Sync
tail        ldy #$06                        ; 007d  2
s1          lda @w str1,y                   ; 007f  4/5
s1w         bvc s1w                         ; 0082  2/3
            clv                             ; 0084  2
            sta $1c01                       ; 0085  4    VIA 2: Schreib-/Lesekopf
            dey                             ; 0088  2
            bpl s1                          ; 0089  2/3
            ldx sec_                        ; 008b  3    das $FF ist noch nicht draussen
            cpx #$11                        ; 008d  2
            bne more                        ; 008f  2/3
            nop                             ; 0091  2    langsame Zonen: das letzte $67 ist noch unterwegs
            nop                             ; 0092  2
            nop                             ; 0093  2
            lda #$ee                        ; 0094  2
gate_off    sta $1c0c                       ; 0096  4    VIA 2: Lesen/Schreiben
            iny                             ; 0099  2    Y war $FF: Port wieder auf Lesen
            sty $1c03                       ; 009a  4    VIA 2: Richtung Port A
            jmp ($fffc)                     ; 009d  5

; --- waehrend das Sync laeuft: Header und Pufferadressen einsetzen (fester Ablauf)
more        lda #$08                        ; 00a0  2    CLK low: gleich kommt ein Sektor
            sta $1800                       ; 00a2  4    VIA 1: serielle Leitungen
            lda hvar,x                      ; 00a5  4
            sta str2+18                     ; 00a7  3
            lda hvar+17,x                   ; 00a9  4
            sta str2+17                     ; 00ab  3
            lda hvar+34,x                   ; 00ad  4
            sta str2+16                     ; 00af  3
            inc sec_                        ; 00b1  5
            lda lo                          ; 00b3  3
            clc                             ; 00b5  2
            adc #$40                        ; 00b6  2
            sta lo                          ; 00b8  3
            lda hi                          ; 00ba  3
            adc #$00                        ; 00bc  2
            sta hi                          ; 00be  3
            sta base0+2                     ; 00c0  4
            sta base1+2                     ; 00c3  4
            sta base2+2                     ; 00c6  4
            sta base3+2                     ; 00c9  4
            lda lo                          ; 00cc  3
            sta base0+1                     ; 00ce  4
            clc                             ; 00d1  2
            adc #$10                        ; 00d2  2
            sta base1+1                     ; 00d4  4
            clc                             ; 00d7  2
            adc #$10                        ; 00d8  2
            sta base2+1                     ; 00da  4
            clc                             ; 00dd  2
            adc #$10                        ; 00de  2
            sta base3+1                     ; 00e0  4
; Takte seit dem Speichern des $FF: dey 2, bpl 2, ldx 3, cpx 2, bne 3, dann die Arbeit
            nop                             ; 00e3  2
            nop                             ; 00e4  2
            nop                             ; 00e5  2
            nop                             ; 00e6  2
            nop                             ; 00e7  2
            nop                             ; 00e8  2
            nop                             ; 00e9  2
            nop                             ; 00ea  2
            nop                             ; 00eb  2
            clv                             ; 00ec  2
            ldy #$13                        ; 00ed  2
s2          lda @w str2,y                   ; 00ef  4/5  endet mit dem ersten $FF vor den Daten
s2w         bvc s2w                         ; 00f2  2/3
            clv                             ; 00f4  2
            sta $1c01                       ; 00f5  4    VIA 2: Schreib-/Lesekopf
            dey                             ; 00f8  2
            bpl s2                          ; 00f9  2/3
lock        bvc lock                        ; 00fb  2/3  endet 2..4 Takte nach einer Bytegrenze
            lda #$02                        ; 00fd  2
            sta $1800                       ; 00ff  4    VIA 1: serielle Leitungen
            nop                             ; 0102  2
            nop                             ; 0103  2
            nop                             ; 0104  2
            nop                             ; 0105  2
            nop                             ; 0106  2
            nop                             ; 0107  2
            lda #$00                        ; 0108  2
            sta $1800                       ; 010a  4    VIA 1: serielle Leitungen
            nop                             ; 010d  2
            nop                             ; 010e  2
            nop                             ; 010f  2
            nop                             ; 0110  2
            lda #$02                        ; 0111  2
            sta $1800                       ; 0113  4    VIA 1: serielle Leitungen
            nop                             ; 0116  2
            nop                             ; 0117  2
            nop                             ; 0118  2
            nop                             ; 0119  2
            lda #$00                        ; 011a  2
            sta $1800                       ; 011c  4    VIA 1: serielle Leitungen
            nop                             ; 011f  2
            nop                             ; 0120  2
            nop                             ; 0121  2
            nop                             ; 0122  2
            lda #$02                        ; 0123  2
            sta $1800                       ; 0125  4    VIA 1: serielle Leitungen
            nop                             ; 0128  2
            nop                             ; 0129  2
            lda #$00                        ; 012a  2
            sta $1800                       ; 012c  4    VIA 1: serielle Leitungen
            bit $24                         ; 012f  3
            nop                             ; 0131  2
            nop                             ; 0132  2
            nop                             ; 0133  2
            nop                             ; 0134  2
            nop                             ; 0135  2
            nop                             ; 0136  2
            nop                             ; 0137  2
            nop                             ; 0138  2
            nop                             ; 0139  2
            nop                             ; 013a  2
            nop                             ; 013b  2
            nop                             ; 013c  2
            nop                             ; 013d  2
            nop                             ; 013e  2
            nop                             ; 013f  2
            nop                             ; 0140  2
            nop                             ; 0141  2
            nop                             ; 0142  2
            nop                             ; 0143  2
            nop                             ; 0144  2
            nop                             ; 0145  2
            nop                             ; 0146  2
            nop                             ; 0147  2
            nop                             ; 0148  2
            nop                             ; 0149  2
            nop                             ; 014a  2
            nop                             ; 014b  2
            nop                             ; 014c  2
            nop                             ; 014d  2
            nop                             ; 014e  2
            nop                             ; 014f  2
            nop                             ; 0150  2
            nop                             ; 0151  2
            ldx #$55                        ; 0152  2
rows        ldy #$10                        ; 0154  2
            jmp entry                       ; 0156  3

; --- Schreibschleife nach PLAN, im Speicher ab dem Befehl hinter JMP
; Zaehlung der Spalten beginnt am Schleifenanfang hinter BPL
loop
base0       ldx @w $00,y                    ; 0159  4/5
            lda $1800                       ; 015c  4    VIA 1: serielle Leitungen
            nop                             ; 015f  2
            asl                             ; 0160  2
            ora $1800                       ; 0161  4    VIA 1: serielle Leitungen
            asl                             ; 0164  2
            asl                             ; 0165  2
            asl                             ; 0166  2
            ora $1800                       ; 0167  4    VIA 1: serielle Leitungen
            nop                             ; 016a  2
            asl                             ; 016b  2
            ora $1800                       ; 016c  4    VIA 1: serielle Leitungen
            nop                             ; 016f  2
            sta $1c01                       ; 0170  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 0173  2
            lda $1800                       ; 0174  4    VIA 1: serielle Leitungen
            nop                             ; 0177  2
            asl                             ; 0178  2
            ora $1800                       ; 0179  4    VIA 1: serielle Leitungen
            asl                             ; 017c  2
            asl                             ; 017d  2
            asl                             ; 017e  2
            ora $1800                       ; 017f  4    VIA 1: serielle Leitungen
            asl                             ; 0182  2
            nop                             ; 0183  2
            ora $1800                       ; 0184  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0187  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 018a  4    VIA 1: serielle Leitungen
            stx $1c01                       ; 018d  4    VIA 2: Schreib-/Lesekopf
            asl                             ; 0190  2
            ora $1800                       ; 0191  4    VIA 1: serielle Leitungen
            asl                             ; 0194  2
            asl                             ; 0195  2
            nop                             ; 0196  2
            asl                             ; 0197  2
            ora $1800                       ; 0198  4    VIA 1: serielle Leitungen
            asl                             ; 019b  2
            nop                             ; 019c  2
            ora $1800                       ; 019d  4    VIA 1: serielle Leitungen
            nop                             ; 01a0  2
            sta $1c01                       ; 01a1  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 01a4  4    VIA 1: serielle Leitungen
            nop                             ; 01a7  2
            asl                             ; 01a8  2
            ora $1800                       ; 01a9  4    VIA 1: serielle Leitungen
            asl                             ; 01ac  2
            asl                             ; 01ad  2
            nop                             ; 01ae  2
            asl                             ; 01af  2
            ora $1800                       ; 01b0  4    VIA 1: serielle Leitungen
            asl                             ; 01b3  2
            nop                             ; 01b4  2
            ora $1800                       ; 01b5  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01b8  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 01bb  2
            nop                             ; 01bc  2
            nop                             ; 01bd  2
            nop                             ; 01be  2
base1       ldx @w $00,y                    ; 01bf  4/5
            lda $1800                       ; 01c2  4    VIA 1: serielle Leitungen
            nop                             ; 01c5  2
            asl                             ; 01c6  2
            ora $1800                       ; 01c7  4    VIA 1: serielle Leitungen
            asl                             ; 01ca  2
            asl                             ; 01cb  2
            asl                             ; 01cc  2
            ora $1800                       ; 01cd  4    VIA 1: serielle Leitungen
            nop                             ; 01d0  2
            asl                             ; 01d1  2
            ora $1800                       ; 01d2  4    VIA 1: serielle Leitungen
            nop                             ; 01d5  2
            sta $1c01                       ; 01d6  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 01d9  2
            lda $1800                       ; 01da  4    VIA 1: serielle Leitungen
            nop                             ; 01dd  2
            asl                             ; 01de  2
            ora $1800                       ; 01df  4    VIA 1: serielle Leitungen
            asl                             ; 01e2  2
            asl                             ; 01e3  2
            asl                             ; 01e4  2
            ora $1800                       ; 01e5  4    VIA 1: serielle Leitungen
            asl                             ; 01e8  2
            nop                             ; 01e9  2
            ora $1800                       ; 01ea  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01ed  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 01f0  4    VIA 1: serielle Leitungen
            stx $1c01                       ; 01f3  4    VIA 2: Schreib-/Lesekopf
            asl                             ; 01f6  2
            ora $1800                       ; 01f7  4    VIA 1: serielle Leitungen
            asl                             ; 01fa  2
            asl                             ; 01fb  2
            nop                             ; 01fc  2
            asl                             ; 01fd  2
            ora $1800                       ; 01fe  4    VIA 1: serielle Leitungen
            asl                             ; 0201  2
            nop                             ; 0202  2
            ora $1800                       ; 0203  4    VIA 1: serielle Leitungen
            nop                             ; 0206  2
            sta $1c01                       ; 0207  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 020a  4    VIA 1: serielle Leitungen
            nop                             ; 020d  2
            asl                             ; 020e  2
            ora $1800                       ; 020f  4    VIA 1: serielle Leitungen
            asl                             ; 0212  2
            asl                             ; 0213  2
            nop                             ; 0214  2
            asl                             ; 0215  2
            ora $1800                       ; 0216  4    VIA 1: serielle Leitungen
            asl                             ; 0219  2
            nop                             ; 021a  2
            ora $1800                       ; 021b  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 021e  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 0221  2
            nop                             ; 0222  2
            nop                             ; 0223  2
            nop                             ; 0224  2
base2       ldx @w $00,y                    ; 0225  4/5
            lda $1800                       ; 0228  4    VIA 1: serielle Leitungen
            nop                             ; 022b  2
            asl                             ; 022c  2
            ora $1800                       ; 022d  4    VIA 1: serielle Leitungen
            asl                             ; 0230  2
            asl                             ; 0231  2
            asl                             ; 0232  2
            ora $1800                       ; 0233  4    VIA 1: serielle Leitungen
            nop                             ; 0236  2
            asl                             ; 0237  2
            ora $1800                       ; 0238  4    VIA 1: serielle Leitungen
            nop                             ; 023b  2
            sta $1c01                       ; 023c  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 023f  2
            lda $1800                       ; 0240  4    VIA 1: serielle Leitungen
            nop                             ; 0243  2
            asl                             ; 0244  2
            ora $1800                       ; 0245  4    VIA 1: serielle Leitungen
            asl                             ; 0248  2
            asl                             ; 0249  2
            asl                             ; 024a  2
            ora $1800                       ; 024b  4    VIA 1: serielle Leitungen
            asl                             ; 024e  2
            nop                             ; 024f  2
            ora $1800                       ; 0250  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0253  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0256  4    VIA 1: serielle Leitungen
            stx $1c01                       ; 0259  4    VIA 2: Schreib-/Lesekopf
            asl                             ; 025c  2
            ora $1800                       ; 025d  4    VIA 1: serielle Leitungen
            asl                             ; 0260  2
            asl                             ; 0261  2
            nop                             ; 0262  2
            asl                             ; 0263  2
            ora $1800                       ; 0264  4    VIA 1: serielle Leitungen
            asl                             ; 0267  2
            nop                             ; 0268  2
            ora $1800                       ; 0269  4    VIA 1: serielle Leitungen
            nop                             ; 026c  2
            sta $1c01                       ; 026d  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0270  4    VIA 1: serielle Leitungen
            nop                             ; 0273  2
            asl                             ; 0274  2
            ora $1800                       ; 0275  4    VIA 1: serielle Leitungen
            asl                             ; 0278  2
            asl                             ; 0279  2
            nop                             ; 027a  2
            asl                             ; 027b  2
            ora $1800                       ; 027c  4    VIA 1: serielle Leitungen
            asl                             ; 027f  2
            nop                             ; 0280  2
            ora $1800                       ; 0281  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0284  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 0287  2
            nop                             ; 0288  2
            nop                             ; 0289  2
            nop                             ; 028a  2
base3       ldx @w $00,y                    ; 028b  4/5
            lda $1800                       ; 028e  4    VIA 1: serielle Leitungen
            nop                             ; 0291  2
            asl                             ; 0292  2
            ora $1800                       ; 0293  4    VIA 1: serielle Leitungen
            asl                             ; 0296  2
            asl                             ; 0297  2
            asl                             ; 0298  2
            ora $1800                       ; 0299  4    VIA 1: serielle Leitungen
            nop                             ; 029c  2
            asl                             ; 029d  2
            ora $1800                       ; 029e  4    VIA 1: serielle Leitungen
            nop                             ; 02a1  2
            sta $1c01                       ; 02a2  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 02a5  2
            lda $1800                       ; 02a6  4    VIA 1: serielle Leitungen
            nop                             ; 02a9  2
            asl                             ; 02aa  2
            ora $1800                       ; 02ab  4    VIA 1: serielle Leitungen
            asl                             ; 02ae  2
            asl                             ; 02af  2
            asl                             ; 02b0  2
            ora $1800                       ; 02b1  4    VIA 1: serielle Leitungen
            asl                             ; 02b4  2
            nop                             ; 02b5  2
            ora $1800                       ; 02b6  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 02b9  4    VIA 2: Schreib-/Lesekopf
entry       lda $1800                       ; 02bc  4    VIA 1: serielle Leitungen
            stx $1c01                       ; 02bf  4    VIA 2: Schreib-/Lesekopf
            asl                             ; 02c2  2
            ora $1800                       ; 02c3  4    VIA 1: serielle Leitungen
            asl                             ; 02c6  2
            asl                             ; 02c7  2
            nop                             ; 02c8  2
            asl                             ; 02c9  2
            ora $1800                       ; 02ca  4    VIA 1: serielle Leitungen
            asl                             ; 02cd  2
            nop                             ; 02ce  2
            ora $1800                       ; 02cf  4    VIA 1: serielle Leitungen
            nop                             ; 02d2  2
            sta $1c01                       ; 02d3  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 02d6  4    VIA 1: serielle Leitungen
            nop                             ; 02d9  2
            asl                             ; 02da  2
            ora $1800                       ; 02db  4    VIA 1: serielle Leitungen
            asl                             ; 02de  2
            asl                             ; 02df  2
            nop                             ; 02e0  2
            asl                             ; 02e1  2
            ora $1800                       ; 02e2  4    VIA 1: serielle Leitungen
            asl                             ; 02e5  2
            nop                             ; 02e6  2
            ora $1800                       ; 02e7  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 02ea  4    VIA 2: Schreib-/Lesekopf
            dey                             ; 02ed  2
            bpl cont                        ; 02ee  2/3
            jmp exit                        ; 02f0  3
cont        jmp loop                        ; 02f3  3

; --- das vorletzte Datenbyte in den naechsten Slot, nach Takten statt nach Byte-Ready
exit        bit $24                         ; 02f6  3
            nop                             ; 02f8  2
            nop                             ; 02f9  2
            nop                             ; 02fa  2
            nop                             ; 02fb  2
            nop                             ; 02fc  2
            nop                             ; 02fd  2
            nop                             ; 02fe  2
            nop                             ; 02ff  2
            nop                             ; 0300  2
            nop                             ; 0301  2
            nop                             ; 0302  2
            nop                             ; 0303  2
            lda #$29                        ; 0304  2
            sta $1c01                       ; 0306  4    VIA 2: Schreib-/Lesekopf
            clv                             ; 0309  2
            jmp tail                        ; 030a  3
            .here
            .bend
            .fill 19, 0                     ; auf volle 32 Byte

; Boot-Code:
; Laeuft ab $0640: prueft die Diskette, faehrt auf die Zielspur, baut die Header, schaltet den
; Kopf ein und kopiert den Schreibcode nach $0000.

boot_z4 .block
            .logical $0640
            lda #$12                        ; 0640  2
            sta $0a                         ; 0642  3
            lda #$00                        ; 0644  2
            sta $0b                         ; 0646  3
            lda #$b0                        ; 0648  2    Seek-Job
            sta $02                         ; 064a  3
            cli                             ; 064c  2
job         lda $02                         ; 064d  3
            bmi job                         ; 064f  2/3
            sei                             ; 0651  2
            sta $07fe                       ; 0652  4
            cmp #$01                        ; 0655  2
            beq ok1                         ; 0657  2/3
bad         jmp wp                          ; 0659  3
ok1         lda $1c00                       ; 065c  4    Schreibschutz
            and #$10                        ; 065f  2
            beq bad                         ; 0661  2/3
            lda #$ee                        ; 0663  2
            sta $1c0c                       ; 0665  4    VIA 2: Lesen/Schreiben

; --- Schreibdichte, dann von Spur 18 zur Zielspur, zwei Halbschritte pro Spur
            lda $1c00                       ; 0668  4    VIA 2: Laufwerk
            and #$9f                        ; 066b  2
            sta $1c00                       ; 066d  4    VIA 2: Laufwerk
            lda $07f8                       ; 0670  4
            sec                             ; 0673  2
            sbc #$12                        ; 0674  2
            beq there                       ; 0676  2/3
            asl                             ; 0678  2
            sta $40                         ; 0679  3
st          lda $1c00                       ; 067b  4    VIA 2: Laufwerk
            clc                             ; 067e  2
            adc #$01                        ; 067f  2
            eor $1c00                       ; 0681  4    VIA 2: Laufwerk
            and #$03                        ; 0684  2
            eor $1c00                       ; 0686  4    VIA 2: Laufwerk
            sta $1c00                       ; 0689  4    VIA 2: Laufwerk
            ldy #$0c                        ; 068c  2
            ldx #$00                        ; 068e  2
sd          dex                             ; 0690  2    15 ms
            bne sd                          ; 0691  2/3
            dey                             ; 0693  2
            bne sd                          ; 0694  2/3
            dec $40                         ; 0696  5
            bne st                          ; 0698  2/3
there

; --- Header: ROM $F6D0 macht aus $52-$55 fuenf GCR-Byte
            lda #$e0                        ; 069a  2
            sta $30                         ; 069c  3
            lda #$07                        ; 069e  2
            sta $31                         ; 06a0  3
            lda #$10                        ; 06a2  2
            sta $54                         ; 06a4  3
hd          lda #$08                        ; 06a6  2
            sta $52                         ; 06a8  3
            lda $07f8                       ; 06aa  4
            sta $55                         ; 06ad  3
            eor $54                         ; 06af  3
            eor $12                         ; 06b1  3
            eor $13                         ; 06b3  3
            sta $53                         ; 06b5  3
            lda #$00                        ; 06b7  2
            sta $34                         ; 06b9  3
            jsr $f6d0                       ; 06bb  6
            ldx $54                         ; 06be  3
            lda $07e1                       ; 06c0  4
            sta $031b,x                     ; 06c3  5
            lda $07e2                       ; 06c6  4
            sta $032c,x                     ; 06c9  5
            lda $07e3                       ; 06cc  4
            sta $033d,x                     ; 06cf  5
            dec $54                         ; 06d2  5
            bpl hd                          ; 06d4  2/3
            lda $13                         ; 06d6  3
            sta $52                         ; 06d8  3
            lda $12                         ; 06da  3
            sta $53                         ; 06dc  3
            lda #$0f                        ; 06de  2
            sta $54                         ; 06e0  3
            sta $55                         ; 06e2  3
            jsr $f6d0                       ; 06e4  6    jetzt $34 = 5
            ldx #$05                        ; 06e7  2
            ldy #$00                        ; 06e9  2
hx          lda $07e4,y                     ; 06eb  4/5
            sta $0311,x                     ; 06ee  5
            iny                             ; 06f1  2
            dex                             ; 06f2  2
            bpl hx                          ; 06f3  2/3

; --- Kopf ein: $55 laeuft ab jetzt von selbst weiter
            lda #$55                        ; 06f5  2
            sta $1c01                       ; 06f7  4    VIA 2: Schreib-/Lesekopf
            lda #$ff                        ; 06fa  2
            sta $1c03                       ; 06fc  4    VIA 2: Richtung Port A
            lda $1c0c                       ; 06ff  4    VIA 2: Lesen/Schreiben
            and #$1f                        ; 0702  2
            ora #$c0                        ; 0704  2
gate_on     sta $1c0c                       ; 0706  4    VIA 2: Lesen/Schreiben
            ldx #$00                        ; 0709  2
c0          lda $0300,x                     ; 070b  4/5
            sta @w $00,x                    ; 070e  5
            lda $0400,x                     ; 0711  4/5
            sta $0100,x                     ; 0714  5
            lda $0500,x                     ; 0717  4/5
            sta $0200,x                     ; 071a  5
            lda $0600,x                     ; 071d  4/5
            sta $0300,x                     ; 0720  5
            inx                             ; 0723  2
            bne c0                          ; 0724  2/3
            lda #$02                        ; 0726  2    DATA low: bereit
            sta $1800                       ; 0728  4    VIA 1: serielle Leitungen
a0          lda $1800                       ; 072b  4    VIA 1: serielle Leitungen
            and #$04                        ; 072e  2
            beq a0                          ; 0730  2/3
            lda #$00                        ; 0732  2
            sta $1800                       ; 0734  4    VIA 1: serielle Leitungen
a1          lda $1800                       ; 0737  4    VIA 1: serielle Leitungen
            and #$04                        ; 073a  2
            bne a1                          ; 073c  2/3
            jmp schreiben_z4.rx             ; 073e  3
wp          lda #$08                        ; 0741  2    CLK low: Fehler
            sta $1800                       ; 0743  4    VIA 1: serielle Leitungen
wpw         lda $1800                       ; 0746  4    VIA 1: serielle Leitungen
            and #$01                        ; 0749  2
            beq wpw                         ; 074b  2/3
            jmp ($fffc)                     ; 074d  5
            .here
            .bend
