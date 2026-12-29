; Laufwerk: Taktmessung
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Taktmessung ab $0300: CLK ist low, solange eine Schleife mit bekannter Zahl von Takten laeuft. Rueckgabe: Code, Takte je Schleife

takt .block
            .logical $0300
            sei                             ; 0300  2    DATA low: bereit
            lda #$02                        ; 0301  2
            sta $1800                       ; 0303  4    VIA 1: serielle Leitungen
b0          lda $1800                       ; 0306  4    VIA 1: serielle Leitungen
            and #$04                        ; 0309  2
            beq b0                          ; 030b  2/3
            lda #$00                        ; 030d  2
            sta $1800                       ; 030f  4    VIA 1: serielle Leitungen
b1          lda $1800                       ; 0312  4    VIA 1: serielle Leitungen
            and #$04                        ; 0315  2
            bne b1                          ; 0317  2/3
            ldx #$00                        ; 0319  2    10 ms: der C64 stellt seine Uhr
            ldy #$08                        ; 031b  2
p0          dex                             ; 031d  2
            bne p0                          ; 031e  2/3
            dey                             ; 0320  2
            bne p0                          ; 0321  2/3
            lda #$08                        ; 0323  2
            sta $1800                       ; 0325  4    VIA 1: serielle Leitungen
            ldy #$33                        ; 0328  2
c0          dex                             ; 032a  2
            bne c0                          ; 032b  2/3
            dey                             ; 032d  2
            bne c0                          ; 032e  2/3
            lda #$00                        ; 0330  2
            sta $1800                       ; 0332  4    VIA 1: serielle Leitungen
            ldx #$00                        ; 0335  2
            ldy #$08                        ; 0337  2
p1          dex                             ; 0339  2
            bne p1                          ; 033a  2/3
            dey                             ; 033c  2
            bne p1                          ; 033d  2/3
            lda #$08                        ; 033f  2
            sta $1800                       ; 0341  4    VIA 1: serielle Leitungen
            ldy #$1c                        ; 0344  2
c1          bit $1800                       ; 0346  4    VIA 1: serielle Leitungen
            dex                             ; 0349  2
            bne c1                          ; 034a  2/3
            dey                             ; 034c  2
            bne c1                          ; 034d  2/3
            lda #$00                        ; 034f  2
            sta $1800                       ; 0351  4    VIA 1: serielle Leitungen
            cli                             ; 0354  2
            rts                             ; 0355  6
            .here
            .bend
