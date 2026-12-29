; Laufwerk, Zone 1: Spur schreiben
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Spuren 1-17, 21 Sektoren, 26 Takte je Byte

; Schreibcode ab $0000:
; Alles, was waehrend des Schreibens im Laufwerk steht. Der Kopf ist hier schon an und
; schreibt laufend $55, solange der Puffer empfangen wird: Das loescht die Spur.

schreiben_z1 .block
            .logical $00
str1        .byte $ff, $67, $55, $55, $67, $55, $4a
str2        .byte $ff, $67, $55, $55, $67, $55, $55, $55, $55, $55, $00, $00, $00, $00, $00, $00
            .byte $00, $00, $00, $52
hvar        .fill 63, $00
tmp         .byte $00
sec_        .byte $00
lo          .byte $80
hi          .byte $02

; --- Pufferbyte: Startimpuls auf CLK, dann 8 Bit auf DATA im festen Abstand von 18 Takten
rx          lda $1800                       ; 005e  4    VIA 1: serielle Leitungen
            and #$04                        ; 0061  2
            beq rx                          ; 0063  2/3
            ldx #$09                        ; 0065  2
            nop                             ; 0067  2
            nop                             ; 0068  2
rxb         lsr                             ; 0069  2
            ror tmp                         ; 006a  5
            nop                             ; 006c  2
            lda $1800                       ; 006d  4    VIA 1: serielle Leitungen
            dex                             ; 0070  2
            bne rxb                         ; 0071  2/3
            lda tmp                         ; 0073  3
dest        sta $02c0                       ; 0075  4
            inc dest+1                      ; 0078  5
            bne rx                          ; 007a  2/3
            inc dest+2                      ; 007c  5
            lda dest+2                      ; 007e  3
            and #$08                        ; 0080  2
            beq rx                          ; 0082  2/3
            clv                             ; 0084  2    erste Luecke: $55 laufen schon, es fehlt das Ende
            ldy #$04                        ; 0085  2
            bne s1                          ; 0087  2/3

; --- Sektorende: Timing der letzten zwei Datenbyte siehe unten, dann Luecke und Sync
tail        ldy #$06                        ; 0089  2
s1          lda @w str1,y                   ; 008b  4/5
s1w         bvc s1w                         ; 008e  2/3
            clv                             ; 0090  2
            sta $1c01                       ; 0091  4    VIA 2: Schreib-/Lesekopf
            dey                             ; 0094  2
            bpl s1                          ; 0095  2/3
            ldx sec_                        ; 0097  3    das $FF ist noch nicht draussen
            cpx #$15                        ; 0099  2
            bne more                        ; 009b  2/3
            lda #$ee                        ; 009d  2
gate_off    sta $1c0c                       ; 009f  4    VIA 2: Lesen/Schreiben
            iny                             ; 00a2  2    Y war $FF: Port wieder auf Lesen
            sty $1c03                       ; 00a3  4    VIA 2: Richtung Port A
            jmp ($fffc)                     ; 00a6  5

; --- waehrend das Sync laeuft: Header und Pufferadressen einsetzen (fester Ablauf)
more        lda #$08                        ; 00a9  2    CLK low: gleich kommt ein Sektor
            sta $1800                       ; 00ab  4    VIA 1: serielle Leitungen
            lda hvar,x                      ; 00ae  4
            sta str2+18                     ; 00b0  3
            lda hvar+21,x                   ; 00b2  4
            sta str2+17                     ; 00b4  3
            lda hvar+42,x                   ; 00b6  4
            sta str2+16                     ; 00b8  3
            inc sec_                        ; 00ba  5
            lda lo                          ; 00bc  3
            clc                             ; 00be  2
            adc #$40                        ; 00bf  2
            sta lo                          ; 00c1  3
            lda hi                          ; 00c3  3
            adc #$00                        ; 00c5  2
            sta hi                          ; 00c7  3
            sta base0+2                     ; 00c9  4
            sta base1+2                     ; 00cc  4
            sta base2+2                     ; 00cf  4
            sta base3+2                     ; 00d2  4
            lda lo                          ; 00d5  3
            sta base0+1                     ; 00d7  4
            clc                             ; 00da  2
            adc #$10                        ; 00db  2
            sta base1+1                     ; 00dd  4
            clc                             ; 00e0  2
            adc #$10                        ; 00e1  2
            sta base2+1                     ; 00e3  4
            clc                             ; 00e6  2
            adc #$10                        ; 00e7  2
            sta base3+1                     ; 00e9  4
