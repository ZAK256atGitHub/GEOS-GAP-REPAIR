; C64: Hauptprogramm
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Uebersetzen mit 64tass: 64tass -C -o geos-gap-repair.prg geos-gap-repair.asm
;
; Die Zeropage-Adressen werden je nach Abschnitt verschieden benutzt, siehe docs/TECHNIK.md.

            .cpu "6502i"                    ; mit dem illegalen Befehl ALR
            * = $0801
            .byte $0b, $08, $0a, $00, $9e, $32, $30, $36, $31, $00, $00, $00 ; 10 SYS 2061

prog .block
            zd1 = zd0
            zd3 = zd0
            testraw = $58                   ; Seite der Testsektoren im Abgleichmodul
            packsrc = $65                   ; Seite des Laufwerkscodes im PRG
            jmp main                        ; 080d  3

; --- GCR output: nibble in A (0..15), appends 5 bits
nib         tax                             ; 0810  2
            lda gcrtab,x                    ; 0811  4/5
            ldx #$05                        ; 0814  2
nb          asl                             ; 0816  2
            rol $06                         ; 0817  5
            dec $07                         ; 0819  5
            bne nn                          ; 081b  2/3
            pha                             ; 081d  3
            lda $06                         ; 081e  3
            sty $0d                         ; 0820  3
            ldy #$00                        ; 0822  2
            sta ($fb),y                     ; 0824  6
            ldy $0d                         ; 0826  3
            inc $fb                         ; 0828  5
            bne np                          ; 082a  2/3
            inc $fc                         ; 082c  5
np          lda #$08                        ; 082e  2
            sta $07                         ; 0830  3
            pla                             ; 0832  4
nn          dex                             ; 0833  2
            bne nb                          ; 0834  2/3
            rts                             ; 0836  6
byte        pha                             ; 0837  3
            lsr                             ; 0838  2
            lsr                             ; 0839  2
            lsr                             ; 083a  2
            lsr                             ; 083b  2
            jsr nib                         ; 083c  6
            pla                             ; 083f  4
            and #$0f                        ; 0840  2
            jmp nib                         ; 0842  3
gcrtab      .byte $50, $58, $90, $98, $70, $78, $b0, $b8, $48, $c8, $d0, $d8, $68, $e8, $f0, $a8
pairs       .byte $07, $17, $27, $37

; --- helpers for the dialogue
print       sta $fb                         ; 0859  3
            sty $fc                         ; 085b  3
            ldy #$00                        ; 085d  2
pr1         sei                             ; 085f  2
            lda #$35                        ; 0860  2
            sta $01                         ; 0862  3
            lda ($fb),y                     ; 0864  5/6
            ldx #$37                        ; 0866  2
            stx $01                         ; 0868  3
            cli                             ; 086a  2
            cmp #$00                        ; 086b  2
            beq pr2                         ; 086d  2/3
            jsr out                         ; 086f  6
            ldy #$00                        ; 0872  2
            inc $fb                         ; 0874  5
            bne pr1                         ; 0876  2/3
            inc $fc                         ; 0878  5
            bne pr1                         ; 087a  2/3
pr2         rts                             ; 087c  6
key         ldx #$00                        ; 087d  2    A = STAGE. Wartet auf RETURN, im Menue auch auf F1-F7, bei der Spurwahl auf Cursor und Leertaste; Carry = STOP
            stx $c6                         ; 087f  3
keynext     sta $02a7                       ; 0881  4    ebenso, aber schon getippte Tasten gelten noch
            sta $0d                         ; 0884  3
k1          ldx $0d                         ; 0886  3
            cpx #$04                        ; 0888  2
            bne k6                          ; 088a  2/3
            jsr kiblink                     ; 088c  6
k6          cpx #$05                        ; 088f  2
            bne k0                          ; 0891  2/3
            jsr blink                       ; 0893  6
k0          jsr $ffe1                       ; 0896  6    STOP
            beq k2                          ; 0899  2/3
            jsr $ffe4                       ; 089b  6    GETIN
            beq k1                          ; 089e  2/3
            cmp #$03                        ; 08a0  2
            beq k2                          ; 08a2  2/3
            cmp #$0d                        ; 08a4  2
            beq k3                          ; 08a6  2/3
            ldx $0d                         ; 08a8  3
            cpx #$04                        ; 08aa  2
            beq k4                          ; 08ac  2/3
            cpx #$05                        ; 08ae  2
            bne k1                          ; 08b0  2/3
            cmp #$20                        ; 08b2  2
            beq k3                          ; 08b4  2/3
            cmp #$1d                        ; 08b6  2
            beq k3                          ; 08b8  2/3
            cmp #$9d                        ; 08ba  2
            beq k3                          ; 08bc  2/3
            bne k1                          ; 08be  2/3
k4          cmp #$85                        ; 08c0  2
            bcc k1                          ; 08c2  2/3
            cmp #$89                        ; 08c4  2
            bcs k1                          ; 08c6  2/3
k3          clc                             ; 08c8  2
k5          tax                             ; 08c9  2
            lda #$00                        ; 08ca  2
            sta $02a7                       ; 08cc  4    STAGE
            sta $02                         ; 08cf  3
            txa                             ; 08d1  2
            rts                             ; 08d2  6
k2          sec                             ; 08d3  2
            bcs k5                          ; 08d4  2/3
open15      jsr $ffe7                       ; 08d6  6    CLALL
            lda #$00                        ; 08d9  2
            jsr $ffbd                       ; 08db  6    SETNAM
            lda #$0f                        ; 08de  2
            ldx #$08                        ; 08e0  2
            ldy #$0f                        ; 08e2  2
            jsr $ffba                       ; 08e4  6    SETLFS
            jmp $ffc0                       ; 08e7  3    OPEN
send        sta $fb                         ; 08ea  3    blk length-prefixed commands from A/Y
            sty $fc                         ; 08ec  3
uc          ldx #$0f                        ; 08ee  2
            jsr $ffc9                       ; 08f0  6    CHKOUT
            bcs se                          ; 08f3  2/4
            ldy #$00                        ; 08f5  2
            lda ($fb),y                     ; 08f7  5/6
            sta $03                         ; 08f9  3
ub          iny                             ; 08fb  2
            sty $0d                         ; 08fc  3
            lda ($fb),y                     ; 08fe  5/6
            jsr $ffd2                       ; 0900  6    CHROUT
            ldy $0d                         ; 0903  3
            dec $03                         ; 0905  5
            bne ub                          ; 0907  2/4
            jsr $ffcc                       ; 0909  6    CLRCHN
            ldy $0d                         ; 090c  3
            iny                             ; 090e  2
            tya                             ; 090f  2
            clc                             ; 0910  2
            adc $fb                         ; 0911  3
            sta $fb                         ; 0913  3
            bcc ud                          ; 0915  2/3
            inc $fc                         ; 0917  5
ud          dec $10                         ; 0919  5
            bne uc                          ; 091b  2/4
            clc                             ; 091d  2
se          rts                             ; 091e  6
mwsend      sta mwh+3                       ; 091f  4    Y mal 32 Byte ab (ptr) ins Laufwerk an Adresse X/A; Carry = Fehler
            stx mwh+4                       ; 0922  4
            sty $10                         ; 0925  3
mw0         ldx #$0f                        ; 0927  2
            jsr $ffc9                       ; 0929  6    CHKOUT
            bcs mw9                         ; 092c  2/3
            ldy #$00                        ; 092e  2
mw1         lda mwh,y                       ; 0930  4/5
            jsr $ffd2                       ; 0933  6    CHROUT
            iny                             ; 0936  2
            cpy #$06                        ; 0937  2
            bne mw1                         ; 0939  2/3
            ldy #$00                        ; 093b  2
mw2         lda ($fb),y                     ; 093d  5/6
            jsr $ffd2                       ; 093f  6    CHROUT
            iny                             ; 0942  2
            cpy #$20                        ; 0943  2
            bne mw2                         ; 0945  2/3
            jsr $ffcc                       ; 0947  6    CLRCHN
            lda $90                         ; 094a  3
            asl                             ; 094c  2
            bcs mw9                         ; 094d  2/3
            clc                             ; 094f  2
            lda $fb                         ; 0950  3
            adc #$20                        ; 0952  2
            sta $fb                         ; 0954  3
            bcc mw3                         ; 0956  2/3
            inc $fc                         ; 0958  5
mw3         clc                             ; 095a  2
            lda mwh+3                       ; 095b  4
            adc #$20                        ; 095e  2
            sta mwh+3                       ; 0960  4
            bcc mw4                         ; 0963  2/3
            inc mwh+4                       ; 0965  6
mw4         dec $10                         ; 0968  5
            bne mw0                         ; 096a  2/3
            clc                             ; 096c  2
mw9         rts                             ; 096d  6
mwh         .byte $4d, $2d, $57, $00, $00, $20
drvst       ldx #$0f                        ; 0974  2    drive status; carry set unless 00
            jsr $ffc6                       ; 0976  6    CHKIN
            bcs ds9                         ; 0979  2/3
            lda #$00                        ; 097b  2
            sta $0c                         ; 097d  3
            sta $03                         ; 097f  3
ds1         jsr $ffcf                       ; 0981  6    CHRIN
            ldx $03                         ; 0984  3
            cpx #$02                        ; 0986  2
            bcs ds2                         ; 0988  2/3
            eor #$30                        ; 098a  2
            ora $0c                         ; 098c  3
            sta $0c                         ; 098e  3
            lda $90                         ; 0990  3    nothing readable: no drive
            bne ds8                         ; 0992  2/3
            inc $03                         ; 0994  5
            bne ds1                         ; 0996  2/3
ds2         lda $90                         ; 0998  3
            beq ds1                         ; 099a  2/3
            jsr $ffcc                       ; 099c  6    CLRCHN
            lda $0c                         ; 099f  3
            cmp #$01                        ; 09a1  2
            rts                             ; 09a3  6
ds8         jsr $ffcc                       ; 09a4  6    CLRCHN
            sec                             ; 09a7  2
ds9         rts                             ; 09a8  6
; Read track 21 with the normal DOS. grp = 0: store at RAW, else compare. Carry set = read
; error; bits = number of different bytes (saturated)
rddos       lda $02a8                       ; 09a9  4    SPUR
            ldx #$30                        ; 09ac  2
rt0         cmp #$0a                        ; 09ae  2
            bcc rt                          ; 09b0  2/3
            sbc #$0a                        ; 09b2  2
            inx                             ; 09b4  2
            bne rt0                         ; 09b5  2/3
rt          stx u1+8                        ; 09b7  4
            ora #$30                        ; 09ba  2
            sta u1+9                        ; 09bc  4
            lda #$00                        ; 09bf  2
            sta $08                         ; 09c1  3
            sta $04                         ; 09c3  3
            sta $07                         ; 09c5  3
            sta $90                         ; 09c7  3
            lda #$45                        ; 09c9  2    nicht 0: Laufwerk oder Diskette fehlt
            sta $09                         ; 09cb  3
            sta $02b3                       ; 09cd  4    RDERR
            jsr open15                      ; 09d0  6
            bcs rde                         ; 09d3  2/4
            lda #$02                        ; 09d5  2
            sta $10                         ; 09d7  3
            lda #<init                      ; 09d9  2
            ldy #>init                      ; 09db  2
            jsr send                        ; 09dd  6
            bcs rde                         ; 09e0  2/4
            jsr drvst                       ; 09e2  6
            bcs rde                         ; 09e5  2/4
            lda #$00                        ; 09e7  2
            sta $02b3                       ; 09e9  4    RDERR
            lda #$01                        ; 09ec  2
            ldx #<hash                      ; 09ee  2
            ldy #>hash                      ; 09f0  2
            jsr $ffbd                       ; 09f2  6    SETNAM
            lda #$02                        ; 09f5  2
            ldx #$08                        ; 09f7  2
            ldy #$02                        ; 09f9  2
            jsr $ffba                       ; 09fb  6    SETLFS
            jsr $ffc0                       ; 09fe  6    OPEN
            bcs rde                         ; 0a01  2/3
ri1         lda $04                         ; 0a03  3
            ldx #$30                        ; 0a05  2
ri0         cmp #$0a                        ; 0a07  2
            bcc ri2                         ; 0a09  2/3
            sbc #$0a                        ; 0a0b  2
            inx                             ; 0a0d  2
            bne ri0                         ; 0a0e  2/3
ri2         stx u1+11                       ; 0a10  4
            ora #$30                        ; 0a13  2
            sta u1+12                       ; 0a15  4
            lda #$01                        ; 0a18  2
            sta $10                         ; 0a1a  3
            lda #<u1                        ; 0a1c  2
            ldy #>u1                        ; 0a1e  2
            jsr send                        ; 0a20  6
            bcs rde                         ; 0a23  2/3
            jsr drvst                       ; 0a25  6
            bcs rde                         ; 0a28  2/3
            lda #$01                        ; 0a2a  2
            sta $10                         ; 0a2c  3
            lda #<bp                        ; 0a2e  2
            ldy #>bp                        ; 0a30  2
            jsr send                        ; 0a32  6
            ldx #$02                        ; 0a35  2
            jsr $ffc6                       ; 0a37  6    CHKIN
            bcc rdok                        ; 0a3a  2/3
rde         jsr shut                        ; 0a3c  6
            sec                             ; 0a3f  2
            rts                             ; 0a40  6
rdok        lda #$00                        ; 0a41  2
            sta $0d                         ; 0a43  3
ri3         jsr $ffcf                       ; 0a45  6    CHRIN
            ldy $0d                         ; 0a48  3
            ldx $0e                         ; 0a4a  3
            bne ri4                         ; 0a4c  2/3
            sta ($08),y                     ; 0a4e  6    Z still set from LDX
            beq ri5                         ; 0a50  2/3
ri4         cmp ($08),y                     ; 0a52  5/6
            beq ri5                         ; 0a54  2/3
            inc $07                         ; 0a56  5
            bne ri5                         ; 0a58  2/3
            dec $07                         ; 0a5a  5
ri5         inc $0d                         ; 0a5c  5
            bne ri3                         ; 0a5e  2/3
            jsr $ffcc                       ; 0a60  6    CLRCHN
            jsr dot                         ; 0a63  6
            inc $09                         ; 0a66  5
            inc $04                         ; 0a68  5
            lda $04                         ; 0a6a  3
            cmp zsect                       ; 0a6c  4
            bne ri1                         ; 0a6f  2/3
fill21
ri6         lda $04                         ; 0a71  3    auf 21 Stellen auffuellen
            cmp #$15                        ; 0a73  2
            beq ri7                         ; 0a75  2/3
            lda #$20                        ; 0a77  2
            jsr out                         ; 0a79  6
            inc $04                         ; 0a7c  5
            bne ri6                         ; 0a7e  2/3
ri7         jsr shut                        ; 0a80  6
            clc                             ; 0a83  2
            rts                             ; 0a84  6
rdtrk       lda $02ba                       ; 0a85  4    LFAIL
            cmp #$02                        ; 0a88  2
            bcc rt1                         ; 0a8a  2/3
            jmp rddos                       ; 0a8c  3
rt1         jsr lfast                       ; 0a8f  6
            bcc rt9                         ; 0a92  2/3
            lda $02b3                       ; 0a94  4    RDERR
            bne rt8                         ; 0a97  2/3
            lda $0f                         ; 0a99  3    schon gezeigte Punkte zuruecknehmen
            beq rt3                         ; 0a9b  2/3
rt2         lda #$9d                        ; 0a9d  2
            jsr out                         ; 0a9f  6
            dec $0f                         ; 0aa2  5
            bne rt2                         ; 0aa4  2/3
rt3         jsr rddos                       ; 0aa6  6
            bcs rt9                         ; 0aa9  2/3
            inc $02ba                       ; 0aab  6    das DOS kann es, der Schnelllader nicht
            clc                             ; 0aae  2
            rts                             ; 0aaf  6
rt8         sec                             ; 0ab0  2
rt9         rts                             ; 0ab1  6
lfast       tsx                             ; 0ab2  2
            stx $02bb                       ; 0ab3  4    LSP
            lda #$00                        ; 0ab6  2
            sta $0f                         ; 0ab8  3
            sta $07                         ; 0aba  3
            sta $04                         ; 0abc  3
            sta $08                         ; 0abe  3
            sta $90                         ; 0ac0  3
            lda #$01                        ; 0ac2  2
            sta $02b3                       ; 0ac4  4    RDERR
            jsr open15                      ; 0ac7  6
            bcs lbad                        ; 0aca  2/4
            lda #$02                        ; 0acc  2
            sta $10                         ; 0ace  3
            lda #<init                      ; 0ad0  2
            ldy #>init                      ; 0ad2  2
            jsr send                        ; 0ad4  6
            bcs lbad                        ; 0ad7  2/4
            jsr drvst                       ; 0ad9  6
            bcs lbad                        ; 0adc  2/4
            lda #$00                        ; 0ade  2
            sta $02b3                       ; 0ae0  4    RDERR
            lda #<lcode                     ; 0ae3  2
            sta $fb                         ; 0ae5  3
            lda #>lcode                     ; 0ae7  2
            sta $fc                         ; 0ae9  3
            lda #$00                        ; 0aeb  2
            ldx #$04                        ; 0aed  2
            ldy #$0c                        ; 0aef  2
            jsr mwsend                      ; 0af1  6
            bcs lbad                        ; 0af4  2/4
            lda #$01                        ; 0af6  2
            sta $10                         ; 0af8  3
            lda #<lme                       ; 0afa  2
            ldy #>lme                       ; 0afc  2
            jsr send                        ; 0afe  6
            bcc lgo                         ; 0b01  2/3
lbad        jsr shut                        ; 0b03  6
            sec                             ; 0b06  2
            rts                             ; 0b07  6
lgo         ldx #$04                        ; 0b08  2    das DOS gibt nach dem Befehl den Bus frei
            jsr ldelay                      ; 0b0a  6
            ldx #$00                        ; 0b0d  2
            stx $03                         ; 0b0f  3
lr0         bit $dd00                       ; 0b11  4    CIA 2: serielle Leitungen
            bpl lr0x                        ; 0b14  2/3
            inx                             ; 0b16  2
            bne lr0                         ; 0b17  2/3
            dec $03                         ; 0b19  5
            bne lr0                         ; 0b1b  2/3
            jmp ldead                       ; 0b1d  3
lr0x        lda #$17                        ; 0b20  2
            sta $dd00                       ; 0b22  4    CIA 2: serielle Leitungen
lr1         bit $dd00                       ; 0b25  4    CIA 2: serielle Leitungen
            bmi lr1x                        ; 0b28  2/3
            inx                             ; 0b2a  2
            bne lr1                         ; 0b2b  2/3
            dec $03                         ; 0b2d  5
            bne lr1                         ; 0b2f  2/3
            jmp ldead                       ; 0b31  3
lr1x        lda #$07                        ; 0b34  2
            sta $dd00                       ; 0b36  4    CIA 2: serielle Leitungen
            lda $02a8                       ; 0b39  4    erstes Bit 1: die Floppy achtet vielleicht noch auf CLK
            sec                             ; 0b3c  2
            rol                             ; 0b3d  2
            jsr ltx                         ; 0b3e  6
ls0         lda #$06                        ; 0b41  2
            sta $10                         ; 0b43  3
ls1         lda $04                         ; 0b45  3
            clc                             ; 0b47  2
            adc #$45                        ; 0b48  2
            sta $09                         ; 0b4a  3
            lda $04                         ; 0b4c  3
            ldx $0e                         ; 0b4e  3
            beq ls2                         ; 0b50  2/3
            ora #$40                        ; 0b52  2
ls2         jsr lreq                        ; 0b54  6    waehrend die Floppy liest
            ldx $0e                         ; 0b57  3
            beq ls3                         ; 0b59  2/3
            jsr lsum                        ; 0b5b  6
ls3         jsr lstat                       ; 0b5e  6
            cmp #$01                        ; 0b61  2
            bne ls8                         ; 0b63  2/3
            jsr lrx                         ; 0b65  6
            sta $02bc                       ; 0b68  4    LSUMS
            jsr lrx                         ; 0b6b  6
            sta $02bd                       ; 0b6e  4
            jsr lrx                         ; 0b71  6
            sta $02be                       ; 0b74  4
            lda $0e                         ; 0b77  3
            bne ls5                         ; 0b79  2/3
            sta $0c                         ; 0b7b  3
ls4         jsr lrx                         ; 0b7d  6
            ldy $0c                         ; 0b80  3
            sta ($08),y                     ; 0b82  6
            inc $0c                         ; 0b84  5
            bne ls4                         ; 0b86  2/3
            jsr lsum                        ; 0b88  6
ls5         lda $11                         ; 0b8b  3
            cmp $02bc                       ; 0b8d  4    LSUMS
            bne ls8                         ; 0b90  2/3
            lda $12                         ; 0b92  3
            cmp $02bd                       ; 0b94  4
            bne ls8                         ; 0b97  2/3
            lda $13                         ; 0b99  3
            cmp $02be                       ; 0b9b  4
            bne ls8                         ; 0b9e  2/3
ls6         jsr dot                         ; 0ba0  6
            inc $0f                         ; 0ba3  5
            ldx zidx                        ; 0ba5  4
            lda $0e                         ; 0ba8  3
            beq lt0                         ; 0baa  2/3
            inx                             ; 0bac  2
            inx                             ; 0bad  2
            inx                             ; 0bae  2
            inx                             ; 0baf  2
lt0         lda $04                         ; 0bb0  3
            clc                             ; 0bb2  2
            adc lstep,x                     ; 0bb3  4/5
            cmp zsect                       ; 0bb6  4
            bcc lt1                         ; 0bb9  2/3
            sbc zsect                       ; 0bbb  4
lt1         sta $04                         ; 0bbe  3
            lda $0f                         ; 0bc0  3
            cmp zsect                       ; 0bc2  4
            beq lt2                         ; 0bc5  2/3
            jmp ls0                         ; 0bc7  3
lt2         lda #$20                        ; 0bca  2
            jsr lreq                        ; 0bcc  6
            jsr shut                        ; 0bcf  6
            lda $0f                         ; 0bd2  3
            sta $04                         ; 0bd4  3
            jmp fill21                      ; 0bd6  3
ls8         dec $10                         ; 0bd9  5    diesen Sektor noch einmal
            beq ls9                         ; 0bdb  2/3
            jmp ls1                         ; 0bdd  3
ls9         lda $0e                         ; 0be0  3
            beq lsa                         ; 0be2  2/3
            lda #$01                        ; 0be4  2    beim Vergleichen: auch nach allen Versuchen anders
            sta $07                         ; 0be6  3
lsa         lda #$20                        ; 0be8  2
            jsr lreq                        ; 0bea  6
            lda $07                         ; 0bed  3
            beq lsb                         ; 0bef  2/3
            jsr shut                        ; 0bf1  6
            clc                             ; 0bf4  2
            rts                             ; 0bf5  6
lsb         jmp lbad                        ; 0bf6  3
lsum        lda #$00                        ; 0bf9  2    Summen der Seite ab src nach S
            sta $11                         ; 0bfb  3
            sta $12                         ; 0bfd  3
            sta $13                         ; 0bff  3
            ldy #$00                        ; 0c01  2
lsu         lda ($08),y                     ; 0c03  5/6
            clc                             ; 0c05  2
            adc $11                         ; 0c06  3
            sta $11                         ; 0c08  3
            clc                             ; 0c0a  2
            adc $12                         ; 0c0b  3
            sta $12                         ; 0c0d  3
            clc                             ; 0c0f  2
            adc $13                         ; 0c10  3
            sta $13                         ; 0c12  3
            iny                             ; 0c14  2
            bne lsu                         ; 0c15  2/3
            rts                             ; 0c17  6
ldead       lda #$07                        ; 0c18  2    die Floppy antwortet nicht: Leitungen frei, bis auch sie aufgegeben hat
            sta $dd00                       ; 0c1a  4    CIA 2: serielle Leitungen
            cli                             ; 0c1d  2
            ldx $02bb                       ; 0c1e  4    LSP
            txs                             ; 0c21  2
            ldx #$78                        ; 0c22  2
            jsr ldelay                      ; 0c24  6
            jmp lbad                        ; 0c27  3
ldelay      lda $a2                         ; 0c2a  3    X mal 1/60 s
ly          cmp $a2                         ; 0c2c  3
            beq ly                          ; 0c2e  2/3
            dex                             ; 0c30  2
            bne ldelay                      ; 0c31  2/3
            rts                             ; 0c33  6
; Auftrag senden: Bit 1-5 Sektor, Bit 6 Ende, Bit 7 nur vergleichen. Bit 0 wiederholt das zuletzt empfangene Bit: Die Floppy
; wartet vielleicht noch auf das Loslassen der Quittung (Interrupt), und auf dieser Leitung darf der C64 dann nicht ziehen.
lreq        asl $06                         ; 0c34  5
            rol                             ; 0c36  2
ltx         sta $06                         ; 0c37  3    Byte in A senden, Bit 0 zuerst
            ldx #$00                        ; 0c39  2
            stx $03                         ; 0c3b  3
            ldy #$08                        ; 0c3d  2
