; Laufwerk, Zone 3: Spur schreiben
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Spuren 25-30, 18 Sektoren, 30 Takte je Byte

; Schreibcode ab $0000:
; Alles, was waehrend des Schreibens im Laufwerk steht. Der Kopf ist hier schon an und
; schreibt laufend $55, solange der Puffer empfangen wird: Das loescht die Spur.

schreiben_z3 .block
            .logical $00
str1        .byte $ff, $67, $55, $55, $67, $55, $55, $55, $55, $4a
str2        .byte $ff, $67, $55, $55, $67, $55, $55, $55, $55, $55, $00, $00, $00, $00, $00, $00
            .byte $00, $00, $00, $52
hvar        .fill 54, $00
tmp         .byte $00
sec_        .byte $00
lo          .byte $40
hi          .byte $03

; --- Pufferbyte: Startimpuls auf CLK, dann 8 Bit auf DATA im festen Abstand von 18 Takten
rx          lda $1800                       ; 0058  4    VIA 1: serielle Leitungen
            and #$04                        ; 005b  2
            beq rx                          ; 005d  2/3
            ldx #$09                        ; 005f  2
            nop                             ; 0061  2
            nop                             ; 0062  2
rxb         lsr                             ; 0063  2
            ror tmp                         ; 0064  5
            nop                             ; 0066  2
            lda $1800                       ; 0067  4    VIA 1: serielle Leitungen
            dex                             ; 006a  2
            bne rxb                         ; 006b  2/3
            lda tmp                         ; 006d  3
dest        sta $0380                       ; 006f  4
            inc dest+1                      ; 0072  5
            bne rx                          ; 0074  2/3
            inc dest+2                      ; 0076  5
            lda dest+2                      ; 0078  3
            and #$08                        ; 007a  2
            beq rx                          ; 007c  2/3
            clv                             ; 007e  2    erste Luecke: $55 laufen schon, es fehlt das Ende
            ldy #$04                        ; 007f  2
            bne s1                          ; 0081  2/3

; --- Sektorende: Timing der letzten zwei Datenbyte siehe unten, dann Luecke und Sync
tail        ldy #$09                        ; 0083  2
s1          lda @w str1,y                   ; 0085  4/5
s1w         bvc s1w                         ; 0088  2/3
            clv                             ; 008a  2
            sta $1c01                       ; 008b  4    VIA 2: Schreib-/Lesekopf
            dey                             ; 008e  2
            bpl s1                          ; 008f  2/3
            ldx sec_                        ; 0091  3    das $FF ist noch nicht draussen
            cpx #$12                        ; 0093  2
            bne more                        ; 0095  2/3
            nop                             ; 0097  2    langsame Zonen: das letzte $67 ist noch unterwegs
            nop                             ; 0098  2
            lda #$ee                        ; 0099  2
gate_off    sta $1c0c                       ; 009b  4    VIA 2: Lesen/Schreiben
            iny                             ; 009e  2    Y war $FF: Port wieder auf Lesen
            sty $1c03                       ; 009f  4    VIA 2: Richtung Port A
            jmp ($fffc)                     ; 00a2  5

; --- waehrend das Sync laeuft: Header und Pufferadressen einsetzen (fester Ablauf)
more        lda #$08                        ; 00a5  2    CLK low: gleich kommt ein Sektor
            sta $1800                       ; 00a7  4    VIA 1: serielle Leitungen
            lda hvar,x                      ; 00aa  4
            sta str2+18                     ; 00ac  3
            lda hvar+18,x                   ; 00ae  4
            sta str2+17                     ; 00b0  3
            lda hvar+36,x                   ; 00b2  4
            sta str2+16                     ; 00b4  3
            inc sec_                        ; 00b6  5
            lda lo                          ; 00b8  3
            clc                             ; 00ba  2
            adc #$40                        ; 00bb  2
            sta lo                          ; 00bd  3
            lda hi                          ; 00bf  3
            adc #$00                        ; 00c1  2
            sta hi                          ; 00c3  3
            sta base0+2                     ; 00c5  4
            sta base1+2                     ; 00c8  4
            sta base2+2                     ; 00cb  4
            sta base3+2                     ; 00ce  4
            lda lo                          ; 00d1  3
            sta base0+1                     ; 00d3  4
            clc                             ; 00d6  2
            adc #$10                        ; 00d7  2
            sta base1+1                     ; 00d9  4
            clc                             ; 00dc  2
            adc #$10                        ; 00dd  2
            sta base2+1                     ; 00df  4
            clc                             ; 00e2  2
            adc #$10                        ; 00e3  2
            sta base3+1                     ; 00e5  4