; Takte seit dem Speichern des $FF: dey 2, bpl 2, ldx 3, cpx 2, bne 3, dann die Arbeit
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
            ldx #$55                        ; 0143  2
rows        ldy #$10                        ; 0145  2
            jmp entry                       ; 0147  3

; --- Schreibschleife nach PLAN, im Speicher ab dem Befehl hinter JMP
; Zaehlung der Spalten beginnt am Schleifenanfang hinter BPL
loop        asl                             ; 014a  2
            ora $1800                       ; 014b  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 014e  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0151  4    VIA 1: serielle Leitungen
            asl                             ; 0154  2
            ora $1800                       ; 0155  4    VIA 1: serielle Leitungen
            asl                             ; 0158  2
            asl                             ; 0159  2
            asl                             ; 015a  2
            ora $1800                       ; 015b  4    VIA 1: serielle Leitungen
            asl                             ; 015e  2
            ora $1800                       ; 015f  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0162  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0165  4    VIA 1: serielle Leitungen
            asl                             ; 0168  2
            ora $1800                       ; 0169  4    VIA 1: serielle Leitungen
            asl                             ; 016c  2
            asl                             ; 016d  2
            asl                             ; 016e  2
            ora $1800                       ; 016f  4    VIA 1: serielle Leitungen
            asl                             ; 0172  2
            ora $1800                       ; 0173  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0176  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0179  4    VIA 1: serielle Leitungen
base3       ldx @w $00,y                    ; 017c  4/5
            asl                             ; 017f  2
            ora $1800                       ; 0180  4    VIA 1: serielle Leitungen
            asl                             ; 0183  2
            asl                             ; 0184  2
            asl                             ; 0185  2
            ora $1800                       ; 0186  4    VIA 1: serielle Leitungen
            asl                             ; 0189  2
            ora $1800                       ; 018a  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 018d  4    VIA 2: Schreib-/Lesekopf
entry       lda $1800                       ; 0190  4    VIA 1: serielle Leitungen
            stx $1c01                       ; 0193  4    VIA 2: Schreib-/Lesekopf
            asl                             ; 0196  2
            ora $1800                       ; 0197  4    VIA 1: serielle Leitungen
            asl                             ; 019a  2
            asl                             ; 019b  2
            asl                             ; 019c  2
            ora $1800                       ; 019d  4    VIA 1: serielle Leitungen
            asl                             ; 01a0  2
            ora $1800                       ; 01a1  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01a4  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 01a7  4    VIA 1: serielle Leitungen
            asl                             ; 01aa  2
            ora $1800                       ; 01ab  4    VIA 1: serielle Leitungen
            asl                             ; 01ae  2
            asl                             ; 01af  2
            asl                             ; 01b0  2
            ora $1800                       ; 01b1  4    VIA 1: serielle Leitungen
            asl                             ; 01b4  2
            ora $1800                       ; 01b5  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01b8  4    VIA 2: Schreib-/Lesekopf
            dey                             ; 01bb  2
            bpl cont                        ; 01bc  2/3
            jmp exit                        ; 01be  3