l0          lsr $06                         ; 0c3f  5
            bcs l1                          ; 0c41  2/3
            lda #$17                        ; 0c43  2
            sta $dd00                       ; 0c45  4    CIA 2: serielle Leitungen
lta         bit $dd00                       ; 0c48  4    CIA 2: serielle Leitungen
            bpl ltax                        ; 0c4b  2/3
            inx                             ; 0c4d  2
            bne lta                         ; 0c4e  2/3
            dec $03                         ; 0c50  5
            bne lta                         ; 0c52  2/3
            jmp ldead                       ; 0c54  3
ltax        lda #$07                        ; 0c57  2
            sta $dd00                       ; 0c59  4    CIA 2: serielle Leitungen
ltb         bit $dd00                       ; 0c5c  4    CIA 2: serielle Leitungen
            bmi ltbx                        ; 0c5f  2/3
            inx                             ; 0c61  2
            bne ltb                         ; 0c62  2/3
            dec $03                         ; 0c64  5
            bne ltb                         ; 0c66  2/3
            jmp ldead                       ; 0c68  3
ltbx        jmp l2                          ; 0c6b  3
l1          lda #$27                        ; 0c6e  2
            sta $dd00                       ; 0c70  4    CIA 2: serielle Leitungen
ltc         bit $dd00                       ; 0c73  4    CIA 2: serielle Leitungen
            bvc ltcx                        ; 0c76  2/3
            inx                             ; 0c78  2
            bne ltc                         ; 0c79  2/3
            dec $03                         ; 0c7b  5
            bne ltc                         ; 0c7d  2/3
            jmp ldead                       ; 0c7f  3
ltcx        lda #$07                        ; 0c82  2
            sta $dd00                       ; 0c84  4    CIA 2: serielle Leitungen
ltd         bit $dd00                       ; 0c87  4    CIA 2: serielle Leitungen
            bvs ltdx                        ; 0c8a  2/3
            inx                             ; 0c8c  2
            bne ltd                         ; 0c8d  2/3
            dec $03                         ; 0c8f  5
            bne ltd                         ; 0c91  2/3
            jmp ldead                       ; 0c93  3
ltdx
l2          dey                             ; 0c96  2
            bne l0                          ; 0c97  2/3
            rts                             ; 0c99  6
; Ergebnis des Lesejobs: darf dauern, die Floppy sucht den Sektor eine Weile
lstat       ldy #$04                        ; 0c9a  2
            ldx #$00                        ; 0c9c  2
            stx $03                         ; 0c9e  3
lw          lda $dd00                       ; 0ca0  4    CIA 2: serielle Leitungen
            and #$c0                        ; 0ca3  2
            cmp #$c0                        ; 0ca5  2
            bne lrx                         ; 0ca7  2/3
            inx                             ; 0ca9  2
            bne lw                          ; 0caa  2/3
            dec $03                         ; 0cac  5
            bne lw                          ; 0cae  2/3
            dey                             ; 0cb0  2
            bne lw                          ; 0cb1  2/3
            jmp ldead                       ; 0cb3  3
lrx         ldx #$00                        ; 0cb6  2    Byte empfangen, auch in acc
            stx $03                         ; 0cb8  3
            ldy #$08                        ; 0cba  2
m0          bit $dd00                       ; 0cbc  4    CIA 2: serielle Leitungen
            bpl m1                          ; 0cbf  2/3
            bvc m2                          ; 0cc1  2/3
            inx                             ; 0cc3  2
            bne m0                          ; 0cc4  2/3
            dec $03                         ; 0cc6  5
            bne m0                          ; 0cc8  2/3
            jmp ldead                       ; 0cca  3
m2          lda #$27                        ; 0ccd  2
            sta $dd00                       ; 0ccf  4    CIA 2: serielle Leitungen
mb          bit $dd00                       ; 0cd2  4    CIA 2: serielle Leitungen
            bvs mbx                         ; 0cd5  2/3
            inx                             ; 0cd7  2
            bne mb                          ; 0cd8  2/3
            dec $03                         ; 0cda  5
            bne mb                          ; 0cdc  2/3
            jmp ldead                       ; 0cde  3
mbx         clc                             ; 0ce1  2
            bcc m3                          ; 0ce2  2/3
m1          lda #$17                        ; 0ce4  2
            sta $dd00                       ; 0ce6  4    CIA 2: serielle Leitungen
mc          bit $dd00                       ; 0ce9  4    CIA 2: serielle Leitungen
            bmi mcx                         ; 0cec  2/3
            inx                             ; 0cee  2
            bne mc                          ; 0cef  2/3
            dec $03                         ; 0cf1  5
            bne mc                          ; 0cf3  2/3
            jmp ldead                       ; 0cf5  3
mcx         sec                             ; 0cf8  2
m3          lda #$07                        ; 0cf9  2
            sta $dd00                       ; 0cfb  4    CIA 2: serielle Leitungen
            ror $06                         ; 0cfe  5
            dey                             ; 0d00  2    mindestens 13 Takte bis zum naechsten Blick auf die Leitungen
            bne m0                          ; 0d01  2/4
            lda $06                         ; 0d03  3
            rts                             ; 0d05  6
lstep       .byte $0a, $08, $07, $08, $08, $08, $07, $07
lme         .byte $05, $4d, $2d, $45, $00, $04
lcode
            .include "floppy-schnelllader.asm"
            .fill 16, 0                     ; auf volle 32 Byte
shut        jsr $ffcc                       ; 0e94  6    CLRCHN
            lda #$02                        ; 0e97  2
            jsr $ffc3                       ; 0e99  6    CLOSE
            lda #$0f                        ; 0e9c  2
            jsr $ffc3                       ; 0e9e  6    CLOSE
            jmp $ffe7                       ; 0ea1  3    CLALL

; --- Werte der Zone fuer die Spur in SPUR bereitstellen
setzone     ldx #$00                        ; 0ea4  2
            lda $02a8                       ; 0ea6  4    SPUR
            cmp #$12                        ; 0ea9  2
            bcc sz1                         ; 0eab  2/3
            inx                             ; 0ead  2
            cmp #$19                        ; 0eae  2
            bcc sz1                         ; 0eb0  2/3
            inx                             ; 0eb2  2
            cmp #$1f                        ; 0eb3  2
            bcc sz1                         ; 0eb5  2/3
            inx                             ; 0eb7  2
sz1         stx zidx                        ; 0eb8  4
            lda zoff,x                      ; 0ebb  4/5
            tay                             ; 0ebe  2
            ldx #$00                        ; 0ebf  2
sz2         lda ztab,y                      ; 0ec1  4/5
            sta zparm,x                     ; 0ec4  5
            iny                             ; 0ec7  2
            inx                             ; 0ec8  2
            cpx #$12                        ; 0ec9  2
            bne sz2                         ; 0ecb  2/3
            lda #$05                        ; 0ecd  2
            sta $03                         ; 0ecf  3
            lda zcmd                        ; 0ed1  4
            sta $08                         ; 0ed4  3
            ldx zcmd+1                      ; 0ed6  4
            lda #$c0                        ; 0ed9  2
            sta $fb                         ; 0edb  3
            lda #$40                        ; 0edd  2
            bne pg0                         ; 0edf  2/3
pages       ldy #$00                        ; 0ee1  2    Seiten von X nach A kopieren, liest das RAM unter dem KERNAL
            sty $fb                         ; 0ee3  3
            sty $08                         ; 0ee5  3
pg0         sta $fc                         ; 0ee7  3
            stx $09                         ; 0ee9  3
            sei                             ; 0eeb  2
            lda #$34                        ; 0eec  2
            sta $01                         ; 0eee  3
            ldy #$00                        ; 0ef0  2    cnt = Zahl der Seiten
            ldx $03                         ; 0ef2  3
pg1         lda ($08),y                     ; 0ef4  5/6
            sta ($fb),y                     ; 0ef6  6
            iny                             ; 0ef8  2
            bne pg1                         ; 0ef9  2/3
            inc $09                         ; 0efb  5
            inc $fc                         ; 0efd  5
            dex                             ; 0eff  2
            bne pg1                         ; 0f00  2/4
            lda #$37                        ; 0f02  2
            sta $01                         ; 0f04  3
            cli                             ; 0f06  2
            rts                             ; 0f07  6

; --- den Sender der Zone erzeugen. Unterwegs: ptr = Ziel, tp = Folge je Bitpaar, src = Tabelle der
; Folgen, gi = Befehle, bp = naechster Tabellenplatz, chk = naechste Seite fuer lange Zugriffe
; (deren Platz am Seitenanfang ist sonst frei), pp = PLO: Tabellenplatz je Bitpaar
emit        ldy #$00                        ; 0f08  2
            sta ($fb),y                     ; 0f0a  6
            inc $fb                         ; 0f0c  5
            bne em1                         ; 0f0e  2/3
            inc $fc                         ; 0f10  5
em1         rts                             ; 0f12  6
getop       ldy #$00                        ; 0f13  2
            lda ($13),y                     ; 0f15  5/6
            inc $13                         ; 0f17  5
            bne ge1                         ; 0f19  2/3
            inc $14                         ; 0f1b  5
ge1         rts                             ; 0f1d  6
gen         lda #$36                        ; 0f1e  2    RAM unter dem BASIC lesbar machen, bis alles gewandelt ist
            sta $01                         ; 0f20  3
            lda #$00                        ; 0f22  2
            sta $fb                         ; 0f24  3
            lda #$6a                        ; 0f26  2
            sta $fc                         ; 0f28  3
            lda #$80                        ; 0f2a  2
            sta $11                         ; 0f2c  3
            lda #$61                        ; 0f2e  2
            sta $12                         ; 0f30  3
            lda zseq                        ; 0f32  4
            sta $fd                         ; 0f35  3
            lda zseq+1                      ; 0f37  4
            sta $fe                         ; 0f3a  3
            lda zfol                        ; 0f3c  4
            sta $08                         ; 0f3f  3
            lda zfol+1                      ; 0f41  4
            sta $09                         ; 0f44  3
            lda zsect                       ; 0f46  4
            sta $0a                         ; 0f49  3
            lda #$87                        ; 0f4b  2
            sta $0b                         ; 0f4d  3
            sta $0c                         ; 0f4f  3
            lda zper                        ; 0f51  4
            sta $03                         ; 0f54  3
gp          ldy #$00                        ; 0f56  2
            lda ($fd),y                     ; 0f58  5/6
            asl                             ; 0f5a  2
            tay                             ; 0f5b  2
            lda ($08),y                     ; 0f5c  5/6
            sta $13                         ; 0f5e  3
            iny                             ; 0f60  2
            lda ($08),y                     ; 0f61  5/6
            sta $14                         ; 0f63  3
            inc $fd                         ; 0f65  5
            bne go1                         ; 0f67  2/3
            inc $fe                         ; 0f69  5
go1         jsr getop                       ; 0f6b  6
            cmp #$05                        ; 0f6e  2
            bcs gl                          ; 0f70  2/3
            tax                             ; 0f72  2
            lda opc,x                       ; 0f73  4/5
            jsr emit                        ; 0f76  6
            cpx #$03                        ; 0f79  2
            bcs gst                         ; 0f7b  2/3
            cpx #$01                        ; 0f7d  2
            bne go1                         ; 0f7f  2/3
            lda #$c0                        ; 0f81  2
            jsr emit                        ; 0f83  6
            jmp go1                         ; 0f86  3
gst         lda #$00                        ; 0f89  2
            jsr emit                        ; 0f8b  6
            lda #$dd                        ; 0f8e  2
            jsr emit                        ; 0f90  6
            clc                             ; 0f93  2
            lda $11                         ; 0f94  3
            adc #$02                        ; 0f96  2
            sta $11                         ; 0f98  3
            bcc gs1                         ; 0f9a  2/3
            inc $12                         ; 0f9c  5
gs1         lda $fd                         ; 0f9e  3
            cmp zseqe                       ; 0fa0  4
            bne gp                          ; 0fa3  2/3
            lda $fe                         ; 0fa5  3
            cmp zseqe+1                     ; 0fa7  4
            bne gp                          ; 0faa  2/3
            ldx #$00                        ; 0fac  2
gt          lda gtail,x                     ; 0fae  4/5
            jsr emit                        ; 0fb1  6
            inx                             ; 0fb4  2
            cpx #$0b                        ; 0fb5  2
            bne gt                          ; 0fb7  2/3
            rts                             ; 0fb9  6
gl          tax                             ; 0fba  2
            lda opc,x                       ; 0fbb  4/5
            jsr emit                        ; 0fbe  6
            cpx #$07                        ; 0fc1  2
            bcs gslow                       ; 0fc3  2/3
            lda $0a                         ; 0fc5  3
            sta $06                         ; 0fc7  3
            lda $0b                         ; 0fc9  3
            sta $07                         ; 0fcb  3
            dec $03                         ; 0fcd  5
            beq gpage                       ; 0fcf  2/3
            clc                             ; 0fd1  2
            lda $0a                         ; 0fd2  3
            adc zsect                       ; 0fd4  4
            sta $0a                         ; 0fd7  3
            jmp gplace                      ; 0fd9  3
gpage       lda zper                        ; 0fdc  4
            sta $03                         ; 0fdf  3
            lda zsect                       ; 0fe1  4
            sta $0a                         ; 0fe4  3
            inc $0b                         ; 0fe6  5
            jmp gplace                      ; 0fe8  3
gslow       lda #$00                        ; 0feb  2
            sta $06                         ; 0fed  3
            lda $0c                         ; 0fef  3
            sta $07                         ; 0ff1  3
            inc $0c                         ; 0ff3  5
gplace      sec                             ; 0ff5  2    Operand = Platz - 1, denn Y = Sektor + 1
            lda $06                         ; 0ff6  3
            sbc #$01                        ; 0ff8  2
            sta $10                         ; 0ffa  3
            lda $07                         ; 0ffc  3
            sbc #$00                        ; 0ffe  2
            sta $0e                         ; 1000  3
            lda $10                         ; 1002  3
            jsr emit                        ; 1004  6
            lda $0e                         ; 1007  3
            jsr emit                        ; 1009  6
            sec                             ; 100c  2
            lda $07                         ; 100d  3
            sbc #$87                        ; 100f  2
            sta $07                         ; 1011  3
            jsr getop                       ; 1013  6
            sta $0f                         ; 1016  3
            and #$0f                        ; 1018  2
            asl                             ; 101a  2
            tay                             ; 101b  2
            lda $06                         ; 101c  3
            sta ($11),y                     ; 101e  6
            iny                             ; 1020  2
            lda $07                         ; 1021  3
            sta ($11),y                     ; 1023  6
            lda $0f                         ; 1025  3
            lsr                             ; 1027  2
            lsr                             ; 1028  2
            lsr                             ; 1029  2
            lsr                             ; 102a  2
            cmp #$0f                        ; 102b  2
            beq gq                          ; 102d  2/3
            asl                             ; 102f  2
            tay                             ; 1030  2
            lda $06                         ; 1031  3
            sta ($11),y                     ; 1033  6
            iny                             ; 1035  2
            lda $07                         ; 1036  3
            ora #$80                        ; 1038  2
            sta ($11),y                     ; 103a  6
gq          jmp go1                         ; 103c  3
opc         .byte $ea, $4b, $4a, $8d, $8e, $b9, $be, $b9, $be
gtail       .byte $ea, $ea, $ea, $a9, $07, $8d, $00, $dd, $4c
            .word back
at          clc                             ; 1053  2
            jmp $fff0                       ; 1054  3    PLOT
out         jmp $ffd2                       ; 1057  3    CHROUT
num         lda #$00                        ; 105a  2    Zahl in X
            jmp $bdcd                       ; 105c  3    BASIC: Zahl ausgeben
blanks      lda #$20                        ; 105f  2
bk          jsr out                         ; 1061  6
            dey                             ; 1064  2
            bne bk                          ; 1065  2/3
            rts                             ; 1067  6
; Punkt je Sektor, dabei auch STOP abfragen
dot         lda $d3                         ; 1068  3
            cmp #$24                        ; 106a  2
            bcs poll                        ; 106c  2/3
            lda #$2e                        ; 106e  2
            jsr out                         ; 1070  6
poll        jsr $ffe4                       ; 1073  6    GETIN
            cmp #$03                        ; 1076  2
            bne po9                         ; 1078  2/3
            lda $02b5                       ; 107a  4    STOPREQ
            bne po9                         ; 107d  2/3
            inc $02b5                       ; 107f  6    STOPREQ
            sec                             ; 1082  2
            jsr $fff0                       ; 1083  6    PLOT
            txa                             ; 1086  2
            pha                             ; 1087  3
            tya                             ; 1088  2
            pha                             ; 1089  3
            ldx #$15                        ; 108a  2
            ldy #$00                        ; 108c  2
            jsr at                          ; 108e  6
            lda #<t_stopping                ; 1091  2
            ldy #>t_stopping                ; 1093  2
            jsr print                       ; 1095  6
            pla                             ; 1098  4
            tay                             ; 1099  2
            pla                             ; 109a  4
            tax                             ; 109b  2
            jsr at                          ; 109c  6
po9         rts                             ; 109f  6

; --- ok in Spalte 37 der laufenden Zeile
done        sec                             ; 10a0  2
            jsr $fff0                       ; 10a1  6    PLOT
            ldy #$25                        ; 10a4  2
            jsr at                          ; 10a6  6
            lda #<t_done                    ; 10a9  2
            ldy #>t_done                    ; 10ab  2
            jsr print                       ; 10ad  6
            rts                             ; 10b0  6

; --- Zeilen loeschen, der Rahmen bleibt stehen: clrcal Abgleich und Lagen, clrstep Schritte und Fehler, clrw nur ab Schreiben
clrcal      lda #$20                        ; 10b1  2
            ldx #$16                        ; 10b3  2
wi4275      sta $0575,x                     ; 10b5  5
            dex                             ; 10b8  2
            bne wi4275                      ; 10b9  2/3
            ldx #$02                        ; 10bb  2
wi4283      sta $058c,x                     ; 10bd  5
            dex                             ; 10c0  2
            bne wi4283                      ; 10c1  2/3
            ldx #$26                        ; 10c3  2
wi4291      sta $05b8,x                     ; 10c5  5
            sta $05e0,x                     ; 10c8  5
            sta $0608,x                     ; 10cb  5
            dex                             ; 10ce  2
            bne wi4291                      ; 10cf  2/3
            rts                             ; 10d1  6
clrstep     lda #$20                        ; 10d2  2
            ldx #$16                        ; 10d4  2
wi4308      sta $0665,x                     ; 10d6  5
            sta $068d,x                     ; 10d9  5
            dex                             ; 10dc  2
            bne wi4308                      ; 10dd  2/3
            ldx #$02                        ; 10df  2
wi4319      sta $067c,x                     ; 10e1  5
            sta $06a4,x                     ; 10e4  5
            dex                             ; 10e7  2
            bne wi4319                      ; 10e8  2/3
clrw        lda #$20                        ; 10ea  2
            ldx #$16                        ; 10ec  2
wi4332      sta $06b5,x                     ; 10ee  5
            sta $06dd,x                     ; 10f1  5
            sta $0705,x                     ; 10f4  5
            dex                             ; 10f7  2
            bne wi4332                      ; 10f8  2/3
            ldx #$02                        ; 10fa  2
wi4346      sta $06cc,x                     ; 10fc  5
            sta $06f4,x                     ; 10ff  5
            sta $071c,x                     ; 1102  5
            dex                             ; 1105  2
            bne wi4346                      ; 1106  2/4
            ldx #$78                        ; 1108  2
wi4360      sta $076f,x                     ; 110a  5
            dex                             ; 110d  2
            bne wi4360                      ; 110e  2/3
            rts                             ; 1110  6
; Volle Zeilen gelten dem KERNAL als verbunden, das hier trennt sie wieder
unlink      ldx #$18                        ; 1111  2
ul          lda @w $d9,x                    ; 1113  4/5
            ora #$80                        ; 1116  2
            sta @w $d9,x                    ; 1118  5
            dex                             ; 111b  2
            bpl ul                          ; 111c  2/3
            rts                             ; 111e  6

; --- Schritt A (0-4) beginnt: Spur und Versuch zeigen, dann zur Zeile des Schritts
step        sta stepno                      ; 111f  4
            jsr spurline                    ; 1122  6
            clc                             ; 1125  2
            lda stepno                      ; 1126  4
            adc #$0f                        ; 1129  2
            tax                             ; 112b  2
            ldy #$0e                        ; 112c  2
            jsr at                          ; 112e  6
            jmp poll                        ; 1131  3
stepno      .byte $00
spurline    ldx #$0e                        ; 1135  2
            ldy #$01                        ; 1137  2
            jsr at                          ; 1139  6
            lda #<t_spur                    ; 113c  2
            ldy #>t_spur                    ; 113e  2
            jsr print                       ; 1140  6
            ldx $02a8                       ; 1143  4    SPUR
            jsr num                         ; 1146  6
            lda #<t_gap                     ; 1149  2
            ldy #>t_gap                     ; 114b  2
            jsr print                       ; 114d  6
            ldx #$0e                        ; 1150  2
            ldy #$0e                        ; 1152  2
            jsr at                          ; 1154  6
            lda $02ae                       ; 1157  4    TRY
            cmp #$02                        ; 115a  2
            bcc st2                         ; 115c  2/3
            lda #<t_try                     ; 115e  2
            ldy #>t_try                     ; 1160  2
            jsr print                       ; 1162  6
            ldx $02ae                       ; 1165  4    TRY
            jsr num                         ; 1168  6
            lda #<t_of1                     ; 116b  2
            ldy #>t_of1                     ; 116d  2
            jsr print                       ; 116f  6
            ldx $02ad                       ; 1172  4    VERS
            jsr num                         ; 1175  6
            rts                             ; 1178  6
st2         lda #<t_line15                  ; 1179  2
            ldy #>t_line15                  ; 117b  2
            jsr print                       ; 117d  6
            rts                             ; 1180  6

; --- Kopf im Batch-Lauf: Abgleich der Zone, Lagen, Sektoren und Takte
thead       jsr calhead                     ; 1181  6
            lda $02aa                       ; 1184  4    GUTE
            cmp #$03                        ; 1187  2
            bcs th2                         ; 1189  2/3
            lda #<t_weak2                   ; 118b  2
            ldy #>t_weak2                   ; 118d  2
            jsr print                       ; 118f  6
            jmp th3                         ; 1192  3
th2         lda #<t_good2                   ; 1195  2
            ldy #>t_good2                   ; 1197  2
            jsr print                       ; 1199  6
th3         lda $02a9                       ; 119c  4    LAGE
            cmp #$04                        ; 119f  2
            beq th4                         ; 11a1  2/3
            lda #$20                        ; 11a3  2
            jsr out                         ; 11a5  6
th4         jsr lagnum                      ; 11a8  6
            jsr done                        ; 11ab  6
            jsr cells2                      ; 11ae  6
; [ ] um die gewaehlte Lage, sie liegt nie ganz aussen (mindestens zwei gute Lagen, die innere zaehlt)
            lda $02a9                       ; 11b1  4    LAGE
            asl                             ; 11b4  2
            asl                             ; 11b5  2
            adc #$04                        ; 11b6  2
            tay                             ; 11b8  2
            ldx #$0b                        ; 11b9  2
            jsr at                          ; 11bb  6
            lda #$05                        ; 11be  2
            jsr out                         ; 11c0  6
            lda #$5b                        ; 11c3  2
            jsr out                         ; 11c5  6
            jsr lagnum                      ; 11c8  6
            lda #$5d                        ; 11cb  2
            jsr out                         ; 11cd  6
            lda #$9a                        ; 11d0  2
            jsr out                         ; 11d2  6
            ldx #$0d                        ; 11d5  2
            ldy #$01                        ; 11d7  2
            jsr at                          ; 11d9  6
            ldx zsect                       ; 11dc  4
            jsr num                         ; 11df  6
            lda #<t_sectors                 ; 11e2  2
            ldy #>t_sectors                 ; 11e4  2
            jsr print                       ; 11e6  6
            ldy zidx                        ; 11e9  4
            lda zslot,y                     ; 11ec  4/5
            tax                             ; 11ef  2
            jsr num                         ; 11f0  6
            lda #<t_cycles                  ; 11f3  2
            ldy #>t_cycles                  ; 11f5  2
            jsr print                       ; 11f7  6
            lda $02ba                       ; 11fa  4    LFAIL
            cmp #$02                        ; 11fd  2
            bcs th1                         ; 11ff  2/3
            lda #<t_fast                    ; 1201  2
            ldy #>t_fast                    ; 1203  2
            jsr print                       ; 1205  6
            rts                             ; 1208  6
th1         lda #<t_dos                     ; 1209  2
            ldy #>t_dos                     ; 120b  2
            jsr print                       ; 120d  6
            rts                             ; 1210  6
zslot       .byte $1a, $1c, $1e, $20
; gewaehlte Lage zweistellig: -1, " 0", +1
lagnum      ldx $02a9                       ; 1215  4    LAGE
            lda lsign,x                     ; 1218  4/5
            jsr out                         ; 121b  6
            ldx $02a9                       ; 121e  4    LAGE
            lda ldig,x                      ; 1221  4/5
            jmp out                         ; 1224  3
