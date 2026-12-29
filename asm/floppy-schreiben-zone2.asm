; Laufwerk, Zone 2: Spur schreiben
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Spuren 18-24, 19 Sektoren, 28 Takte je Byte

; Schreibcode ab $0000:
; Alles, was waehrend des Schreibens im Laufwerk steht. Der Kopf ist hier schon an und
; schreibt laufend $55, solange der Puffer empfangen wird: Das loescht die Spur.

schreiben_z2 .block
            .logical $00
str1        .byte $ff, $67, $55, $55, $67, $55, $55, $55, $55, $4a
str2        .byte $ff, $67, $55, $55, $67, $55, $55, $55, $55, $55, $00, $00, $00, $00, $00, $00
            .byte $00, $00, $00, $52
hvar        .fill 57, $00
tmp         .byte $00
sec_        .byte $00
lo          .byte $00
hi          .byte $03

; --- Pufferbyte: Startimpuls auf CLK, dann 8 Bit auf DATA im festen Abstand von 18 Takten
rx          lda $1800                       ; 005b  4    VIA 1: serielle Leitungen
            and #$04                        ; 005e  2
            beq rx                          ; 0060  2/3
            ldx #$09                        ; 0062  2
            nop                             ; 0064  2
            nop                             ; 0065  2
rxb         lsr                             ; 0066  2
            ror tmp                         ; 0067  5
            nop                             ; 0069  2
            lda $1800                       ; 006a  4    VIA 1: serielle Leitungen
            dex                             ; 006d  2
            bne rxb                         ; 006e  2/3
            lda tmp                         ; 0070  3
dest        sta $0340                       ; 0072  4
            inc dest+1                      ; 0075  5
            bne rx                          ; 0077  2/3
            inc dest+2                      ; 0079  5
            lda dest+2                      ; 007b  3
            and #$08                        ; 007d  2
            beq rx                          ; 007f  2/3
            clv                             ; 0081  2    erste Luecke: $55 laufen schon, es fehlt das Ende
            ldy #$04                        ; 0082  2
            bne s1                          ; 0084  2/3

; --- Sektorende: Timing der letzten zwei Datenbyte siehe unten, dann Luecke und Sync
tail        ldy #$09                        ; 0086  2
s1          lda @w str1,y                   ; 0088  4/5
s1w         bvc s1w                         ; 008b  2/3
            clv                             ; 008d  2
            sta $1c01                       ; 008e  4    VIA 2: Schreib-/Lesekopf
            dey                             ; 0091  2
            bpl s1                          ; 0092  2/3
            ldx sec_                        ; 0094  3    das $FF ist noch nicht draussen
            cpx #$13                        ; 0096  2
            bne more                        ; 0098  2/3
            nop                             ; 009a  2    langsame Zonen: das letzte $67 ist noch unterwegs
            lda #$ee                        ; 009b  2
gate_off    sta $1c0c                       ; 009d  4    VIA 2: Lesen/Schreiben
            iny                             ; 00a0  2    Y war $FF: Port wieder auf Lesen
            sty $1c03                       ; 00a1  4    VIA 2: Richtung Port A
            jmp ($fffc)                     ; 00a4  5

; --- waehrend das Sync laeuft: Header und Pufferadressen einsetzen (fester Ablauf)
more        lda #$08                        ; 00a7  2    CLK low: gleich kommt ein Sektor
            sta $1800                       ; 00a9  4    VIA 1: serielle Leitungen
            lda hvar,x                      ; 00ac  4
            sta str2+18                     ; 00ae  3
            lda hvar+19,x                   ; 00b0  4
            sta str2+17                     ; 00b2  3
            lda hvar+38,x                   ; 00b4  4
            sta str2+16                     ; 00b6  3
            inc sec_                        ; 00b8  5
            lda lo                          ; 00ba  3
            clc                             ; 00bc  2
            adc #$40                        ; 00bd  2
            sta lo                          ; 00bf  3
            lda hi                          ; 00c1  3
            adc #$00                        ; 00c3  2
            sta hi                          ; 00c5  3
            sta base0+2                     ; 00c7  4
            sta base1+2                     ; 00ca  4
            sta base2+2                     ; 00cd  4
            sta base3+2                     ; 00d0  4
            lda lo                          ; 00d3  3
            sta base0+1                     ; 00d5  4
            clc                             ; 00d8  2
            adc #$10                        ; 00d9  2
            sta base1+1                     ; 00db  4
            clc                             ; 00de  2
            adc #$10                        ; 00df  2
            sta base2+1                     ; 00e1  4
            clc                             ; 00e4  2
            adc #$10                        ; 00e5  2
            sta base3+1                     ; 00e7  4