; Takte seit dem Speichern des $FF: dey 2, bpl 2, ldx 3, cpx 2, bne 3, dann die Arbeit
            nop                             ; 00e8  2
            nop                             ; 00e9  2
            nop                             ; 00ea  2
            nop                             ; 00eb  2
            nop                             ; 00ec  2
            clv                             ; 00ed  2
            ldy #$13                        ; 00ee  2
s2          lda @w str2,y                   ; 00f0  4/5  endet mit dem ersten $FF vor den Daten
s2w         bvc s2w                         ; 00f3  2/3
            clv                             ; 00f5  2
            sta $1c01                       ; 00f6  4    VIA 2: Schreib-/Lesekopf
            dey                             ; 00f9  2
            bpl s2                          ; 00fa  2/3
lock        bvc lock                        ; 00fc  2/3  endet 2..4 Takte nach einer Bytegrenze
            lda #$02                        ; 00fe  2
            sta $1800                       ; 0100  4    VIA 1: serielle Leitungen
            nop                             ; 0103  2
            nop                             ; 0104  2
            nop                             ; 0105  2
            nop                             ; 0106  2
            nop                             ; 0107  2
            nop                             ; 0108  2
            lda #$00                        ; 0109  2
            sta $1800                       ; 010b  4    VIA 1: serielle Leitungen
            nop                             ; 010e  2
            nop                             ; 010f  2
            nop                             ; 0110  2
            nop                             ; 0111  2
            lda #$02                        ; 0112  2
            sta $1800                       ; 0114  4    VIA 1: serielle Leitungen
            nop                             ; 0117  2
            nop                             ; 0118  2
            nop                             ; 0119  2
            nop                             ; 011a  2
            lda #$00                        ; 011b  2
            sta $1800                       ; 011d  4    VIA 1: serielle Leitungen
            nop                             ; 0120  2
            nop                             ; 0121  2
            nop                             ; 0122  2
            nop                             ; 0123  2
            lda #$02                        ; 0124  2
            sta $1800                       ; 0126  4    VIA 1: serielle Leitungen
            nop                             ; 0129  2
            nop                             ; 012a  2
            lda #$00                        ; 012b  2
            sta $1800                       ; 012d  4    VIA 1: serielle Leitungen
            bit $24                         ; 0130  3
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
            ldx #$ff                        ; 013e  2
rows        ldy #$10                        ; 0140  2
            jmp entry                       ; 0142  3

; --- Schreibschleife nach PLAN, im Speicher ab dem Befehl hinter JMP
; Zaehlung der Spalten beginnt am Schleifenanfang hinter BPL
loop        lda $1800                       ; 0145  4    VIA 1: serielle Leitungen
            asl                             ; 0148  2
            nop                             ; 0149  2
            ora $1800                       ; 014a  4    VIA 1: serielle Leitungen
            asl                             ; 014d  2
base0       ldx @w $00,y                    ; 014e  4/5
            asl                             ; 0151  2
            asl                             ; 0152  2
            ora $1800                       ; 0153  4    VIA 1: serielle Leitungen
            nop                             ; 0156  2
            asl                             ; 0157  2
            ora $1800                       ; 0158  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 015b  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 015e  2
            lda $1800                       ; 015f  4    VIA 1: serielle Leitungen
            nop                             ; 0162  2
            asl                             ; 0163  2
            ora $1800                       ; 0164  4    VIA 1: serielle Leitungen
            asl                             ; 0167  2
            asl                             ; 0168  2
            nop                             ; 0169  2
            asl                             ; 016a  2
            ora $1800                       ; 016b  4    VIA 1: serielle Leitungen
            asl                             ; 016e  2
            stx $1c01                       ; 016f  4    VIA 2: Schreib-/Lesekopf
            ora $1800                       ; 0172  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0175  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 0178  2
            lda $1800                       ; 0179  4    VIA 1: serielle Leitungen
            asl                             ; 017c  2
            ora $1800                       ; 017d  4    VIA 1: serielle Leitungen
            asl                             ; 0180  2
            asl                             ; 0181  2
            asl                             ; 0182  2
            ora $1800                       ; 0183  4    VIA 1: serielle Leitungen
            asl                             ; 0186  2
            ora $1800                       ; 0187  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 018a  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 018d  4    VIA 1: serielle Leitungen
            asl                             ; 0190  2
            nop                             ; 0191  2
            ora $1800                       ; 0192  4    VIA 1: serielle Leitungen
            asl                             ; 0195  2
            asl                             ; 0196  2
            asl                             ; 0197  2
            ora $1800                       ; 0198  4    VIA 1: serielle Leitungen
            asl                             ; 019b  2
            ora $1800                       ; 019c  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 019f  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 01a2  2
            nop                             ; 01a3  2
            nop                             ; 01a4  2
            nop                             ; 01a5  2
            lda $1800                       ; 01a6  4    VIA 1: serielle Leitungen
            asl                             ; 01a9  2
            nop                             ; 01aa  2
            ora $1800                       ; 01ab  4    VIA 1: serielle Leitungen
            asl                             ; 01ae  2