lsign       .byte $2d, $2d, $2d, $2d, $20, $2b, $2b, $2b, $2b
ldig        .byte $34, $33, $32, $31, $30, $31, $32, $33, $34
; Nummer der Zone, danach steht der Cursor beim Ergebnis des Abgleichs
calhead     ldx #$08                        ; 1239  2
            ldy #$01                        ; 123b  2
            jsr at                          ; 123d  6
            lda #<t_zone                    ; 1240  2
            ldy #>t_zone                    ; 1242  2
            jsr print                       ; 1244  6
            ldx zidx                        ; 1247  4
            inx                             ; 124a  2
            jsr num                         ; 124b  6
            lda #$9a                        ; 124e  2
            jsr out                         ; 1250  6
            ldx #$09                        ; 1253  2
            ldy #$0e                        ; 1255  2
            jmp at                          ; 1257  3
; Batch-Lauf: Zeile der Lagen und darunter gut oder x
cells2      ldx #$0b                        ; 125a  2
            ldy #$01                        ; 125c  2
            jsr at                          ; 125e  6
            lda #<t_lage2                   ; 1261  2
            ldy #>t_lage2                   ; 1263  2
            jsr print                       ; 1265  6
            ldx #$0c                        ; 1268  2
            ldy #$01                        ; 126a  2
            jsr at                          ; 126c  6
            ldy #$02                        ; 126f  2
            jmp cells                       ; 1271  3
; Y Leerzeichen, dann je Lage gut oder x
cells       jsr blanks                      ; 1274  6
            lda #$00                        ; 1277  2
            sta $03                         ; 1279  3
la1         ldx $03                         ; 127b  3
            lda $02e3,x                     ; 127d  4/5  GOODT
            beq la2                         ; 1280  2/3
            lda #<t_gut                     ; 1282  2
            ldy #>t_gut                     ; 1284  2
            jsr print                       ; 1286  6
            jmp la3                         ; 1289  3
la2         lda #<t_x                       ; 128c  2
            ldy #>t_x                       ; 128e  2
            jsr print                       ; 1290  6
la3         inc $03                         ; 1293  5
            lda $03                         ; 1295  3
            cmp #$09                        ; 1297  2
            bne la1                         ; 1299  2/3
            rts                             ; 129b  6

; --- Ergebnis des Abgleichs je Zone merken: 9 Lagen, gewaehlte Lage, A = Zahl der guten (0 = gescheitert, $FF = nicht gemessen)
calsave     pha                             ; 129c  3
            ldy zidx                        ; 129d  4
            ldx zres,y                      ; 12a0  4/5
            ldy #$00                        ; 12a3  2
cv1         lda $02e3,y                     ; 12a5  4/5  GOODT
            sta calres,x                    ; 12a8  5
            inx                             ; 12ab  2
            iny                             ; 12ac  2
            cpy #$09                        ; 12ad  2
            bne cv1                         ; 12af  2/3
            ldy zidx                        ; 12b1  4
            ldx zres,y                      ; 12b4  4/5
            lda $02a9                       ; 12b7  4    LAGE
            sta reslage,x                   ; 12ba  5
            pla                             ; 12bd  4
            sta resgute,x                   ; 12be  5
            rts                             ; 12c1  6
zres        .byte $00, $0b, $16, $21
calres      .byte $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
reslage     .byte $ff
resgute     .fill 34, $ff

; --- nach dem Lauf: Abgleich aller Zonen als Tabelle
caltab      ldx #$08                        ; 12f2  2
            ldy #$00                        ; 12f4  2
            jsr at                          ; 12f6  6
            lda #<t_tab                     ; 12f9  2
            ldy #>t_tab                     ; 12fb  2
            jsr print                       ; 12fd  6
            jsr unlink                      ; 1300  6
            lda #$00                        ; 1303  2
            sta tzone                       ; 1305  4
tz1         ldy tzone                       ; 1308  4
            ldx zres,y                      ; 130b  4/5
            stx tpos                        ; 130e  4
            lda resgute,x                   ; 1311  4/5
            cmp #$ff                        ; 1314  2
            bne tz2                         ; 1316  2/3
            jmp tz9                         ; 1318  3
tz2         clc                             ; 131b  2
            tya                             ; 131c  2
            adc #$0a                        ; 131d  2
            tax                             ; 131f  2
            ldy #$06                        ; 1320  2
            jsr at                          ; 1322  6
            lda #$00                        ; 1325  2
            sta tlage                       ; 1327  4
tl1         clc                             ; 132a  2
            lda tpos                        ; 132b  4
            adc tlage                       ; 132e  4
            tay                             ; 1331  2
            lda calres,y                    ; 1332  4/5
            sta tgood                       ; 1335  4
            ldx tpos                        ; 1338  4
            lda reslage,x                   ; 133b  4/5
            cmp tlage                       ; 133e  4
            beq tl2                         ; 1341  2/3
            lda #$20                        ; 1343  2
            jsr out                         ; 1345  6
            lda #$9a                        ; 1348  2
            ldx tgood                       ; 134a  4
            beq tl3                         ; 134d  2/3
            lda #$99                        ; 134f  2
            bne tl3                         ; 1351  2/3
tl2         lda #$05                        ; 1353  2
            jsr out                         ; 1355  6
            lda #$5b                        ; 1358  2
tl3         jsr out                         ; 135a  6
            lda #$58                        ; 135d  2
            ldx tgood                       ; 135f  4
            beq tl4                         ; 1362  2/3
            lda #$ba                        ; 1364  2
tl4         jsr out                         ; 1366  6
            ldx tpos                        ; 1369  4
            lda reslage,x                   ; 136c  4/5
            cmp tlage                       ; 136f  4
            beq tl5                         ; 1372  2/3
            lda #$20                        ; 1374  2
            bne tl6                         ; 1376  2/3
tl5         lda #$5d                        ; 1378  2
tl6         jsr out                         ; 137a  6
            inc tlage                       ; 137d  6
            lda tlage                       ; 1380  4
            cmp #$09                        ; 1383  2
            bne tl1                         ; 1385  2/3
            ldx tpos                        ; 1387  4
            lda resgute,x                   ; 138a  4/5
            beq tv0                         ; 138d  2/3
            cmp #$03                        ; 138f  2
            bcs tv3                         ; 1391  2/3
            lda #<t_vknapp                  ; 1393  2
            ldy #>t_vknapp                  ; 1395  2
            jsr print                       ; 1397  6
            jmp tz9                         ; 139a  3
tv3         lda #<t_vgut                    ; 139d  2
            ldy #>t_vgut                    ; 139f  2
            jsr print                       ; 13a1  6
            jmp tz9                         ; 13a4  3
tv0         lda #<t_vfehler                 ; 13a7  2
            ldy #>t_vfehler                 ; 13a9  2
            jsr print                       ; 13ab  6
tz9         inc tzone                       ; 13ae  6
            lda tzone                       ; 13b1  4
            cmp #$04                        ; 13b4  2
            beq tz0                         ; 13b6  2/3
            jmp tz1                         ; 13b8  3
tz0         rts                             ; 13bb  6
tzone       .byte $00
tpos        .byte $00
tlage       .byte $00
tgood       .byte $00
getmod      lda #$15                        ; 13c0  2
            sta $03                         ; 13c2  3
            lda #$45                        ; 13c4  2
            ldx #$e0                        ; 13c6  2
            jmp pages                       ; 13c8  3

; --- Sender bauen und abgleichen; A = 0 oder Fehler
calib       lda #$ff                        ; 13cb  2
            sta $02b2                       ; 13cd  4    CALZ
            jsr getmod                      ; 13d0  6
            jsr gen                         ; 13d3  6
            lda #$02                        ; 13d6  2
            sta nenc                        ; 13d8  4
            lda #testraw                    ; 13db  2
            jsr encode                      ; 13dd  6
            jsr $4500                       ; 13e0  6
            bne ca9                         ; 13e3  2/3
            ldx zidx                        ; 13e5  4
            stx $02b2                       ; 13e8  4    CALZ
            lda #$00                        ; 13eb  2
ca9         rts                             ; 13ed  6

; --- Spur lesen, so oft wie eingestellt; Carry = Fehler, RDERR = 1: schon das Laufwerk antwortet nicht
doread      lda #$01                        ; 13ee  2
            sta $02ae                       ; 13f0  4    TRY
dr1         lda #$00                        ; 13f3  2
            jsr step                        ; 13f5  6
            lda #$00                        ; 13f8  2
            sta $0e                         ; 13fa  3
            jsr rdtrk                       ; 13fc  6
            bcs dr2                         ; 13ff  2/3
            jsr done                        ; 1401  6
            clc                             ; 1404  2
            rts                             ; 1405  6
dr2         lda #$0d                        ; 1406  2
            jsr out                         ; 1408  6
            lda $02b3                       ; 140b  4    RDERR
            bne dr3                         ; 140e  2/3
            lda $02ae                       ; 1410  4    TRY
            cmp $02ad                       ; 1413  4    VERS
            bcs dr3                         ; 1416  2/3
            inc $02ae                       ; 1418  6    TRY
            jsr clrstep                     ; 141b  6
            jmp dr1                         ; 141e  3
dr3         sec                             ; 1421  2
            rts                             ; 1422  6
doenc       lda #$01                        ; 1423  2
            sta $02ae                       ; 1425  4    TRY
            lda #$01                        ; 1428  2
            jsr step                        ; 142a  6
            lda #<t_gcr                     ; 142d  2
            ldy #>t_gcr                     ; 142f  2
            jsr print                       ; 1431  6
            lda zsect                       ; 1434  4
            sta nenc                        ; 1437  4
            lda #$45                        ; 143a  2
            jsr encode                      ; 143c  6
            jmp done                        ; 143f  3

; --- schreiben und pruefen, bis es klappt oder die Versuche verbraucht sind; A = Ergebnis
wloop       lda #$01                        ; 1442  2
            sta $02ae                       ; 1444  4    TRY
wl1         jsr dowrite                     ; 1447  6
            cmp #$01                        ; 144a  2
            beq wl9                         ; 144c  2/3
            pha                             ; 144e  3
            cmp #$03                        ; 144f  2
            beq wl2                         ; 1451  2/3
            sta $02b4                       ; 1453  4    DIRTY
wl2         jsr errmsg                      ; 1456  6
            jsr pause                       ; 1459  6
            pla                             ; 145c  4
            cmp #$03                        ; 145d  2
            beq wl9                         ; 145f  2/3
            ldx $02ae                       ; 1461  4    TRY
            cpx $02ad                       ; 1464  4    VERS
            bcs wl9                         ; 1467  2/3
            inc $02ae                       ; 1469  6    TRY
            jsr clrw                        ; 146c  6
            jmp wl1                         ; 146f  3
wl9         rts                             ; 1472  6

; --- Meldung zum Fehler in A
errmsg      pha                             ; 1473  3
            ldx #$16                        ; 1474  2
            ldy #$00                        ; 1476  2
            jsr at                          ; 1478  6
            pla                             ; 147b  4
            cmp #$02                        ; 147c  2
            bne er_2                        ; 147e  2/3
            lda #<t_etimeout                ; 1480  2
            ldy #>t_etimeout                ; 1482  2
            jsr print                       ; 1484  6
            rts                             ; 1487  6
er_2        cmp #$03                        ; 1488  2
            bne er_3                        ; 148a  2/3
            lda #<t_edisk                   ; 148c  2
            ldy #>t_edisk                   ; 148e  2
            jsr print                       ; 1490  6
            rts                             ; 1493  6
er_3        cmp #$05                        ; 1494  2
            bne er_5                        ; 1496  2/3
            lda #<t_egeos                   ; 1498  2
            ldy #>t_egeos                   ; 149a  2
            jsr print                       ; 149c  6
            rts                             ; 149f  6
er_5        cmp #$04                        ; 14a0  2
            bne er_4                        ; 14a2  2/3
            lda #<t_esource                 ; 14a4  2
            ldy #>t_esource                 ; 14a6  2
            jsr print                       ; 14a8  6
            rts                             ; 14ab  6
er_4        cmp #$08                        ; 14ac  2
            bne er_8                        ; 14ae  2/3
            lda #<t_ecal                    ; 14b0  2
            ldy #>t_ecal                    ; 14b2  2
            jsr print                       ; 14b4  6
            rts                             ; 14b7  6
er_8        lda #<t_edata                   ; 14b8  2
            ldy #>t_edata                   ; 14ba  2
            jsr print                       ; 14bc  6
            rts                             ; 14bf  6
; ================================================================ Menue
main        lda moved                       ; 14c0  4    Abgleich und Texte sichern, RAW wird ueberschrieben
            bne mv                          ; 14c3  2/3
            inc moved                       ; 14c5  6
            lda #$20                        ; 14c8  2
            sta $03                         ; 14ca  3
            lda #$e0                        ; 14cc  2
            ldx #$45                        ; 14ce  2
            jsr pages                       ; 14d0  6
            lda #$10                        ; 14d3  2
            sta $03                         ; 14d5  3
            lda #$d0                        ; 14d7  2
            ldx #packsrc                    ; 14d9  2
            jsr pages                       ; 14db  6
mv          lda #$03                        ; 14de  2
            sta $02ad                       ; 14e0  4    VERS
            lda #$01                        ; 14e3  2
            sta $02ab                       ; 14e5  4    CURS
            lda #$00                        ; 14e8  2
            ldx #$22                        ; 14ea  2
mv1         sta $0340,x                     ; 14ec  5    SEL
            dex                             ; 14ef  2
            bpl mv1                         ; 14f0  2/3
menu        lda #$00                        ; 14f2  2
            sta $02b5                       ; 14f4  4    STOPREQ
            sta $02ba                       ; 14f7  4    LFAIL
            lda #<t_clr                     ; 14fa  2
            ldy #>t_clr                     ; 14fc  2
            jsr print                       ; 14fe  6
me1         lda #<t_menu                    ; 1501  2
            ldy #>t_menu                    ; 1503  2
            jsr print                       ; 1505  6
            ldx $02ad                       ; 1508  4    VERS
            jsr num                         ; 150b  6
            lda #<t_menu2                   ; 150e  2
            ldy #>t_menu2                   ; 1510  2
            jsr print                       ; 1512  6
            lda #$04                        ; 1515  2
            jsr key                         ; 1517  6
            bcc me2                         ; 151a  2/3
            jsr ki1                         ; 151c  6
            lda #<t_stop                    ; 151f  2
            ldy #>t_stop                    ; 1521  2
            jsr print                       ; 1523  6
            lda #$07                        ; 1526  2
            sta $02                         ; 1528  3
            rts                             ; 152a  6
me2         cmp #$85                        ; 152b  2
            bne me3                         ; 152d  2/3
            lda #$05                        ; 152f  2
            ldx #$22                        ; 1531  2
me7         sta $02c0,x                     ; 1533  5    RESULT
            dex                             ; 1536  2
            bpl me7                         ; 1537  2/3
            lda #$00                        ; 1539  2
            sta $02d4                       ; 153b  4
            jmp batch                       ; 153e  3
me3         cmp #$86                        ; 1541  2
            bne me4                         ; 1543  2/3
            lda #$00                        ; 1545  2
            ldx #$22                        ; 1547  2
me6         sta $02c0,x                     ; 1549  5    RESULT
            dex                             ; 154c  2
            bpl me6                         ; 154d  2/3
            jmp batch                       ; 154f  3
me4         cmp #$87                        ; 1552  2
            beq range                       ; 1554  2/3
            cmp #$88                        ; 1556  2
            bne me1                         ; 1558  2/3
            ldx $02ad                       ; 155a  4    VERS
            inx                             ; 155d  2
            cpx #$0a                        ; 155e  2
            bne me5                         ; 1560  2/3
            ldx #$01                        ; 1562  2
me5         stx $02ad                       ; 1564  4    VERS
            jmp me1                         ; 1567  3

; --- Spuren selbst waehlen: Karte wie im Lauf, Cursortasten wandern, die Leertaste schaltet um. Das Feld unter dem Cursor blinkt (blink)
range       lda #<t_clr                     ; 156a  2
            ldy #>t_clr                     ; 156c  2
            jsr print                       ; 156e  6
            lda #<t_frame                   ; 1571  2
            ldy #>t_frame                   ; 1573  2
            jsr print                       ; 1575  6
            lda #<t_wtitel                  ; 1578  2
            ldy #>t_wtitel                  ; 157a  2
            jsr print                       ; 157c  6
            lda #<t_karte                   ; 157f  2
            ldy #>t_karte                   ; 1581  2
            jsr print                       ; 1583  6
            lda #<t_wahl                    ; 1586  2
            ldy #>t_wahl                    ; 1588  2
            jsr print                       ; 158a  6
            jsr unlink                      ; 158d  6
            lda #$00                        ; 1590  2
            sta $c6                         ; 1592  3
            lda #$06                        ; 1594  2
            sta msel                        ; 1596  4
            lda #$dc                        ; 1599  2
            sta $02b8                       ; 159b  4    DUR
            lda #$05                        ; 159e  2
            sta $02b9                       ; 15a0  4
ra1         ldx #$23                        ; 15a3  2
ra2         ldy #$05                        ; 15a5  2
            lda $033f,x                     ; 15a7  4/5
            beq ra3                         ; 15aa  2/3
            ldy #$00                        ; 15ac  2
ra3         tya                             ; 15ae  2    die Auswahl wird gleich zur Aufgabenliste
            sta $02bf,x                     ; 15af  5
            dex                             ; 15b2  2
            bne ra2                         ; 15b3  2/3
            lda $02ab                       ; 15b5  4    CURS
            sta $02a8                       ; 15b8  4    SPUR
            jsr map                         ; 15bb  6
            lda #$20                        ; 15be  2
            ldx #$19                        ; 15c0  2
wi5568      sta $0575,x                     ; 15c2  5
            sta $05ed,x                     ; 15c5  5
            sta $0665,x                     ; 15c8  5
            sta $068d,x                     ; 15cb  5
            dex                             ; 15ce  2
            bne wi5568                      ; 15cf  2/3
            ldx #$08                        ; 15d1  2
            ldy #$01                        ; 15d3  2
            jsr at                          ; 15d5  6
            lda #<t_spur                    ; 15d8  2
            ldy #>t_spur                    ; 15da  2
            jsr print                       ; 15dc  6
            ldx $02a8                       ; 15df  4    SPUR
            jsr num                         ; 15e2  6
            lda #<t_gap                     ; 15e5  2
            ldy #>t_gap                     ; 15e7  2
            jsr print                       ; 15e9  6
            ldx $02ab                       ; 15ec  4    CURS
            lda mzone,x                     ; 15ef  4/5
            sta wzone                       ; 15f2  4
            ldx #$0a                        ; 15f5  2
            ldy #$0e                        ; 15f7  2
            jsr at                          ; 15f9  6
            ldx wzone                       ; 15fc  4
            jsr num                         ; 15ff  6
            ldx #$0b                        ; 1602  2
            ldy #$0e                        ; 1604  2
            jsr at                          ; 1606  6
            ldy wzone                       ; 1609  4
            lda wsect-1,y                   ; 160c  4/5
            tax                             ; 160f  2
            jsr num                         ; 1610  6
            lda #<t_wsect                   ; 1613  2
            ldy #>t_wsect                   ; 1615  2
            jsr print                       ; 1617  6
            ldy wzone                       ; 161a  4
            lda zslot-1,y                   ; 161d  4/5
            tax                             ; 1620  2
            jsr num                         ; 1621  6
            lda #<t_wtakt                   ; 1624  2
            ldy #>t_wtakt                   ; 1626  2
            jsr print                       ; 1628  6
            ldx #$0f                        ; 162b  2
            ldy #$0e                        ; 162d  2
            jsr at                          ; 162f  6
            lda #<t_wspur                   ; 1632  2
            ldy #>t_wspur                   ; 1634  2
            jsr print                       ; 1636  6
            ldx $02a8                       ; 1639  4    SPUR
            jsr num                         ; 163c  6
            ldx #$09                        ; 163f  2
            ldy #$0e                        ; 1641  2
            jsr at                          ; 1643  6
            ldx $02ab                       ; 1646  4    CURS
            lda $033f,x                     ; 1649  4/5
            bne rw1                         ; 164c  2/3
            lda #<t_wnein                   ; 164e  2
            ldy #>t_wnein                   ; 1650  2
            jsr print                       ; 1652  6
            jsr wtaste                      ; 1655  6
            lda #<t_wan                     ; 1658  2
            ldy #>t_wan                     ; 165a  2
            jsr print                       ; 165c  6
            jmp rw2                         ; 165f  3
rw1         lda #<t_wja                     ; 1662  2
            ldy #>t_wja                     ; 1664  2
            jsr print                       ; 1666  6
            jsr wtaste                      ; 1669  6
            lda #<t_waus                    ; 166c  2
            ldy #>t_waus                    ; 166e  2
            jsr print                       ; 1670  6
rw2         ldx #$0c                        ; 1673  2
            ldy #$0e                        ; 1675  2
            jsr at                          ; 1677  6
            lda #$00                        ; 167a  2
            jsr count                       ; 167c  6
            jsr spuren                      ; 167f  6
            lda anzahl                      ; 1682  4
            bne rw3                         ; 1685  2/3
            ldx #$10                        ; 1687  2
            ldy #$0e                        ; 1689  2
            jsr at                          ; 168b  6
            lda #<t_wleer                   ; 168e  2
            ldy #>t_wleer                   ; 1690  2
            jsr print                       ; 1692  6
            jmp ra5                         ; 1695  3
rw3         lda #<t_ask2                    ; 1698  2
            ldy #>t_ask2                    ; 169a  2
            jsr print                       ; 169c  6
            jsr minutes                     ; 169f  6
            jsr num                         ; 16a2  6
            lda #<t_wmin                    ; 16a5  2
            ldy #>t_wmin                    ; 16a7  2
            jsr print                       ; 16a9  6
            ldx #$10                        ; 16ac  2
            ldy #$0e                        ; 16ae  2
            jsr at                          ; 16b0  6
            lda #<t_wweiter                 ; 16b3  2
            ldy #>t_wweiter                 ; 16b5  2
            jsr print                       ; 16b7  6
            ldx anzahl                      ; 16ba  4
            jsr spuren                      ; 16bd  6
ra5         lda #$05                        ; 16c0  2
            jsr keynext                     ; 16c2  6
            bcc ra6                         ; 16c5  2/3
            jmp menu                        ; 16c7  3
ra6         ldx $02ab                       ; 16ca  4    CURS
            cmp #$0d                        ; 16cd  2
            beq ra9                         ; 16cf  2/3
            cmp #$20                        ; 16d1  2
            bne ra7                         ; 16d3  2/3
            lda $033f,x                     ; 16d5  4/5
            eor #$01                        ; 16d8  2
            sta $033f,x                     ; 16da  5
            jmp ra1                         ; 16dd  3
ra7         cmp #$9d                        ; 16e0  2
            beq ra8                         ; 16e2  2/3
            inx                             ; 16e4  2
            cpx #$24                        ; 16e5  2
            bne rax                         ; 16e7  2/3
            ldx #$01                        ; 16e9  2
            bne rax                         ; 16eb  2/3
ra8         dex                             ; 16ed  2
            bne rax                         ; 16ee  2/3
            ldx #$23                        ; 16f0  2
rax         stx $02ab                       ; 16f2  4    CURS
            jmp ra1                         ; 16f5  3
ra9         lda #$00                        ; 16f8  2    nichts gewaehlt: weiter warten
            jsr count                       ; 16fa  6
            beq ra5                         ; 16fd  2/3
            jmp batch                       ; 16ff  3
; hinter "Spur 21" in der Zeile der Leertaste
wtaste      lda $02ab                       ; 1702  4    CURS
            cmp #$0a                        ; 1705  2
            ldy #$14                        ; 1707  2
            bcc wt1                         ; 1709  2/3
            iny                             ; 170b  2
wt1         ldx #$0f                        ; 170c  2
            jmp at                          ; 170e  3
wzone       .byte $00
wsect       .byte $15, $13, $12, $11
; aus der Warteschleife keynext: Feld unter dem Cursor umschalten, etwa zweimal pro Sekunde
blink       ldx $02ab                       ; 1716  4    CURS
            ldy mcol,x                      ; 1719  4/5
            lda $a2                         ; 171c  3
            and #$10                        ; 171e  2
            asl                             ; 1720  2
            asl                             ; 1721  2
            asl                             ; 1722  2
            sta wzone                       ; 1723  4
            lda $04c8,y                     ; 1726  4/5
            ora #$80                        ; 1729  2
            eor wzone                       ; 172b  4
            sta $04c8,y                     ; 172e  5
            rts                             ; 1731  6
; ebenso im Menue: Hinweis auf die KI blinkt, etwa einmal pro Sekunde. Nur die Farbe wechselt; ki1 = sichtbar
kiblink     lda $a2                         ; 1732  3
            and #$20                        ; 1734  2
            bne ki1                         ; 1736  2/3
            lda $d021                       ; 1738  4    VIC: Hintergrundfarbe
            jmp ki2                         ; 173b  3