; Takte seit dem Speichern des $FF: dey 2, bpl 2, ldx 3, cpx 2, bne 3, dann die Arbeit
            nop                             ; 00ea  2
            clv                             ; 00eb  2
            ldy #$13                        ; 00ec  2
s2          lda @w str2,y                   ; 00ee  4/5  endet mit dem ersten $FF vor den Daten
s2w         bvc s2w                         ; 00f1  2/3
            clv                             ; 00f3  2
            sta $1c01                       ; 00f4  4    VIA 2: Schreib-/Lesekopf
            dey                             ; 00f7  2
            bpl s2                          ; 00f8  2/3
lock        bvc lock                        ; 00fa  2/3  endet 2..4 Takte nach einer Bytegrenze
            lda #$02                        ; 00fc  2
            sta $1800                       ; 00fe  4    VIA 1: serielle Leitungen
            nop                             ; 0101  2
            nop                             ; 0102  2
            nop                             ; 0103  2
            nop                             ; 0104  2
            nop                             ; 0105  2
            nop                             ; 0106  2
            lda #$00                        ; 0107  2
            sta $1800                       ; 0109  4    VIA 1: serielle Leitungen
            nop                             ; 010c  2
            nop                             ; 010d  2
            nop                             ; 010e  2
            nop                             ; 010f  2
            lda #$02                        ; 0110  2
            sta $1800                       ; 0112  4    VIA 1: serielle Leitungen
            nop                             ; 0115  2
            nop                             ; 0116  2
            nop                             ; 0117  2
            nop                             ; 0118  2
            lda #$00                        ; 0119  2
            sta $1800                       ; 011b  4    VIA 1: serielle Leitungen
            nop                             ; 011e  2
            nop                             ; 011f  2
            nop                             ; 0120  2
            nop                             ; 0121  2
            lda #$02                        ; 0122  2
            sta $1800                       ; 0124  4    VIA 1: serielle Leitungen
            nop                             ; 0127  2
            nop                             ; 0128  2
            lda #$00                        ; 0129  2
            sta $1800                       ; 012b  4    VIA 1: serielle Leitungen
            bit $24                         ; 012e  3
            nop                             ; 0130  2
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
            ldx #$55                        ; 0147  2
rows        ldy #$10                        ; 0149  2
            jmp entry                       ; 014b  3

; --- Schreibschleife nach PLAN, im Speicher ab dem Befehl hinter JMP
; Zaehlung der Spalten beginnt am Schleifenanfang hinter BPL
loop        lda $1800                       ; 014e  4    VIA 1: serielle Leitungen
            asl                             ; 0151  2
            ora $1800                       ; 0152  4    VIA 1: serielle Leitungen
            asl                             ; 0155  2
            asl                             ; 0156  2
            asl                             ; 0157  2
            ora $1800                       ; 0158  4    VIA 1: serielle Leitungen
            asl                             ; 015b  2
            ora $1800                       ; 015c  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 015f  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0162  4    VIA 1: serielle Leitungen
            asl                             ; 0165  2
base0       ldx @w $00,y                    ; 0166  4/5
            ora $1800                       ; 0169  4    VIA 1: serielle Leitungen
            asl                             ; 016c  2
            asl                             ; 016d  2
            asl                             ; 016e  2
            ora $1800                       ; 016f  4    VIA 1: serielle Leitungen
            asl                             ; 0172  2
            ora $1800                       ; 0173  4    VIA 1: serielle Leitungen
            nop                             ; 0176  2
            sta $1c01                       ; 0177  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 017a  4    VIA 1: serielle Leitungen
            nop                             ; 017d  2
            asl                             ; 017e  2
            ora $1800                       ; 017f  4    VIA 1: serielle Leitungen
            asl                             ; 0182  2
            asl                             ; 0183  2
            asl                             ; 0184  2
            ora $1800                       ; 0185  4    VIA 1: serielle Leitungen
            asl                             ; 0188  2
            stx $1c01                       ; 0189  4    VIA 2: Schreib-/Lesekopf
            ora $1800                       ; 018c  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 018f  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0192  4    VIA 1: serielle Leitungen
            asl                             ; 0195  2
            ora $1800                       ; 0196  4    VIA 1: serielle Leitungen
            asl                             ; 0199  2
            asl                             ; 019a  2
            asl                             ; 019b  2
            ora $1800                       ; 019c  4    VIA 1: serielle Leitungen
            asl                             ; 019f  2
            ora $1800                       ; 01a0  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01a3  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 01a6  2
            nop                             ; 01a7  2
            nop                             ; 01a8  2
            nop                             ; 01a9  2
            lda $1800                       ; 01aa  4    VIA 1: serielle Leitungen
            asl                             ; 01ad  2
            ora $1800                       ; 01ae  4    VIA 1: serielle Leitungen
            asl                             ; 01b1  2
            asl                             ; 01b2  2
            asl                             ; 01b3  2
            ora $1800                       ; 01b4  4    VIA 1: serielle Leitungen
            asl                             ; 01b7  2
            ora $1800                       ; 01b8  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01bb  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 01be  4    VIA 1: serielle Leitungen
            asl                             ; 01c1  2