base1       ldx @w $00,y                    ; 01af  4/5
            asl                             ; 01b2  2
            asl                             ; 01b3  2
            ora $1800                       ; 01b4  4    VIA 1: serielle Leitungen
            nop                             ; 01b7  2
            asl                             ; 01b8  2
            ora $1800                       ; 01b9  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01bc  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 01bf  2
            lda $1800                       ; 01c0  4    VIA 1: serielle Leitungen
            nop                             ; 01c3  2
            asl                             ; 01c4  2
            ora $1800                       ; 01c5  4    VIA 1: serielle Leitungen
            asl                             ; 01c8  2
            asl                             ; 01c9  2
            nop                             ; 01ca  2
            asl                             ; 01cb  2
            ora $1800                       ; 01cc  4    VIA 1: serielle Leitungen
            asl                             ; 01cf  2
            stx $1c01                       ; 01d0  4    VIA 2: Schreib-/Lesekopf
            ora $1800                       ; 01d3  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01d6  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 01d9  2
            lda $1800                       ; 01da  4    VIA 1: serielle Leitungen
            asl                             ; 01dd  2
            ora $1800                       ; 01de  4    VIA 1: serielle Leitungen
            asl                             ; 01e1  2
            asl                             ; 01e2  2
            asl                             ; 01e3  2
            ora $1800                       ; 01e4  4    VIA 1: serielle Leitungen
            asl                             ; 01e7  2
            ora $1800                       ; 01e8  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01eb  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 01ee  4    VIA 1: serielle Leitungen
            asl                             ; 01f1  2
            nop                             ; 01f2  2
            ora $1800                       ; 01f3  4    VIA 1: serielle Leitungen
            asl                             ; 01f6  2
            asl                             ; 01f7  2
            asl                             ; 01f8  2
            ora $1800                       ; 01f9  4    VIA 1: serielle Leitungen
            asl                             ; 01fc  2
            ora $1800                       ; 01fd  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0200  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 0203  2
            nop                             ; 0204  2
            nop                             ; 0205  2
            nop                             ; 0206  2
            lda $1800                       ; 0207  4    VIA 1: serielle Leitungen
            asl                             ; 020a  2
            nop                             ; 020b  2
            ora $1800                       ; 020c  4    VIA 1: serielle Leitungen
            asl                             ; 020f  2
base2       ldx @w $00,y                    ; 0210  4/5
            asl                             ; 0213  2
            asl                             ; 0214  2
            ora $1800                       ; 0215  4    VIA 1: serielle Leitungen
            nop                             ; 0218  2
            asl                             ; 0219  2
            ora $1800                       ; 021a  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 021d  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 0220  2
            lda $1800                       ; 0221  4    VIA 1: serielle Leitungen
            nop                             ; 0224  2
            asl                             ; 0225  2
            ora $1800                       ; 0226  4    VIA 1: serielle Leitungen
            asl                             ; 0229  2
            asl                             ; 022a  2
            nop                             ; 022b  2
            asl                             ; 022c  2
            ora $1800                       ; 022d  4    VIA 1: serielle Leitungen
            asl                             ; 0230  2
            stx $1c01                       ; 0231  4    VIA 2: Schreib-/Lesekopf
            ora $1800                       ; 0234  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0237  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 023a  2
            lda $1800                       ; 023b  4    VIA 1: serielle Leitungen
            asl                             ; 023e  2
            ora $1800                       ; 023f  4    VIA 1: serielle Leitungen
            asl                             ; 0242  2
            asl                             ; 0243  2
            asl                             ; 0244  2
            ora $1800                       ; 0245  4    VIA 1: serielle Leitungen
            asl                             ; 0248  2
            ora $1800                       ; 0249  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 024c  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 024f  4    VIA 1: serielle Leitungen
            asl                             ; 0252  2
            nop                             ; 0253  2
            ora $1800                       ; 0254  4    VIA 1: serielle Leitungen
            asl                             ; 0257  2
            asl                             ; 0258  2
            asl                             ; 0259  2
            ora $1800                       ; 025a  4    VIA 1: serielle Leitungen
            asl                             ; 025d  2
            ora $1800                       ; 025e  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0261  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 0264  2
            nop                             ; 0265  2
            nop                             ; 0266  2
            nop                             ; 0267  2
            lda $1800                       ; 0268  4    VIA 1: serielle Leitungen
            asl                             ; 026b  2
            nop                             ; 026c  2
            ora $1800                       ; 026d  4    VIA 1: serielle Leitungen
            asl                             ; 0270  2
