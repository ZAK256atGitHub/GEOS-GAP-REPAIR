; Laufwerk: Pruefung der Luecken
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Rebuild of the GEOS 2.0 gap check, run as an execute job on the new track: skip the known number
; of bytes, then every byte up to the next sync must be $55 or $67. All header gaps and all data
; gaps but the last. Result: job code (1 = passed), gaps passed, offending byte.
;
; Im Programm steckt dieser Code in M-W-Befehlen zu je 32 Byte (Marke chkcmds). Diese Datei wird deshalb nicht eingebunden,
; sie dient zum Lesen. Die Zahl der Sektoren (hier 21) setzt der C64 passend zur Zone ein.

            .cpu "6502i"
            * = $0500

            lda #$00                        ; 0500  2
            sta $0601                       ; 0502  4
            sta $0602                       ; 0505  4
            jsr $f510                       ; 0508  6    ROM: find header of sector 0; ends the job on error
            ldy #$02                        ; 050b  2
            jsr skip                        ; 050d  6
            ldx #$15                        ; 0510  2
            bne hgap                        ; 0512  2/3
loop        ldy #$00                        ; 0514  2    data block: 256 + 69 bytes
            jsr skip                        ; 0516  6
            ldy #$45                        ; 0519  2
            jsr skip                        ; 051b  6
            jsr gap                         ; 051e  6
            ldy #$0a                        ; 0521  2
            jsr skip                        ; 0523  6
hgap        jsr gap                         ; 0526  6
            dex                             ; 0529  2
            bne loop                        ; 052a  2/3
            lda #$01                        ; 052c  2    ROM: end of job, A = result
            jmp $f969                       ; 052e  3
skip        bvc skip                        ; 0531  2/3
            clv                             ; 0533  2
            lda $1c01                       ; 0534  4    VIA 2: Schreib-/Lesekopf
            dey                             ; 0537  2
            bne skip                        ; 0538  2/3
            rts                             ; 053a  6
gap         ldy $1c00                       ; 053b  4    VIA 2: Laufwerk
            bpl sync                        ; 053e  2/3
            bvc gap                         ; 0540  2/3
            clv                             ; 0542  2
            lda $1c01                       ; 0543  4    VIA 2: Schreib-/Lesekopf
            cmp #$55                        ; 0546  2
            beq gap                         ; 0548  2/3
            cmp #$67                        ; 054a  2
            beq gap                         ; 054c  2/3
            sta $0602                       ; 054e  4
            pla                             ; 0551  4
            pla                             ; 0552  4
            lda #$02                        ; 0553  2
            jmp $f969                       ; 0555  3
sync        lda $1c01                       ; 0558  4    VIA 2: Schreib-/Lesekopf
            clv                             ; 055b  2
            inc $0601                       ; 055c  6
            rts                             ; 055f  6
start       lda $07f8                       ; 0560  4    entry for M-E
            sta $0a                         ; 0563  3
            lda #$00                        ; 0565  2
            sta $0b                         ; 0567  3
            lda #$e0                        ; 0569  2
            sta $02                         ; 056b  3
w           lda $02                         ; 056d  3
            bmi w                           ; 056f  2/3
            sta $0600                       ; 0571  4
            rts                             ; 0574  6