base1       ldx @w $00,y                    ; 01c2  4/5
            ora $1800                       ; 01c5  4    VIA 1: serielle Leitungen
            asl                             ; 01c8  2
            asl                             ; 01c9  2
            asl                             ; 01ca  2
            ora $1800                       ; 01cb  4    VIA 1: serielle Leitungen
            asl                             ; 01ce  2
            ora $1800                       ; 01cf  4    VIA 1: serielle Leitungen
            nop                             ; 01d2  2
            sta $1c01                       ; 01d3  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 01d6  4    VIA 1: serielle Leitungen
            nop                             ; 01d9  2
            asl                             ; 01da  2
            ora $1800                       ; 01db  4    VIA 1: serielle Leitungen
            asl                             ; 01de  2
            asl                             ; 01df  2
            asl                             ; 01e0  2
            ora $1800                       ; 01e1  4    VIA 1: serielle Leitungen
            asl                             ; 01e4  2
            stx $1c01                       ; 01e5  4    VIA 2: Schreib-/Lesekopf
            ora $1800                       ; 01e8  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01eb  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 01ee  4    VIA 1: serielle Leitungen
            asl                             ; 01f1  2
            ora $1800                       ; 01f2  4    VIA 1: serielle Leitungen
            asl                             ; 01f5  2
            asl                             ; 01f6  2
            asl                             ; 01f7  2
            ora $1800                       ; 01f8  4    VIA 1: serielle Leitungen
            asl                             ; 01fb  2
            ora $1800                       ; 01fc  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01ff  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 0202  2
            nop                             ; 0203  2
            nop                             ; 0204  2
            nop                             ; 0205  2
            lda $1800                       ; 0206  4    VIA 1: serielle Leitungen
            asl                             ; 0209  2
            ora $1800                       ; 020a  4    VIA 1: serielle Leitungen
            asl                             ; 020d  2
            asl                             ; 020e  2
            asl                             ; 020f  2
            ora $1800                       ; 0210  4    VIA 1: serielle Leitungen
            asl                             ; 0213  2
            ora $1800                       ; 0214  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0217  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 021a  4    VIA 1: serielle Leitungen
            asl                             ; 021d  2
base2       ldx @w $00,y                    ; 021e  4/5
            ora $1800                       ; 0221  4    VIA 1: serielle Leitungen
            asl                             ; 0224  2
            asl                             ; 0225  2
            asl                             ; 0226  2
            ora $1800                       ; 0227  4    VIA 1: serielle Leitungen
            asl                             ; 022a  2
            ora $1800                       ; 022b  4    VIA 1: serielle Leitungen
            nop                             ; 022e  2
            sta $1c01                       ; 022f  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0232  4    VIA 1: serielle Leitungen
            nop                             ; 0235  2
            asl                             ; 0236  2
            ora $1800                       ; 0237  4    VIA 1: serielle Leitungen
            asl                             ; 023a  2
            asl                             ; 023b  2
            asl                             ; 023c  2
            ora $1800                       ; 023d  4    VIA 1: serielle Leitungen
            asl                             ; 0240  2
            stx $1c01                       ; 0241  4    VIA 2: Schreib-/Lesekopf
            ora $1800                       ; 0244  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0247  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 024a  4    VIA 1: serielle Leitungen
            asl                             ; 024d  2
            ora $1800                       ; 024e  4    VIA 1: serielle Leitungen
            asl                             ; 0251  2
            asl                             ; 0252  2
            asl                             ; 0253  2
            ora $1800                       ; 0254  4    VIA 1: serielle Leitungen
            asl                             ; 0257  2
            ora $1800                       ; 0258  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 025b  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 025e  2
            nop                             ; 025f  2
            nop                             ; 0260  2
            nop                             ; 0261  2
            lda $1800                       ; 0262  4    VIA 1: serielle Leitungen
            asl                             ; 0265  2
            ora $1800                       ; 0266  4    VIA 1: serielle Leitungen
            asl                             ; 0269  2
            asl                             ; 026a  2
            asl                             ; 026b  2
            ora $1800                       ; 026c  4    VIA 1: serielle Leitungen
            asl                             ; 026f  2
            ora $1800                       ; 0270  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0273  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0276  4    VIA 1: serielle Leitungen
            asl                             ; 0279  2