ki1         lda #$07                        ; 173e  2
ki2         ldx #$27                        ; 1740  2
ki3         sta $db20,x                     ; 1742  5
            sta $db48,x                     ; 1745  5
            dex                             ; 1748  2
            bpl ki3                         ; 1749  2/3
            rts                             ; 174b  6
; Meldung zum Grund WHY; Carry = zu wenige gute Lagen. 0 = Laufwerk 8 fehlt ganz
whymsg      lda $02ec                       ; 174c  4    WHY
            cmp #$02                        ; 174f  2
            beq wy1                         ; 1751  2/3
            bcs wy2                         ; 1753  2/3
            lda #<t_enoans                  ; 1755  2
            ldy #>t_enoans                  ; 1757  2
            jsr print                       ; 1759  6
            clc                             ; 175c  2
            rts                             ; 175d  6
wy1         lda #<t_eclk                    ; 175e  2
            ldy #>t_eclk                    ; 1760  2
            jsr print                       ; 1762  6
            clc                             ; 1765  2
            rts                             ; 1766  6
wy2         lda #<t_ecal                    ; 1767  2
            ldy #>t_ecal                    ; 1769  2
            jsr print                       ; 176b  6
            sec                             ; 176e  2
            rts                             ; 176f  6
; ================================================================ Batch-Lauf auf einer Diskette
batch       lda #$00                        ; 1770  2
            sta msel                        ; 1772  4
            lda #$00                        ; 1775  2
            sta $02b4                       ; 1777  4    DIRTY
            lda #$ff                        ; 177a  2
            sta $02b2                       ; 177c  4    CALZ
            lda #$dc                        ; 177f  2
            sta $02b8                       ; 1781  4    DUR
            lda #$05                        ; 1784  2
            sta $02b9                       ; 1786  4
            lda #$01                        ; 1789  2
            sta $02ae                       ; 178b  4    TRY
            lda #$ff                        ; 178e  2    noch keine Zone gemessen
            ldx #$2b                        ; 1790  2
ba3         sta calres,x                    ; 1792  5
            dex                             ; 1795  2
            bpl ba3                         ; 1796  2/3
            lda #$00                        ; 1798  2
            jsr count                       ; 179a  6
            stx chosen                      ; 179d  4
; Laufwerkstest, noch ohne Diskette
dt1         lda #<t_clr                     ; 17a0  2
            ldy #>t_clr                     ; 17a2  2
            jsr print                       ; 17a4  6
            lda #<t_head                    ; 17a7  2
            ldy #>t_head                    ; 17a9  2
            jsr print                       ; 17ab  6
            lda #<t_test                    ; 17ae  2
            ldy #>t_test                    ; 17b0  2
            jsr print                       ; 17b2  6
            jsr getmod                      ; 17b5  6
            jsr $4506                       ; 17b8  6
            beq dt2                         ; 17bb  2/3
            ldx #$04                        ; 17bd  2
            ldy #$00                        ; 17bf  2
            jsr at                          ; 17c1  6
            jsr $4503                       ; 17c4  6
            ldx #$06                        ; 17c7  2
            ldy #$00                        ; 17c9  2
            jsr at                          ; 17cb  6
            jsr whymsg                      ; 17ce  6
            lda #<t_dhalt                   ; 17d1  2
            ldy #>t_dhalt                   ; 17d3  2
            jsr print                       ; 17d5  6
            lda #$08                        ; 17d8  2
            jsr key                         ; 17da  6
            bcc dt1                         ; 17dd  2/3
            jmp menu                        ; 17df  3
dt2         jsr done                        ; 17e2  6
            lda #<t_ask                     ; 17e5  2
            ldy #>t_ask                     ; 17e7  2
            jsr print                       ; 17e9  6
            ldx chosen                      ; 17ec  4
            jsr spuren                      ; 17ef  6
            lda #<t_ask2                    ; 17f2  2
            ldy #>t_ask2                    ; 17f4  2
            jsr print                       ; 17f6  6
            jsr minutes                     ; 17f9  6
            jsr num                         ; 17fc  6
            lda #<t_ask3                    ; 17ff  2
            ldy #>t_ask3                    ; 1801  2
            jsr print                       ; 1803  6
            lda #$06                        ; 1806  2
            jsr key                         ; 1808  6
            bcc ba2                         ; 180b  2/3
            jmp menu                        ; 180d  3
ba2         lda #<t_clr                     ; 1810  2
            ldy #>t_clr                     ; 1812  2
            jsr print                       ; 1814  6
            lda #<t_frame                   ; 1817  2
            ldy #>t_frame                   ; 1819  2
            jsr print                       ; 181b  6
            ldx chosen                      ; 181e  4
            jsr spuren                      ; 1821  6
            lda #<t_karte                   ; 1824  2
            ldy #>t_karte                   ; 1826  2
            jsr print                       ; 1828  6
            lda #<t_frame2                  ; 182b  2
            ldy #>t_frame2                  ; 182d  2
            jsr print                       ; 182f  6
            jsr unlink                      ; 1832  6
bl          lda $02b5                       ; 1835  4    STOPREQ
            bne bl0                         ; 1838  2/3
            jsr pick                        ; 183a  6
            bcc bl1                         ; 183d  2/3
bl0         jmp bend                        ; 183f  3
bl1         lda $a2                         ; 1842  3
            sta $02b6                       ; 1844  4    T0
            lda $a1                         ; 1847  3
            sta $02b7                       ; 1849  4
            lda #$01                        ; 184c  2
            sta $02ae                       ; 184e  4    TRY
            lda #$00                        ; 1851  2
            sta $02b4                       ; 1853  4    DIRTY
            jsr map                         ; 1856  6
            ldx #$15                        ; 1859  2
            ldy #$00                        ; 185b  2
            jsr at                          ; 185d  6
            lda #<t_help                    ; 1860  2
            ldy #>t_help                    ; 1862  2
            jsr print                       ; 1864  6
            jsr minutes                     ; 1867  6
            jsr num                         ; 186a  6
            lda #<t_minutes                 ; 186d  2
            ldy #>t_minutes                 ; 186f  2
            jsr print                       ; 1871  6
            jsr clrstep                     ; 1874  6
            jsr spurline                    ; 1877  6
            jsr setzone                     ; 187a  6
            lda $02b2                       ; 187d  4    CALZ
            cmp zidx                        ; 1880  4
            bne blm                         ; 1883  2/3
            jmp bl3                         ; 1885  3
blm         jsr clrcal                      ; 1888  6
            jsr calhead                     ; 188b  6
            lda #<t_calrun                  ; 188e  2
            ldy #>t_calrun                  ; 1890  2
            jsr print                       ; 1892  6
            jsr calib                       ; 1895  6
            bne bl6                         ; 1898  2/3
calok       lda $02aa                       ; 189a  4    GUTE
            jsr calsave                     ; 189d  6
            jmp bl3                         ; 18a0  3
bl6         pha                             ; 18a3  3
            cmp #$08                        ; 18a4  2
            beq bl2                         ; 18a6  2/3
            pla                             ; 18a8  4
            jsr errmsg                      ; 18a9  6
            lda #$04                        ; 18ac  2
blh         jsr halt                        ; 18ae  6
            bcs bl0                         ; 18b1  2/3
            jmp bl                          ; 18b3  3
bl2         pla                             ; 18b6  4
            jsr clrcal                      ; 18b7  6
            jsr calhead                     ; 18ba  6
            ldx #$0d                        ; 18bd  2    gemessener Takt des Laufwerks
            ldy #$01                        ; 18bf  2
            jsr at                          ; 18c1  6
            jsr $4503                       ; 18c4  6
            ldx #$16                        ; 18c7  2
            ldy #$00                        ; 18c9  2
            jsr at                          ; 18cb  6
            jsr whymsg                      ; 18ce  6
            bcc bl9                         ; 18d1  2/3
            lda #$00                        ; 18d3  2    nur hier sind die Lagen gemessen
            jsr calsave                     ; 18d5  6
            ldx #$09                        ; 18d8  2
            ldy #$0e                        ; 18da  2
            jsr at                          ; 18dc  6
            lda #<t_calbad                  ; 18df  2
            ldy #>t_calbad                  ; 18e1  2
            jsr print                       ; 18e3  6
            jsr cells2                      ; 18e6  6
bl9         lda #$08                        ; 18e9  2
            bne blh                         ; 18eb  2/3
bl3         jsr thead                       ; 18ed  6
            jsr doread                      ; 18f0  6
            bcc bl5                         ; 18f3  2/4
            lda $02b3                       ; 18f5  4    nur unlesbar: ueberspringen
            beq bl4                         ; 18f8  2/4
            lda #$04                        ; 18fa  2
            jsr errmsg                      ; 18fc  6
            lda #$04                        ; 18ff  2
            bne blh                         ; 1901  2/4
bl4         lda #$02                        ; 1903  2
            bne bnext                       ; 1905  2/3
bl5         jsr doenc                       ; 1907  6
bw          jsr wloop                       ; 190a  6
            cmp #$01                        ; 190d  2
            bne bw1                         ; 190f  2/3
            lda #$01                        ; 1911  2
bnext       ldx $02a8                       ; 1913  4    SPUR
            sta $02bf,x                     ; 1916  5
            sec                             ; 1919  2
            lda $a2                         ; 191a  3
            sbc $02b6                       ; 191c  4    T0
            sta $02b8                       ; 191f  4    DUR
            lda $a1                         ; 1922  3
            sbc $02b7                       ; 1924  4
            sta $02b9                       ; 1927  4
            clc                             ; 192a  2
            lda $02b8                       ; 192b  4    DUR
            adc #$1c                        ; 192e  2
            sta $02b8                       ; 1930  4    DUR
            lda $02b9                       ; 1933  4
            adc #$02                        ; 1936  2
            sta $02b9                       ; 1938  4
            jmp bl                          ; 193b  3
bw1         pha                             ; 193e  3
            lda $02b4                       ; 193f  4    DIRTY
            beq bw2                         ; 1942  2/3
            ldx $02a8                       ; 1944  4    SPUR
            lda #$03                        ; 1947  2
            sta $02bf,x                     ; 1949  5
            jsr map                         ; 194c  6
bw2         pla                             ; 194f  4
            jsr halt                        ; 1950  6
            bcs bend                        ; 1953  2/3
            ldx $02a8                       ; 1955  4    SPUR
            lda #$00                        ; 1958  2
            sta $02bf,x                     ; 195a  5
            jsr map                         ; 195d  6
            jsr clrw                        ; 1960  6
            jmp bw                          ; 1963  3

; --- anhalten: A = Fehler fuer STATUS; Carry = STOP
halt        sta $02                         ; 1966  3
            ldx #$18                        ; 1968  2
            ldy #$00                        ; 196a  2
            jsr at                          ; 196c  6
            lda #<t_halt                    ; 196f  2
            ldy #>t_halt                    ; 1971  2
            jsr print                       ; 1973  6
            lda #$08                        ; 1976  2
            jmp key                         ; 1978  3

; --- Ende: Karte bleibt stehen, darunter die Zahlen
bend        lda #$00                        ; 197b  2
            sta $02a8                       ; 197d  4    SPUR
            jsr map                         ; 1980  6
            jsr caltab                      ; 1983  6
            ldx #$0e                        ; 1986  2
            ldy #$00                        ; 1988  2
            jsr at                          ; 198a  6
            lda #<t_close                   ; 198d  2
            ldy #>t_close                   ; 198f  2
            jsr print                       ; 1991  6
            jsr unlink                      ; 1994  6
            lda #$20                        ; 1997  2
            ldx #$c8                        ; 1999  2
wi6553      sta $0657,x                     ; 199b  5
            sta $071f,x                     ; 199e  5
            dex                             ; 19a1  2
            bne wi6553                      ; 19a2  2/3
            ldx #$0f                        ; 19a4  2
            ldy #$00                        ; 19a6  2
            jsr at                          ; 19a8  6
            lda #$00                        ; 19ab  2
            jsr count                       ; 19ad  6
            bne be1                         ; 19b0  2/3
            lda #<t_finished                ; 19b2  2
            ldy #>t_finished                ; 19b4  2
            jsr print                       ; 19b6  6
            jmp be2                         ; 19b9  3
be1         lda #<t_halted                  ; 19bc  2
            ldy #>t_halted                  ; 19be  2
            jsr print                       ; 19c0  6
be2         lda #$01                        ; 19c3  2
            jsr count                       ; 19c5  6
            jsr spuren                      ; 19c8  6
            lda #<t_cgood                   ; 19cb  2
            ldy #>t_cgood                   ; 19cd  2
            jsr print                       ; 19cf  6
            lda #$01                        ; 19d2  2
            sta final                       ; 19d4  4
            lda #$00                        ; 19d7  2
            jsr count                       ; 19d9  6
            beq be3                         ; 19dc  2/3
            jsr spuren                      ; 19de  6
            lda #<t_copen                   ; 19e1  2
            ldy #>t_copen                   ; 19e3  2
            jsr print                       ; 19e5  6
            lda #$07                        ; 19e8  2
            sta final                       ; 19ea  4
be3         lda #$02                        ; 19ed  2
            jsr count                       ; 19ef  6
            beq be4                         ; 19f2  2/4
            lda #<t_cskip                   ; 19f4  2
            ldy #>t_cskip                   ; 19f6  2
            jsr print                       ; 19f8  6
            lda #$02                        ; 19fb  2
            jsr list                        ; 19fd  6
            lda #$04                        ; 1a00  2
            sta final                       ; 1a02  4
be4         lda #$03                        ; 1a05  2
            jsr count                       ; 1a07  6
            beq be5                         ; 1a0a  2/3
            lda #<t_cbad                    ; 1a0c  2
            ldy #>t_cbad                    ; 1a0e  2
            jsr print                       ; 1a10  6
            lda #$03                        ; 1a13  2
            jsr list                        ; 1a15  6
            lda #<t_cbad2                   ; 1a18  2
            ldy #>t_cbad2                   ; 1a1a  2
            jsr print                       ; 1a1c  6
            lda #$06                        ; 1a1f  2
            sta final                       ; 1a21  4
be5         lda final                       ; 1a24  4
            sta $02                         ; 1a27  3
            jmp ende                        ; 1a29  3
ende        lda #<t_tomenu                  ; 1a2c  2
            ldy #>t_tomenu                  ; 1a2e  2
            jsr print                       ; 1a30  6
            lda #$07                        ; 1a33  2
            jsr key                         ; 1a35  6
            jmp menu                        ; 1a38  3
final       .byte $00
chosen      .byte $00

; --- X Spuren ausgeben: 1 Spur, sonst n Spuren
spuren      stx anzahl                      ; 1a3d  4
            jsr num                         ; 1a40  6
            lda #<t_spur1                   ; 1a43  2
            ldy #>t_spur1                   ; 1a45  2
            jsr print                       ; 1a47  6
            lda anzahl                      ; 1a4a  4
            cmp #$01                        ; 1a4d  2
            beq sp9                         ; 1a4f  2/3
            lda #<t_en                      ; 1a51  2
            ldy #>t_en                      ; 1a53  2
            jsr print                       ; 1a55  6
sp9         rts                             ; 1a58  6
anzahl      .byte $00

; --- X und Z = Zahl der Spuren mit Ergebnis A
count       sta $0d                         ; 1a5a  3
            lda #$00                        ; 1a5c  2
            sta $0f                         ; 1a5e  3
            ldx #$23                        ; 1a60  2
co1         lda $02bf,x                     ; 1a62  4/5
            cmp $0d                         ; 1a65  3
            bne co2                         ; 1a67  2/3
            inc $0f                         ; 1a69  5
co2         dex                             ; 1a6b  2
            bne co1                         ; 1a6c  2/3
            ldx $0f                         ; 1a6e  3
            rts                             ; 1a70  6
list        sta lval                        ; 1a71  4
            lda #$01                        ; 1a74  2
            sta $0f                         ; 1a76  3
li1         ldx $0f                         ; 1a78  3
            lda $02bf,x                     ; 1a7a  4/5
            cmp lval                        ; 1a7d  4
            bne li2                         ; 1a80  2/3
            lda #$20                        ; 1a82  2
            jsr out                         ; 1a84  6
            ldx $0f                         ; 1a87  3
            jsr num                         ; 1a89  6
li2         inc $0f                         ; 1a8c  5
            lda #$23                        ; 1a8e  2
            cmp $0f                         ; 1a90  3
            bcs li1                         ; 1a92  2/3
            lda #$0d                        ; 1a94  2
            jmp out                         ; 1a96  3
lval        .byte $00                       ; nicht im Zeropage-Bereich: die Zahlenausgabe des BASIC benutzt $0D

; --- naechste offene Spur der Reihe nach; Carry = keine mehr
pick        ldx #$01                        ; 1a9a  2
pi1         lda $02bf,x                     ; 1a9c  4/5
            beq pi3                         ; 1a9f  2/3
            inx                             ; 1aa1  2
            cpx #$24                        ; 1aa2  2
            bne pi1                         ; 1aa4  2/3
            sec                             ; 1aa6  2
            rts                             ; 1aa7  6
pi3         stx $02a8                       ; 1aa8  4    SPUR
            clc                             ; 1aab  2
            rts                             ; 1aac  6

; --- Karte direkt in den Bildschirm: je Spur ein Zeichen, die Spalte steht in mcol (Trennstriche zwischen den Zonen)
; Gelb: Nummer der laufenden Spur (zwei Zeilen darueber) und darueber die Beschriftung ihrer Zone; SPUR = 0: nichts
map         ldx $02a8                       ; 1aad  4    SPUR
            lda mzone,x                     ; 1ab0  4/5
            sta mcur                        ; 1ab3  4
            ldx #$23                        ; 1ab6  2
ma1         lda $02bf,x                     ; 1ab8  4/5
            tay                             ; 1abb  2
            bne ma3                         ; 1abc  2/3
            cpx $02a8                       ; 1abe  4    SPUR
            bne ma3                         ; 1ac1  2/3
            ldy #$04                        ; 1ac3  2
ma3         tya                             ; 1ac5  2
            clc                             ; 1ac6  2
            adc msel                        ; 1ac7  4
            tay                             ; 1aca  2
            lda mch,y                       ; 1acb  4/5
            sta $0d                         ; 1ace  3
            lda mco,y                       ; 1ad0  4/5
            pha                             ; 1ad3  3
            lda mcol,x                      ; 1ad4  4/5
            tay                             ; 1ad7  2
            pla                             ; 1ad8  4
            sta $d8c8,y                     ; 1ad9  5
            lda $0d                         ; 1adc  3
            sta $04c8,y                     ; 1ade  5
            lda #$0e                        ; 1ae1  2
            cpx $02a8                       ; 1ae3  4    SPUR
            bne ma4                         ; 1ae6  2/3
            lda #$07                        ; 1ae8  2
ma4         sta $d878,y                     ; 1aea  5
            sta $d8a0,y                     ; 1aed  5
            lda mzone,x                     ; 1af0  4/5
            cmp mcur                        ; 1af3  4
            beq ma5                         ; 1af6  2/3
            lda #$0e                        ; 1af8  2
            bne ma6                         ; 1afa  2/3
ma5         lda #$07                        ; 1afc  2
ma6         sta $d850,y                     ; 1afe  5
            dex                             ; 1b01  2
            beq ma7                         ; 1b02  2/3
            jmp ma1                         ; 1b04  3
ma7         rts                             ; 1b07  6
mcur        .byte $00
msel        .byte $00                       ; 0 = Lauf, 6 = Spurwahl (zweite Haelfte von mch und mco)
mzone       .byte $ff, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01, $01
            .byte $01, $01, $02, $02, $02, $02, $02, $02, $02, $03, $03, $03, $03, $03, $03, $04
            .byte $04, $04, $04, $04
mcol        .byte $00, $01, $02, $03, $04, $05, $06, $07, $08, $09, $0a, $0b, $0c, $0d, $0e, $0f
            .byte $10, $11, $13, $14, $15, $16, $17, $18, $19, $1b, $1c, $1d, $1e, $1f, $20, $22
            .byte $23, $24, $25, $26
mch         .byte $2e, $2b, $2d, $58, $2a, $20, $d8, $00, $00, $00, $d8, $ad
mco         .byte $0e, $05, $07, $0a, $01, $0e, $07, $07, $07, $07, $07, $07

; --- X = Minuten bis zum Ende: offene Spuren * Dauer der letzten Spur
minutes     lda #$00                        ; 1b6a  2
            jsr count                       ; 1b6c  6
            stx $03                         ; 1b6f  3
            lda #$08                        ; 1b71  2
            sta $fb                         ; 1b73  3
            lda #$07                        ; 1b75  2
            sta $fc                         ; 1b77  3
            lda #$00                        ; 1b79  2
            sta $fd                         ; 1b7b  3
mi1         lda $03                         ; 1b7d  3
            beq mi2                         ; 1b7f  2/3
            clc                             ; 1b81  2
            lda $fb                         ; 1b82  3
            adc $02b8                       ; 1b84  4    DUR
            sta $fb                         ; 1b87  3
            lda $fc                         ; 1b89  3
            adc $02b9                       ; 1b8b  4
            sta $fc                         ; 1b8e  3
            bcc mi3                         ; 1b90  2/3
            inc $fd                         ; 1b92  5
mi3         dec $03                         ; 1b94  5
            jmp mi1                         ; 1b96  3
mi2         ldx #$ff                        ; 1b99  2
mi4         inx                             ; 1b9b  2
            sec                             ; 1b9c  2
            lda $fb                         ; 1b9d  3
            sbc #$10                        ; 1b9f  2
            sta $fb                         ; 1ba1  3
            lda $fc                         ; 1ba3  3
            sbc #$0e                        ; 1ba5  2
            sta $fc                         ; 1ba7  3
            lda $fd                         ; 1ba9  3
            sbc #$00                        ; 1bab  2
            sta $fd                         ; 1bad  3
            bcs mi4                         ; 1baf  2/3
            cpx #$00                        ; 1bb1  2
            bne mi5                         ; 1bb3  2/3
            inx                             ; 1bb5  2
mi5         rts                             ; 1bb6  6

; --- Menue, einzelne Spur, Batch-Lauf
moved       .byte $00

; --- nenc Sektoren ab Seite A wandeln
encode      sta $09                         ; 1bb8  3    RAM unter dem BASIC lesbar
            lda #$36                        ; 1bba  2
            sta $01                         ; 1bbc  3
            lda #$00                        ; 1bbe  2
            sta $04                         ; 1bc0  3
            sta $08                         ; 1bc2  3
            lda #$00                        ; 1bc4  2
            sta $0a                         ; 1bc6  3
            lda #$5c                        ; 1bc8  2
            sta $0b                         ; 1bca  3
enc         lda #$00                        ; 1bcc  2
            sta $fb                         ; 1bce  3
            lda #$5a                        ; 1bd0  2
            sta $fc                         ; 1bd2  3
            lda #$08                        ; 1bd4  2
            sta $07                         ; 1bd6  3
            lda #$07                        ; 1bd8  2
            jsr byte                        ; 1bda  6
            ldy #$00                        ; 1bdd  2
            sty $0c                         ; 1bdf  3
ed          lda ($08),y                     ; 1be1  5/6
            eor $0c                         ; 1be3  3
            sta $0c                         ; 1be5  3
            lda ($08),y                     ; 1be7  5/6
            jsr byte                        ; 1be9  6
            iny                             ; 1bec  2
            bne ed                          ; 1bed  2/3
            lda $0c                         ; 1bef  3
            jsr byte                        ; 1bf1  6
            lda #$00                        ; 1bf4  2
            jsr byte                        ; 1bf6  6
            lda #$00                        ; 1bf9  2
            jsr byte                        ; 1bfb  6
; verteilen nach Tabelle dest: 0-63 = Platz im Puffer, $FF = live, $FE = fest
            lda #$80                        ; 1bfe  2
            sta $fd                         ; 1c00  3
            lda #$61                        ; 1c02  2
            sta $fe                         ; 1c04  3
            lda #$00                        ; 1c06  2
            sta $fb                         ; 1c08  3
            lda #$5a                        ; 1c0a  2
            sta $fc                         ; 1c0c  3
            lda zdest                       ; 1c0e  4
            sta $13                         ; 1c11  3
            lda zdest+1                     ; 1c13  4
            sta $14                         ; 1c16  3
            lda #$45                        ; 1c18  2
            sta $03                         ; 1c1a  3
            lda #$02                        ; 1c1c  2
            sta $0e                         ; 1c1e  3
dg          ldy #$00                        ; 1c20  2
            lda ($fb),y                     ; 1c22  5/6
            sta $06                         ; 1c24  3
            lda ($13),y                     ; 1c26  5/6
            cmp #$fe                        ; 1c28  2
            bne d0                          ; 1c2a  2/3
            jmp dn                          ; 1c2c  3
d0          bcs dl                          ; 1c2f  2/3
            tay                             ; 1c31  2
            lda $06                         ; 1c32  3
            sta ($0a),y                     ; 1c34  6
            jmp dn                          ; 1c36  3
