; Laufwerk: Schnelllader
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Schnelllader ab V0.10: liest oder vergleicht eine Spur, ohne genaue Takte.
;
; Jedes Bit wird quittiert. Der Sender zieht DATA (1) oder CLK (0), der Empfaenger antwortet auf der anderen Leitung,
; der Sender gibt frei, der Empfaenger gibt frei. Jede Seite darf beliebig langsam sein; nach dem Freigeben vergehen beim
; Empfaenger mindestens 13 Takte, bis er wieder hinsieht, damit die Leitung sicher oben ist.
;
; Ablauf: Der C64 schickt die Spur, dann je Sektor einen Auftrag (siehe lreq: Nummer, nur vergleichen oder Ende). Die Floppy liest ihn
; mit dem Lesejob ihres DOS (prueft Header und Pruefsumme) und schickt das Ergebnis des Jobs und drei Summen ueber den
; Inhalt (24 Bit). Beim Lesen folgen die 256 Byte, beim Vergleichen genuegen die Summen.

lader .block
            .logical $0400
            jmp begin                       ; 0400  3
dead1       ldx $08                         ; 0403  3    der C64 antwortet nicht: Leitungen frei, zurueck ins DOS
            txs                             ; 0405  2
quit        lda #$00                        ; 0406  2
            sta $1800                       ; 0408  4    VIA 1: serielle Leitungen
            rts                             ; 040b  6
begin       tsx                             ; 040c  2
            stx $08                         ; 040d  3
            ldx #$00                        ; 040f  2
            stx $0b                         ; 0411  3
            lda #$02                        ; 0413  2    DATA low: bereit
            sta $1800                       ; 0415  4    VIA 1: serielle Leitungen
            lda #$04                        ; 0418  2
r0          bit $1800                       ; 041a  4    VIA 1: serielle Leitungen
            bne r0x                         ; 041d  2/3
            inx                             ; 041f  2
            bne r0                          ; 0420  2/3
            dec $0b                         ; 0422  5
            bne r0                          ; 0424  2/3
            beq dead1                       ; 0426  2/3
r0x         lda #$00                        ; 0428  2
            sta $1800                       ; 042a  4    VIA 1: serielle Leitungen
            lda #$04                        ; 042d  2
r1          bit $1800                       ; 042f  4    VIA 1: serielle Leitungen
            beq r1x                         ; 0432  2/3
            inx                             ; 0434  2
            bne r1                          ; 0435  2/3
            dec $0b                         ; 0437  5
            bne r1                          ; 0439  2/3
            beq dead1                       ; 043b  2/3
r1x         jsr rx                          ; 043d  6
            lsr                             ; 0440  2
            sta $09                         ; 0441  3
main        jsr rx                          ; 0443  6
            sta mode                        ; 0446  4
            asl                             ; 0449  2
            bmi quit                        ; 044a  2/3
            lda mode                        ; 044c  4
            and #$3e                        ; 044f  2
            lsr                             ; 0451  2
            sta $07                         ; 0452  3
            lda $09                         ; 0454  3
            sta $06                         ; 0456  3
            lda #$80                        ; 0458  2
            sta $00                         ; 045a  3
job         lda $00                         ; 045c  3
            bmi job                         ; 045e  2/3
            pha                             ; 0460  3
            jsr tx                          ; 0461  6
            pla                             ; 0464  4
            cmp #$01                        ; 0465  2
            bne main                        ; 0467  2/3
            lda #$00                        ; 0469  2
            sta $0c                         ; 046b  3
            sta $0d                         ; 046d  3
            sta $0e                         ; 046f  3
            ldy #$00                        ; 0471  2
su          lda $0300,y                     ; 0473  4/5
            clc                             ; 0476  2
            adc $0c                         ; 0477  3
            sta $0c                         ; 0479  3
            clc                             ; 047b  2
            adc $0d                         ; 047c  3
            sta $0d                         ; 047e  3
            clc                             ; 0480  2
            adc $0e                         ; 0481  3
            sta $0e                         ; 0483  3
            iny                             ; 0485  2
            bne su                          ; 0486  2/3
            lda $0c                         ; 0488  3
            jsr tx                          ; 048a  6
            lda $0d                         ; 048d  3
            jsr tx                          ; 048f  6
            lda $0e                         ; 0492  3
            jsr tx                          ; 0494  6
            lda mode                        ; 0497  4
            bmi main                        ; 049a  2/3
            lda #$00                        ; 049c  2
            sta $0f                         ; 049e  3
d1          ldx $0f                         ; 04a0  3
            lda $0300,x                     ; 04a2  4/5
            jsr tx                          ; 04a5  6
            inc $0f                         ; 04a8  5
            bne d1                          ; 04aa  2/3
            beq main                        ; 04ac  2/3