base3       ldx @w $00,y                    ; 027a  4/5
            ora $1800                       ; 027d  4    VIA 1: serielle Leitungen
            asl                             ; 0280  2
            asl                             ; 0281  2
            asl                             ; 0282  2
            ora $1800                       ; 0283  4    VIA 1: serielle Leitungen
            asl                             ; 0286  2
            ora $1800                       ; 0287  4    VIA 1: serielle Leitungen
            nop                             ; 028a  2
            sta $1c01                       ; 028b  4    VIA 2: Schreib-/Lesekopf
entry       lda $1800                       ; 028e  4    VIA 1: serielle Leitungen
            nop                             ; 0291  2
            asl                             ; 0292  2
            ora $1800                       ; 0293  4    VIA 1: serielle Leitungen
            asl                             ; 0296  2
            asl                             ; 0297  2
            asl                             ; 0298  2
            ora $1800                       ; 0299  4    VIA 1: serielle Leitungen
            asl                             ; 029c  2
            stx $1c01                       ; 029d  4    VIA 2: Schreib-/Lesekopf
            ora $1800                       ; 02a0  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 02a3  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 02a6  4    VIA 1: serielle Leitungen
            asl                             ; 02a9  2
            ora $1800                       ; 02aa  4    VIA 1: serielle Leitungen
            asl                             ; 02ad  2
            asl                             ; 02ae  2
            asl                             ; 02af  2
            ora $1800                       ; 02b0  4    VIA 1: serielle Leitungen
            asl                             ; 02b3  2
            ora $1800                       ; 02b4  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 02b7  4    VIA 2: Schreib-/Lesekopf
            dey                             ; 02ba  2
            bpl cont                        ; 02bb  2/3
            jmp exit                        ; 02bd  3
cont        jmp loop                        ; 02c0  3

; --- das vorletzte Datenbyte in den naechsten Slot, nach Takten statt nach Byte-Ready
exit        bit $24                         ; 02c3  3
            nop                             ; 02c5  2
            nop                             ; 02c6  2
            nop                             ; 02c7  2
            nop                             ; 02c8  2
            nop                             ; 02c9  2
            nop                             ; 02ca  2
            nop                             ; 02cb  2
            nop                             ; 02cc  2
            nop                             ; 02cd  2
            nop                             ; 02ce  2
            lda #$29                        ; 02cf  2
            sta $1c01                       ; 02d1  4    VIA 2: Schreib-/Lesekopf
            clv                             ; 02d4  2
            jmp tail                        ; 02d5  3
            .here
            .bend
            .fill 8, 0                      ; auf volle 32 Byte

; Boot-Code:
; Laeuft ab $0640: prueft die Diskette, faehrt auf die Zielspur, baut die Header, schaltet den
; Kopf ein und kopiert den Schreibcode nach $0000.

boot_z2 .block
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
            ora #$40                        ; 066d  2
            sta $1c00                       ; 066f  4    VIA 2: Laufwerk
            lda $07f8                       ; 0672  4
            sec                             ; 0675  2
            sbc #$12                        ; 0676  2
            beq there                       ; 0678  2/3
            asl                             ; 067a  2
            sta $40                         ; 067b  3
st          lda $1c00                       ; 067d  4    VIA 2: Laufwerk
            clc                             ; 0680  2
            adc #$01                        ; 0681  2
            eor $1c00                       ; 0683  4    VIA 2: Laufwerk
            and #$03                        ; 0686  2
            eor $1c00                       ; 0688  4    VIA 2: Laufwerk
            sta $1c00                       ; 068b  4    VIA 2: Laufwerk
            ldy #$0c                        ; 068e  2
            ldx #$00                        ; 0690  2