dl          ldx #$07                        ; 1c39  2
            lda $06                         ; 1c3b  3
            and #$80                        ; 1c3d  2
            beq x0                          ; 1c3f  2/3
            ldx #$17                        ; 1c41  2
x0          lda $06                         ; 1c43  3
            and #$20                        ; 1c45  2
            beq y0                          ; 1c47  2/3
            txa                             ; 1c49  2
            ora #$27                        ; 1c4a  2
            tax                             ; 1c4c  2
y0          ldy #$00                        ; 1c4d  2
            lda ($fd),y                     ; 1c4f  5/6
            sta $11                         ; 1c51  3
            iny                             ; 1c53  2
            lda ($fd),y                     ; 1c54  5/6
            ldy $04                         ; 1c56  3    Bit 15: zweites Paar, kommt nach Bit 7/6
            asl                             ; 1c58  2
            bcs v0                          ; 1c59  2/3
            lsr                             ; 1c5b  2
            adc #$87                        ; 1c5c  2
            sta $12                         ; 1c5e  3
            txa                             ; 1c60  2
            sta ($11),y                     ; 1c61  6
            jmp w0                          ; 1c63  3
v0          lsr                             ; 1c66  2
            clc                             ; 1c67  2
            adc #$87                        ; 1c68  2
            sta $12                         ; 1c6a  3
            txa                             ; 1c6c  2
            and #$30                        ; 1c6d  2
            asl                             ; 1c6f  2
            asl                             ; 1c70  2
            ora ($11),y                     ; 1c71  5/6
            sta ($11),y                     ; 1c73  6
w0          clc                             ; 1c75  2
            lda $fd                         ; 1c76  3
            adc #$02                        ; 1c78  2
            sta $fd                         ; 1c7a  3
            bcc z0                          ; 1c7c  2/3
            inc $fe                         ; 1c7e  5
z0          ldx #$07                        ; 1c80  2
            lda $06                         ; 1c82  3
            and #$40                        ; 1c84  2
            beq x1                          ; 1c86  2/3
            ldx #$17                        ; 1c88  2
x1          lda $06                         ; 1c8a  3
            and #$10                        ; 1c8c  2
            beq y1                          ; 1c8e  2/3
            txa                             ; 1c90  2
            ora #$27                        ; 1c91  2
            tax                             ; 1c93  2
y1          ldy #$00                        ; 1c94  2
            lda ($fd),y                     ; 1c96  5/6
            sta $11                         ; 1c98  3
            iny                             ; 1c9a  2
            lda ($fd),y                     ; 1c9b  5/6
            ldy $04                         ; 1c9d  3
            asl                             ; 1c9f  2
            bcs v1                          ; 1ca0  2/3
            lsr                             ; 1ca2  2
            adc #$87                        ; 1ca3  2
            sta $12                         ; 1ca5  3
            txa                             ; 1ca7  2
            sta ($11),y                     ; 1ca8  6
            jmp w1                          ; 1caa  3
v1          lsr                             ; 1cad  2
            clc                             ; 1cae  2
            adc #$87                        ; 1caf  2
            sta $12                         ; 1cb1  3
            txa                             ; 1cb3  2
            and #$30                        ; 1cb4  2
            asl                             ; 1cb6  2
            asl                             ; 1cb7  2
            ora ($11),y                     ; 1cb8  5/6
            sta ($11),y                     ; 1cba  6
w1          clc                             ; 1cbc  2
            lda $fd                         ; 1cbd  3
            adc #$02                        ; 1cbf  2
            sta $fd                         ; 1cc1  3
            bcc z1                          ; 1cc3  2/3
            inc $fe                         ; 1cc5  5
z1          ldx #$07                        ; 1cc7  2
            lda $06                         ; 1cc9  3
            and #$08                        ; 1ccb  2
            beq x2                          ; 1ccd  2/3
            ldx #$17                        ; 1ccf  2
x2          lda $06                         ; 1cd1  3
            and #$02                        ; 1cd3  2
            beq y2                          ; 1cd5  2/3
            txa                             ; 1cd7  2
            ora #$27                        ; 1cd8  2
            tax                             ; 1cda  2
y2          ldy #$00                        ; 1cdb  2
            lda ($fd),y                     ; 1cdd  5/6
            sta $11                         ; 1cdf  3
            iny                             ; 1ce1  2
            lda ($fd),y                     ; 1ce2  5/6
            ldy $04                         ; 1ce4  3
            asl                             ; 1ce6  2
            bcs v2                          ; 1ce7  2/3
            lsr                             ; 1ce9  2
            adc #$87                        ; 1cea  2
            sta $12                         ; 1cec  3
            txa                             ; 1cee  2
            sta ($11),y                     ; 1cef  6
            jmp w2                          ; 1cf1  3
v2          lsr                             ; 1cf4  2
            clc                             ; 1cf5  2
            adc #$87                        ; 1cf6  2
            sta $12                         ; 1cf8  3
            txa                             ; 1cfa  2
            and #$30                        ; 1cfb  2
            asl                             ; 1cfd  2
            asl                             ; 1cfe  2
            ora ($11),y                     ; 1cff  5/6
            sta ($11),y                     ; 1d01  6
w2          clc                             ; 1d03  2
            lda $fd                         ; 1d04  3
            adc #$02                        ; 1d06  2
            sta $fd                         ; 1d08  3
            bcc z2                          ; 1d0a  2/3
            inc $fe                         ; 1d0c  5
z2          ldx #$07                        ; 1d0e  2
            lda $06                         ; 1d10  3
            and #$04                        ; 1d12  2
            beq x3                          ; 1d14  2/3
            ldx #$17                        ; 1d16  2
x3          lda $06                         ; 1d18  3
            and #$01                        ; 1d1a  2
            beq y3                          ; 1d1c  2/3
            txa                             ; 1d1e  2
            ora #$27                        ; 1d1f  2
            tax                             ; 1d21  2
y3          ldy #$00                        ; 1d22  2
            lda ($fd),y                     ; 1d24  5/6
            sta $11                         ; 1d26  3
            iny                             ; 1d28  2
            lda ($fd),y                     ; 1d29  5/6
            ldy $04                         ; 1d2b  3
            asl                             ; 1d2d  2
            bcs v3                          ; 1d2e  2/3
            lsr                             ; 1d30  2
            adc #$87                        ; 1d31  2
            sta $12                         ; 1d33  3
            txa                             ; 1d35  2
            sta ($11),y                     ; 1d36  6
            jmp w3                          ; 1d38  3
v3          lsr                             ; 1d3b  2
            clc                             ; 1d3c  2
            adc #$87                        ; 1d3d  2
            sta $12                         ; 1d3f  3
            txa                             ; 1d41  2
            and #$30                        ; 1d42  2
            asl                             ; 1d44  2
            asl                             ; 1d45  2
            ora ($11),y                     ; 1d46  5/6
            sta ($11),y                     ; 1d48  6
w3          clc                             ; 1d4a  2
            lda $fd                         ; 1d4b  3
            adc #$02                        ; 1d4d  2
            sta $fd                         ; 1d4f  3
            bcc z3                          ; 1d51  2/3
            inc $fe                         ; 1d53  5
z3
dn          inc $fb                         ; 1d55  5
            bne d1                          ; 1d57  2/3
            inc $fc                         ; 1d59  5
d1          inc $13                         ; 1d5b  5
            bne d2                          ; 1d5d  2/3
            inc $14                         ; 1d5f  5
d2          dec $03                         ; 1d61  5
            beq dq                          ; 1d63  2/3
            jmp dg                          ; 1d65  3
dq          dec $0e                         ; 1d68  5
            beq dr                          ; 1d6a  2/3
            jmp dg                          ; 1d6c  3
dr          clc                             ; 1d6f  2
            lda $0a                         ; 1d70  3
            adc #$40                        ; 1d72  2
            sta $0a                         ; 1d74  3
            bcc ds                          ; 1d76  2/3
            inc $0b                         ; 1d78  5
ds          inc $09                         ; 1d7a  5
            inc $04                         ; 1d7c  5
            lda $04                         ; 1d7e  3
            cmp nenc                        ; 1d80  4
            beq encx                        ; 1d83  2/3
            jmp enc                         ; 1d85  3
encx        lda #$37                        ; 1d88  2
            sta $01                         ; 1d8a  3
            rts                             ; 1d8c  6

; --- schreiben und pruefen; A = OK oder Fehler
dowrite     lda #$02                        ; 1d8d  2
            jsr step                        ; 1d8f  6
            lda #<t_one                     ; 1d92  2
            ldy #>t_one                     ; 1d94  2
            jsr print                       ; 1d96  6

; --- upload drive code with M-W, start with M-E
            jsr open15                      ; 1d99  6
            bcc wr2                         ; 1d9c  2/3
wrx         jsr shut                        ; 1d9e  6
            lda #$03                        ; 1da1  2
            rts                             ; 1da3  6
wr2         lda $02a8                       ; 1da4  4    SPUR
            sta trk+7                       ; 1da7  4
            sta chkcmds+16                  ; 1daa  4
            lda zsect                       ; 1dad  4
            sta chkcmds+41                  ; 1db0  4
            lda #$02                        ; 1db3  2
            sta $10                         ; 1db5  3
            lda #<init                      ; 1db7  2
            ldy #>init                      ; 1db9  2
            jsr send                        ; 1dbb  6
            bcs wrx2                        ; 1dbe  2/3
            lda #$c0                        ; 1dc0  2
            sta $fb                         ; 1dc2  3
            lda #$40                        ; 1dc4  2
            sta $fc                         ; 1dc6  3
            lda #$00                        ; 1dc8  2
            ldx #$03                        ; 1dca  2
            ldy zcmdn                       ; 1dcc  4
            jsr mwsend                      ; 1dcf  6
            bcs wrx2                        ; 1dd2  2/3
            lda #$40                        ; 1dd4  2
            ldx #$06                        ; 1dd6  2
            ldy #$09                        ; 1dd8  2
            jsr mwsend                      ; 1dda  6
            bcs wrx2                        ; 1ddd  2/3
            lda #$02                        ; 1ddf  2
            sta $10                         ; 1de1  3
            lda #<trk                       ; 1de3  2
            ldy #>trk                       ; 1de5  2
            jsr send                        ; 1de7  6
            bcc wr3                         ; 1dea  2/3
wrx2        jmp wrx                         ; 1dec  3
wr3

; --- quiet machine: no IRQ, screen or sprites
            sei                             ; 1def  2
            lda #$00                        ; 1df0  2
            sta $d015                       ; 1df2  4    VIC: Sprites
            lda $d011                       ; 1df5  4    VIC: Bildschirm
            and #$6f                        ; 1df8  2
            sta $d011                       ; 1dfa  4    VIC: Bildschirm
            lda #$07                        ; 1dfd  2
            sta $dd00                       ; 1dff  4    CIA 2: serielle Leitungen
            ldy #$28                        ; 1e02  2    > 1 frame, lets the DOS release the bus
dly         ldx #$00                        ; 1e04  2
dl2         dex                             ; 1e06  2
            bne dl2                         ; 1e07  2/3
            dey                             ; 1e09  2
            bne dly                         ; 1e0a  2/3
rdy         bit $dd00                       ; 1e0c  4    CIA 2: serielle Leitungen
            bvc wpr                         ; 1e0f  2/3
            bmi rdy                         ; 1e11  2/3
            lda #$17                        ; 1e13  2
            sta $dd00                       ; 1e15  4    CIA 2: serielle Leitungen
rd2         bit $dd00                       ; 1e18  4    CIA 2: serielle Leitungen
            bpl rd2                         ; 1e1b  2/3
            lda #$07                        ; 1e1d  2
            sta $dd00                       ; 1e1f  4    CIA 2: serielle Leitungen
            jmp pre                         ; 1e22  3
wpr         lda #$27                        ; 1e25  2
            sta $dd00                       ; 1e27  4    CIA 2: serielle Leitungen
wp2         bit $dd00                       ; 1e2a  4    CIA 2: serielle Leitungen
            bvc wp2                         ; 1e2d  2/3
            lda #$03                        ; 1e2f  2
            jmp exit                        ; 1e31  3

; --- 1344 Pufferbyte: Startimpuls auf CLK, 8 Datenbit im Abstand von 18 Takten, keine Quittung
pre         lda #$36                        ; 1e34  2    BASIC-ROM aus: dort liegen Tabellen
            sta $01                         ; 1e36  3
            lda #$00                        ; 1e38  2
            sta $0a                         ; 1e3a  3
            lda #$5c                        ; 1e3c  2
            sta $0b                         ; 1e3e  3
            lda zbuf+1                      ; 1e40  4
            sta $0e                         ; 1e43  3
            lda zbuf                        ; 1e45  4
            sta $03                         ; 1e48  3
            ldy #$28                        ; 1e4a  2
pw          dey                             ; 1e4c  2
            bne pw                          ; 1e4d  2/3
pb          ldy #$00                        ; 1e4f  2
            lda ($0a),y                     ; 1e51  5/6
            sta $06                         ; 1e53  3
            lda #$17                        ; 1e55  2
            sta $dd00                       ; 1e57  4    CIA 2: serielle Leitungen
; 6 + 2 + 2 + 2 + 2 + 4 = 18 Takte
            lsr @w $06                      ; 1e5a  6
            lda #$38                        ; 1e5d  2
            ror                             ; 1e5f  2
            lsr                             ; 1e60  2
            lsr                             ; 1e61  2
            sta $dd00                       ; 1e62  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e65  6
            lda #$38                        ; 1e68  2
            ror                             ; 1e6a  2
            lsr                             ; 1e6b  2
            lsr                             ; 1e6c  2
            sta $dd00                       ; 1e6d  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e70  6
            lda #$38                        ; 1e73  2
            ror                             ; 1e75  2
            lsr                             ; 1e76  2
            lsr                             ; 1e77  2
            sta $dd00                       ; 1e78  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e7b  6
            lda #$38                        ; 1e7e  2
            ror                             ; 1e80  2
            lsr                             ; 1e81  2
            lsr                             ; 1e82  2
            sta $dd00                       ; 1e83  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e86  6
            lda #$38                        ; 1e89  2
            ror                             ; 1e8b  2
            lsr                             ; 1e8c  2
            lsr                             ; 1e8d  2
            sta $dd00                       ; 1e8e  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e91  6
            lda #$38                        ; 1e94  2
            ror                             ; 1e96  2
            lsr                             ; 1e97  2
            lsr                             ; 1e98  2
            sta $dd00                       ; 1e99  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e9c  6
            lda #$38                        ; 1e9f  2
            ror                             ; 1ea1  2
            lsr                             ; 1ea2  2
            lsr                             ; 1ea3  2
            sta $dd00                       ; 1ea4  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1ea7  6
            lda #$38                        ; 1eaa  2
            ror                             ; 1eac  2
            lsr                             ; 1ead  2
            lsr                             ; 1eae  2
            sta $dd00                       ; 1eaf  4    CIA 2: serielle Leitungen
            nop                             ; 1eb2  2
            nop                             ; 1eb3  2
            nop                             ; 1eb4  2
            nop                             ; 1eb5  2
            nop                             ; 1eb6  2
            nop                             ; 1eb7  2
            nop                             ; 1eb8  2
            lda #$07                        ; 1eb9  2
            sta $dd00                       ; 1ebb  4    CIA 2: serielle Leitungen
            ldy #$08                        ; 1ebe  2    Zeit zum Ablegen
pg          dey                             ; 1ec0  2
            bne pg                          ; 1ec1  2/3
            inc $0a                         ; 1ec3  5
            bne pc                          ; 1ec5  2/3
            inc $0b                         ; 1ec7  5
pc          lda $03                         ; 1ec9  3
            bne pd                          ; 1ecb  2/3
            dec $0e                         ; 1ecd  5
pd          dec $03                         ; 1ecf  5
            lda $03                         ; 1ed1  3
            ora $0e                         ; 1ed3  3
            beq pe                          ; 1ed5  2/3
            jmp pb                          ; 1ed7  3
pe

; --- write phase: one pass of the unrolled sender per sector
            lda #$00                        ; 1eda  2
            sta $04                         ; 1edc  3
            lda #$38                        ; 1ede  2    nur ATN, CLK, DATA als Ausgang: ALR loescht Bit 0-2
            sta $dd02                       ; 1ee0  4    CIA 2: Richtung Port A
ws          ldy #$00                        ; 1ee3  2    coarse wait with timeout (~0.8 s)
            ldx #$00                        ; 1ee5  2
wc          bit $dd00                       ; 1ee7  4    CIA 2: serielle Leitungen
            bvc wg                          ; 1eea  2/3
            dex                             ; 1eec  2
            bne wc                          ; 1eed  2/3
            dey                             ; 1eef  2
            bne wc                          ; 1ef0  2/3
            lda #$02                        ; 1ef2  2
            jmp (vtime)                     ; 1ef4  5
wg          ldy $04                         ; 1ef7  3
            bne fine                        ; 1ef9  2/4
            lda #$ff                        ; 1efb  2    CIA 2 timers count the write phase
            sta $dd04                       ; 1efd  4    CIA 2: Timer A
            sta $dd05                       ; 1f00  4    CIA 2: Timer A
            sta $dd06                       ; 1f03  4    CIA 2: Timer B
            sta $dd07                       ; 1f06  4    CIA 2: Timer B
            lda #$59                        ; 1f09  2
            sta $dd0f                       ; 1f0b  4    CIA 2: Steuerung B
            lda #$11                        ; 1f0e  2
            sta $dd0e                       ; 1f10  4    CIA 2: Steuerung A
fine
f0          bit $dd00                       ; 1f13  4    CIA 2: serielle Leitungen
            bmi f0                          ; 1f16  2/3
            nop                             ; 1f18  2
            nop                             ; 1f19  2
            nop                             ; 1f1a  2
            nop                             ; 1f1b  2
            bit $dd00                       ; 1f1c  4    CIA 2: serielle Leitungen
            bmi s0                          ; 1f1f  2/3
            bit $24                         ; 1f21  3
            nop                             ; 1f23  2
s0          bit $24                         ; 1f24  3
            nop                             ; 1f26  2
            bit $dd00                       ; 1f27  4    CIA 2: serielle Leitungen
            bpl s1                          ; 1f2a  2/3
            bit $24                         ; 1f2c  3
s1          nop                             ; 1f2e  2
            nop                             ; 1f2f  2
            nop                             ; 1f30  2
            bit $dd00                       ; 1f31  4    CIA 2: serielle Leitungen
            bmi s2                          ; 1f34  2/3
            nop                             ; 1f36  2
s2          nop                             ; 1f37  2
            nop                             ; 1f38  2
            nop                             ; 1f39  2
            bit $dd00                       ; 1f3a  4    CIA 2: serielle Leitungen
            bpl s3                          ; 1f3d  2/3
            nop                             ; 1f3f  2
s3          iny                             ; 1f40  2    Y = Sektor + 1
goslide     jmp $00                         ; 1f41  3    Einsprung je nach Zone und Abgleich, siehe zslide
slide       .fill 58, $c9                   ; r Byte vor dem Ende: r + 1 Takte
            .byte $c5, $ea
slend       jmp $6a00                       ; 1f80  3    vom C64 selbst erzeugt, siehe 'gen'
vback
            .word back1
vtime
            .word exit
back        jmp (vback)                     ; 1f87  5
back1       sty $04                         ; 1f8a  3
            cpy zsect                       ; 1f8c  4
            beq fin                         ; 1f8f  2/3
            jmp ws                          ; 1f91  3
fin         lda #$00                        ; 1f94  2
            sta $dd0e                       ; 1f96  4    CIA 2: Steuerung A
            lda #$01                        ; 1f99  2
exit        pha                             ; 1f9b  3
            lda #$37                        ; 1f9c  2
            sta $01                         ; 1f9e  3
            lda $d011                       ; 1fa0  4    VIC: Bildschirm
            and #$7f                        ; 1fa3  2
            ora #$10                        ; 1fa5  2
            sta $d011                       ; 1fa7  4    VIC: Bildschirm
            lda #$07                        ; 1faa  2
            sta $dd00                       ; 1fac  4    CIA 2: serielle Leitungen
            lda #$3f                        ; 1faf  2
            sta $dd02                       ; 1fb1  4    CIA 2: Richtung Port A
            pla                             ; 1fb4  4
            cli                             ; 1fb5  2
            cmp #$01                        ; 1fb6  2
            beq verify                      ; 1fb8  2/3
            rts                             ; 1fba  6
pause       lda $a2                         ; 1fbb  3    die Uhr nicht stellen, der Batch-Lauf misst damit
            sta pstart                      ; 1fbd  4
pa1         bit $dd00                       ; 1fc0  4    (bus access keeps the drive in step in VICE)
            lda $a2                         ; 1fc3  3
            sec                             ; 1fc5  2
            sbc pstart                      ; 1fc6  4
            cmp #$b4                        ; 1fc9  2
            bcc pa1                         ; 1fcb  2/3
            rts                             ; 1fcd  6
pstart      .byte $00

; --- check the new track: GEOS gaps, then the data
verify      lda #$03                        ; 1fcf  2
            sta $02a7                       ; 1fd1  4    STAGE
            jsr pause                       ; 1fd4  6
            jsr done                        ; 1fd7  6
            lda #$03                        ; 1fda  2
            jsr step                        ; 1fdc  6
            lda #$00                        ; 1fdf  2
            sta $90                         ; 1fe1  3
            sta $0f                         ; 1fe3  3
            sta $06                         ; 1fe5  3
            jsr open15                      ; 1fe7  6
            bcs vf                          ; 1fea  2/4
            lda #$09                        ; 1fec  2
            sta $10                         ; 1fee  3
            lda #<chkcmds                   ; 1ff0  2
            ldy #>chkcmds                   ; 1ff2  2
            jsr send                        ; 1ff4  6
            bcs vf                          ; 1ff7  2/4
            ldx #$0f                        ; 1ff9  2
            jsr $ffc6                       ; 1ffb  6    CHKIN
            bcs vf                          ; 1ffe  2/3
            jsr $ffcf                       ; 2000  6    CHRIN
            sta $03                         ; 2003  3
            jsr $ffcf                       ; 2005  6    gaps passed
            sta $0f                         ; 2008  3
            jsr $ffcf                       ; 200a  6    CHRIN
            sta $06                         ; 200d  3
            jsr $ffcc                       ; 200f  6    CLRCHN
            ldx $0f                         ; 2012  3
            jsr num                         ; 2014  6
            lda #<t_of1                     ; 2017  2
            ldy #>t_of1                     ; 2019  2
            jsr print                       ; 201b  6
            ldx zchk                        ; 201e  4
            jsr num                         ; 2021  6
            lda #<t_of2                     ; 2024  2
            ldy #>t_of2                     ; 2026  2
            jsr print                       ; 2028  6
            lda $03                         ; 202b  3
            cmp #$01                        ; 202d  2
            bne vf                          ; 202f  2/3
            lda $0f                         ; 2031  3
            cmp zchk                        ; 2033  4
            beq vd                          ; 2036  2/3
vf          jsr shut                        ; 2038  6
            lda #$05                        ; 203b  2
            rts                             ; 203d  6
vd          jsr shut                        ; 203e  6
            jsr done                        ; 2041  6
            lda #$04                        ; 2044  2
            jsr step                        ; 2046  6
            lda #$01                        ; 2049  2
            sta $0e                         ; 204b  3
            jsr rdtrk                       ; 204d  6
            bcs ve                          ; 2050  2/3
            lda $07                         ; 2052  3
            beq good                        ; 2054  2/3
ve          lda #$06                        ; 2056  2
            rts                             ; 2058  6
good        jsr done                        ; 2059  6
            lda #$01                        ; 205c  2
            rts                             ; 205e  6
trk         .byte $07
            .byte $4d, $2d, $57, $f8, $07, $01, $00
            .byte $05
            .byte $4d, $2d, $45, $40, $06
chkcmds     .byte $05
            .byte $55, $30, $3e, $4d, $30
            .byte $02
            .byte $49, $30
            .byte $07
            .byte $4d, $2d, $57, $f8, $07, $01, $00
            .byte $26
            .byte $4d, $2d, $57, $00, $05, $20, $a9, $00, $8d, $01, $06, $8d, $02, $06, $20, $10
            .byte $f5, $a0, $02, $20, $31, $05, $a2, $15, $d0, $12, $a0, $00, $20, $31, $05, $a0
            .byte $45, $20, $31, $05, $20, $3b
            .byte $26
            .byte $4d, $2d, $57, $20, $05, $20, $05, $a0, $0a, $20, $31, $05, $20, $3b, $05, $ca
            .byte $d0, $e8, $a9, $01, $4c, $69, $f9, $50, $fe, $b8, $ad, $01, $1c, $88, $d0, $f7
            .byte $60, $ac, $00, $1c, $10, $18
            .byte $26
            .byte $4d, $2d, $57, $40, $05, $20, $50, $f9, $b8, $ad, $01, $1c, $c9, $55, $f0, $f1
            .byte $c9, $67, $f0, $ed, $8d, $02, $06, $68, $68, $a9, $02, $4c, $69, $f9, $ad, $01
            .byte $1c, $b8, $ee, $01, $06, $60
            .byte $1b
            .byte $4d, $2d, $57, $60, $05, $15, $ad, $f8, $07, $85, $0a, $a9, $00, $85, $0b, $a9
            .byte $e0, $85, $02, $a5, $02, $30, $fc, $8d, $00, $06, $60
            .byte $05
            .byte $4d, $2d, $45, $60, $05
            .byte $06
            .byte $4d, $2d, $52, $00, $06, $03