tx          sta $0a                         ; 04ae  3    Byte in A senden, Bit 0 zuerst
            ldx #$00                        ; 04b0  2
            stx $0b                         ; 04b2  3
            ldy #$08                        ; 04b4  2
t0          lsr $0a                         ; 04b6  5
            bcs t1                          ; 04b8  2/3
            lda #$08                        ; 04ba  2
            sta $1800                       ; 04bc  4    VIA 1: serielle Leitungen
            lda #$01                        ; 04bf  2
ta          bit $1800                       ; 04c1  4    VIA 1: serielle Leitungen
            bne tax_                        ; 04c4  2/3
            inx                             ; 04c6  2
            bne ta                          ; 04c7  2/3
            dec $0b                         ; 04c9  5
            bne ta                          ; 04cb  2/3
            beq dead                        ; 04cd  2/4
tax_        lda #$00                        ; 04cf  2
            sta $1800                       ; 04d1  4    VIA 1: serielle Leitungen
            lda #$01                        ; 04d4  2
tb          bit $1800                       ; 04d6  4    VIA 1: serielle Leitungen
            beq tbx                         ; 04d9  2/3
            inx                             ; 04db  2
            bne tb                          ; 04dc  2/3
            dec $0b                         ; 04de  5
            bne tb                          ; 04e0  2/3
            beq dead                        ; 04e2  2/4
tbx         dey                             ; 04e4  2
            bne t0                          ; 04e5  2/3
            rts                             ; 04e7  6
t1          lda #$02                        ; 04e8  2
            sta $1800                       ; 04ea  4    VIA 1: serielle Leitungen
            lda #$04                        ; 04ed  2
tc          bit $1800                       ; 04ef  4    VIA 1: serielle Leitungen
            bne tcx                         ; 04f2  2/3
            inx                             ; 04f4  2
            bne tc                          ; 04f5  2/3
            dec $0b                         ; 04f7  5
            bne tc                          ; 04f9  2/3
            beq dead                        ; 04fb  2/4
tcx         lda #$00                        ; 04fd  2
            sta $1800                       ; 04ff  4    VIA 1: serielle Leitungen
            lda #$04                        ; 0502  2
td          bit $1800                       ; 0504  4    VIA 1: serielle Leitungen
            beq tdx                         ; 0507  2/3
            inx                             ; 0509  2
            bne td                          ; 050a  2/3
            dec $0b                         ; 050c  5
            bne td                          ; 050e  2/3
            beq dead                        ; 0510  2/3
tdx         dey                             ; 0512  2
            bne t0                          ; 0513  2/4
            rts                             ; 0515  6
dead        jmp dead1                       ; 0516  3
rx          ldx #$00                        ; 0519  2    Byte empfangen
            stx $0b                         ; 051b  3
            ldy #$08                        ; 051d  2
x0          lda $1800                       ; 051f  4    VIA 1: serielle Leitungen
            and #$05                        ; 0522  2
            bne x3                          ; 0524  2/3
            inx                             ; 0526  2
            bne x0                          ; 0527  2/3
            dec $0b                         ; 0529  5
            bne x0                          ; 052b  2/3
            beq dead                        ; 052d  2/3
x3          lsr                             ; 052f  2    Bit 0 = DATA low = 1, Bit 2 = CLK low = 0
            bcs x1                          ; 0530  2/3
            lda #$02                        ; 0532  2
            sta $1800                       ; 0534  4    VIA 1: serielle Leitungen
            lda #$04                        ; 0537  2
xb          bit $1800                       ; 0539  4    VIA 1: serielle Leitungen
            beq x2                          ; 053c  2/3
            inx                             ; 053e  2
            bne xb                          ; 053f  2/3
            dec $0b                         ; 0541  5
            bne xb                          ; 0543  2/3
            beq dead                        ; 0545  2/3
x2          clc                             ; 0547  2
            bcc x4                          ; 0548  2/3
x1          lda #$08                        ; 054a  2
            sta $1800                       ; 054c  4    VIA 1: serielle Leitungen
            lda #$01                        ; 054f  2
xc          bit $1800                       ; 0551  4    VIA 1: serielle Leitungen
            beq x5                          ; 0554  2/3
            inx                             ; 0556  2
            bne xc                          ; 0557  2/3
            dec $0b                         ; 0559  5
            bne xc                          ; 055b  2/3
            beq dead                        ; 055d  2/3
x5          sec                             ; 055f  2
x4          lda #$00                        ; 0560  2
            sta $1800                       ; 0562  4    VIA 1: serielle Leitungen
            ror $0a                         ; 0565  5
            nop                             ; 0567  2
            nop                             ; 0568  2
            dey                             ; 0569  2
            bne x0                          ; 056a  2/3
            lda $0a                         ; 056c  3
            rts                             ; 056e  6
mode        .byte $00
            .here
            .bend