sd          dex                             ; 0692  2    15 ms
            bne sd                          ; 0693  2/3
            dey                             ; 0695  2
            bne sd                          ; 0696  2/3
            dec $40                         ; 0698  5
            bne st                          ; 069a  2/3
there

; --- Header: ROM $F6D0 macht aus $52-$55 fuenf GCR-Byte
            lda #$e0                        ; 069c  2
            sta $30                         ; 069e  3
            lda #$07                        ; 06a0  2
            sta $31                         ; 06a2  3
            lda #$12                        ; 06a4  2
            sta $54                         ; 06a6  3
hd          lda #$08                        ; 06a8  2
            sta $52                         ; 06aa  3
            lda $07f8                       ; 06ac  4
            sta $55                         ; 06af  3
            eor $54                         ; 06b1  3
            eor $12                         ; 06b3  3
            eor $13                         ; 06b5  3
            sta $53                         ; 06b7  3
            lda #$00                        ; 06b9  2
            sta $34                         ; 06bb  3
            jsr $f6d0                       ; 06bd  6
            ldx $54                         ; 06c0  3
            lda $07e1                       ; 06c2  4
            sta $031e,x                     ; 06c5  5
            lda $07e2                       ; 06c8  4
            sta $0331,x                     ; 06cb  5
            lda $07e3                       ; 06ce  4
            sta $0344,x                     ; 06d1  5
            dec $54                         ; 06d4  5
            bpl hd                          ; 06d6  2/3
            lda $13                         ; 06d8  3
            sta $52                         ; 06da  3
            lda $12                         ; 06dc  3
            sta $53                         ; 06de  3
            lda #$0f                        ; 06e0  2
            sta $54                         ; 06e2  3
            sta $55                         ; 06e4  3
            jsr $f6d0                       ; 06e6  6    jetzt $34 = 5
            ldx #$05                        ; 06e9  2
            ldy #$00                        ; 06eb  2
hx          lda $07e4,y                     ; 06ed  4/5
            sta $0314,x                     ; 06f0  5
            iny                             ; 06f3  2
            dex                             ; 06f4  2
            bpl hx                          ; 06f5  2/3

; --- Kopf ein: $55 laeuft ab jetzt von selbst weiter
            lda #$55                        ; 06f7  2
            sta $1c01                       ; 06f9  4    VIA 2: Schreib-/Lesekopf
            lda #$ff                        ; 06fc  2
            sta $1c03                       ; 06fe  4    VIA 2: Richtung Port A
            lda $1c0c                       ; 0701  4    VIA 2: Lesen/Schreiben
            and #$1f                        ; 0704  2
            ora #$c0                        ; 0706  2
gate_on     sta $1c0c                       ; 0708  4    VIA 2: Lesen/Schreiben
            ldx #$00                        ; 070b  2
c0          lda $0300,x                     ; 070d  4/5
            sta @w $00,x                    ; 0710  5
            lda $0400,x                     ; 0713  4/5
            sta $0100,x                     ; 0716  5
            lda $0500,x                     ; 0719  4/5
            sta $0200,x                     ; 071c  5
            inx                             ; 071f  2
            bne c0                          ; 0720  2/3
            lda #$02                        ; 0722  2    DATA low: bereit
            sta $1800                       ; 0724  4    VIA 1: serielle Leitungen
a0          lda $1800                       ; 0727  4    VIA 1: serielle Leitungen
            and #$04                        ; 072a  2
            beq a0                          ; 072c  2/3
            lda #$00                        ; 072e  2
            sta $1800                       ; 0730  4    VIA 1: serielle Leitungen
a1          lda $1800                       ; 0733  4    VIA 1: serielle Leitungen
            and #$04                        ; 0736  2
            bne a1                          ; 0738  2/3
            jmp schreiben_z2.rx             ; 073a  3
wp          lda #$08                        ; 073d  2    CLK low: Fehler
            sta $1800                       ; 073f  4    VIA 1: serielle Leitungen
wpw         lda $1800                       ; 0742  4    VIA 1: serielle Leitungen
            and #$01                        ; 0745  2
            beq wpw                         ; 0747  2/3
            jmp ($fffc)                     ; 0749  5
            .here
            .bend