init        .byte $05
            .byte $55, $30, $3e, $4d, $30
            .byte $02
            .byte $49, $30
u1          .byte $0c
            .byte $55, $31, $20, $32, $20, $30, $20, $32, $31, $20, $30, $30
bp          .byte $07
            .byte $42, $2d, $50, $20, $32, $20, $30
hash        .byte $23

; --- je Zone: Laufwerkscode als M-W-Befehle, Folge je Bitpaar, Befehle der Folgen, Verteilung
zi0         .byte $08, $07, $13, $00, $03, $16, $06, $14, $0c, $01, $08, $12, $03, $16, $08, $00
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $11, $03, $02, $08, $11
            .byte $03, $16, $06, $11, $03, $02, $08, $11, $03, $01, $08, $12, $03, $16, $08, $00
            .byte $08, $0c, $16, $06, $11, $03, $16, $06, $0e, $16, $0c, $16, $08, $00, $0c, $02
            .byte $08, $11, $04, $05, $0f, $02, $0e, $16, $0c, $01, $08, $12, $03, $02, $08, $14
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $11, $03, $01, $08, $12
            .byte $03, $16, $09, $11, $03, $02, $08, $11, $03, $02, $08, $11, $03, $16, $08, $00
            .byte $08, $08, $0c, $02, $08, $11, $03, $02, $08, $14, $08, $08, $08, $08, $0c, $02
            .byte $08, $11, $03, $02, $08, $14, $08, $08, $0c, $02, $08, $11, $03, $16, $08, $00
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $16, $08, $10, $04, $05, $15, $06
            .byte $14, $0b, $02, $11, $03, $02, $08, $11, $03, $01, $08, $12, $03, $16, $08, $00
            .byte $08, $08, $0c, $02, $08, $11, $03, $02, $08, $14, $08, $08, $08, $08, $0c, $02
            .byte $08, $11, $03, $02, $08, $14, $0c, $16, $08, $10, $03, $02, $08, $14, $0d, $16
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $11, $03, $02, $08, $11
            .byte $03, $16, $06, $11, $03, $02, $08, $11, $03, $01, $08, $12, $03, $16, $08, $00
            .byte $08, $0c, $16, $06, $11, $03, $16, $06, $0e, $16, $0c, $16, $08, $00, $0c, $02
            .byte $08, $11, $04, $05, $0f, $02, $0e, $16, $0c, $01, $08, $12, $03, $02, $08, $14
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $11, $03, $01, $08, $12
            .byte $03, $16, $09, $11, $03, $02, $08, $11, $03, $02, $08, $11, $03, $16, $08, $00
            .byte $08, $08, $0c, $02, $08, $11, $03, $02, $08, $14, $08, $08, $08, $08, $0c, $02
            .byte $08, $11, $03, $02, $08, $14, $08, $08, $0c, $02, $08, $11, $03, $16, $08, $00
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $16, $08, $10, $04, $05, $15, $06
            .byte $14, $0b, $02, $11, $03, $02, $08, $11, $03, $02, $08, $11, $03, $16, $08, $00
            .byte $08, $08, $0c, $02, $08, $11, $03, $02, $08, $14, $08, $08, $08, $08, $0c, $02
            .byte $08, $11, $03, $02, $08, $14, $0c, $16, $08, $10, $03, $02, $08, $14, $0d, $16
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $11, $03, $02, $08, $11
            .byte $03, $16, $06, $11, $03, $02, $08, $11, $03, $01, $08, $12, $03, $16, $08, $00
            .byte $08, $0c, $16, $06, $11, $03, $16, $06, $0e, $16, $0c, $16, $08, $00, $0c, $02
            .byte $08, $11, $04, $05, $0f, $02, $0e, $16, $0c, $01, $08, $12, $03, $02, $08, $14
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $11, $03, $01, $08, $12
            .byte $03, $16, $06, $11, $03, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $14
            .byte $08, $0c, $16, $06, $11, $03, $02, $0a, $14, $08, $08, $08, $08, $08, $0c, $02
            .byte $08, $11, $03, $02, $08, $14, $08, $08, $0c, $02, $08, $11, $03, $16, $08, $00
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $16, $08, $10, $04, $05, $15, $06
            .byte $14, $0b, $02, $11, $03, $02, $08, $11, $03, $02, $08, $11, $03, $16, $08, $00
            .byte $08, $08, $0c, $02, $08, $11, $03, $02, $08, $14, $08, $08, $08, $08, $0c, $02
            .byte $08, $11, $03, $02, $08, $14, $0c, $16, $08, $10, $03, $02, $08, $14, $0d, $16
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $11, $03, $02, $08, $11
            .byte $03, $16, $06, $11, $03, $02, $08, $11, $03, $01, $08, $12, $03, $16, $08, $00
            .byte $08, $0c, $16, $06, $11, $03, $16, $06, $0e, $16, $0c, $16, $08, $00, $0c, $02
            .byte $08, $11, $03, $01, $08, $15, $0c, $16, $08, $10, $04, $05, $0f, $02, $0e, $16
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $11, $03, $01, $08, $12
            .byte $03, $16, $06, $11, $03, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $14
            .byte $08, $0c, $16, $06, $11, $03, $02, $0a, $14, $08, $08, $08, $08, $08, $0c, $02
            .byte $08, $11, $03, $02, $08, $14, $08, $08, $0c, $02, $08, $11, $03, $16, $08, $00
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $16, $08, $10, $04, $05, $15, $06
            .byte $14, $0b, $02, $11, $03, $02, $08, $11, $03, $02, $08, $11, $03, $16, $08, $00
            .byte $08, $08, $0c, $02, $08, $11, $03, $02, $08, $14, $08, $08, $08, $08, $0c, $02
            .byte $08, $11, $03, $02, $08, $14, $0c, $16, $08, $10, $03, $02, $08, $14, $0d, $16
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $11, $03, $02, $08, $11
            .byte $03, $16, $06, $11, $03, $02, $08, $11, $03, $01, $08, $12, $03, $16, $08, $00
            .byte $08, $0c, $16, $06, $11, $03, $16, $06, $0e, $16, $0c, $16, $08, $00, $0c, $02
            .byte $08, $11, $03, $01, $08, $15, $0c, $16, $08, $10, $04, $05, $0f, $02, $0e, $16
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $11, $03, $01, $08, $12
            .byte $03, $16, $06, $11, $03, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $14
            .byte $08, $0c, $16, $06, $11, $03, $02, $0a, $14, $08, $08, $08, $08, $08, $0c, $02
            .byte $08, $11, $03, $02, $08, $14, $08, $08, $0c, $02, $08, $11, $03, $16, $08, $00
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $16, $08, $10, $04, $05, $15, $06
            .byte $14, $0b, $02, $11, $03, $02, $08, $11, $03, $02, $08, $11, $03, $16, $08, $00
            .byte $08, $08, $0c, $02, $08, $11, $03, $02, $08, $14, $08, $08, $08, $08, $0c, $02
            .byte $08, $11, $03, $02, $08, $14, $0c, $16, $08, $10, $03, $02, $08, $14, $0d, $16
            .byte $0c, $02, $08, $11, $03, $01, $08, $12, $03, $02, $08, $11, $03, $02, $08, $11
            .byte $03, $16, $06, $11, $03, $02, $08, $11, $03, $01, $08, $12, $03, $16, $08, $00
            .byte $08, $0c, $16, $06, $11, $03, $16, $06, $0e, $16, $0c, $16, $08, $00, $0c, $02
            .byte $08, $11, $03, $01, $08, $15, $0d, $16
ze0
zs0_0       .byte $01, $02, $03
zs0_1       .byte $01, $02, $04
zs0_2       .byte $01, $04
zs0_3       .byte $05, $30, $03
zs0_4       .byte $05, $f0, $03
zs0_5       .byte $05, $31, $04
zs0_6       .byte $06, $f0, $01, $04
zs0_7       .byte $06, $f0, $05, $21, $04
zs0_8       .byte $06, $f0, $04
zs0_9       .byte $08, $f0, $01, $04
zs0_10      .byte $08, $f0, $04
zs0_11      .byte $06, $f1, $05, $20, $03
zs0_12      .byte $06, $f1, $05, $30, $03
zs0_13      .byte $06, $f1, $05, $f0, $03
zs0_14      .byte $06, $f1, $02, $03
zs0_15      .byte $06, $f1, $03
zs0_16      .byte $06, $f2, $01, $02, $03
zs0_17      .byte $06, $f2, $02, $03
zs0_18      .byte $06, $f2, $03
zs0_19      .byte $06, $f3, $03
zs0_20      .byte $02, $03
zs0_21      .byte $03
zs0_22      .byte $04
zf0
            .word zs0_0
            .word zs0_1
            .word zs0_2
            .word zs0_3
            .word zs0_4
            .word zs0_5
            .word zs0_6
            .word zs0_7
            .word zs0_8
            .word zs0_9
            .word zs0_10
            .word zs0_11
            .word zs0_12
            .word zs0_13
            .word zs0_14
            .word zs0_15
            .word zs0_16
            .word zs0_17
            .word zs0_18
            .word zs0_19
            .word zs0_20
            .word zs0_21
            .word zs0_22
zd0         .byte $fe, $ff, $ff, $ff, $ff, $0f, $ff, $ff, $ff, $ff, $1f, $ff, $ff, $ff, $ff, $2f
            .byte $ff, $ff, $ff, $ff, $3f, $ff, $ff, $ff, $ff, $0e, $ff, $ff, $ff, $ff, $1e, $ff
            .byte $ff, $ff, $ff, $2e, $ff, $ff, $ff, $ff, $3e, $ff, $ff, $ff, $ff, $0d, $ff, $ff
            .byte $ff, $ff, $1d, $ff, $ff, $ff, $ff, $2d, $ff, $ff, $ff, $ff, $3d, $ff, $ff, $ff
            .byte $ff, $0c, $ff, $ff, $ff, $ff, $1c, $ff, $ff, $ff, $ff, $2c, $ff, $ff, $ff, $ff
            .byte $3c, $ff, $ff, $ff, $ff, $0b, $ff, $ff, $ff, $ff, $1b, $ff, $ff, $ff, $ff, $2b
            .byte $ff, $ff, $ff, $ff, $3b, $ff, $ff, $ff, $ff, $0a, $ff, $ff, $ff, $ff, $1a, $ff
            .byte $ff, $ff, $ff, $2a, $ff, $ff, $ff, $ff, $3a, $ff, $ff, $ff, $ff, $09, $ff, $ff
            .byte $ff, $ff, $19, $ff, $ff, $ff, $ff, $29, $ff, $ff, $ff, $ff, $39, $ff, $ff, $ff
            .byte $ff, $08, $ff, $ff, $ff, $ff, $18, $ff, $ff, $ff, $ff, $28, $ff, $ff, $ff, $ff
            .byte $38, $ff, $ff, $ff, $ff, $07, $ff, $ff, $ff, $ff, $17, $ff, $ff, $ff, $ff, $27
            .byte $ff, $ff, $ff, $ff, $37, $ff, $ff, $ff, $ff, $06, $ff, $ff, $ff, $ff, $16, $ff
            .byte $ff, $ff, $ff, $26, $ff, $ff, $ff, $ff, $36, $ff, $ff, $ff, $ff, $05, $ff, $ff
            .byte $ff, $ff, $15, $ff, $ff, $ff, $ff, $25, $ff, $ff, $ff, $ff, $35, $ff, $ff, $ff
            .byte $ff, $04, $ff, $ff, $ff, $ff, $14, $ff, $ff, $ff, $ff, $24, $ff, $ff, $ff, $ff
            .byte $34, $ff, $ff, $ff, $ff, $03, $ff, $ff, $ff, $ff, $13, $ff, $ff, $ff, $ff, $23
            .byte $ff, $ff, $ff, $ff, $33, $ff, $ff, $ff, $ff, $02, $ff, $ff, $ff, $ff, $12, $ff
            .byte $ff, $ff, $ff, $22, $ff, $ff, $ff, $ff, $32, $ff, $ff, $ff, $ff, $01, $ff, $ff
            .byte $ff, $ff, $11, $ff, $ff, $ff, $ff, $21, $ff, $ff, $ff, $ff, $31, $ff, $ff, $ff
            .byte $ff, $00, $ff, $ff, $ff, $ff, $10, $ff, $ff, $ff, $ff, $20, $ff, $ff, $ff, $ff
            .byte $30, $ff, $ff, $fe, $fe
zi1         .byte $13, $00, $10, $18, $09, $03, $10, $19, $08, $04, $11, $1c, $10, $10, $0f, $10
            .byte $10, $0f, $10, $07, $0d, $1c, $10, $10, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $11, $10, $10
            .byte $10, $0f, $11, $10, $10, $10, $10, $10, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $17, $09, $03, $11, $1f, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $17, $09, $03, $11, $1f, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $1a, $0a, $03, $10, $19, $0b, $0c, $1d, $02, $10, $10, $10, $10
            .byte $0f, $10, $0f, $10, $10, $10, $10, $10, $13, $01, $10, $14, $20, $10, $0f, $10
            .byte $0f, $10, $0f, $10, $10, $10, $10, $10, $13, $01, $10, $14, $20, $10, $0f, $10
            .byte $0f, $10, $0f, $10, $10, $10, $10, $10, $15, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $1a, $0a, $03, $10, $19, $08, $04, $11, $1c, $10, $10, $0f, $10
            .byte $10, $0f, $10, $07, $0d, $1c, $10, $10, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $11, $10, $10
            .byte $10, $0f, $11, $10, $10, $10, $10, $10, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $17, $09, $03, $11, $1f, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $17, $09, $03, $11, $1f, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $1a, $0a, $03, $10, $19, $0b, $0c, $1d, $02, $10, $10, $10, $10
            .byte $0f, $10, $0f, $10, $10, $10, $10, $10, $13, $01, $10, $19, $0a, $06, $0e, $19
            .byte $09, $06, $10, $16, $0a, $03, $10, $19, $08, $01, $10, $14, $20, $0f, $10, $10
            .byte $0f, $10, $0f, $10, $10, $10, $10, $10, $13, $01, $10, $14, $20, $10, $0f, $10
            .byte $0f, $10, $0f, $10, $10, $10, $10, $10, $15, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $11, $10, $10
            .byte $10, $0f, $11, $10, $10, $10, $10, $10, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $17, $09, $03, $11, $1f, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $17, $09, $03, $11, $1f, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $17, $09, $03, $11, $1f, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $1a, $0a, $03, $10, $19, $0b, $0c, $1d, $02, $10, $10, $10, $10
            .byte $0f, $10, $0f, $10, $10, $10, $10, $10, $13, $01, $10, $14, $20, $10, $0f, $10
            .byte $0f, $10, $0f, $10, $10, $10, $10, $10, $13, $01, $10, $14, $20, $10, $0f, $10
            .byte $0f, $10, $0f, $10, $10, $10, $10, $10, $15, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $10, $0f, $10
            .byte $10, $10, $0f, $10, $10, $10, $10, $10, $12, $03, $10, $14, $1e, $11, $10, $10
            .byte $10, $0f, $11, $10, $10, $10, $10, $10, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $17, $09, $03, $11, $1f, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $17, $09, $03, $11, $1f, $13, $01, $10, $19, $0a, $06, $11, $17
            .byte $0a, $05, $10, $1a, $0a, $03, $10, $19, $0b, $0c, $1d, $02, $10, $10, $10, $10
            .byte $0f, $10, $0f, $10, $10, $10, $10, $10, $13, $01, $10, $14, $20, $10, $0f, $10
            .byte $0f, $10, $0f, $10, $10, $10, $10, $10, $13, $01, $10, $14, $20, $10, $0f, $10
            .byte $0f, $10, $0f, $10, $10, $10, $10, $10, $15, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $1a, $0a, $03, $10, $19, $08, $04, $11, $1c, $10, $10, $0f, $10
            .byte $10, $0f, $10, $07, $0d, $1c, $10, $10, $12, $03, $10, $19, $0a, $06, $0e, $18
            .byte $0a, $05, $10, $17, $09, $06, $10, $1b
ze1
zs1_0       .byte $01, $02, $00, $00, $00, $00, $00, $04
zs1_1       .byte $01, $02, $00, $04
zs1_2       .byte $01, $02, $03
zs1_3       .byte $01, $02, $04
zs1_4       .byte $01, $00, $00, $04
zs1_5       .byte $01, $00, $04
zs1_6       .byte $01, $04
zs1_7       .byte $05, $20, $03
zs1_8       .byte $05, $30, $00, $00, $03
zs1_9       .byte $05, $30, $00, $03
zs1_10      .byte $05, $30, $03
zs1_11      .byte $05, $f0, $03
zs1_12      .byte $05, $21, $00, $00, $00, $04
zs1_13      .byte $06, $f0, $01, $04
zs1_14      .byte $06, $f0, $02, $04
zs1_15      .byte $06, $f0, $00, $04
zs1_16      .byte $06, $f0, $04
zs1_17      .byte $08, $f0, $04
zs1_18      .byte $06, $f1, $05, $30, $00, $03
zs1_19      .byte $06, $f1, $05, $30, $03
zs1_20      .byte $06, $f1, $03
zs1_21      .byte $08, $f1, $05, $30, $03
zs1_22      .byte $06, $f2, $02, $00, $03
zs1_23      .byte $06, $f2, $02, $03
zs1_24      .byte $06, $f2, $00, $03
zs1_25      .byte $06, $f2, $03
zs1_26      .byte $08, $f2, $02, $03
zs1_27      .byte $02, $00, $03
zs1_28      .byte $02, $03
zs1_29      .byte $00, $00, $03
zs1_30      .byte $00, $00, $04
zs1_31      .byte $00, $03
zs1_32      .byte $00, $04
zf1
            .word zs1_0
            .word zs1_1
            .word zs1_2
            .word zs1_3
            .word zs1_4
            .word zs1_5
            .word zs1_6
            .word zs1_7
            .word zs1_8
            .word zs1_9
            .word zs1_10
            .word zs1_11
            .word zs1_12
            .word zs1_13
            .word zs1_14
            .word zs1_15
            .word zs1_16
            .word zs1_17
            .word zs1_18
            .word zs1_19
            .word zs1_20
            .word zs1_21
            .word zs1_22
            .word zs1_23
            .word zs1_24
            .word zs1_25
            .word zs1_26
            .word zs1_27
            .word zs1_28
            .word zs1_29
            .word zs1_30
            .word zs1_31
            .word zs1_32
zi2         .byte $19, $00, $15, $22, $0c, $10, $1b, $04, $23, $0a, $06, $11, $22, $08, $04, $12
            .byte $23, $09, $06, $13, $1e, $0a, $06, $11, $23, $0a, $06, $16, $1f, $08, $04, $12
            .byte $23, $09, $04, $13, $24, $09, $06, $11, $2c, $15, $16, $15, $1a, $0f, $29, $1c
            .byte $09, $04, $15, $21, $08, $06, $15, $25, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $01, $19, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $29, $03, $19, $02, $15, $24, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $2b, $01, $19, $02, $15, $24, $07, $04, $2c, $15, $15, $16, $1a, $0f, $29, $1c
            .byte $09, $04, $15, $21, $08, $06, $15, $25, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $01, $19, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $29, $03, $19, $02, $15, $24, $0a, $05, $15, $26, $16, $15, $1a, $0f, $29, $1c
            .byte $09, $04, $15, $21, $08, $06, $15, $25, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $04, $15, $20, $08, $2a
            .byte $15, $01, $19, $06, $11, $22, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $03, $18, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $2b, $01, $19, $02, $15, $24, $07, $04, $2c, $15, $15, $16, $1a, $0f, $29, $1c
            .byte $09, $04, $15, $21, $08, $06, $15, $25, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $04, $15, $20, $08, $2a
            .byte $15, $01, $19, $06, $11, $22, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $03, $18, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $2b, $01, $19, $02, $15, $24, $07, $04, $2c, $15, $15, $16, $1a, $0f, $29, $1c
            .byte $09, $04, $15, $21, $08, $06, $15, $25, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $01, $19, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $29, $03, $19, $02, $15, $24, $0a, $05, $15, $26, $16, $15, $1a, $0f, $29, $1c
            .byte $09, $04, $16, $29, $19, $04, $16, $2c, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $09, $06, $15, $26, $1a, $2d, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $03, $18, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $29, $03, $19, $02, $15, $24, $0a, $05, $15, $26, $16, $15, $1a, $0f, $29, $1c
            .byte $09, $04, $15, $21, $08, $06, $15, $25, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $04, $15, $20, $08, $2a
            .byte $15, $01, $19, $06, $11, $22, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $03, $18, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $2b, $01, $19, $02, $15, $24, $07, $04, $2c, $15, $15, $16, $1a, $0f, $29, $1c
            .byte $09, $04, $15, $21, $08, $06, $15, $25, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $01, $19, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $29, $03, $19, $02, $15, $24, $0a, $04, $15, $2c, $16, $15, $1a, $0f, $29, $1c
            .byte $09, $04, $16, $29, $19, $04, $16, $2c, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $09, $06, $15, $26, $1a, $2d, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $03, $18, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $29, $03, $19, $02, $15, $24, $0a, $05, $15, $26, $16, $15, $1a, $0f, $29, $1c
            .byte $09, $04, $15, $21, $08, $06, $15, $25, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $04, $15, $20, $08, $2a
            .byte $15, $01, $19, $06, $11, $22, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $03, $18, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $2b, $01, $19, $02, $15, $24, $07, $04, $2c, $15, $15, $16, $1a, $0f, $29, $1c
            .byte $09, $04, $15, $21, $08, $06, $15, $25, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $01, $19, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $29, $03, $19, $02, $15, $24, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $2b, $01, $19, $02, $15, $24, $07, $04, $2c, $15, $15, $16, $1a, $0f, $29, $1c
            .byte $09, $04, $15, $21, $08, $06, $15, $25, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $03, $18, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $29, $03, $19, $02, $15, $24, $0a, $05, $15, $26, $16, $15, $1a, $0f, $29, $1c
            .byte $09, $04, $15, $21, $08, $06, $15, $25, $15, $15, $15, $15, $19, $02, $15, $27
            .byte $15, $14, $15, $17, $06, $1f, $0a, $04, $15, $23, $0a, $04, $15, $20, $08, $2a
            .byte $15, $01, $19, $06, $11, $22, $0a, $04, $15, $23, $0a, $05, $15, $1d, $0a, $28
            .byte $15, $03, $18, $06, $11, $22, $0a, $04, $15, $23, $0b, $06, $15, $1d, $0d, $0e
            .byte $2b, $01, $19, $02, $15, $24, $07, $04, $2c, $15, $15, $16, $1a, $0f, $29, $1c
            .byte $09, $04, $15, $21, $08, $06, $15, $25, $15, $15, $15, $15
ze2
zs2_0       .byte $01, $02, $00, $00, $00, $00, $00, $04
zs2_1       .byte $01, $02, $00, $03
zs2_2       .byte $01, $02, $00, $04
zs2_3       .byte $01, $02, $03
zs2_4       .byte $01, $02, $04
zs2_5       .byte $01, $00, $04
zs2_6       .byte $01, $04
zs2_7       .byte $05, $20, $03
zs2_8       .byte $05, $30, $00, $00, $03
zs2_9       .byte $05, $30, $00, $03
zs2_10      .byte $05, $30, $03
zs2_11      .byte $07, $30, $03
zs2_12      .byte $05, $f0, $00, $03
zs2_13      .byte $05, $f0, $03
zs2_14      .byte $05, $21, $00, $00, $00, $04
zs2_15      .byte $05, $21, $00, $04
zs2_16      .byte $05, $31, $00, $04
zs2_17      .byte $06, $f0, $02, $04
zs2_18      .byte $06, $f0, $00, $00, $00, $04
zs2_19      .byte $06, $f0, $00, $00, $04
zs2_20      .byte $06, $f0, $00, $04
zs2_21      .byte $06, $f0, $04
zs2_22      .byte $08, $f0, $04
zs2_23      .byte $06, $f1, $05, $20, $00, $03
zs2_24      .byte $06, $f1, $05, $30, $00, $03
zs2_25      .byte $06, $f1, $05, $30, $03
zs2_26      .byte $06, $f1, $05, $f0, $03
zs2_27      .byte $06, $f1, $03
zs2_28      .byte $06, $f2, $01, $02, $03
zs2_29      .byte $06, $f2, $02, $00, $00, $03
zs2_30      .byte $06, $f2, $02, $00, $03
zs2_31      .byte $06, $f2, $02, $03
zs2_32      .byte $06, $f2, $00, $00, $00, $03
zs2_33      .byte $06, $f2, $00, $00, $03
zs2_34      .byte $06, $f2, $00, $03
zs2_35      .byte $06, $f2, $03
zs2_36      .byte $08, $f2, $03
zs2_37      .byte $02, $00, $03
zs2_38      .byte $02, $03
zs2_39      .byte $00, $00, $00, $00, $00, $03
zs2_40      .byte $00, $00, $00, $00, $00, $04
zs2_41      .byte $00, $00, $00, $03
zs2_42      .byte $00, $00, $00, $04
zs2_43      .byte $00, $00, $03
zs2_44      .byte $00, $03
zs2_45      .byte $00, $04
zf2
            .word zs2_0
            .word zs2_1
            .word zs2_2
            .word zs2_3
            .word zs2_4
            .word zs2_5
            .word zs2_6
            .word zs2_7
            .word zs2_8
            .word zs2_9
            .word zs2_10
            .word zs2_11
            .word zs2_12
            .word zs2_13
            .word zs2_14
            .word zs2_15
            .word zs2_16
            .word zs2_17
            .word zs2_18
            .word zs2_19
            .word zs2_20
            .word zs2_21
            .word zs2_22
            .word zs2_23
            .word zs2_24
            .word zs2_25
            .word zs2_26
            .word zs2_27
            .word zs2_28
            .word zs2_29
            .word zs2_30
            .word zs2_31
            .word zs2_32
            .word zs2_33
            .word zs2_34
            .word zs2_35
            .word zs2_36
            .word zs2_37
            .word zs2_38
            .word zs2_39
            .word zs2_40
            .word zs2_41
            .word zs2_42
            .word zs2_43
            .word zs2_44
            .word zs2_45