cont        lda $1800                       ; 01c1  4    VIA 1: serielle Leitungen
            asl                             ; 01c4  2
            ora $1800                       ; 01c5  4    VIA 1: serielle Leitungen
            asl                             ; 01c8  2
            asl                             ; 01c9  2
            asl                             ; 01ca  2
            ora $1800                       ; 01cb  4    VIA 1: serielle Leitungen
            asl                             ; 01ce  2
            ora $1800                       ; 01cf  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01d2  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 01d5  4    VIA 1: serielle Leitungen
            asl                             ; 01d8  2
            ora $1800                       ; 01d9  4    VIA 1: serielle Leitungen
            asl                             ; 01dc  2
            asl                             ; 01dd  2
            asl                             ; 01de  2
            ora $1800                       ; 01df  4    VIA 1: serielle Leitungen
            asl                             ; 01e2  2
            ora $1800                       ; 01e3  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 01e6  4    VIA 2: Schreib-/Lesekopf
base0       ldx @w $00,y                    ; 01e9  4/5
            lda $1800                       ; 01ec  4    VIA 1: serielle Leitungen
            asl                             ; 01ef  2
            ora $1800                       ; 01f0  4    VIA 1: serielle Leitungen
            asl                             ; 01f3  2
            asl                             ; 01f4  2
            asl                             ; 01f5  2
            ora $1800                       ; 01f6  4    VIA 1: serielle Leitungen
            stx $1c01                       ; 01f9  4    VIA 2: Schreib-/Lesekopf
            asl                             ; 01fc  2
            ora $1800                       ; 01fd  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0200  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0203  4    VIA 1: serielle Leitungen
            asl                             ; 0206  2
            ora $1800                       ; 0207  4    VIA 1: serielle Leitungen
            asl                             ; 020a  2
            asl                             ; 020b  2
            asl                             ; 020c  2
            ora $1800                       ; 020d  4    VIA 1: serielle Leitungen
            asl                             ; 0210  2
            ora $1800                       ; 0211  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0214  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0217  4    VIA 1: serielle Leitungen
            asl                             ; 021a  2
            ora $1800                       ; 021b  4    VIA 1: serielle Leitungen
            asl                             ; 021e  2
            asl                             ; 021f  2
            asl                             ; 0220  2
            ora $1800                       ; 0221  4    VIA 1: serielle Leitungen
base1       ldx @w $00,y                    ; 0224  4/5
            asl                             ; 0227  2
            ora $1800                       ; 0228  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 022b  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 022e  4    VIA 1: serielle Leitungen
            asl                             ; 0231  2
            ora $1800                       ; 0232  4    VIA 1: serielle Leitungen
            asl                             ; 0235  2
            asl                             ; 0236  2
            asl                             ; 0237  2
            ora $1800                       ; 0238  4    VIA 1: serielle Leitungen
            asl                             ; 023b  2
            ora $1800                       ; 023c  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 023f  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0242  4    VIA 1: serielle Leitungen
            stx $1c01                       ; 0245  4    VIA 2: Schreib-/Lesekopf
            asl                             ; 0248  2
            ora $1800                       ; 0249  4    VIA 1: serielle Leitungen
            asl                             ; 024c  2
            asl                             ; 024d  2
            asl                             ; 024e  2
            ora $1800                       ; 024f  4    VIA 1: serielle Leitungen
            asl                             ; 0252  2
            ora $1800                       ; 0253  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0256  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0259  4    VIA 1: serielle Leitungen
            asl                             ; 025c  2
            ora $1800                       ; 025d  4    VIA 1: serielle Leitungen
            asl                             ; 0260  2
            asl                             ; 0261  2
            asl                             ; 0262  2
            ora $1800                       ; 0263  4    VIA 1: serielle Leitungen