base3       ldx @w $00,y                    ; 0271  4/5
            asl                             ; 0274  2
            asl                             ; 0275  2
            ora $1800                       ; 0276  4    VIA 1: serielle Leitungen
            nop                             ; 0279  2
            asl                             ; 027a  2
            ora $1800                       ; 027b  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 027e  4    VIA 2: Schreib-/Lesekopf
entry       nop                             ; 0281  2
            lda $1800                       ; 0282  4    VIA 1: serielle Leitungen
            nop                             ; 0285  2
            asl                             ; 0286  2
            ora $1800                       ; 0287  4    VIA 1: serielle Leitungen
            asl                             ; 028a  2
            asl                             ; 028b  2
            nop                             ; 028c  2
            asl                             ; 028d  2
            ora $1800                       ; 028e  4    VIA 1: serielle Leitungen
            asl                             ; 0291  2
            stx $1c01                       ; 0292  4    VIA 2: Schreib-/Lesekopf
            ora $1800                       ; 0295  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0298  4    VIA 2: Schreib-/Lesekopf
            nop                             ; 029b  2
            lda $1800                       ; 029c  4    VIA 1: serielle Leitungen
            asl                             ; 029f  2
            ora $1800                       ; 02a0  4    VIA 1: serielle Leitungen
            asl                             ; 02a3  2
            asl                             ; 02a4  2
            asl                             ; 02a5  2
            ora $1800                       ; 02a6  4    VIA 1: serielle Leitungen
            asl                             ; 02a9  2
            ora $1800                       ; 02aa  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 02ad  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 02b0  4    VIA 1: serielle Leitungen
            asl                             ; 02b3  2
            nop                             ; 02b4  2
            ora $1800                       ; 02b5  4    VIA 1: serielle Leitungen
            asl                             ; 02b8  2
            asl                             ; 02b9  2
            asl                             ; 02ba  2
            ora $1800                       ; 02bb  4    VIA 1: serielle Leitungen
            asl                             ; 02be  2
            ora $1800                       ; 02bf  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 02c2  4    VIA 2: Schreib-/Lesekopf
            dey                             ; 02c5  2
            bpl cont                        ; 02c6  2/3
            jmp exit                        ; 02c8  3
cont        jmp loop                        ; 02cb  3

; --- das vorletzte Datenbyte in den naechsten Slot, nach Takten statt nach Byte-Ready
exit        nop                             ; 02ce  2
            nop                             ; 02cf  2
            nop                             ; 02d0  2
            nop                             ; 02d1  2
            nop                             ; 02d2  2
            nop                             ; 02d3  2
            nop                             ; 02d4  2
            nop                             ; 02d5  2
            nop                             ; 02d6  2
            nop                             ; 02d7  2
            nop                             ; 02d8  2
            nop                             ; 02d9  2
            lda #$29                        ; 02da  2
            sta $1c01                       ; 02dc  4    VIA 2: Schreib-/Lesekopf
            clv                             ; 02df  2
            jmp tail                        ; 02e0  3
            .here
            .bend
            .fill 29, 0                     ; auf volle 32 Byte

; Boot-Code:
; Laeuft ab $0640: prueft die Diskette, faehrt auf die Zielspur, baut die Header, schaltet den
; Kopf ein und kopiert den Schreibcode nach $0000.

boot_z3 .block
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
            ora #$20                        ; 066d  2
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
            lda #$11                        ; 06a4  2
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
            sta $0330,x                     ; 06cb  5
            lda $07e3                       ; 06ce  4
            sta $0342,x                     ; 06d1  5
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
            jmp schreiben_z3.rx             ; 073a  3
wp          lda #$08                        ; 073d  2    CLK low: Fehler
            sta $1800                       ; 073f  4    VIA 1: serielle Leitungen
wpw         lda $1800                       ; 0742  4    VIA 1: serielle Leitungen
            and #$01                        ; 0745  2
            beq wpw                         ; 0747  2/3
            jmp ($fffc)                     ; 0749  5
            .here
            .bend