zd2         .byte $ff, $ff, $ff, $ff, $0f, $ff, $ff, $ff, $ff, $1f, $ff, $ff, $ff, $ff, $2f, $ff
            .byte $ff, $ff, $ff, $3f, $ff, $ff, $ff, $ff, $0e, $ff, $ff, $ff, $ff, $1e, $ff, $ff
            .byte $ff, $ff, $2e, $ff, $ff, $ff, $ff, $3e, $ff, $ff, $ff, $ff, $0d, $ff, $ff, $ff
            .byte $ff, $1d, $ff, $ff, $ff, $ff, $2d, $ff, $ff, $ff, $ff, $3d, $ff, $ff, $ff, $ff
            .byte $0c, $ff, $ff, $ff, $ff, $1c, $ff, $ff, $ff, $ff, $2c, $ff, $ff, $ff, $ff, $3c
            .byte $ff, $ff, $ff, $ff, $0b, $ff, $ff, $ff, $ff, $1b, $ff, $ff, $ff, $ff, $2b, $ff
            .byte $ff, $ff, $ff, $3b, $ff, $ff, $ff, $ff, $0a, $ff, $ff, $ff, $ff, $1a, $ff, $ff
            .byte $ff, $ff, $2a, $ff, $ff, $ff, $ff, $3a, $ff, $ff, $ff, $ff, $09, $ff, $ff, $ff
            .byte $ff, $19, $ff, $ff, $ff, $ff, $29, $ff, $ff, $ff, $ff, $39, $ff, $ff, $ff, $ff
            .byte $08, $ff, $ff, $ff, $ff, $18, $ff, $ff, $ff, $ff, $28, $ff, $ff, $ff, $ff, $38
            .byte $ff, $ff, $ff, $ff, $07, $ff, $ff, $ff, $ff, $17, $ff, $ff, $ff, $ff, $27, $ff
            .byte $ff, $ff, $ff, $37, $ff, $ff, $ff, $ff, $06, $ff, $ff, $ff, $ff, $16, $ff, $ff
            .byte $ff, $ff, $26, $ff, $ff, $ff, $ff, $36, $ff, $ff, $ff, $ff, $05, $ff, $ff, $ff
            .byte $ff, $15, $ff, $ff, $ff, $ff, $25, $ff, $ff, $ff, $ff, $35, $ff, $ff, $ff, $ff
            .byte $04, $ff, $ff, $ff, $ff, $14, $ff, $ff, $ff, $ff, $24, $ff, $ff, $ff, $ff, $34
            .byte $ff, $ff, $ff, $ff, $03, $ff, $ff, $ff, $ff, $13, $ff, $ff, $ff, $ff, $23, $ff
            .byte $ff, $ff, $ff, $33, $ff, $ff, $ff, $ff, $02, $ff, $ff, $ff, $ff, $12, $ff, $ff
            .byte $ff, $ff, $22, $ff, $ff, $ff, $ff, $32, $ff, $ff, $ff, $ff, $01, $ff, $ff, $ff
            .byte $ff, $11, $ff, $ff, $ff, $ff, $21, $ff, $ff, $ff, $ff, $31, $ff, $ff, $ff, $ff
            .byte $00, $ff, $ff, $ff, $ff, $10, $ff, $ff, $ff, $ff, $20, $ff, $ff, $ff, $ff, $30
            .byte $ff, $ff, $ff, $fe, $fe
zi3         .byte $16, $00, $11, $25, $12, $11, $17, $2a, $17, $0d, $27, $03, $16, $04, $11, $21
            .byte $09, $04, $11, $19, $2a, $11, $12, $11, $15, $24, $12, $01, $11, $11, $12, $11
            .byte $12, $12, $15, $04, $12, $21, $08, $28, $12, $1d, $09, $02, $12, $25, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $12, $21
            .byte $09, $02, $12, $25, $12, $11, $17, $2a, $17, $0c, $29, $01, $12, $11, $12, $11
            .byte $12, $11, $17, $2a, $12, $11, $17, $2a, $1c, $24, $12, $01, $16, $04, $12, $20
            .byte $09, $04, $12, $19, $28, $12, $11, $11, $15, $24, $12, $01, $16, $04, $12, $21
            .byte $09, $02, $12, $25, $12, $11, $17, $2a, $17, $0c, $29, $01, $12, $11, $12, $11
            .byte $12, $11, $16, $06, $12, $1f, $0b, $0e, $29, $1e, $08, $04, $12, $19, $28, $12
            .byte $12, $12, $15, $04, $12, $20, $0a, $28, $12, $1d, $09, $02, $12, $23, $09, $02
            .byte $12, $21, $08, $26, $12, $03, $11, $11, $15, $24, $12, $01, $16, $04, $12, $20
            .byte $09, $04, $11, $1a, $28, $12, $11, $11, $15, $24, $12, $01, $16, $04, $12, $1a
            .byte $2b, $12, $15, $04, $12, $20, $0b, $0e, $29, $1d, $09, $28, $12, $01, $11, $12
            .byte $12, $11, $16, $04, $11, $21, $0b, $0e, $29, $1d, $09, $04, $12, $19, $28, $12
            .byte $12, $11, $17, $2a, $12, $11, $17, $2a, $17, $0d, $27, $03, $16, $04, $11, $21
            .byte $09, $04, $11, $19, $2a, $11, $12, $11, $15, $24, $12, $01, $11, $11, $12, $11
            .byte $12, $12, $15, $04, $12, $21, $08, $28, $12, $1d, $09, $02, $12, $25, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $12, $21
            .byte $09, $02, $12, $25, $12, $11, $17, $2a, $17, $0c, $29, $01, $12, $11, $12, $11
            .byte $12, $11, $16, $06, $12, $1f, $0b, $0e, $29, $22, $09, $02, $12, $25, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $12, $21
            .byte $09, $02, $12, $25, $12, $11, $17, $2a, $1c, $24, $12, $01, $17, $2a, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $12, $1a
            .byte $2b, $12, $15, $04, $12, $20, $0b, $0e, $29, $1d, $09, $28, $14, $01, $12, $11
            .byte $12, $12, $15, $04, $12, $21, $08, $28, $12, $1d, $09, $02, $12, $25, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $14, $21
            .byte $09, $04, $11, $19, $2a, $11, $12, $11, $15, $24, $12, $01, $11, $11, $12, $11
            .byte $12, $12, $15, $04, $12, $21, $08, $28, $12, $1d, $09, $02, $12, $25, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $12, $21
            .byte $09, $02, $12, $25, $12, $11, $17, $2a, $17, $0c, $29, $01, $12, $11, $12, $11
            .byte $12, $11, $17, $2a, $12, $11, $17, $2a, $1c, $24, $12, $01, $16, $04, $12, $20
            .byte $09, $07, $10, $19, $28, $12, $11, $11, $15, $24, $12, $01, $16, $04, $12, $21
            .byte $09, $02, $12, $25, $12, $11, $17, $2a, $17, $0c, $29, $01, $12, $11, $12, $11
            .byte $12, $11, $17, $2a, $12, $11, $17, $2a, $17, $0d, $27, $03, $16, $04, $11, $21
            .byte $09, $04, $11, $19, $2a, $11, $12, $13, $17, $0c, $29, $01, $14, $11, $12, $11
            .byte $12, $12, $15, $04, $12, $21, $08, $28, $12, $1d, $09, $02, $12, $25, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $14, $21
            .byte $09, $04, $11, $19, $2a, $11, $12, $11, $15, $24, $12, $01, $11, $11, $12, $11
            .byte $12, $12, $15, $04, $12, $21, $08, $28, $12, $1d, $09, $02, $12, $25, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $12, $21
            .byte $09, $02, $12, $25, $12, $11, $17, $2a, $17, $0c, $29, $01, $12, $11, $12, $11
            .byte $12, $11, $17, $2a, $12, $11, $17, $2a, $17, $0c, $29, $03, $16, $04, $11, $21
            .byte $09, $02, $12, $25, $12, $11, $17, $2a, $17, $0d, $27, $03, $16, $04, $11, $21
            .byte $09, $04, $11, $19, $2a, $11, $12, $11, $15, $24, $12, $01, $11, $11, $12, $11
            .byte $12, $12, $15, $07, $12, $1f, $08, $28, $12, $1d, $09, $02, $12, $25, $14, $12
            .byte $12, $12, $15, $04, $12, $20, $0a, $28, $12, $1d, $09, $02, $12, $25, $12, $12
            .byte $12, $11, $16, $04, $11, $21, $0b, $0e, $29, $1d, $0b, $0f, $1b, $05, $18, $2a
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $12, $1a
            .byte $2b, $12, $15, $04, $12, $20, $0b, $0e, $29, $1d, $09, $28, $14, $01, $12, $11
            .byte $12, $12, $15, $04, $12, $21, $08, $28, $12, $1d, $09, $02, $12, $25, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $14, $21
            .byte $09, $04, $11, $19, $2a, $11, $12, $11, $15, $24, $12, $01, $11, $11, $12, $11
            .byte $12, $12, $15, $04, $12, $21, $08, $28, $12, $1d, $09, $02, $12, $25, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $12, $21
            .byte $09, $02, $12, $25, $12, $11, $17, $2a, $17, $0c, $29, $01, $12, $11, $12, $11
            .byte $12, $11, $17, $2a, $12, $11, $17, $2a, $1c, $24, $12, $01, $16, $04, $12, $20
            .byte $09, $07, $10, $19, $28, $12, $11, $11, $15, $24, $12, $01, $16, $04, $12, $21
            .byte $09, $02, $12, $25, $12, $11, $17, $2a, $1c, $24, $12, $01, $17, $2a, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $14, $21
            .byte $09, $04, $11, $19, $2a, $11, $12, $13, $17, $0c, $29, $01, $14, $11, $12, $11
            .byte $12, $12, $15, $04, $12, $21, $08, $28, $12, $1d, $09, $02, $12, $25, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11, $15, $24, $12, $01, $16, $04, $14, $21
            .byte $09, $04, $11, $19, $2a, $11, $12, $11, $15, $24, $12, $01, $11, $11, $12, $11
            .byte $12, $12, $15, $04, $12, $21, $08, $28, $12, $1d, $09, $02, $12, $25, $12, $11
            .byte $12, $12, $11, $11, $11, $12, $11, $11
ze3
zs3_0       .byte $01, $02, $00, $00, $00, $00, $00, $04
zs3_1       .byte $01, $02, $00, $03
zs3_2       .byte $01, $02, $00, $04
zs3_3       .byte $01, $02, $03
zs3_4       .byte $01, $02, $04
zs3_5       .byte $01, $00, $00, $00, $04
zs3_6       .byte $01, $00, $04
zs3_7       .byte $01, $04
zs3_8       .byte $05, $30, $00, $03
zs3_9       .byte $05, $30, $03
zs3_10      .byte $07, $30, $03
zs3_11      .byte $05, $f0, $03
zs3_12      .byte $05, $21, $00, $00, $00, $00, $04
zs3_13      .byte $05, $21, $00, $00, $00, $04
zs3_14      .byte $05, $21, $00, $00, $04
zs3_15      .byte $07, $31, $04
zs3_16      .byte $06, $f0, $02, $04
zs3_17      .byte $06, $f0, $00, $04
zs3_18      .byte $06, $f0, $04
zs3_19      .byte $08, $f0, $00, $04
zs3_20      .byte $08, $f0, $04
zs3_21      .byte $06, $f1, $05, $30, $00, $03
zs3_22      .byte $06, $f1, $05, $30, $03
zs3_23      .byte $06, $f1, $05, $f0, $03
zs3_24      .byte $06, $f1, $02, $03
zs3_25      .byte $06, $f1, $00, $00, $03
zs3_26      .byte $06, $f1, $00, $03
zs3_27      .byte $06, $f1, $03
zs3_28      .byte $08, $f1, $05, $30, $03
zs3_29      .byte $06, $f2, $01, $02, $00, $00, $00, $00, $03
zs3_30      .byte $06, $f2, $01, $02, $00, $00, $00, $03
zs3_31      .byte $06, $f2, $02, $03
zs3_32      .byte $06, $f2, $00, $03
zs3_33      .byte $06, $f2, $03
zs3_34      .byte $08, $f2, $01, $02, $00, $00, $00, $03
zs3_35      .byte $08, $f2, $00, $03
zs3_36      .byte $00, $00, $00, $00, $00, $04
zs3_37      .byte $00, $00, $00, $00, $03
zs3_38      .byte $00, $00, $00, $00, $04
zs3_39      .byte $00, $00, $00, $03
zs3_40      .byte $00, $00, $00, $04
zs3_41      .byte $00, $00, $03
zs3_42      .byte $00, $00, $04
zs3_43      .byte $00, $04
zf3
            .word zs3_0
            .word zs3_1
            .word zs3_2
            .word zs3_3
            .word zs3_4
            .word zs3_5
            .word zs3_6
            .word zs3_7
            .word zs3_8
            .word zs3_9
            .word zs3_10
            .word zs3_11
            .word zs3_12
            .word zs3_13
            .word zs3_14
            .word zs3_15
            .word zs3_16
            .word zs3_17
            .word zs3_18
            .word zs3_19
            .word zs3_20
            .word zs3_21
            .word zs3_22
            .word zs3_23
            .word zs3_24
            .word zs3_25
            .word zs3_26
            .word zs3_27
            .word zs3_28
            .word zs3_29
            .word zs3_30
            .word zs3_31
            .word zs3_32
            .word zs3_33
            .word zs3_34
            .word zs3_35
            .word zs3_36
            .word zs3_37
            .word zs3_38
            .word zs3_39
            .word zs3_40
            .word zs3_41
            .word zs3_42
            .word zs3_43
ztab        .byte $15, $16, $29, $5f, $00, $0b
            .byte $40, $05
            .word zc0
            .word zi0
            .word ze0
            .word zf0
            .word zd0
            .byte $13, $17, $25, $64, $00, $0c
            .byte $c0, $04
            .word zc1
            .word zi1
            .word ze1
            .word zf1
            .word zd1
            .byte $12, $18, $23, $76, $00, $0d
            .byte $80, $04
            .word zc2
            .word zi2
            .word ze2
            .word zf2
            .word zd2
            .byte $11, $19, $21, $4f, $00, $0e
            .byte $40, $04
            .word zc3
            .word zi3
            .word ze3
            .word zf3
            .word zd3
zoff        .byte $00, $12, $24, $36
zidx        .byte $00
nenc        .byte $00
zparm
zsect       .byte $00
zcmdn       .byte $00
zchk        .byte $00
zslide      .byte $00
zfree       .byte $00
zper        .byte $00
zbuf        .byte $00, $00
zcmd        .byte $00, $00
zseq        .byte $00, $00
zseqe       .byte $00, $00
zfol        .byte $00, $00
zdest       .byte $00, $00

; |│ - nicht gewählt    {gelb}X{normal} wird bearbeitet│
; |├────────────┬─────────────────────────┤
; |│ Auswahl    │                         │
; |│ Zone       │                         │
; |│ Sektoren   │                         │
; |│ Gewählt   │                         │
; |├{weiss}Tasten{normal}──────┼─────────────────────────┤
; |│ {gelb}Cursor{normal}     │<-zu einer anderen Spur->│
; |│ {gelb}Leertaste{normal}  │                         │
; |│ {gelb}RETURN{normal}     │                         │
; |│ {gelb}STOP{normal}       │zurück zum Menü        │
; |└────────────┴─────────────────────────┘
t_wahl      .byte $dd, $20, $2d, $20, $4e, $49, $43, $48, $54, $20, $47, $45, $57, $41, $45, $48
            .byte $4c, $54, $20, $20, $20, $20, $9e, $d8, $9a, $20, $57, $49, $52, $44, $20, $42
            .byte $45, $41, $52, $42, $45, $49, $54, $45, $54, $dd, $ab, $c0, $c0, $c0, $c0, $c0
            .byte $c0, $c0, $c0, $c0, $c0, $c0, $c0, $b2, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0
            .fill 17, $c0
            .byte $b3, $dd, $20, $c1, $55, $53, $57, $41, $48, $4c, $20, $20, $20, $20, $dd, $20
            .fill 24, $20
            .byte $dd, $dd, $20, $da, $4f, $4e, $45, $20, $20, $20, $20, $20, $20, $20, $dd, $20
            .fill 24, $20
            .byte $dd, $dd, $20, $d3, $45, $4b, $54, $4f, $52, $45, $4e, $20, $20, $20, $dd, $20
            .fill 24, $20
            .byte $dd, $dd, $20, $c7, $45, $57, $41, $45, $48, $4c, $54, $20, $20, $20, $dd, $20
            .fill 24, $20
            .byte $dd, $ab, $05, $d4, $41, $53, $54, $45, $4e, $9a, $c0, $c0, $c0, $c0, $c0, $c0
            .byte $db, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0
            .byte $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $b3, $dd, $20, $9e, $c3, $55
            .byte $52, $53, $4f, $52, $9a, $20, $20, $20, $20, $20, $dd, $3c, $2d, $5a, $55, $20
            .byte $45, $49, $4e, $45, $52, $20, $41, $4e, $44, $45, $52, $45, $4e, $20, $d3, $50
            .byte $55, $52, $2d, $3e, $dd, $dd, $20, $9e, $cc, $45, $45, $52, $54, $41, $53, $54
            .byte $45, $9a, $20, $20, $dd, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
            .byte $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $dd, $dd
            .byte $20, $9e, $d2, $c5, $d4, $d5, $d2, $ce, $9a, $20, $20, $20, $20, $20, $dd, $20
            .fill 24, $20
            .byte $dd, $dd, $20, $9e, $d3, $d4, $cf, $d0, $9a, $20, $20, $20, $20, $20, $20, $20
            .byte $dd, $5a, $55, $52, $55, $45, $43, $4b, $20, $5a, $55, $4d, $20, $cd, $45, $4e
            .byte $55, $45, $20, $20, $20, $20, $20, $20, $20, $20, $dd, $ad, $c0, $c0, $c0, $c0
            .byte $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $b1, $c0, $c0, $c0, $c0, $c0, $c0, $c0
            .fill 18, $c0
            .byte $bd, $00

; |
; |┌{weiss}Spuren{normal}───────────┬───────┬──────┬─────┐
; |│Zone1            │Zone2  │Zone3 │Zone4│
; |│         11111111│1122222│222223│33333│
; |│12345678901234567│8901234│567890│12345│
; |│                 │       │      │     │
; |├─────────────────┴───────┴──────┴─────┤
t_karte     .byte $0d, $b0, $05, $d3, $50, $55, $52, $45, $4e, $9a, $c0, $c0, $c0, $c0, $c0, $c0
            .byte $c0, $c0, $c0, $c0, $c0, $b2, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $b2, $c0, $c0
            .byte $c0, $c0, $c0, $c0, $b2, $c0, $c0, $c0, $c0, $c0, $ae, $dd, $da, $4f, $4e, $45
            .byte $31, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $dd, $da, $4f
            .byte $4e, $45, $32, $20, $20, $dd, $da, $4f, $4e, $45, $33, $20, $dd, $da, $4f, $4e
            .byte $45, $34, $dd, $dd, $20, $20, $20, $20, $20, $20, $20, $20, $20, $31, $31, $31
            .byte $31, $31, $31, $31, $31, $dd, $31, $31, $32, $32, $32, $32, $32, $dd, $32, $32
            .byte $32, $32, $32, $33, $dd, $33, $33, $33, $33, $33, $dd, $dd, $31, $32, $33, $34
            .byte $35, $36, $37, $38, $39, $30, $31, $32, $33, $34, $35, $36, $37, $dd, $38, $39
            .byte $30, $31, $32, $33, $34, $dd, $35, $36, $37, $38, $39, $30, $dd, $31, $32, $33
            .byte $34, $35, $dd, $dd, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
            .byte $20, $20, $20, $20, $20, $dd, $20, $20, $20, $20, $20, $20, $20, $dd, $20, $20
            .byte $20, $20, $20, $20, $dd, $20, $20, $20, $20, $20, $dd, $ab, $c0, $c0, $c0, $c0
            .byte $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $b1, $c0, $c0
            .byte $c0, $c0, $c0, $c0, $c0, $b1, $c0, $c0, $c0, $c0, $c0, $c0, $b1, $c0, $c0, $c0
            .byte $c0, $c0, $b3, $00

; |│.offen {weiss}*{normal}läuft {gruen}+{normal}gut {gelb}-{normal}unlesbar {rot}X{normal}Fehler │
; |├────────────┬──────────────────────┬──┤
; |│Abgleich    │                      │  │
; |├────────────┴──────────────────────┴──┤
; |│                                      │
; |│                                      │
; |│                                      │
; |├────────────┬──────────────────────┬──┤
; |│ Lesen      │                      │  │
; |│ Umwandeln  │                      │  │
; |│ Schreiben  │                      │  │
; |│ GEOS-Test  │                      │  │
; |│ Vergleichen│                      │  │
; |└────────────┴──────────────────────┴──┘
t_frame2    .byte $dd, $2e, $4f, $46, $46, $45, $4e, $20, $05, $2a, $9a, $4c, $41, $45, $55, $46
            .byte $54, $20, $99, $2b, $9a, $47, $55, $54, $20, $9e, $2d, $9a, $55, $4e, $4c, $45
            .byte $53, $42, $41, $52, $20, $96, $d8, $9a, $c6, $45, $48, $4c, $45, $52, $20, $dd
            .byte $ab, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $b2, $c0, $c0
            .fill 20, $c0
            .byte $b2, $c0, $c0, $b3, $dd, $c1, $42, $47, $4c, $45, $49, $43, $48, $20, $20, $20
            .byte $20, $dd, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
            .byte $20, $20, $20, $20, $20, $20, $20, $20, $dd, $20, $20, $dd, $ab, $c0, $c0, $c0
            .byte $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $b1, $c0, $c0, $c0, $c0, $c0, $c0
            .byte $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0
            .byte $b1, $c0, $c0, $b3, $dd, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
            .fill 27, $20
            .byte $dd, $dd, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
            .fill 24, $20
            .byte $dd, $dd, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
            .fill 24, $20
            .byte $dd, $ab, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $b2, $c0
            .fill 21, $c0
            .byte $b2, $c0, $c0, $b3, $dd, $20, $cc, $45, $53, $45, $4e, $20, $20, $20, $20, $20
            .byte $20, $dd, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
            .byte $20, $20, $20, $20, $20, $20, $20, $20, $dd, $20, $20, $dd, $dd, $20, $d5, $4d
            .byte $57, $41, $4e, $44, $45, $4c, $4e, $20, $20, $dd, $20, $20, $20, $20, $20, $20
            .byte $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
            .byte $dd, $20, $20, $dd, $dd, $20, $d3, $43, $48, $52, $45, $49, $42, $45, $4e, $20
            .byte $20, $dd, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
            .byte $20, $20, $20, $20, $20, $20, $20, $20, $dd, $20, $20, $dd, $dd, $20, $c7, $c5
            .byte $cf, $d3, $2d, $d4, $45, $53, $54, $20, $20, $dd, $20, $20, $20, $20, $20, $20
            .byte $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
            .byte $dd, $20, $20, $dd, $dd, $20, $d6, $45, $52, $47, $4c, $45, $49, $43, $48, $45
            .byte $4e, $dd, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20, $20
            .byte $20, $20, $20, $20, $20, $20, $20, $20, $dd, $20, $20, $dd, $ad, $c0, $c0, $c0
            .byte $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $b1, $c0, $c0, $c0, $c0, $c0, $c0
            .byte $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0
            .byte $b1, $c0, $c0, $bd, $00