base2       ldx @w $00,y                    ; 0266  4/5
            asl                             ; 0269  2
            ora $1800                       ; 026a  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 026d  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0270  4    VIA 1: serielle Leitungen
            asl                             ; 0273  2
            ora $1800                       ; 0274  4    VIA 1: serielle Leitungen
            asl                             ; 0277  2
            asl                             ; 0278  2
            asl                             ; 0279  2
            ora $1800                       ; 027a  4    VIA 1: serielle Leitungen
            asl                             ; 027d  2
            ora $1800                       ; 027e  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0281  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0284  4    VIA 1: serielle Leitungen
            asl                             ; 0287  2
            ora $1800                       ; 0288  4    VIA 1: serielle Leitungen
            asl                             ; 028b  2
            asl                             ; 028c  2
            asl                             ; 028d  2
            ora $1800                       ; 028e  4    VIA 1: serielle Leitungen
            asl                             ; 0291  2
            ora $1800                       ; 0292  4    VIA 1: serielle Leitungen
            sta $1c01                       ; 0295  4    VIA 2: Schreib-/Lesekopf
            lda $1800                       ; 0298  4    VIA 1: serielle Leitungen
            asl                             ; 029b  2
            stx $1c01                       ; 029c  4    VIA 2: Schreib-/Lesekopf
            ora $1800                       ; 029f  4    VIA 1: serielle Leitungen
            asl                             ; 02a2  2
            asl                             ; 02a3  2
            asl                             ; 02a4  2
            ora $1800                       ; 02a5  4    VIA 1: serielle Leitungen
            jmp loop                        ; 02a8  3

; --- das vorletzte Datenbyte in den naechsten Slot, nach Takten statt nach Byte-Ready
exit        nop                             ; 02ab  2
            nop                             ; 02ac  2
            nop                             ; 02ad  2
            nop                             ; 02ae  2
            nop                             ; 02af  2
            nop                             ; 02b0  2
            nop                             ; 02b1  2
            nop                             ; 02b2  2
            nop                             ; 02b3  2
            lda #$29                        ; 02b4  2
            sta $1c01                       ; 02b6  4    VIA 2: Schreib-/Lesekopf
            clv                             ; 02b9  2
            jmp tail                        ; 02ba  3
            .here
            .bend
            .fill 3, 0                      ; auf volle 32 Byte

; Boot-Code:
; Laeuft ab $0640: prueft die Diskette, faehrt auf die Zielspur, baut die Header, schaltet den
; Kopf ein und kopiert den Schreibcode nach $0000.

boot_z1 .block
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
            ora #$60                        ; 066d  2
            sta $1c00                       ; 066f  4    VIA 2: Laufwerk
            lda #$12                        ; 0672  2
            sec                             ; 0674  2
            sbc $07f8                       ; 0675  4
            asl                             ; 0678  2
            sta $40                         ; 0679  3
st          lda $1c00                       ; 067b  4    VIA 2: Laufwerk
            sec                             ; 067e  2
            sbc #$01                        ; 067f  2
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
            lda #$14                        ; 06a2  2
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
            sta $0330,x                     ; 06c9  5
            lda $07e3                       ; 06cc  4
            sta $0345,x                     ; 06cf  5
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
            inx                             ; 071d  2
            bne c0                          ; 071e  2/3
            lda #$02                        ; 0720  2    DATA low: bereit
            sta $1800                       ; 0722  4    VIA 1: serielle Leitungen
a0          lda $1800                       ; 0725  4    VIA 1: serielle Leitungen
            and #$04                        ; 0728  2
            beq a0                          ; 072a  2/3
            lda #$00                        ; 072c  2
            sta $1800                       ; 072e  4    VIA 1: serielle Leitungen
a1          lda $1800                       ; 0731  4    VIA 1: serielle Leitungen
            and #$04                        ; 0734  2
            bne a1                          ; 0736  2/3
            jmp schreiben_z1.rx             ; 0738  3
wp          lda #$08                        ; 073b  2    CLK low: Fehler
            sta $1800                       ; 073d  4    VIA 1: serielle Leitungen
wpw         lda $1800                       ; 0740  4    VIA 1: serielle Leitungen
            and #$01                        ; 0743  2
            beq wpw                         ; 0745  2/3
            jmp ($fffc)                     ; 0747  5
            .here
            .bend