; |├{weiss}Abgleich{normal}──────────────────────────────┤
; |│Lage -4 -3 -2 -1  0 +1 +2 +3 +4       │
; |│Zone1 -  -  -  -  -  -  -  -  -    -  │
; |│Zone2 -  -  -  -  -  -  -  -  -    -  │
; |│Zone3 -  -  -  -  -  -  -  -  -    -  │
; |│Zone4 -  -  -  -  -  -  -  -  -    -  │
t_tab       .byte $ab, $05, $c1, $42, $47, $4c, $45, $49, $43, $48, $9a, $c0, $c0, $c0, $c0, $c0
            .fill 25, $c0
            .byte $b3, $dd, $cc, $41, $47, $45, $20, $2d, $34, $20, $2d, $33, $20, $2d, $32, $20
            .byte $2d, $31, $20, $20, $30, $20, $2b, $31, $20, $2b, $32, $20, $2b, $33, $20, $2b
            .byte $34, $20, $20, $20, $20, $20, $20, $20, $dd, $dd, $da, $4f, $4e, $45, $31, $20
            .byte $2d, $20, $20, $2d, $20, $20, $2d, $20, $20, $2d, $20, $20, $2d, $20, $20, $2d
            .byte $20, $20, $2d, $20, $20, $2d, $20, $20, $2d, $20, $20, $20, $20, $2d, $20, $20
            .byte $dd, $dd, $da, $4f, $4e, $45, $32, $20, $2d, $20, $20, $2d, $20, $20, $2d, $20
            .byte $20, $2d, $20, $20, $2d, $20, $20, $2d, $20, $20, $2d, $20, $20, $2d, $20, $20
            .byte $2d, $20, $20, $20, $20, $2d, $20, $20, $dd, $dd, $da, $4f, $4e, $45, $33, $20
            .byte $2d, $20, $20, $2d, $20, $20, $2d, $20, $20, $2d, $20, $20, $2d, $20, $20, $2d
            .byte $20, $20, $2d, $20, $20, $2d, $20, $20, $2d, $20, $20, $20, $20, $2d, $20, $20
            .byte $dd, $dd, $da, $4f, $4e, $45, $34, $20, $2d, $20, $20, $2d, $20, $20, $2d, $20
            .byte $20, $2d, $20, $20, $2d, $20, $20, $2d, $20, $20, $2d, $20, $20, $2d, $20, $20
            .byte $2d, $20, $20, $20, $20, $2d, $20, $20, $dd, $00

; |   {rot}FEHLER: Laufwerkstakt nicht 1 MHz
; |   {normal}Anderes DOS einstellen
t_eclk      .byte $20, $20, $20, $96, $c6, $c5, $c8, $cc, $c5, $d2, $3a, $20, $cc, $41, $55, $46
            .byte $57, $45, $52, $4b, $53, $54, $41, $4b, $54, $20, $4e, $49, $43, $48, $54, $20
            .byte $31, $20, $cd, $c8, $5a, $0d, $20, $20, $20, $9a, $c1, $4e, $44, $45, $52, $45
            .byte $53, $20, $c4, $cf, $d3, $20, $45, $49, $4e, $53, $54, $45, $4c, $4c, $45, $4e
            .byte $0d, $00

; |   {rot}FEHLER: Laufwerk antwortet nicht
; |   {normal}Aus- und einschalten
t_enoans    .byte $20, $20, $20, $96, $c6, $c5, $c8, $cc, $c5, $d2, $3a, $20, $cc, $41, $55, $46
            .byte $57, $45, $52, $4b, $20, $41, $4e, $54, $57, $4f, $52, $54, $45, $54, $20, $4e
            .byte $49, $43, $48, $54, $0d, $20, $20, $20, $9a, $c1, $55, $53, $2d, $20, $55, $4e
            .byte $44, $20, $45, $49, $4e, $53, $43, $48, $41, $4c, $54, $45, $4e, $0d, $00
rti_        .byte $40
            .fill 1726, $00
            .include "abgleich.asm"
            .logical $f500                  ; dorthin kopiert das Programm die Texte

; |{clr}
t_clr       .byte $0e, $93, $00

; |{home}{weiss}GEOS GAP REPAIR V0.96 by ZAK256{normal}
; |{rot}Nur mit einer Kopie arbeiten!{normal}
; |
; |- liest nur die Sektordaten
; |- schreibt jede Spur in einem Durchgang
; |  und fügt die GEOS-Lückendaten hinzu
; |
; |{weiss}Was möchtest du reparieren?{normal}
; |
; | {gelb}F1{normal}  GEOS-Systemdiskette (nur Spur 21)
; |
; | {gelb}F3{normal}  alle 35 Spuren
; |
; | {gelb}F5{normal}  Spuren selbst auswählen
; |
; | {gelb}F7{normal}  Versuche bei Fehlern:
t_menu      .byte $13, $05, $c7, $c5, $cf, $d3, $20, $c7, $c1, $d0, $20, $d2, $c5, $d0, $c1, $c9
            .byte $d2, $20, $d6, $30, $2e, $39, $36, $20, $42, $59, $20, $da, $c1, $cb, $32, $35
            .byte $36, $9a, $0d, $96, $ce, $55, $52, $20, $4d, $49, $54, $20, $45, $49, $4e, $45
            .byte $52, $20, $cb, $4f, $50, $49, $45, $20, $41, $52, $42, $45, $49, $54, $45, $4e
            .byte $21, $9a, $0d, $0d, $2d, $20, $4c, $49, $45, $53, $54, $20, $4e, $55, $52, $20
            .byte $44, $49, $45, $20, $d3, $45, $4b, $54, $4f, $52, $44, $41, $54, $45, $4e, $0d
            .byte $2d, $20, $53, $43, $48, $52, $45, $49, $42, $54, $20, $4a, $45, $44, $45, $20
            .byte $d3, $50, $55, $52, $20, $49, $4e, $20, $45, $49, $4e, $45, $4d, $20, $c4, $55
            .byte $52, $43, $48, $47, $41, $4e, $47, $0d, $20, $20, $55, $4e, $44, $20, $46, $55
            .byte $45, $47, $54, $20, $44, $49, $45, $20, $c7, $c5, $cf, $d3, $2d, $cc, $55, $45
            .byte $43, $4b, $45, $4e, $44, $41, $54, $45, $4e, $20, $48, $49, $4e, $5a, $55, $0d
            .byte $0d, $05, $d7, $41, $53, $20, $4d, $4f, $45, $43, $48, $54, $45, $53, $54, $20
            .byte $44, $55, $20, $52, $45, $50, $41, $52, $49, $45, $52, $45, $4e, $3f, $9a, $0d
            .byte $0d, $20, $9e, $c6, $31, $9a, $20, $20, $c7, $c5, $cf, $d3, $2d, $d3, $59, $53
            .byte $54, $45, $4d, $44, $49, $53, $4b, $45, $54, $54, $45, $20, $28, $4e, $55, $52
            .byte $20, $d3, $50, $55, $52, $20, $32, $31, $29, $0d, $0d, $20, $9e, $c6, $33, $9a
            .byte $20, $20, $41, $4c, $4c, $45, $20, $33, $35, $20, $d3, $50, $55, $52, $45, $4e
            .byte $0d, $0d, $20, $9e, $c6, $35, $9a, $20, $20, $d3, $50, $55, $52, $45, $4e, $20
            .byte $53, $45, $4c, $42, $53, $54, $20, $41, $55, $53, $57, $41, $45, $48, $4c, $45
            .byte $4e, $0d, $0d, $20, $9e, $c6, $37, $9a, $20, $20, $d6, $45, $52, $53, $55, $43
            .byte $48, $45, $20, $42, $45, $49, $20, $c6, $45, $48, $4c, $45, $52, $4e, $3a, $20
            .byte $00

; |
; |
; | STOP = Ende
; |
; |
; |{gelb}       Das Programm wurde mit KI-
; |   Hilfe (Claude Opus 5.6) erstellt!{normal}
t_menu2     .byte $0d, $0d, $20, $d3, $d4, $cf, $d0, $20, $3d, $20, $c5, $4e, $44, $45, $0d, $0d
            .byte $0d, $9e, $20, $20, $20, $20, $20, $20, $20, $c4, $41, $53, $20, $d0, $52, $4f
            .byte $47, $52, $41, $4d, $4d, $20, $57, $55, $52, $44, $45, $20, $4d, $49, $54, $20
            .byte $cb, $c9, $2d, $0d, $20, $20, $20, $c8, $49, $4c, $46, $45, $20, $28, $c3, $4c
            .byte $41, $55, $44, $45, $20, $cf, $50, $55, $53, $20, $35, $2e, $36, $29, $20, $45
            .byte $52, $53, $54, $45, $4c, $4c, $54, $21, $9a, $00

; |Spuren wählen
t_wtitel    .byte $d3, $50, $55, $52, $45, $4e, $20, $57, $41, $45, $48, $4c, $45, $4e, $00

; |nicht gewählt
t_wnein     .byte $4e, $49, $43, $48, $54, $20, $47, $45, $57, $41, $45, $48, $4c, $54, $00

; |{weiss}wird bearbeitet{normal}
t_wja       .byte $05, $57, $49, $52, $44, $20, $42, $45, $41, $52, $42, $45, $49, $54, $45, $54
            .byte $9a, $00

; |,
t_wsect     .byte $2c, $20, $00

; | Takte/Byte
t_wtakt     .byte $20, $d4, $41, $4b, $54, $45, $2f, $c2, $59, $54, $45, $00

; | min
t_wmin      .byte $20, $4d, $49, $4e, $00

; |Spur
t_wspur     .byte $d3, $50, $55, $52, $20, $00

; | auswählen
t_wan       .byte $20, $41, $55, $53, $57, $41, $45, $48, $4c, $45, $4e, $00

; | wieder abwählen
t_waus      .byte $20, $57, $49, $45, $44, $45, $52, $20, $41, $42, $57, $41, $45, $48, $4c, $45
            .byte $4e, $00

; |{gelb}erst eine Spur auswählen{normal}
t_wleer     .byte $9e, $45, $52, $53, $54, $20, $45, $49, $4e, $45, $20, $d3, $50, $55, $52, $20
            .byte $41, $55, $53, $57, $41, $45, $48, $4c, $45, $4e, $9a, $00

; |weiter mit
t_wweiter   .byte $57, $45, $49, $54, $45, $52, $20, $4d, $49, $54, $20, $00

; |{weiss}GEOS GAP REPAIR V0.96{normal}
t_head      .byte $05, $c7, $c5, $cf, $d3, $20, $c7, $c1, $d0, $20, $d2, $c5, $d0, $c1, $c9, $d2
            .byte $20, $d6, $30, $2e, $39, $36, $9a, $0d, $00

; |{gruen} gut{normal}
t_gut       .byte $99, $20, $47, $55, $54, $9a, $00

; |   x
t_x         .byte $20, $20, $20, $58, $00

; |Daten in GCR-Format
t_gcr       .byte $c4, $41, $54, $45, $4e, $20, $49, $4e, $20, $c7, $c3, $d2, $2d, $c6, $4f, $52
            .byte $4d, $41, $54, $00

; |{gruen}ok{normal}
t_done      .byte $99, $4f, $4b, $9a, $0d, $00

; |in einem Durchgang
t_one       .byte $49, $4e, $20, $45, $49, $4e, $45, $4d, $20, $c4, $55, $52, $43, $48, $47, $41
            .byte $4e, $47, $00

; | von
t_of1       .byte $20, $56, $4f, $4e, $20, $00

; | Lücken
t_of2       .byte $20, $cc, $55, $45, $43, $4b, $45, $4e, $00

; |   RETURN = Menü
t_tomenu    .byte $20, $20, $20, $d2, $c5, $d4, $d5, $d2, $ce, $20, $3d, $20, $cd, $45, $4e, $55
            .byte $45, $00

; |
; |
; |Abgebrochen.
t_stop      .byte $0d, $0d, $c1, $42, $47, $45, $42, $52, $4f, $43, $48, $45, $4e, $2e, $0d, $00

; |
; |Laufwerk 8 wird geprüft ...
t_test      .byte $0d, $cc, $41, $55, $46, $57, $45, $52, $4b, $20, $38, $20, $57, $49, $52, $44
            .byte $20, $47, $45, $50, $52, $55, $45, $46, $54, $20, $2e, $2e, $2e, $00

; |
; |RETURN = nochmal, STOP = Menü
t_dhalt     .byte $0d, $d2, $c5, $d4, $d5, $d2, $ce, $20, $3d, $20, $4e, $4f, $43, $48, $4d, $41
            .byte $4c, $2c, $20, $d3, $d4, $cf, $d0, $20, $3d, $20, $cd, $45, $4e, $55, $45, $0d
            .byte $00

; |
; |{weiss}KOPIE einlegen{normal}, {gelb}nie das Original!{normal}
; |Sie wird neu beschrieben.
; |
t_ask       .byte $0d, $05, $cb, $cf, $d0, $c9, $c5, $20, $45, $49, $4e, $4c, $45, $47, $45, $4e
            .byte $9a, $2c, $20, $9e, $4e, $49, $45, $20, $44, $41, $53, $20, $cf, $52, $49, $47
            .byte $49, $4e, $41, $4c, $21, $9a, $0d, $d3, $49, $45, $20, $57, $49, $52, $44, $20
            .byte $4e, $45, $55, $20, $42, $45, $53, $43, $48, $52, $49, $45, $42, $45, $4e, $2e
            .byte $0d, $0d, $00

; |, etwa
t_ask2      .byte $2c, $20, $45, $54, $57, $41, $20, $00

; | min
; |
; |RETURN = Start, STOP = Menü
t_ask3      .byte $20, $4d, $49, $4e, $0d, $0d, $d2, $c5, $d4, $d5, $d2, $ce, $20, $3d, $20, $d3
            .byte $54, $41, $52, $54, $2c, $20, $d3, $d4, $cf, $d0, $20, $3d, $20, $cd, $45, $4e
            .byte $55, $45, $0d, $00

; |{home}{weiss}GEOS GAP REPAIR V0.96{normal}
t_frame     .byte $13, $05, $c7, $c5, $cf, $d3, $20, $c7, $c1, $d0, $20, $d2, $c5, $d0, $c1, $c9
            .byte $d2, $20, $d6, $30, $2e, $39, $36, $9a, $20, $20, $20, $00

; | Spur
t_spur1     .byte $20, $d3, $50, $55, $52, $00

; |en
t_en        .byte $45, $4e, $00

; |└──────────────────────────────────────┘
t_close     .byte $ad, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0
            .fill 23, $c0
            .byte $bd, $00

; |{gruen}  gut {normal}
t_vgut      .byte $99, $20, $20, $47, $55, $54, $20, $9a, $00

; |{gelb} knapp{normal}
t_vknapp    .byte $9e, $20, $4b, $4e, $41, $50, $50, $9a, $00

; |{rot}Fehler{normal}
t_vfehler   .byte $96, $c6, $45, $48, $4c, $45, $52, $9a, $00

; |{gelb}Zone
t_zone      .byte $9e, $da, $4f, $4e, $45, $20, $00

; |läuft ...
t_calrun    .byte $4c, $41, $45, $55, $46, $54, $20, $2e, $2e, $2e, $00

; |{rot}Übertragung unsicher{normal}
t_calbad    .byte $96, $d5, $45, $42, $45, $52, $54, $52, $41, $47, $55, $4e, $47, $20, $55, $4e
            .byte $53, $49, $43, $48, $45, $52, $9a, $00

; |Verbindung gut bei
t_good2     .byte $d6, $45, $52, $42, $49, $4e, $44, $55, $4e, $47, $20, $47, $55, $54, $20, $42
            .byte $45, $49, $00

; |Verbindung {gelb}knapp{normal},
t_weak2     .byte $d6, $45, $52, $42, $49, $4e, $44, $55, $4e, $47, $20, $9e, $4b, $4e, $41, $50
            .byte $50, $9a, $2c, $00

; |Lage-4  -3  -2  -1   0  +1  +2  +3  +4
t_lage2     .byte $cc, $41, $47, $45, $2d, $34, $20, $20, $2d, $33, $20, $20, $2d, $32, $20, $20
            .byte $2d, $31, $20, $20, $20, $30, $20, $20, $2b, $31, $20, $20, $2b, $32, $20, $20
            .byte $2b, $33, $20, $20, $2b, $34, $00

; |{gelb}Spur
t_spur      .byte $9e, $d3, $50, $55, $52, $20, $00

; |{normal}──
t_gap       .byte $9a, $c0, $c0, $00

; |───────────────
t_line15    .byte $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $c0, $00

; |Versuch
t_try       .byte $d6, $45, $52, $53, $55, $43, $48, $20, $00

; | Sektoren,
t_sectors   .byte $20, $d3, $45, $4b, $54, $4f, $52, $45, $4e, $2c, $00

; | Takte/Byte,
t_cycles    .byte $20, $d4, $41, $4b, $54, $45, $2f, $c2, $59, $54, $45, $2c, $00

; |Schnelllader
t_fast      .byte $d3, $43, $48, $4e, $45, $4c, $4c, $4c, $41, $44, $45, $52, $00

; |DOS-Lader
t_dos       .byte $c4, $cf, $d3, $2d, $cc, $41, $44, $45, $52, $20, $20, $20, $00

; |STOP = anhalten     noch etwa
t_help      .byte $d3, $d4, $cf, $d0, $20, $3d, $20, $41, $4e, $48, $41, $4c, $54, $45, $4e, $20
            .byte $20, $20, $20, $20, $4e, $4f, $43, $48, $20, $45, $54, $57, $41, $20, $00

; | min
t_minutes   .byte $20, $4d, $49, $4e, $20, $00

; |{gelb}Halt nach dieser Spur ...{normal}
t_stopping  .byte $9e, $c8, $41, $4c, $54, $20, $4e, $41, $43, $48, $20, $44, $49, $45, $53, $45
            .byte $52, $20, $d3, $50, $55, $52, $20, $2e, $2e, $2e, $9a, $20, $20, $20, $20, $20
            .byte $20, $20, $20, $20, $20, $20, $20, $00

; |   RETURN = nochmal, STOP = Ende
t_halt      .byte $20, $20, $20, $d2, $c5, $d4, $d5, $d2, $ce, $20, $3d, $20, $4e, $4f, $43, $48
            .byte $4d, $41, $4c, $2c, $20, $d3, $d4, $cf, $d0, $20, $3d, $20, $c5, $4e, $44, $45
            .byte $00

; |{weiss}Fertig{normal}
t_finished  .byte $05, $c6, $45, $52, $54, $49, $47, $9a, $0d, $00

; |{gelb}Angehalten{normal}
t_halted    .byte $9e, $c1, $4e, $47, $45, $48, $41, $4c, $54, $45, $4e, $9a, $0d, $00

; | repariert
t_cgood     .byte $20, $52, $45, $50, $41, $52, $49, $45, $52, $54, $0d, $00

; | noch offen
t_copen     .byte $20, $4e, $4f, $43, $48, $20, $4f, $46, $46, $45, $4e, $0d, $00

; |Unlesbar, nicht verändert:
t_cskip     .byte $d5, $4e, $4c, $45, $53, $42, $41, $52, $2c, $20, $4e, $49, $43, $48, $54, $20
            .byte $56, $45, $52, $41, $45, $4e, $44, $45, $52, $54, $3a, $00

; |{rot}FEHLER, Spur beschädigt:{normal}
t_cbad      .byte $96, $c6, $c5, $c8, $cc, $c5, $d2, $2c, $20, $d3, $50, $55, $52, $20, $42, $45
            .byte $53, $43, $48, $41, $45, $44, $49, $47, $54, $3a, $9a, $00

; |{gelb}Bitte eine neue Kopie verwenden{normal}
t_cbad2     .byte $9e, $c2, $49, $54, $54, $45, $20, $45, $49, $4e, $45, $20, $4e, $45, $55, $45
            .byte $20, $cb, $4f, $50, $49, $45, $20, $56, $45, $52, $57, $45, $4e, $44, $45, $4e
            .byte $9a, $0d, $00

; |   {rot}FEHLER: Spur nicht lesbar{normal}
; |   Diskette und Laufwerk 8 prüfen
t_esource   .byte $20, $20, $20, $96, $c6, $c5, $c8, $cc, $c5, $d2, $3a, $20, $d3, $50, $55, $52
            .byte $20, $4e, $49, $43, $48, $54, $20, $4c, $45, $53, $42, $41, $52, $9a, $0d, $20
            .byte $20, $20, $c4, $49, $53, $4b, $45, $54, $54, $45, $20, $55, $4e, $44, $20, $cc
            .byte $41, $55, $46, $57, $45, $52, $4b, $20, $38, $20, $50, $52, $55, $45, $46, $45
            .byte $4e, $0d, $00

; |   {rot}FEHLER: Übertragung zu unsicher{normal}
; |   Es wurde nichts geschrieben
t_ecal      .byte $20, $20, $20, $96, $c6, $c5, $c8, $cc, $c5, $d2, $3a, $20, $d5, $45, $42, $45
            .byte $52, $54, $52, $41, $47, $55, $4e, $47, $20, $5a, $55, $20, $55, $4e, $53, $49
            .byte $43, $48, $45, $52, $9a, $0d, $20, $20, $20, $c5, $53, $20, $57, $55, $52, $44
            .byte $45, $20, $4e, $49, $43, $48, $54, $53, $20, $47, $45, $53, $43, $48, $52, $49
            .byte $45, $42, $45, $4e, $0d, $00

; |   {rot}FEHLER: Nichts geschrieben{normal}
; |   Schreibschutz oder Diskette prüfen
t_edisk     .byte $20, $20, $20, $96, $c6, $c5, $c8, $cc, $c5, $d2, $3a, $20, $ce, $49, $43, $48
            .byte $54, $53, $20, $47, $45, $53, $43, $48, $52, $49, $45, $42, $45, $4e, $9a, $0d
            .byte $20, $20, $20, $d3, $43, $48, $52, $45, $49, $42, $53, $43, $48, $55, $54, $5a
            .byte $20, $4f, $44, $45, $52, $20, $c4, $49, $53, $4b, $45, $54, $54, $45, $20, $50
            .byte $52, $55, $45, $46, $45, $4e, $0d, $00

; |   {rot}FEHLER: Spur ist unvollständig{normal}
; |   Sie muss neu geschrieben werden
t_etimeout  .byte $20, $20, $20, $96, $c6, $c5, $c8, $cc, $c5, $d2, $3a, $20, $d3, $50, $55, $52
            .byte $20, $49, $53, $54, $20, $55, $4e, $56, $4f, $4c, $4c, $53, $54, $41, $45, $4e
            .byte $44, $49, $47, $9a, $0d, $20, $20, $20, $d3, $49, $45, $20, $4d, $55, $53, $53
            .byte $20, $4e, $45, $55, $20, $47, $45, $53, $43, $48, $52, $49, $45, $42, $45, $4e
            .byte $20, $57, $45, $52, $44, $45, $4e, $0d, $00

; |   {rot}FEHLER: Lücken falsch{normal}
; |   Die Spur muss neu geschrieben werden
t_egeos     .byte $20, $20, $20, $96, $c6, $c5, $c8, $cc, $c5, $d2, $3a, $20, $cc, $55, $45, $43
            .byte $4b, $45, $4e, $20, $46, $41, $4c, $53, $43, $48, $9a, $0d, $20, $20, $20, $c4
            .byte $49, $45, $20, $d3, $50, $55, $52, $20, $4d, $55, $53, $53, $20, $4e, $45, $55
            .byte $20, $47, $45, $53, $43, $48, $52, $49, $45, $42, $45, $4e, $20, $57, $45, $52
            .byte $44, $45, $4e, $0d, $00

; |   {rot}FEHLER: Daten stimmen nicht{normal}
; |   Die Spur muss neu geschrieben werden
t_edata     .byte $20, $20, $20, $96, $c6, $c5, $c8, $cc, $c5, $d2, $3a, $20, $c4, $41, $54, $45
            .byte $4e, $20, $53, $54, $49, $4d, $4d, $45, $4e, $20, $4e, $49, $43, $48, $54, $9a
            .byte $0d, $20, $20, $20, $c4, $49, $45, $20, $d3, $50, $55, $52, $20, $4d, $55, $53
            .byte $53, $20, $4e, $45, $55, $20, $47, $45, $53, $43, $48, $52, $49, $45, $42, $45
            .byte $4e, $20, $57, $45, $52, $44, $45, $4e, $0d, $00
            .fill 945, 0
            .word rti_, rti_, rti_          ; NMI, Reset, IRQ, waehrend das KERNAL aus ist
            .here
            .logical $d000                  ; Laufwerkscode aller Zonen, liegt spaeter im RAM unter dem I/O-Bereich
zc0
            .include "floppy-schreiben-zone1.asm"
zc1
            .include "floppy-schreiben-zone2.asm"
zc2
            .include "floppy-schreiben-zone3.asm"
zc3
            .include "floppy-schreiben-zone4.asm"
            .fill 14, 0
            .here
            .bend
