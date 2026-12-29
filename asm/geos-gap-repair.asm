; C64: Hauptprogramm
;
; GEOS GAP REPAIR V0.95
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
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
            cpx #$05                        ; 0888  2
            bne k0                          ; 088a  2/3
            jsr blink                       ; 088c  6
k0          jsr $ffe1                       ; 088f  6    STOP
            beq k2                          ; 0892  2/3
            jsr $ffe4                       ; 0894  6    GETIN
            beq k1                          ; 0897  2/3
            cmp #$03                        ; 0899  2
            beq k2                          ; 089b  2/3
            cmp #$0d                        ; 089d  2
            beq k3                          ; 089f  2/3
            ldx $0d                         ; 08a1  3
            cpx #$04                        ; 08a3  2
            beq k4                          ; 08a5  2/3
            cpx #$05                        ; 08a7  2
            bne k1                          ; 08a9  2/3
            cmp #$20                        ; 08ab  2
            beq k3                          ; 08ad  2/3
            cmp #$1d                        ; 08af  2
            beq k3                          ; 08b1  2/3
            cmp #$9d                        ; 08b3  2
            beq k3                          ; 08b5  2/3
            bne k1                          ; 08b7  2/3
k4          cmp #$85                        ; 08b9  2
            bcc k1                          ; 08bb  2/3
            cmp #$89                        ; 08bd  2
            bcs k1                          ; 08bf  2/3
k3          clc                             ; 08c1  2
k5          tax                             ; 08c2  2
            lda #$00                        ; 08c3  2
            sta $02a7                       ; 08c5  4    STAGE
            sta $02                         ; 08c8  3
            txa                             ; 08ca  2
            rts                             ; 08cb  6
k2          sec                             ; 08cc  2
            bcs k5                          ; 08cd  2/3
open15      jsr $ffe7                       ; 08cf  6    CLALL
            lda #$00                        ; 08d2  2
            jsr $ffbd                       ; 08d4  6    SETNAM
            lda #$0f                        ; 08d7  2
            ldx #$08                        ; 08d9  2
            ldy #$0f                        ; 08db  2
            jsr $ffba                       ; 08dd  6    SETLFS
            jmp $ffc0                       ; 08e0  3    OPEN
send        sta $fb                         ; 08e3  3    blk length-prefixed commands from A/Y
            sty $fc                         ; 08e5  3
uc          ldx #$0f                        ; 08e7  2
            jsr $ffc9                       ; 08e9  6    CHKOUT
            bcs se                          ; 08ec  2/4
            ldy #$00                        ; 08ee  2
            lda ($fb),y                     ; 08f0  5/6
            sta $03                         ; 08f2  3
ub          iny                             ; 08f4  2
            sty $0d                         ; 08f5  3
            lda ($fb),y                     ; 08f7  5/6
            jsr $ffd2                       ; 08f9  6    CHROUT
            ldy $0d                         ; 08fc  3
            dec $03                         ; 08fe  5
            bne ub                          ; 0900  2/4
            jsr $ffcc                       ; 0902  6    CLRCHN
            ldy $0d                         ; 0905  3
            iny                             ; 0907  2
            tya                             ; 0908  2
            clc                             ; 0909  2
            adc $fb                         ; 090a  3
            sta $fb                         ; 090c  3
            bcc ud                          ; 090e  2/3
            inc $fc                         ; 0910  5
ud          dec $10                         ; 0912  5
            bne uc                          ; 0914  2/4
            clc                             ; 0916  2
se          rts                             ; 0917  6
mwsend      sta mwh+3                       ; 0918  4    Y mal 32 Byte ab (ptr) ins Laufwerk an Adresse X/A; Carry = Fehler
            stx mwh+4                       ; 091b  4
            sty $10                         ; 091e  3
mw0         ldx #$0f                        ; 0920  2
            jsr $ffc9                       ; 0922  6    CHKOUT
            bcs mw9                         ; 0925  2/3
            ldy #$00                        ; 0927  2
mw1         lda mwh,y                       ; 0929  4/5
            jsr $ffd2                       ; 092c  6    CHROUT
            iny                             ; 092f  2
            cpy #$06                        ; 0930  2
            bne mw1                         ; 0932  2/3
            ldy #$00                        ; 0934  2
mw2         lda ($fb),y                     ; 0936  5/6
            jsr $ffd2                       ; 0938  6    CHROUT
            iny                             ; 093b  2
            cpy #$20                        ; 093c  2
            bne mw2                         ; 093e  2/3
            jsr $ffcc                       ; 0940  6    CLRCHN
            lda $90                         ; 0943  3
            asl                             ; 0945  2
            bcs mw9                         ; 0946  2/3
            clc                             ; 0948  2
            lda $fb                         ; 0949  3
            adc #$20                        ; 094b  2
            sta $fb                         ; 094d  3
            bcc mw3                         ; 094f  2/3
            inc $fc                         ; 0951  5
mw3         clc                             ; 0953  2
            lda mwh+3                       ; 0954  4
            adc #$20                        ; 0957  2
            sta mwh+3                       ; 0959  4
            bcc mw4                         ; 095c  2/3
            inc mwh+4                       ; 095e  6
mw4         dec $10                         ; 0961  5
            bne mw0                         ; 0963  2/3
            clc                             ; 0965  2
mw9         rts                             ; 0966  6
mwh         .byte $4d, $2d, $57, $00, $00, $20
drvst       ldx #$0f                        ; 096d  2    drive status; carry set unless 00
            jsr $ffc6                       ; 096f  6    CHKIN
            bcs ds9                         ; 0972  2/3
            lda #$00                        ; 0974  2
            sta $0c                         ; 0976  3
            sta $03                         ; 0978  3
ds1         jsr $ffcf                       ; 097a  6    CHRIN
            ldx $03                         ; 097d  3
            cpx #$02                        ; 097f  2
            bcs ds2                         ; 0981  2/3
            eor #$30                        ; 0983  2
            ora $0c                         ; 0985  3
            sta $0c                         ; 0987  3
            lda $90                         ; 0989  3    nothing readable: no drive
            bne ds8                         ; 098b  2/3
            inc $03                         ; 098d  5
            bne ds1                         ; 098f  2/3
ds2         lda $90                         ; 0991  3
            beq ds1                         ; 0993  2/3
            jsr $ffcc                       ; 0995  6    CLRCHN
            lda $0c                         ; 0998  3
            cmp #$01                        ; 099a  2
            rts                             ; 099c  6
ds8         jsr $ffcc                       ; 099d  6    CLRCHN
            sec                             ; 09a0  2
ds9         rts                             ; 09a1  6
; Read track 21 with the normal DOS. grp = 0: store at RAW, else compare. Carry set = read
; error; bits = number of different bytes (saturated)
rddos       lda $02a8                       ; 09a2  4    SPUR
            ldx #$30                        ; 09a5  2
rt0         cmp #$0a                        ; 09a7  2
            bcc rt                          ; 09a9  2/3
            sbc #$0a                        ; 09ab  2
            inx                             ; 09ad  2
            bne rt0                         ; 09ae  2/3
rt          stx u1+8                        ; 09b0  4
            ora #$30                        ; 09b3  2
            sta u1+9                        ; 09b5  4
            lda #$00                        ; 09b8  2
            sta $08                         ; 09ba  3
            sta $04                         ; 09bc  3
            sta $07                         ; 09be  3
            sta $90                         ; 09c0  3
            lda #$45                        ; 09c2  2    nicht 0: Laufwerk oder Diskette fehlt
            sta $09                         ; 09c4  3
            sta $02b3                       ; 09c6  4    RDERR
            jsr open15                      ; 09c9  6
            bcs rde                         ; 09cc  2/4
            lda #$02                        ; 09ce  2
            sta $10                         ; 09d0  3
            lda #<init                      ; 09d2  2
            ldy #>init                      ; 09d4  2
            jsr send                        ; 09d6  6
            bcs rde                         ; 09d9  2/4
            jsr drvst                       ; 09db  6
            bcs rde                         ; 09de  2/4
            lda #$00                        ; 09e0  2
            sta $02b3                       ; 09e2  4    RDERR
            lda #$01                        ; 09e5  2
            ldx #<hash                      ; 09e7  2
            ldy #>hash                      ; 09e9  2
            jsr $ffbd                       ; 09eb  6    SETNAM
            lda #$02                        ; 09ee  2
            ldx #$08                        ; 09f0  2
            ldy #$02                        ; 09f2  2
            jsr $ffba                       ; 09f4  6    SETLFS
            jsr $ffc0                       ; 09f7  6    OPEN
            bcs rde                         ; 09fa  2/4
ri1         lda $04                         ; 09fc  3
            ldx #$30                        ; 09fe  2
ri0         cmp #$0a                        ; 0a00  2
            bcc ri2                         ; 0a02  2/3
            sbc #$0a                        ; 0a04  2
            inx                             ; 0a06  2
            bne ri0                         ; 0a07  2/3
ri2         stx u1+11                       ; 0a09  4
            ora #$30                        ; 0a0c  2
            sta u1+12                       ; 0a0e  4
            lda #$01                        ; 0a11  2
            sta $10                         ; 0a13  3
            lda #<u1                        ; 0a15  2
            ldy #>u1                        ; 0a17  2
            jsr send                        ; 0a19  6
            bcs rde                         ; 0a1c  2/3
            jsr drvst                       ; 0a1e  6
            bcs rde                         ; 0a21  2/3
            lda #$01                        ; 0a23  2
            sta $10                         ; 0a25  3
            lda #<bp                        ; 0a27  2
            ldy #>bp                        ; 0a29  2
            jsr send                        ; 0a2b  6
            ldx #$02                        ; 0a2e  2
            jsr $ffc6                       ; 0a30  6    CHKIN
            bcc rdok                        ; 0a33  2/3
rde         jsr shut                        ; 0a35  6
            sec                             ; 0a38  2
            rts                             ; 0a39  6
rdok        lda #$00                        ; 0a3a  2
            sta $0d                         ; 0a3c  3
ri3         jsr $ffcf                       ; 0a3e  6    CHRIN
            ldy $0d                         ; 0a41  3
            ldx $0e                         ; 0a43  3
            bne ri4                         ; 0a45  2/3
            sta ($08),y                     ; 0a47  6    Z still set from LDX
            beq ri5                         ; 0a49  2/3
ri4         cmp ($08),y                     ; 0a4b  5/6
            beq ri5                         ; 0a4d  2/3
            inc $07                         ; 0a4f  5
            bne ri5                         ; 0a51  2/3
            dec $07                         ; 0a53  5
ri5         inc $0d                         ; 0a55  5
            bne ri3                         ; 0a57  2/3
            jsr $ffcc                       ; 0a59  6    CLRCHN
            jsr dot                         ; 0a5c  6
            inc $09                         ; 0a5f  5
            inc $04                         ; 0a61  5
            lda $04                         ; 0a63  3
            cmp zsect                       ; 0a65  4
            bne ri1                         ; 0a68  2/4
fill21
ri6         lda $04                         ; 0a6a  3    auf 21 Stellen auffuellen
            cmp #$15                        ; 0a6c  2
            beq ri7                         ; 0a6e  2/3
            lda #$20                        ; 0a70  2
            jsr out                         ; 0a72  6
            inc $04                         ; 0a75  5
            bne ri6                         ; 0a77  2/3
ri7         jsr shut                        ; 0a79  6
            clc                             ; 0a7c  2
            rts                             ; 0a7d  6
rdtrk       lda $02ba                       ; 0a7e  4    LFAIL
            cmp #$02                        ; 0a81  2
            bcc rt1                         ; 0a83  2/3
            jmp rddos                       ; 0a85  3
rt1         jsr lfast                       ; 0a88  6
            bcc rt9                         ; 0a8b  2/3
            lda $02b3                       ; 0a8d  4    RDERR
            bne rt8                         ; 0a90  2/3
            lda $0f                         ; 0a92  3    schon gezeigte Punkte zuruecknehmen
            beq rt3                         ; 0a94  2/3
rt2         lda #$9d                        ; 0a96  2
            jsr out                         ; 0a98  6
            dec $0f                         ; 0a9b  5
            bne rt2                         ; 0a9d  2/3
rt3         jsr rddos                       ; 0a9f  6
            bcs rt9                         ; 0aa2  2/3
            inc $02ba                       ; 0aa4  6    das DOS kann es, der Schnelllader nicht
            clc                             ; 0aa7  2
            rts                             ; 0aa8  6
rt8         sec                             ; 0aa9  2
rt9         rts                             ; 0aaa  6
lfast       tsx                             ; 0aab  2
            stx $02bb                       ; 0aac  4    LSP
            lda #$00                        ; 0aaf  2
            sta $0f                         ; 0ab1  3
            sta $07                         ; 0ab3  3
            sta $04                         ; 0ab5  3
            sta $08                         ; 0ab7  3
            sta $90                         ; 0ab9  3
            lda #$01                        ; 0abb  2
            sta $02b3                       ; 0abd  4    RDERR
            jsr open15                      ; 0ac0  6
            bcs lbad                        ; 0ac3  2/3
            lda #$02                        ; 0ac5  2
            sta $10                         ; 0ac7  3
            lda #<init                      ; 0ac9  2
            ldy #>init                      ; 0acb  2
            jsr send                        ; 0acd  6
            bcs lbad                        ; 0ad0  2/3
            jsr drvst                       ; 0ad2  6
            bcs lbad                        ; 0ad5  2/3
            lda #$00                        ; 0ad7  2
            sta $02b3                       ; 0ad9  4    RDERR
            lda #<lcode                     ; 0adc  2
            sta $fb                         ; 0ade  3
            lda #>lcode                     ; 0ae0  2
            sta $fc                         ; 0ae2  3
            lda #$00                        ; 0ae4  2
            ldx #$04                        ; 0ae6  2
            ldy #$0c                        ; 0ae8  2
            jsr mwsend                      ; 0aea  6
            bcs lbad                        ; 0aed  2/3
            lda #$01                        ; 0aef  2
            sta $10                         ; 0af1  3
            lda #<lme                       ; 0af3  2
            ldy #>lme                       ; 0af5  2
            jsr send                        ; 0af7  6
            bcc lgo                         ; 0afa  2/4
lbad        jsr shut                        ; 0afc  6
            sec                             ; 0aff  2
            rts                             ; 0b00  6
lgo         ldx #$04                        ; 0b01  2    das DOS gibt nach dem Befehl den Bus frei
            jsr ldelay                      ; 0b03  6
            ldx #$00                        ; 0b06  2
            stx $03                         ; 0b08  3
lr0         bit $dd00                       ; 0b0a  4    CIA 2: serielle Leitungen
            bpl lr0x                        ; 0b0d  2/3
            inx                             ; 0b0f  2
            bne lr0                         ; 0b10  2/3
            dec $03                         ; 0b12  5
            bne lr0                         ; 0b14  2/3
            jmp ldead                       ; 0b16  3
lr0x        lda #$17                        ; 0b19  2
            sta $dd00                       ; 0b1b  4    CIA 2: serielle Leitungen
lr1         bit $dd00                       ; 0b1e  4    CIA 2: serielle Leitungen
            bmi lr1x                        ; 0b21  2/3
            inx                             ; 0b23  2
            bne lr1                         ; 0b24  2/3
            dec $03                         ; 0b26  5
            bne lr1                         ; 0b28  2/3
            jmp ldead                       ; 0b2a  3
lr1x        lda #$07                        ; 0b2d  2
            sta $dd00                       ; 0b2f  4    CIA 2: serielle Leitungen
            lda $02a8                       ; 0b32  4    erstes Bit 1: die Floppy achtet vielleicht noch auf CLK
            sec                             ; 0b35  2
            rol                             ; 0b36  2
            jsr ltx                         ; 0b37  6
ls0         lda #$06                        ; 0b3a  2
            sta $10                         ; 0b3c  3
ls1         lda $04                         ; 0b3e  3
            clc                             ; 0b40  2
            adc #$45                        ; 0b41  2
            sta $09                         ; 0b43  3
            lda $04                         ; 0b45  3
            ldx $0e                         ; 0b47  3
            beq ls2                         ; 0b49  2/3
            ora #$40                        ; 0b4b  2
ls2         jsr lreq                        ; 0b4d  6    waehrend die Floppy liest
            ldx $0e                         ; 0b50  3
            beq ls3                         ; 0b52  2/3
            jsr lsum                        ; 0b54  6
ls3         jsr lstat                       ; 0b57  6
            cmp #$01                        ; 0b5a  2
            bne ls8                         ; 0b5c  2/3
            jsr lrx                         ; 0b5e  6
            sta $02bc                       ; 0b61  4    LSUMS
            jsr lrx                         ; 0b64  6
            sta $02bd                       ; 0b67  4
            jsr lrx                         ; 0b6a  6
            sta $02be                       ; 0b6d  4
            lda $0e                         ; 0b70  3
            bne ls5                         ; 0b72  2/3
            sta $0c                         ; 0b74  3
ls4         jsr lrx                         ; 0b76  6
            ldy $0c                         ; 0b79  3
            sta ($08),y                     ; 0b7b  6
            inc $0c                         ; 0b7d  5
            bne ls4                         ; 0b7f  2/3
            jsr lsum                        ; 0b81  6
ls5         lda $11                         ; 0b84  3
            cmp $02bc                       ; 0b86  4    LSUMS
            bne ls8                         ; 0b89  2/3
            lda $12                         ; 0b8b  3
            cmp $02bd                       ; 0b8d  4
            bne ls8                         ; 0b90  2/3
            lda $13                         ; 0b92  3
            cmp $02be                       ; 0b94  4
            bne ls8                         ; 0b97  2/3
ls6         jsr dot                         ; 0b99  6
            inc $0f                         ; 0b9c  5
            ldx zidx                        ; 0b9e  4
            lda $0e                         ; 0ba1  3
            beq lt0                         ; 0ba3  2/3
            inx                             ; 0ba5  2
            inx                             ; 0ba6  2
            inx                             ; 0ba7  2
            inx                             ; 0ba8  2
lt0         lda $04                         ; 0ba9  3
            clc                             ; 0bab  2
            adc lstep,x                     ; 0bac  4/5
            cmp zsect                       ; 0baf  4
            bcc lt1                         ; 0bb2  2/3
            sbc zsect                       ; 0bb4  4
lt1         sta $04                         ; 0bb7  3
            lda $0f                         ; 0bb9  3
            cmp zsect                       ; 0bbb  4
            beq lt2                         ; 0bbe  2/3
            jmp ls0                         ; 0bc0  3
lt2         lda #$20                        ; 0bc3  2
            jsr lreq                        ; 0bc5  6
            jsr shut                        ; 0bc8  6
            lda $0f                         ; 0bcb  3
            sta $04                         ; 0bcd  3
            jmp fill21                      ; 0bcf  3
ls8         dec $10                         ; 0bd2  5    diesen Sektor noch einmal
            beq ls9                         ; 0bd4  2/3
            jmp ls1                         ; 0bd6  3
ls9         lda $0e                         ; 0bd9  3
            beq lsa                         ; 0bdb  2/3
            lda #$01                        ; 0bdd  2    beim Vergleichen: auch nach allen Versuchen anders
            sta $07                         ; 0bdf  3
lsa         lda #$20                        ; 0be1  2
            jsr lreq                        ; 0be3  6
            lda $07                         ; 0be6  3
            beq lsb                         ; 0be8  2/3
            jsr shut                        ; 0bea  6
            clc                             ; 0bed  2
            rts                             ; 0bee  6
lsb         jmp lbad                        ; 0bef  3
lsum        lda #$00                        ; 0bf2  2    Summen der Seite ab src nach S
            sta $11                         ; 0bf4  3
            sta $12                         ; 0bf6  3
            sta $13                         ; 0bf8  3
            ldy #$00                        ; 0bfa  2
lsu         lda ($08),y                     ; 0bfc  5/6
            clc                             ; 0bfe  2
            adc $11                         ; 0bff  3
            sta $11                         ; 0c01  3
            clc                             ; 0c03  2
            adc $12                         ; 0c04  3
            sta $12                         ; 0c06  3
            clc                             ; 0c08  2
            adc $13                         ; 0c09  3
            sta $13                         ; 0c0b  3
            iny                             ; 0c0d  2
            bne lsu                         ; 0c0e  2/4
            rts                             ; 0c10  6
ldead       lda #$07                        ; 0c11  2    die Floppy antwortet nicht: Leitungen frei, bis auch sie aufgegeben hat
            sta $dd00                       ; 0c13  4    CIA 2: serielle Leitungen
            cli                             ; 0c16  2
            ldx $02bb                       ; 0c17  4    LSP
            txs                             ; 0c1a  2
            ldx #$78                        ; 0c1b  2
            jsr ldelay                      ; 0c1d  6
            jmp lbad                        ; 0c20  3
ldelay      lda $a2                         ; 0c23  3    X mal 1/60 s
ly          cmp $a2                         ; 0c25  3
            beq ly                          ; 0c27  2/3
            dex                             ; 0c29  2
            bne ldelay                      ; 0c2a  2/3
            rts                             ; 0c2c  6
; Auftrag senden: Bit 1-5 Sektor, Bit 6 Ende, Bit 7 nur vergleichen. Bit 0 wiederholt das zuletzt empfangene Bit: Die Floppy
; wartet vielleicht noch auf das Loslassen der Quittung (Interrupt), und auf dieser Leitung darf der C64 dann nicht ziehen.
lreq        asl $06                         ; 0c2d  5
            rol                             ; 0c2f  2
ltx         sta $06                         ; 0c30  3    Byte in A senden, Bit 0 zuerst
            ldx #$00                        ; 0c32  2
            stx $03                         ; 0c34  3
            ldy #$08                        ; 0c36  2
l0          lsr $06                         ; 0c38  5
            bcs l1                          ; 0c3a  2/3
            lda #$17                        ; 0c3c  2
            sta $dd00                       ; 0c3e  4    CIA 2: serielle Leitungen
lta         bit $dd00                       ; 0c41  4    CIA 2: serielle Leitungen
            bpl ltax                        ; 0c44  2/3
            inx                             ; 0c46  2
            bne lta                         ; 0c47  2/3
            dec $03                         ; 0c49  5
            bne lta                         ; 0c4b  2/3
            jmp ldead                       ; 0c4d  3
ltax        lda #$07                        ; 0c50  2
            sta $dd00                       ; 0c52  4    CIA 2: serielle Leitungen
ltb         bit $dd00                       ; 0c55  4    CIA 2: serielle Leitungen
            bmi ltbx                        ; 0c58  2/3
            inx                             ; 0c5a  2
            bne ltb                         ; 0c5b  2/3
            dec $03                         ; 0c5d  5
            bne ltb                         ; 0c5f  2/3
            jmp ldead                       ; 0c61  3
ltbx        jmp l2                          ; 0c64  3
l1          lda #$27                        ; 0c67  2
            sta $dd00                       ; 0c69  4    CIA 2: serielle Leitungen
ltc         bit $dd00                       ; 0c6c  4    CIA 2: serielle Leitungen
            bvc ltcx                        ; 0c6f  2/3
            inx                             ; 0c71  2
            bne ltc                         ; 0c72  2/3
            dec $03                         ; 0c74  5
            bne ltc                         ; 0c76  2/3
            jmp ldead                       ; 0c78  3
ltcx        lda #$07                        ; 0c7b  2
            sta $dd00                       ; 0c7d  4    CIA 2: serielle Leitungen
ltd         bit $dd00                       ; 0c80  4    CIA 2: serielle Leitungen
            bvs ltdx                        ; 0c83  2/3
            inx                             ; 0c85  2
            bne ltd                         ; 0c86  2/3
            dec $03                         ; 0c88  5
            bne ltd                         ; 0c8a  2/3
            jmp ldead                       ; 0c8c  3
ltdx
l2          dey                             ; 0c8f  2
            bne l0                          ; 0c90  2/3
            rts                             ; 0c92  6
; Ergebnis des Lesejobs: darf dauern, die Floppy sucht den Sektor eine Weile
lstat       ldy #$04                        ; 0c93  2
            ldx #$00                        ; 0c95  2
            stx $03                         ; 0c97  3
lw          lda $dd00                       ; 0c99  4    CIA 2: serielle Leitungen
            and #$c0                        ; 0c9c  2
            cmp #$c0                        ; 0c9e  2
            bne lrx                         ; 0ca0  2/3
            inx                             ; 0ca2  2
            bne lw                          ; 0ca3  2/3
            dec $03                         ; 0ca5  5
            bne lw                          ; 0ca7  2/3
            dey                             ; 0ca9  2
            bne lw                          ; 0caa  2/3
            jmp ldead                       ; 0cac  3
lrx         ldx #$00                        ; 0caf  2    Byte empfangen, auch in acc
            stx $03                         ; 0cb1  3
            ldy #$08                        ; 0cb3  2
m0          bit $dd00                       ; 0cb5  4    CIA 2: serielle Leitungen
            bpl m1                          ; 0cb8  2/3
            bvc m2                          ; 0cba  2/3
            inx                             ; 0cbc  2
            bne m0                          ; 0cbd  2/3
            dec $03                         ; 0cbf  5
            bne m0                          ; 0cc1  2/3
            jmp ldead                       ; 0cc3  3
m2          lda #$27                        ; 0cc6  2
            sta $dd00                       ; 0cc8  4    CIA 2: serielle Leitungen
mb          bit $dd00                       ; 0ccb  4    CIA 2: serielle Leitungen
            bvs mbx                         ; 0cce  2/3
            inx                             ; 0cd0  2
            bne mb                          ; 0cd1  2/3
            dec $03                         ; 0cd3  5
            bne mb                          ; 0cd5  2/3
            jmp ldead                       ; 0cd7  3
mbx         clc                             ; 0cda  2
            bcc m3                          ; 0cdb  2/3
m1          lda #$17                        ; 0cdd  2
            sta $dd00                       ; 0cdf  4    CIA 2: serielle Leitungen
mc          bit $dd00                       ; 0ce2  4    CIA 2: serielle Leitungen
            bmi mcx                         ; 0ce5  2/3
            inx                             ; 0ce7  2
            bne mc                          ; 0ce8  2/3
            dec $03                         ; 0cea  5
            bne mc                          ; 0cec  2/3
            jmp ldead                       ; 0cee  3
mcx         sec                             ; 0cf1  2
m3          lda #$07                        ; 0cf2  2
            sta $dd00                       ; 0cf4  4    CIA 2: serielle Leitungen
            ror $06                         ; 0cf7  5
            dey                             ; 0cf9  2    mindestens 13 Takte bis zum naechsten Blick auf die Leitungen
            bne m0                          ; 0cfa  2/3
            lda $06                         ; 0cfc  3
            rts                             ; 0cfe  6
lstep       .byte $0a, $08, $07, $08, $08, $08, $07, $07
lme         .byte $05, $4d, $2d, $45, $00, $04
lcode
            .include "floppy-schnelllader.asm"
            .fill 16, 0                     ; auf volle 32 Byte
shut        jsr $ffcc                       ; 0e8d  6    CLRCHN
            lda #$02                        ; 0e90  2
            jsr $ffc3                       ; 0e92  6    CLOSE
            lda #$0f                        ; 0e95  2
            jsr $ffc3                       ; 0e97  6    CLOSE
            jmp $ffe7                       ; 0e9a  3    CLALL

; --- Werte der Zone fuer die Spur in SPUR bereitstellen
setzone     ldx #$00                        ; 0e9d  2
            lda $02a8                       ; 0e9f  4    SPUR
            cmp #$12                        ; 0ea2  2
            bcc sz1                         ; 0ea4  2/3
            inx                             ; 0ea6  2
            cmp #$19                        ; 0ea7  2
            bcc sz1                         ; 0ea9  2/3
            inx                             ; 0eab  2
            cmp #$1f                        ; 0eac  2
            bcc sz1                         ; 0eae  2/3
            inx                             ; 0eb0  2
sz1         stx zidx                        ; 0eb1  4
            lda zoff,x                      ; 0eb4  4/5
            tay                             ; 0eb7  2
            ldx #$00                        ; 0eb8  2
sz2         lda ztab,y                      ; 0eba  4/5
            sta zparm,x                     ; 0ebd  5
            iny                             ; 0ec0  2
            inx                             ; 0ec1  2
            cpx #$12                        ; 0ec2  2
            bne sz2                         ; 0ec4  2/3
            lda #$05                        ; 0ec6  2
            sta $03                         ; 0ec8  3
            lda zcmd                        ; 0eca  4
            sta $08                         ; 0ecd  3
            ldx zcmd+1                      ; 0ecf  4
            lda #$c0                        ; 0ed2  2
            sta $fb                         ; 0ed4  3
            lda #$40                        ; 0ed6  2
            bne pg0                         ; 0ed8  2/3
pages       ldy #$00                        ; 0eda  2    Seiten von X nach A kopieren, liest das RAM unter dem KERNAL
            sty $fb                         ; 0edc  3
            sty $08                         ; 0ede  3
pg0         sta $fc                         ; 0ee0  3
            stx $09                         ; 0ee2  3
            sei                             ; 0ee4  2
            lda #$34                        ; 0ee5  2
            sta $01                         ; 0ee7  3
            ldy #$00                        ; 0ee9  2    cnt = Zahl der Seiten
            ldx $03                         ; 0eeb  3
pg1         lda ($08),y                     ; 0eed  5/6
            sta ($fb),y                     ; 0eef  6
            iny                             ; 0ef1  2
            bne pg1                         ; 0ef2  2/3
            inc $09                         ; 0ef4  5
            inc $fc                         ; 0ef6  5
            dex                             ; 0ef8  2
            bne pg1                         ; 0ef9  2/3
            lda #$37                        ; 0efb  2
            sta $01                         ; 0efd  3
            cli                             ; 0eff  2
            rts                             ; 0f00  6

; --- den Sender der Zone erzeugen. Unterwegs: ptr = Ziel, tp = Folge je Bitpaar, src = Tabelle der
; Folgen, gi = Befehle, bp = naechster Tabellenplatz, chk = naechste Seite fuer lange Zugriffe
; (deren Platz am Seitenanfang ist sonst frei), pp = PLO: Tabellenplatz je Bitpaar
emit        ldy #$00                        ; 0f01  2
            sta ($fb),y                     ; 0f03  6
            inc $fb                         ; 0f05  5
            bne em1                         ; 0f07  2/3
            inc $fc                         ; 0f09  5
em1         rts                             ; 0f0b  6
getop       ldy #$00                        ; 0f0c  2
            lda ($13),y                     ; 0f0e  5/6
            inc $13                         ; 0f10  5
            bne ge1                         ; 0f12  2/3
            inc $14                         ; 0f14  5
ge1         rts                             ; 0f16  6
gen         lda #$36                        ; 0f17  2    RAM unter dem BASIC lesbar machen, bis alles gewandelt ist
            sta $01                         ; 0f19  3
            lda #$00                        ; 0f1b  2
            sta $fb                         ; 0f1d  3
            lda #$6a                        ; 0f1f  2
            sta $fc                         ; 0f21  3
            lda #$80                        ; 0f23  2
            sta $11                         ; 0f25  3
            lda #$61                        ; 0f27  2
            sta $12                         ; 0f29  3
            lda zseq                        ; 0f2b  4
            sta $fd                         ; 0f2e  3
            lda zseq+1                      ; 0f30  4
            sta $fe                         ; 0f33  3
            lda zfol                        ; 0f35  4
            sta $08                         ; 0f38  3
            lda zfol+1                      ; 0f3a  4
            sta $09                         ; 0f3d  3
            lda zsect                       ; 0f3f  4
            sta $0a                         ; 0f42  3
            lda #$87                        ; 0f44  2
            sta $0b                         ; 0f46  3
            sta $0c                         ; 0f48  3
            lda zper                        ; 0f4a  4
            sta $03                         ; 0f4d  3
gp          ldy #$00                        ; 0f4f  2
            lda ($fd),y                     ; 0f51  5/6
            asl                             ; 0f53  2
            tay                             ; 0f54  2
            lda ($08),y                     ; 0f55  5/6
            sta $13                         ; 0f57  3
            iny                             ; 0f59  2
            lda ($08),y                     ; 0f5a  5/6
            sta $14                         ; 0f5c  3
            inc $fd                         ; 0f5e  5
            bne go1                         ; 0f60  2/3
            inc $fe                         ; 0f62  5
go1         jsr getop                       ; 0f64  6
            cmp #$05                        ; 0f67  2
            bcs gl                          ; 0f69  2/3
            tax                             ; 0f6b  2
            lda opc,x                       ; 0f6c  4/5
            jsr emit                        ; 0f6f  6
            cpx #$03                        ; 0f72  2
            bcs gst                         ; 0f74  2/3
            cpx #$01                        ; 0f76  2
            bne go1                         ; 0f78  2/3
            lda #$c0                        ; 0f7a  2
            jsr emit                        ; 0f7c  6
            jmp go1                         ; 0f7f  3
gst         lda #$00                        ; 0f82  2
            jsr emit                        ; 0f84  6
            lda #$dd                        ; 0f87  2
            jsr emit                        ; 0f89  6
            clc                             ; 0f8c  2
            lda $11                         ; 0f8d  3
            adc #$02                        ; 0f8f  2
            sta $11                         ; 0f91  3
            bcc gs1                         ; 0f93  2/3
            inc $12                         ; 0f95  5
gs1         lda $fd                         ; 0f97  3
            cmp zseqe                       ; 0f99  4
            bne gp                          ; 0f9c  2/3
            lda $fe                         ; 0f9e  3
            cmp zseqe+1                     ; 0fa0  4
            bne gp                          ; 0fa3  2/3
            ldx #$00                        ; 0fa5  2
gt          lda gtail,x                     ; 0fa7  4/5
            jsr emit                        ; 0faa  6
            inx                             ; 0fad  2
            cpx #$0b                        ; 0fae  2
            bne gt                          ; 0fb0  2/3
            rts                             ; 0fb2  6
gl          tax                             ; 0fb3  2
            lda opc,x                       ; 0fb4  4/5
            jsr emit                        ; 0fb7  6
            cpx #$07                        ; 0fba  2
            bcs gslow                       ; 0fbc  2/3
            lda $0a                         ; 0fbe  3
            sta $06                         ; 0fc0  3
            lda $0b                         ; 0fc2  3
            sta $07                         ; 0fc4  3
            dec $03                         ; 0fc6  5
            beq gpage                       ; 0fc8  2/3
            clc                             ; 0fca  2
            lda $0a                         ; 0fcb  3
            adc zsect                       ; 0fcd  4
            sta $0a                         ; 0fd0  3
            jmp gplace                      ; 0fd2  3
gpage       lda zper                        ; 0fd5  4
            sta $03                         ; 0fd8  3
            lda zsect                       ; 0fda  4
            sta $0a                         ; 0fdd  3
            inc $0b                         ; 0fdf  5
            jmp gplace                      ; 0fe1  3
gslow       lda #$00                        ; 0fe4  2
            sta $06                         ; 0fe6  3
            lda $0c                         ; 0fe8  3
            sta $07                         ; 0fea  3
            inc $0c                         ; 0fec  5
gplace      sec                             ; 0fee  2    Operand = Platz - 1, denn Y = Sektor + 1
            lda $06                         ; 0fef  3
            sbc #$01                        ; 0ff1  2
            sta $10                         ; 0ff3  3
            lda $07                         ; 0ff5  3
            sbc #$00                        ; 0ff7  2
            sta $0e                         ; 0ff9  3
            lda $10                         ; 0ffb  3
            jsr emit                        ; 0ffd  6
            lda $0e                         ; 1000  3
            jsr emit                        ; 1002  6
            sec                             ; 1005  2
            lda $07                         ; 1006  3
            sbc #$87                        ; 1008  2
            sta $07                         ; 100a  3
            jsr getop                       ; 100c  6
            sta $0f                         ; 100f  3
            and #$0f                        ; 1011  2
            asl                             ; 1013  2
            tay                             ; 1014  2
            lda $06                         ; 1015  3
            sta ($11),y                     ; 1017  6
            iny                             ; 1019  2
            lda $07                         ; 101a  3
            sta ($11),y                     ; 101c  6
            lda $0f                         ; 101e  3
            lsr                             ; 1020  2
            lsr                             ; 1021  2
            lsr                             ; 1022  2
            lsr                             ; 1023  2
            cmp #$0f                        ; 1024  2
            beq gq                          ; 1026  2/3
            asl                             ; 1028  2
            tay                             ; 1029  2
            lda $06                         ; 102a  3
            sta ($11),y                     ; 102c  6
            iny                             ; 102e  2
            lda $07                         ; 102f  3
            ora #$80                        ; 1031  2
            sta ($11),y                     ; 1033  6
gq          jmp go1                         ; 1035  3
opc         .byte $ea, $4b, $4a, $8d, $8e, $b9, $be, $b9, $be
gtail       .byte $ea, $ea, $ea, $a9, $07, $8d, $00, $dd, $4c
            .word back
at          clc                             ; 104c  2
            jmp $fff0                       ; 104d  3    PLOT
out         jmp $ffd2                       ; 1050  3    CHROUT
num         lda #$00                        ; 1053  2    Zahl in X
            jmp $bdcd                       ; 1055  3    BASIC: Zahl ausgeben
blanks      lda #$20                        ; 1058  2
bk          jsr out                         ; 105a  6
            dey                             ; 105d  2
            bne bk                          ; 105e  2/3
            rts                             ; 1060  6
; Punkt je Sektor, dabei auch STOP abfragen
dot         lda $d3                         ; 1061  3
            cmp #$24                        ; 1063  2
            bcs poll                        ; 1065  2/3
            lda #$2e                        ; 1067  2
            jsr out                         ; 1069  6
poll        jsr $ffe4                       ; 106c  6    GETIN
            cmp #$03                        ; 106f  2
            bne po9                         ; 1071  2/3
            lda $02b5                       ; 1073  4    STOPREQ
            bne po9                         ; 1076  2/3
            inc $02b5                       ; 1078  6    STOPREQ
            sec                             ; 107b  2
            jsr $fff0                       ; 107c  6    PLOT
            txa                             ; 107f  2
            pha                             ; 1080  3
            tya                             ; 1081  2
            pha                             ; 1082  3
            ldx #$15                        ; 1083  2
            ldy #$00                        ; 1085  2
            jsr at                          ; 1087  6
            lda #<t_stopping                ; 108a  2
            ldy #>t_stopping                ; 108c  2
            jsr print                       ; 108e  6
            pla                             ; 1091  4
            tay                             ; 1092  2
            pla                             ; 1093  4
            tax                             ; 1094  2
            jsr at                          ; 1095  6
po9         rts                             ; 1098  6

; --- ok in Spalte 37 der laufenden Zeile
done        sec                             ; 1099  2
            jsr $fff0                       ; 109a  6    PLOT
            ldy #$25                        ; 109d  2
            jsr at                          ; 109f  6
            lda #<t_done                    ; 10a2  2
            ldy #>t_done                    ; 10a4  2
            jsr print                       ; 10a6  6
            rts                             ; 10a9  6

; --- Zeilen loeschen, der Rahmen bleibt stehen: clrcal Abgleich und Lagen, clrstep Schritte und Fehler, clrw nur ab Schreiben
clrcal      lda #$20                        ; 10aa  2
            ldx #$16                        ; 10ac  2
wi4268      sta $0575,x                     ; 10ae  5
            dex                             ; 10b1  2
            bne wi4268                      ; 10b2  2/3
            ldx #$02                        ; 10b4  2
wi4276      sta $058c,x                     ; 10b6  5
            dex                             ; 10b9  2
            bne wi4276                      ; 10ba  2/3
            ldx #$26                        ; 10bc  2
wi4284      sta $05b8,x                     ; 10be  5
            sta $05e0,x                     ; 10c1  5
            sta $0608,x                     ; 10c4  5
            dex                             ; 10c7  2
            bne wi4284                      ; 10c8  2/3
            rts                             ; 10ca  6
clrstep     lda #$20                        ; 10cb  2
            ldx #$16                        ; 10cd  2
wi4301      sta $0665,x                     ; 10cf  5
            sta $068d,x                     ; 10d2  5
            dex                             ; 10d5  2
            bne wi4301                      ; 10d6  2/3
            ldx #$02                        ; 10d8  2
wi4312      sta $067c,x                     ; 10da  5
            sta $06a4,x                     ; 10dd  5
            dex                             ; 10e0  2
            bne wi4312                      ; 10e1  2/3
clrw        lda #$20                        ; 10e3  2
            ldx #$16                        ; 10e5  2
wi4325      sta $06b5,x                     ; 10e7  5
            sta $06dd,x                     ; 10ea  5
            sta $0705,x                     ; 10ed  5
            dex                             ; 10f0  2
            bne wi4325                      ; 10f1  2/3
            ldx #$02                        ; 10f3  2
wi4339      sta $06cc,x                     ; 10f5  5
            sta $06f4,x                     ; 10f8  5
            sta $071c,x                     ; 10fb  5
            dex                             ; 10fe  2
            bne wi4339                      ; 10ff  2/4
            ldx #$78                        ; 1101  2
wi4353      sta $076f,x                     ; 1103  5
            dex                             ; 1106  2
            bne wi4353                      ; 1107  2/3
            rts                             ; 1109  6
; Volle Zeilen gelten dem KERNAL als verbunden, das hier trennt sie wieder
unlink      ldx #$18                        ; 110a  2
ul          lda @w $d9,x                    ; 110c  4/5
            ora #$80                        ; 110f  2
            sta @w $d9,x                    ; 1111  5
            dex                             ; 1114  2
            bpl ul                          ; 1115  2/3
            rts                             ; 1117  6

; --- Schritt A (0-4) beginnt: Spur und Versuch zeigen, dann zur Zeile des Schritts
step        sta stepno                      ; 1118  4
            jsr spurline                    ; 111b  6
            clc                             ; 111e  2
            lda stepno                      ; 111f  4
            adc #$0f                        ; 1122  2
            tax                             ; 1124  2
            ldy #$0e                        ; 1125  2
            jsr at                          ; 1127  6
            jmp poll                        ; 112a  3
stepno      .byte $00
spurline    ldx #$0e                        ; 112e  2
            ldy #$01                        ; 1130  2
            jsr at                          ; 1132  6
            lda #<t_spur                    ; 1135  2
            ldy #>t_spur                    ; 1137  2
            jsr print                       ; 1139  6
            ldx $02a8                       ; 113c  4    SPUR
            jsr num                         ; 113f  6
            lda #<t_gap                     ; 1142  2
            ldy #>t_gap                     ; 1144  2
            jsr print                       ; 1146  6
            ldx #$0e                        ; 1149  2
            ldy #$0e                        ; 114b  2
            jsr at                          ; 114d  6
            lda $02ae                       ; 1150  4    TRY
            cmp #$02                        ; 1153  2
            bcc st2                         ; 1155  2/3
            lda #<t_try                     ; 1157  2
            ldy #>t_try                     ; 1159  2
            jsr print                       ; 115b  6
            ldx $02ae                       ; 115e  4    TRY
            jsr num                         ; 1161  6
            lda #<t_of1                     ; 1164  2
            ldy #>t_of1                     ; 1166  2
            jsr print                       ; 1168  6
            ldx $02ad                       ; 116b  4    VERS
            jsr num                         ; 116e  6
            rts                             ; 1171  6
st2         lda #<t_line15                  ; 1172  2
            ldy #>t_line15                  ; 1174  2
            jsr print                       ; 1176  6
            rts                             ; 1179  6

; --- Kopf im Batch-Lauf: Abgleich der Zone, Lagen, Sektoren und Takte
thead       jsr calhead                     ; 117a  6
            lda $02aa                       ; 117d  4    GUTE
            cmp #$03                        ; 1180  2
            bcs th2                         ; 1182  2/3
            lda #<t_weak2                   ; 1184  2
            ldy #>t_weak2                   ; 1186  2
            jsr print                       ; 1188  6
            jmp th3                         ; 118b  3
th2         lda #<t_good2                   ; 118e  2
            ldy #>t_good2                   ; 1190  2
            jsr print                       ; 1192  6
th3         lda $02a9                       ; 1195  4    LAGE
            cmp #$04                        ; 1198  2
            beq th4                         ; 119a  2/3
            lda #$20                        ; 119c  2
            jsr out                         ; 119e  6
th4         jsr lagnum                      ; 11a1  6
            jsr done                        ; 11a4  6
            jsr cells2                      ; 11a7  6
; [ ] um die gewaehlte Lage, sie liegt nie ganz aussen (mindestens zwei gute Lagen, die innere zaehlt)
            lda $02a9                       ; 11aa  4    LAGE
            asl                             ; 11ad  2
            asl                             ; 11ae  2
            adc #$04                        ; 11af  2
            tay                             ; 11b1  2
            ldx #$0b                        ; 11b2  2
            jsr at                          ; 11b4  6
            lda #$05                        ; 11b7  2
            jsr out                         ; 11b9  6
            lda #$5b                        ; 11bc  2
            jsr out                         ; 11be  6
            jsr lagnum                      ; 11c1  6
            lda #$5d                        ; 11c4  2
            jsr out                         ; 11c6  6
            lda #$9a                        ; 11c9  2
            jsr out                         ; 11cb  6
            ldx #$0d                        ; 11ce  2
            ldy #$01                        ; 11d0  2
            jsr at                          ; 11d2  6
            ldx zsect                       ; 11d5  4
            jsr num                         ; 11d8  6
            lda #<t_sectors                 ; 11db  2
            ldy #>t_sectors                 ; 11dd  2
            jsr print                       ; 11df  6
            ldy zidx                        ; 11e2  4
            lda zslot,y                     ; 11e5  4/5
            tax                             ; 11e8  2
            jsr num                         ; 11e9  6
            lda #<t_cycles                  ; 11ec  2
            ldy #>t_cycles                  ; 11ee  2
            jsr print                       ; 11f0  6
            lda $02ba                       ; 11f3  4    LFAIL
            cmp #$02                        ; 11f6  2
            bcs th1                         ; 11f8  2/4
            lda #<t_fast                    ; 11fa  2
            ldy #>t_fast                    ; 11fc  2
            jsr print                       ; 11fe  6
            rts                             ; 1201  6
th1         lda #<t_dos                     ; 1202  2
            ldy #>t_dos                     ; 1204  2
            jsr print                       ; 1206  6
            rts                             ; 1209  6
zslot       .byte $1a, $1c, $1e, $20
; gewaehlte Lage zweistellig: -1, " 0", +1
lagnum      ldx $02a9                       ; 120e  4    LAGE
            lda lsign,x                     ; 1211  4/5
            jsr out                         ; 1214  6
            ldx $02a9                       ; 1217  4    LAGE
            lda ldig,x                      ; 121a  4/5
            jmp out                         ; 121d  3
lsign       .byte $2d, $2d, $2d, $2d, $20, $2b, $2b, $2b, $2b
ldig        .byte $34, $33, $32, $31, $30, $31, $32, $33, $34
; Nummer der Zone, danach steht der Cursor beim Ergebnis des Abgleichs
calhead     ldx #$08                        ; 1232  2
            ldy #$01                        ; 1234  2
            jsr at                          ; 1236  6
            lda #<t_zone                    ; 1239  2
            ldy #>t_zone                    ; 123b  2
            jsr print                       ; 123d  6
            ldx zidx                        ; 1240  4
            inx                             ; 1243  2
            jsr num                         ; 1244  6
            lda #$9a                        ; 1247  2
            jsr out                         ; 1249  6
            ldx #$09                        ; 124c  2
            ldy #$0e                        ; 124e  2
            jmp at                          ; 1250  3
; Batch-Lauf: Zeile der Lagen und darunter gut oder x
cells2      ldx #$0b                        ; 1253  2
            ldy #$01                        ; 1255  2
            jsr at                          ; 1257  6
            lda #<t_lage2                   ; 125a  2
            ldy #>t_lage2                   ; 125c  2
            jsr print                       ; 125e  6
            ldx #$0c                        ; 1261  2
            ldy #$01                        ; 1263  2
            jsr at                          ; 1265  6
            ldy #$02                        ; 1268  2
            jmp cells                       ; 126a  3
; Y Leerzeichen, dann je Lage gut oder x
cells       jsr blanks                      ; 126d  6
            lda #$00                        ; 1270  2
            sta $03                         ; 1272  3
la1         ldx $03                         ; 1274  3
            lda $02e3,x                     ; 1276  4/5  GOODT
            beq la2                         ; 1279  2/3
            lda #<t_gut                     ; 127b  2
            ldy #>t_gut                     ; 127d  2
            jsr print                       ; 127f  6
            jmp la3                         ; 1282  3
la2         lda #<t_x                       ; 1285  2
            ldy #>t_x                       ; 1287  2
            jsr print                       ; 1289  6
la3         inc $03                         ; 128c  5
            lda $03                         ; 128e  3
            cmp #$09                        ; 1290  2
            bne la1                         ; 1292  2/3
            rts                             ; 1294  6

; --- Ergebnis des Abgleichs je Zone merken: 9 Lagen, gewaehlte Lage, A = Zahl der guten (0 = gescheitert, $FF = nicht gemessen)
calsave     pha                             ; 1295  3
            ldy zidx                        ; 1296  4
            ldx zres,y                      ; 1299  4/5
            ldy #$00                        ; 129c  2
cv1         lda $02e3,y                     ; 129e  4/5  GOODT
            sta calres,x                    ; 12a1  5
            inx                             ; 12a4  2
            iny                             ; 12a5  2
            cpy #$09                        ; 12a6  2
            bne cv1                         ; 12a8  2/3
            ldy zidx                        ; 12aa  4
            ldx zres,y                      ; 12ad  4/5
            lda $02a9                       ; 12b0  4    LAGE
            sta reslage,x                   ; 12b3  5
            pla                             ; 12b6  4
            sta resgute,x                   ; 12b7  5
            rts                             ; 12ba  6
zres        .byte $00, $0b, $16, $21
calres      .byte $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff, $ff
reslage     .byte $ff
resgute     .fill 34, $ff

; --- nach dem Lauf: Abgleich aller Zonen als Tabelle
caltab      ldx #$08                        ; 12eb  2
            ldy #$00                        ; 12ed  2
            jsr at                          ; 12ef  6
            lda #<t_tab                     ; 12f2  2
            ldy #>t_tab                     ; 12f4  2
            jsr print                       ; 12f6  6
            jsr unlink                      ; 12f9  6
            lda #$00                        ; 12fc  2
            sta tzone                       ; 12fe  4
tz1         ldy tzone                       ; 1301  4
            ldx zres,y                      ; 1304  4/5
            stx tpos                        ; 1307  4
            lda resgute,x                   ; 130a  4/5
            cmp #$ff                        ; 130d  2
            bne tz2                         ; 130f  2/3
            jmp tz9                         ; 1311  3
tz2         clc                             ; 1314  2
            tya                             ; 1315  2
            adc #$0a                        ; 1316  2
            tax                             ; 1318  2
            ldy #$06                        ; 1319  2
            jsr at                          ; 131b  6
            lda #$00                        ; 131e  2
            sta tlage                       ; 1320  4
tl1         clc                             ; 1323  2
            lda tpos                        ; 1324  4
            adc tlage                       ; 1327  4
            tay                             ; 132a  2
            lda calres,y                    ; 132b  4/5
            sta tgood                       ; 132e  4
            ldx tpos                        ; 1331  4
            lda reslage,x                   ; 1334  4/5
            cmp tlage                       ; 1337  4
            beq tl2                         ; 133a  2/3
            lda #$20                        ; 133c  2
            jsr out                         ; 133e  6
            lda #$9a                        ; 1341  2
            ldx tgood                       ; 1343  4
            beq tl3                         ; 1346  2/3
            lda #$99                        ; 1348  2
            bne tl3                         ; 134a  2/3
tl2         lda #$05                        ; 134c  2
            jsr out                         ; 134e  6
            lda #$5b                        ; 1351  2
tl3         jsr out                         ; 1353  6
            lda #$58                        ; 1356  2
            ldx tgood                       ; 1358  4
            beq tl4                         ; 135b  2/3
            lda #$ba                        ; 135d  2
tl4         jsr out                         ; 135f  6
            ldx tpos                        ; 1362  4
            lda reslage,x                   ; 1365  4/5
            cmp tlage                       ; 1368  4
            beq tl5                         ; 136b  2/3
            lda #$20                        ; 136d  2
            bne tl6                         ; 136f  2/3
tl5         lda #$5d                        ; 1371  2
tl6         jsr out                         ; 1373  6
            inc tlage                       ; 1376  6
            lda tlage                       ; 1379  4
            cmp #$09                        ; 137c  2
            bne tl1                         ; 137e  2/3
            ldx tpos                        ; 1380  4
            lda resgute,x                   ; 1383  4/5
            beq tv0                         ; 1386  2/3
            cmp #$03                        ; 1388  2
            bcs tv3                         ; 138a  2/3
            lda #<t_vknapp                  ; 138c  2
            ldy #>t_vknapp                  ; 138e  2
            jsr print                       ; 1390  6
            jmp tz9                         ; 1393  3
tv3         lda #<t_vgut                    ; 1396  2
            ldy #>t_vgut                    ; 1398  2
            jsr print                       ; 139a  6
            jmp tz9                         ; 139d  3
tv0         lda #<t_vfehler                 ; 13a0  2
            ldy #>t_vfehler                 ; 13a2  2
            jsr print                       ; 13a4  6
tz9         inc tzone                       ; 13a7  6
            lda tzone                       ; 13aa  4
            cmp #$04                        ; 13ad  2
            beq tz0                         ; 13af  2/3
            jmp tz1                         ; 13b1  3
tz0         rts                             ; 13b4  6
tzone       .byte $00
tpos        .byte $00
tlage       .byte $00
tgood       .byte $00
getmod      lda #$15                        ; 13b9  2
            sta $03                         ; 13bb  3
            lda #$45                        ; 13bd  2
            ldx #$e0                        ; 13bf  2
            jmp pages                       ; 13c1  3

; --- Sender bauen und abgleichen; A = 0 oder Fehler
calib       lda #$ff                        ; 13c4  2
            sta $02b2                       ; 13c6  4    CALZ
            jsr getmod                      ; 13c9  6
            jsr gen                         ; 13cc  6
            lda #$02                        ; 13cf  2
            sta nenc                        ; 13d1  4
            lda #testraw                    ; 13d4  2
            jsr encode                      ; 13d6  6
            jsr $4500                       ; 13d9  6
            bne ca9                         ; 13dc  2/3
            ldx zidx                        ; 13de  4
            stx $02b2                       ; 13e1  4    CALZ
            lda #$00                        ; 13e4  2
ca9         rts                             ; 13e6  6

; --- Spur lesen, so oft wie eingestellt; Carry = Fehler, RDERR = 1: schon das Laufwerk antwortet nicht
doread      lda #$01                        ; 13e7  2
            sta $02ae                       ; 13e9  4    TRY
dr1         lda #$00                        ; 13ec  2
            jsr step                        ; 13ee  6
            lda #$00                        ; 13f1  2
            sta $0e                         ; 13f3  3
            jsr rdtrk                       ; 13f5  6
            bcs dr2                         ; 13f8  2/3
            jsr done                        ; 13fa  6
            clc                             ; 13fd  2
            rts                             ; 13fe  6
dr2         lda #$0d                        ; 13ff  2
            jsr out                         ; 1401  6
            lda $02b3                       ; 1404  4    RDERR
            bne dr3                         ; 1407  2/3
            lda $02ae                       ; 1409  4    TRY
            cmp $02ad                       ; 140c  4    VERS
            bcs dr3                         ; 140f  2/3
            inc $02ae                       ; 1411  6    TRY
            jsr clrstep                     ; 1414  6
            jmp dr1                         ; 1417  3
dr3         sec                             ; 141a  2
            rts                             ; 141b  6
doenc       lda #$01                        ; 141c  2
            sta $02ae                       ; 141e  4    TRY
            lda #$01                        ; 1421  2
            jsr step                        ; 1423  6
            lda #<t_gcr                     ; 1426  2
            ldy #>t_gcr                     ; 1428  2
            jsr print                       ; 142a  6
            lda zsect                       ; 142d  4
            sta nenc                        ; 1430  4
            lda #$45                        ; 1433  2
            jsr encode                      ; 1435  6
            jmp done                        ; 1438  3

; --- schreiben und pruefen, bis es klappt oder die Versuche verbraucht sind; A = Ergebnis
wloop       lda #$01                        ; 143b  2
            sta $02ae                       ; 143d  4    TRY
wl1         jsr dowrite                     ; 1440  6
            cmp #$01                        ; 1443  2
            beq wl9                         ; 1445  2/3
            pha                             ; 1447  3
            cmp #$03                        ; 1448  2
            beq wl2                         ; 144a  2/3
            sta $02b4                       ; 144c  4    DIRTY
wl2         jsr errmsg                      ; 144f  6
            jsr pause                       ; 1452  6
            pla                             ; 1455  4
            cmp #$03                        ; 1456  2
            beq wl9                         ; 1458  2/3
            ldx $02ae                       ; 145a  4    TRY
            cpx $02ad                       ; 145d  4    VERS
            bcs wl9                         ; 1460  2/3
            inc $02ae                       ; 1462  6    TRY
            jsr clrw                        ; 1465  6
            jmp wl1                         ; 1468  3
wl9         rts                             ; 146b  6

; --- Meldung zum Fehler in A
errmsg      pha                             ; 146c  3
            ldx #$16                        ; 146d  2
            ldy #$00                        ; 146f  2
            jsr at                          ; 1471  6
            pla                             ; 1474  4
            cmp #$02                        ; 1475  2
            bne er_2                        ; 1477  2/3
            lda #<t_etimeout                ; 1479  2
            ldy #>t_etimeout                ; 147b  2
            jsr print                       ; 147d  6
            rts                             ; 1480  6
er_2        cmp #$03                        ; 1481  2
            bne er_3                        ; 1483  2/3
            lda #<t_edisk                   ; 1485  2
            ldy #>t_edisk                   ; 1487  2
            jsr print                       ; 1489  6
            rts                             ; 148c  6
er_3        cmp #$05                        ; 148d  2
            bne er_5                        ; 148f  2/3
            lda #<t_egeos                   ; 1491  2
            ldy #>t_egeos                   ; 1493  2
            jsr print                       ; 1495  6
            rts                             ; 1498  6
er_5        cmp #$04                        ; 1499  2
            bne er_4                        ; 149b  2/3
            lda #<t_esource                 ; 149d  2
            ldy #>t_esource                 ; 149f  2
            jsr print                       ; 14a1  6
            rts                             ; 14a4  6
er_4        cmp #$08                        ; 14a5  2
            bne er_8                        ; 14a7  2/3
            lda #<t_ecal                    ; 14a9  2
            ldy #>t_ecal                    ; 14ab  2
            jsr print                       ; 14ad  6
            rts                             ; 14b0  6
er_8        lda #<t_edata                   ; 14b1  2
            ldy #>t_edata                   ; 14b3  2
            jsr print                       ; 14b5  6
            rts                             ; 14b8  6
; ================================================================ Menue
main        lda moved                       ; 14b9  4    Abgleich und Texte sichern, RAW wird ueberschrieben
            bne mv                          ; 14bc  2/3
            inc moved                       ; 14be  6
            lda #$20                        ; 14c1  2
            sta $03                         ; 14c3  3
            lda #$e0                        ; 14c5  2
            ldx #$45                        ; 14c7  2
            jsr pages                       ; 14c9  6
            lda #$10                        ; 14cc  2
            sta $03                         ; 14ce  3
            lda #$d0                        ; 14d0  2
            ldx #packsrc                    ; 14d2  2
            jsr pages                       ; 14d4  6
mv          lda #$03                        ; 14d7  2
            sta $02ad                       ; 14d9  4    VERS
            lda #$01                        ; 14dc  2
            sta $02ab                       ; 14de  4    CURS
            lda #$00                        ; 14e1  2
            ldx #$22                        ; 14e3  2
mv1         sta $0340,x                     ; 14e5  5    SEL
            dex                             ; 14e8  2
            bpl mv1                         ; 14e9  2/3
menu        lda #$00                        ; 14eb  2
            sta $02b5                       ; 14ed  4    STOPREQ
            sta $02ba                       ; 14f0  4    LFAIL
            lda #<t_clr                     ; 14f3  2
            ldy #>t_clr                     ; 14f5  2
            jsr print                       ; 14f7  6
me1         lda #<t_menu                    ; 14fa  2
            ldy #>t_menu                    ; 14fc  2
            jsr print                       ; 14fe  6
            ldx $02ad                       ; 1501  4    VERS
            jsr num                         ; 1504  6
            lda #<t_menu2                   ; 1507  2
            ldy #>t_menu2                   ; 1509  2
            jsr print                       ; 150b  6
            lda #$04                        ; 150e  2
            jsr key                         ; 1510  6
            bcc me2                         ; 1513  2/3
            lda #<t_stop                    ; 1515  2
            ldy #>t_stop                    ; 1517  2
            jsr print                       ; 1519  6
            lda #$07                        ; 151c  2
            sta $02                         ; 151e  3
            rts                             ; 1520  6
me2         cmp #$85                        ; 1521  2
            bne me3                         ; 1523  2/3
            lda #$05                        ; 1525  2
            ldx #$22                        ; 1527  2
me7         sta $02c0,x                     ; 1529  5    RESULT
            dex                             ; 152c  2
            bpl me7                         ; 152d  2/3
            lda #$00                        ; 152f  2
            sta $02d4                       ; 1531  4
            jmp batch                       ; 1534  3
me3         cmp #$86                        ; 1537  2
            bne me4                         ; 1539  2/3
            lda #$00                        ; 153b  2
            ldx #$22                        ; 153d  2
me6         sta $02c0,x                     ; 153f  5    RESULT
            dex                             ; 1542  2
            bpl me6                         ; 1543  2/3
            jmp batch                       ; 1545  3
me4         cmp #$87                        ; 1548  2
            beq range                       ; 154a  2/3
            cmp #$88                        ; 154c  2
            bne me1                         ; 154e  2/4
            ldx $02ad                       ; 1550  4    VERS
            inx                             ; 1553  2
            cpx #$0a                        ; 1554  2
            bne me5                         ; 1556  2/3
            ldx #$01                        ; 1558  2
me5         stx $02ad                       ; 155a  4    VERS
            jmp me1                         ; 155d  3

; --- Spuren selbst waehlen: Karte wie im Lauf, Cursortasten wandern, die Leertaste schaltet um. Das Feld unter dem Cursor blinkt (blink)
range       lda #<t_clr                     ; 1560  2
            ldy #>t_clr                     ; 1562  2
            jsr print                       ; 1564  6
            lda #<t_frame                   ; 1567  2
            ldy #>t_frame                   ; 1569  2
            jsr print                       ; 156b  6
            lda #<t_wtitel                  ; 156e  2
            ldy #>t_wtitel                  ; 1570  2
            jsr print                       ; 1572  6
            lda #<t_karte                   ; 1575  2
            ldy #>t_karte                   ; 1577  2
            jsr print                       ; 1579  6
            lda #<t_wahl                    ; 157c  2
            ldy #>t_wahl                    ; 157e  2
            jsr print                       ; 1580  6
            jsr unlink                      ; 1583  6
            lda #$00                        ; 1586  2
            sta $c6                         ; 1588  3
            lda #$06                        ; 158a  2
            sta msel                        ; 158c  4
            lda #$dc                        ; 158f  2
            sta $02b8                       ; 1591  4    DUR
            lda #$05                        ; 1594  2
            sta $02b9                       ; 1596  4
ra1         ldx #$23                        ; 1599  2
ra2         ldy #$05                        ; 159b  2
            lda $033f,x                     ; 159d  4/5
            beq ra3                         ; 15a0  2/3
            ldy #$00                        ; 15a2  2
ra3         tya                             ; 15a4  2    die Auswahl wird gleich zur Aufgabenliste
            sta $02bf,x                     ; 15a5  5
            dex                             ; 15a8  2
            bne ra2                         ; 15a9  2/3
            lda $02ab                       ; 15ab  4    CURS
            sta $02a8                       ; 15ae  4    SPUR
            jsr map                         ; 15b1  6
            lda #$20                        ; 15b4  2
            ldx #$19                        ; 15b6  2
wi5558      sta $0575,x                     ; 15b8  5
            sta $05ed,x                     ; 15bb  5
            sta $0665,x                     ; 15be  5
            sta $068d,x                     ; 15c1  5
            dex                             ; 15c4  2
            bne wi5558                      ; 15c5  2/3
            ldx #$08                        ; 15c7  2
            ldy #$01                        ; 15c9  2
            jsr at                          ; 15cb  6
            lda #<t_spur                    ; 15ce  2
            ldy #>t_spur                    ; 15d0  2
            jsr print                       ; 15d2  6
            ldx $02a8                       ; 15d5  4    SPUR
            jsr num                         ; 15d8  6
            lda #<t_gap                     ; 15db  2
            ldy #>t_gap                     ; 15dd  2
            jsr print                       ; 15df  6
            ldx $02ab                       ; 15e2  4    CURS
            lda mzone,x                     ; 15e5  4/5
            sta wzone                       ; 15e8  4
            ldx #$0a                        ; 15eb  2
            ldy #$0e                        ; 15ed  2
            jsr at                          ; 15ef  6
            ldx wzone                       ; 15f2  4
            jsr num                         ; 15f5  6
            ldx #$0b                        ; 15f8  2
            ldy #$0e                        ; 15fa  2
            jsr at                          ; 15fc  6
            ldy wzone                       ; 15ff  4
            lda wsect-1,y                   ; 1602  4/5
            tax                             ; 1605  2
            jsr num                         ; 1606  6
            lda #<t_wsect                   ; 1609  2
            ldy #>t_wsect                   ; 160b  2
            jsr print                       ; 160d  6
            ldy wzone                       ; 1610  4
            lda zslot-1,y                   ; 1613  4/5
            tax                             ; 1616  2
            jsr num                         ; 1617  6
            lda #<t_wtakt                   ; 161a  2
            ldy #>t_wtakt                   ; 161c  2
            jsr print                       ; 161e  6
            ldx #$0f                        ; 1621  2
            ldy #$0e                        ; 1623  2
            jsr at                          ; 1625  6
            lda #<t_wspur                   ; 1628  2
            ldy #>t_wspur                   ; 162a  2
            jsr print                       ; 162c  6
            ldx $02a8                       ; 162f  4    SPUR
            jsr num                         ; 1632  6
            ldx #$09                        ; 1635  2
            ldy #$0e                        ; 1637  2
            jsr at                          ; 1639  6
            ldx $02ab                       ; 163c  4    CURS
            lda $033f,x                     ; 163f  4/5
            bne rw1                         ; 1642  2/3
            lda #<t_wnein                   ; 1644  2
            ldy #>t_wnein                   ; 1646  2
            jsr print                       ; 1648  6
            jsr wtaste                      ; 164b  6
            lda #<t_wan                     ; 164e  2
            ldy #>t_wan                     ; 1650  2
            jsr print                       ; 1652  6
            jmp rw2                         ; 1655  3
rw1         lda #<t_wja                     ; 1658  2
            ldy #>t_wja                     ; 165a  2
            jsr print                       ; 165c  6
            jsr wtaste                      ; 165f  6
            lda #<t_waus                    ; 1662  2
            ldy #>t_waus                    ; 1664  2
            jsr print                       ; 1666  6
rw2         ldx #$0c                        ; 1669  2
            ldy #$0e                        ; 166b  2
            jsr at                          ; 166d  6
            lda #$00                        ; 1670  2
            jsr count                       ; 1672  6
            jsr spuren                      ; 1675  6
            lda anzahl                      ; 1678  4
            bne rw3                         ; 167b  2/3
            ldx #$10                        ; 167d  2
            ldy #$0e                        ; 167f  2
            jsr at                          ; 1681  6
            lda #<t_wleer                   ; 1684  2
            ldy #>t_wleer                   ; 1686  2
            jsr print                       ; 1688  6
            jmp ra5                         ; 168b  3
rw3         lda #<t_ask2                    ; 168e  2
            ldy #>t_ask2                    ; 1690  2
            jsr print                       ; 1692  6
            jsr minutes                     ; 1695  6
            jsr num                         ; 1698  6
            lda #<t_wmin                    ; 169b  2
            ldy #>t_wmin                    ; 169d  2
            jsr print                       ; 169f  6
            ldx #$10                        ; 16a2  2
            ldy #$0e                        ; 16a4  2
            jsr at                          ; 16a6  6
            lda #<t_wweiter                 ; 16a9  2
            ldy #>t_wweiter                 ; 16ab  2
            jsr print                       ; 16ad  6
            ldx anzahl                      ; 16b0  4
            jsr spuren                      ; 16b3  6
ra5         lda #$05                        ; 16b6  2
            jsr keynext                     ; 16b8  6
            bcc ra6                         ; 16bb  2/3
            jmp menu                        ; 16bd  3
ra6         ldx $02ab                       ; 16c0  4    CURS
            cmp #$0d                        ; 16c3  2
            beq ra9                         ; 16c5  2/3
            cmp #$20                        ; 16c7  2
            bne ra7                         ; 16c9  2/3
            lda $033f,x                     ; 16cb  4/5
            eor #$01                        ; 16ce  2
            sta $033f,x                     ; 16d0  5
            jmp ra1                         ; 16d3  3
ra7         cmp #$9d                        ; 16d6  2
            beq ra8                         ; 16d8  2/3
            inx                             ; 16da  2
            cpx #$24                        ; 16db  2
            bne rax                         ; 16dd  2/3
            ldx #$01                        ; 16df  2
            bne rax                         ; 16e1  2/3
ra8         dex                             ; 16e3  2
            bne rax                         ; 16e4  2/3
            ldx #$23                        ; 16e6  2
rax         stx $02ab                       ; 16e8  4    CURS
            jmp ra1                         ; 16eb  3
ra9         lda #$00                        ; 16ee  2    nichts gewaehlt: weiter warten
            jsr count                       ; 16f0  6
            beq ra5                         ; 16f3  2/3
            jmp batch                       ; 16f5  3
; hinter "Spur 21" in der Zeile der Leertaste
wtaste      lda $02ab                       ; 16f8  4    CURS
            cmp #$0a                        ; 16fb  2
            ldy #$14                        ; 16fd  2
            bcc wt1                         ; 16ff  2/3
            iny                             ; 1701  2
wt1         ldx #$0f                        ; 1702  2
            jmp at                          ; 1704  3
wzone       .byte $00
wsect       .byte $15, $13, $12, $11
; aus der Warteschleife keynext: Feld unter dem Cursor umschalten, etwa zweimal pro Sekunde
blink       ldx $02ab                       ; 170c  4    CURS
            ldy mcol,x                      ; 170f  4/5
            lda $a2                         ; 1712  3
            and #$10                        ; 1714  2
            asl                             ; 1716  2
            asl                             ; 1717  2
            asl                             ; 1718  2
            sta wzone                       ; 1719  4
            lda $04c8,y                     ; 171c  4/5
            ora #$80                        ; 171f  2
            eor wzone                       ; 1721  4
            sta $04c8,y                     ; 1724  5
            rts                             ; 1727  6
; Meldung zum Grund WHY; Carry = zu wenige gute Lagen. 0 = Laufwerk 8 fehlt ganz
whymsg      lda $02ec                       ; 1728  4    WHY
            cmp #$02                        ; 172b  2
            beq wy1                         ; 172d  2/3
            bcs wy2                         ; 172f  2/3
            lda #<t_enoans                  ; 1731  2
            ldy #>t_enoans                  ; 1733  2
            jsr print                       ; 1735  6
            clc                             ; 1738  2
            rts                             ; 1739  6
wy1         lda #<t_eclk                    ; 173a  2
            ldy #>t_eclk                    ; 173c  2
            jsr print                       ; 173e  6
            clc                             ; 1741  2
            rts                             ; 1742  6
wy2         lda #<t_ecal                    ; 1743  2
            ldy #>t_ecal                    ; 1745  2
            jsr print                       ; 1747  6
            sec                             ; 174a  2
            rts                             ; 174b  6
; ================================================================ Batch-Lauf auf einer Diskette
batch       lda #$00                        ; 174c  2
            sta msel                        ; 174e  4
            lda #$00                        ; 1751  2
            sta $02b4                       ; 1753  4    DIRTY
            lda #$ff                        ; 1756  2
            sta $02b2                       ; 1758  4    CALZ
            lda #$dc                        ; 175b  2
            sta $02b8                       ; 175d  4    DUR
            lda #$05                        ; 1760  2
            sta $02b9                       ; 1762  4
            lda #$01                        ; 1765  2
            sta $02ae                       ; 1767  4    TRY
            lda #$ff                        ; 176a  2    noch keine Zone gemessen
            ldx #$2b                        ; 176c  2
ba3         sta calres,x                    ; 176e  5
            dex                             ; 1771  2
            bpl ba3                         ; 1772  2/3
            lda #$00                        ; 1774  2
            jsr count                       ; 1776  6
            stx chosen                      ; 1779  4
; Laufwerkstest, noch ohne Diskette
dt1         lda #<t_clr                     ; 177c  2
            ldy #>t_clr                     ; 177e  2
            jsr print                       ; 1780  6
            lda #<t_head                    ; 1783  2
            ldy #>t_head                    ; 1785  2
            jsr print                       ; 1787  6
            lda #<t_test                    ; 178a  2
            ldy #>t_test                    ; 178c  2
            jsr print                       ; 178e  6
            jsr getmod                      ; 1791  6
            jsr $4506                       ; 1794  6
            beq dt2                         ; 1797  2/3
            ldx #$04                        ; 1799  2
            ldy #$00                        ; 179b  2
            jsr at                          ; 179d  6
            jsr $4503                       ; 17a0  6
            ldx #$06                        ; 17a3  2
            ldy #$00                        ; 17a5  2
            jsr at                          ; 17a7  6
            jsr whymsg                      ; 17aa  6
            lda #<t_dhalt                   ; 17ad  2
            ldy #>t_dhalt                   ; 17af  2
            jsr print                       ; 17b1  6
            lda #$08                        ; 17b4  2
            jsr key                         ; 17b6  6
            bcc dt1                         ; 17b9  2/3
            jmp menu                        ; 17bb  3
dt2         jsr done                        ; 17be  6
            lda #<t_ask                     ; 17c1  2
            ldy #>t_ask                     ; 17c3  2
            jsr print                       ; 17c5  6
            ldx chosen                      ; 17c8  4
            jsr spuren                      ; 17cb  6
            lda #<t_ask2                    ; 17ce  2
            ldy #>t_ask2                    ; 17d0  2
            jsr print                       ; 17d2  6
            jsr minutes                     ; 17d5  6
            jsr num                         ; 17d8  6
            lda #<t_ask3                    ; 17db  2
            ldy #>t_ask3                    ; 17dd  2
            jsr print                       ; 17df  6
            lda #$06                        ; 17e2  2
            jsr key                         ; 17e4  6
            bcc ba2                         ; 17e7  2/3
            jmp menu                        ; 17e9  3
ba2         lda #<t_clr                     ; 17ec  2
            ldy #>t_clr                     ; 17ee  2
            jsr print                       ; 17f0  6
            lda #<t_frame                   ; 17f3  2
            ldy #>t_frame                   ; 17f5  2
            jsr print                       ; 17f7  6
            ldx chosen                      ; 17fa  4
            jsr spuren                      ; 17fd  6
            lda #<t_karte                   ; 1800  2
            ldy #>t_karte                   ; 1802  2
            jsr print                       ; 1804  6
            lda #<t_frame2                  ; 1807  2
            ldy #>t_frame2                  ; 1809  2
            jsr print                       ; 180b  6
            jsr unlink                      ; 180e  6
bl          lda $02b5                       ; 1811  4    STOPREQ
            bne bl0                         ; 1814  2/3
            jsr pick                        ; 1816  6
            bcc bl1                         ; 1819  2/3
bl0         jmp bend                        ; 181b  3
bl1         lda $a2                         ; 181e  3
            sta $02b6                       ; 1820  4    T0
            lda $a1                         ; 1823  3
            sta $02b7                       ; 1825  4
            lda #$01                        ; 1828  2
            sta $02ae                       ; 182a  4    TRY
            lda #$00                        ; 182d  2
            sta $02b4                       ; 182f  4    DIRTY
            jsr map                         ; 1832  6
            ldx #$15                        ; 1835  2
            ldy #$00                        ; 1837  2
            jsr at                          ; 1839  6
            lda #<t_help                    ; 183c  2
            ldy #>t_help                    ; 183e  2
            jsr print                       ; 1840  6
            jsr minutes                     ; 1843  6
            jsr num                         ; 1846  6
            lda #<t_minutes                 ; 1849  2
            ldy #>t_minutes                 ; 184b  2
            jsr print                       ; 184d  6
            jsr clrstep                     ; 1850  6
            jsr spurline                    ; 1853  6
            jsr setzone                     ; 1856  6
            lda $02b2                       ; 1859  4    CALZ
            cmp zidx                        ; 185c  4
            bne blm                         ; 185f  2/3
            jmp bl3                         ; 1861  3
blm         jsr clrcal                      ; 1864  6
            jsr calhead                     ; 1867  6
            lda #<t_calrun                  ; 186a  2
            ldy #>t_calrun                  ; 186c  2
            jsr print                       ; 186e  6
            jsr calib                       ; 1871  6
            bne bl6                         ; 1874  2/3
calok       lda $02aa                       ; 1876  4    GUTE
            jsr calsave                     ; 1879  6
            jmp bl3                         ; 187c  3
bl6         pha                             ; 187f  3
            cmp #$08                        ; 1880  2
            beq bl2                         ; 1882  2/3
            pla                             ; 1884  4
            jsr errmsg                      ; 1885  6
            lda #$04                        ; 1888  2
blh         jsr halt                        ; 188a  6
            bcs bl0                         ; 188d  2/3
            jmp bl                          ; 188f  3
bl2         pla                             ; 1892  4
            jsr clrcal                      ; 1893  6
            jsr calhead                     ; 1896  6
            ldx #$0d                        ; 1899  2    gemessener Takt des Laufwerks
            ldy #$01                        ; 189b  2
            jsr at                          ; 189d  6
            jsr $4503                       ; 18a0  6
            ldx #$16                        ; 18a3  2
            ldy #$00                        ; 18a5  2
            jsr at                          ; 18a7  6
            jsr whymsg                      ; 18aa  6
            bcc bl9                         ; 18ad  2/3
            lda #$00                        ; 18af  2    nur hier sind die Lagen gemessen
            jsr calsave                     ; 18b1  6
            ldx #$09                        ; 18b4  2
            ldy #$0e                        ; 18b6  2
            jsr at                          ; 18b8  6
            lda #<t_calbad                  ; 18bb  2
            ldy #>t_calbad                  ; 18bd  2
            jsr print                       ; 18bf  6
            jsr cells2                      ; 18c2  6
bl9         lda #$08                        ; 18c5  2
            bne blh                         ; 18c7  2/3
bl3         jsr thead                       ; 18c9  6
            jsr doread                      ; 18cc  6
            bcc bl5                         ; 18cf  2/3
            lda $02b3                       ; 18d1  4    nur unlesbar: ueberspringen
            beq bl4                         ; 18d4  2/3
            lda #$04                        ; 18d6  2
            jsr errmsg                      ; 18d8  6
            lda #$04                        ; 18db  2
            bne blh                         ; 18dd  2/3
bl4         lda #$02                        ; 18df  2
            bne bnext                       ; 18e1  2/3
bl5         jsr doenc                       ; 18e3  6
bw          jsr wloop                       ; 18e6  6
            cmp #$01                        ; 18e9  2
            bne bw1                         ; 18eb  2/4
            lda #$01                        ; 18ed  2
bnext       ldx $02a8                       ; 18ef  4    SPUR
            sta $02bf,x                     ; 18f2  5
            sec                             ; 18f5  2
            lda $a2                         ; 18f6  3
            sbc $02b6                       ; 18f8  4    T0
            sta $02b8                       ; 18fb  4    DUR
            lda $a1                         ; 18fe  3
            sbc $02b7                       ; 1900  4
            sta $02b9                       ; 1903  4
            clc                             ; 1906  2
            lda $02b8                       ; 1907  4    DUR
            adc #$1c                        ; 190a  2
            sta $02b8                       ; 190c  4    DUR
            lda $02b9                       ; 190f  4
            adc #$02                        ; 1912  2
            sta $02b9                       ; 1914  4
            jmp bl                          ; 1917  3
bw1         pha                             ; 191a  3
            lda $02b4                       ; 191b  4    DIRTY
            beq bw2                         ; 191e  2/3
            ldx $02a8                       ; 1920  4    SPUR
            lda #$03                        ; 1923  2
            sta $02bf,x                     ; 1925  5
            jsr map                         ; 1928  6
bw2         pla                             ; 192b  4
            jsr halt                        ; 192c  6
            bcs bend                        ; 192f  2/3
            ldx $02a8                       ; 1931  4    SPUR
            lda #$00                        ; 1934  2
            sta $02bf,x                     ; 1936  5
            jsr map                         ; 1939  6
            jsr clrw                        ; 193c  6
            jmp bw                          ; 193f  3

; --- anhalten: A = Fehler fuer STATUS; Carry = STOP
halt        sta $02                         ; 1942  3
            ldx #$18                        ; 1944  2
            ldy #$00                        ; 1946  2
            jsr at                          ; 1948  6
            lda #<t_halt                    ; 194b  2
            ldy #>t_halt                    ; 194d  2
            jsr print                       ; 194f  6
            lda #$08                        ; 1952  2
            jmp key                         ; 1954  3

; --- Ende: Karte bleibt stehen, darunter die Zahlen
bend        lda #$00                        ; 1957  2
            sta $02a8                       ; 1959  4    SPUR
            jsr map                         ; 195c  6
            jsr caltab                      ; 195f  6
            ldx #$0e                        ; 1962  2
            ldy #$00                        ; 1964  2
            jsr at                          ; 1966  6
            lda #<t_close                   ; 1969  2
            ldy #>t_close                   ; 196b  2
            jsr print                       ; 196d  6
            jsr unlink                      ; 1970  6
            lda #$20                        ; 1973  2
            ldx #$c8                        ; 1975  2
wi6517      sta $0657,x                     ; 1977  5
            sta $071f,x                     ; 197a  5
            dex                             ; 197d  2
            bne wi6517                      ; 197e  2/3
            ldx #$0f                        ; 1980  2
            ldy #$00                        ; 1982  2
            jsr at                          ; 1984  6
            lda #$00                        ; 1987  2
            jsr count                       ; 1989  6
            bne be1                         ; 198c  2/3
            lda #<t_finished                ; 198e  2
            ldy #>t_finished                ; 1990  2
            jsr print                       ; 1992  6
            jmp be2                         ; 1995  3
be1         lda #<t_halted                  ; 1998  2
            ldy #>t_halted                  ; 199a  2
            jsr print                       ; 199c  6
be2         lda #$01                        ; 199f  2
            jsr count                       ; 19a1  6
            jsr spuren                      ; 19a4  6
            lda #<t_cgood                   ; 19a7  2
            ldy #>t_cgood                   ; 19a9  2
            jsr print                       ; 19ab  6
            lda #$01                        ; 19ae  2
            sta final                       ; 19b0  4
            lda #$00                        ; 19b3  2
            jsr count                       ; 19b5  6
            beq be3                         ; 19b8  2/3
            jsr spuren                      ; 19ba  6
            lda #<t_copen                   ; 19bd  2
            ldy #>t_copen                   ; 19bf  2
            jsr print                       ; 19c1  6
            lda #$07                        ; 19c4  2
            sta final                       ; 19c6  4
be3         lda #$02                        ; 19c9  2
            jsr count                       ; 19cb  6
            beq be4                         ; 19ce  2/3
            lda #<t_cskip                   ; 19d0  2
            ldy #>t_cskip                   ; 19d2  2
            jsr print                       ; 19d4  6
            lda #$02                        ; 19d7  2
            jsr list                        ; 19d9  6
            lda #$04                        ; 19dc  2
            sta final                       ; 19de  4
be4         lda #$03                        ; 19e1  2
            jsr count                       ; 19e3  6
            beq be5                         ; 19e6  2/4
            lda #<t_cbad                    ; 19e8  2
            ldy #>t_cbad                    ; 19ea  2
            jsr print                       ; 19ec  6
            lda #$03                        ; 19ef  2
            jsr list                        ; 19f1  6
            lda #<t_cbad2                   ; 19f4  2
            ldy #>t_cbad2                   ; 19f6  2
            jsr print                       ; 19f8  6
            lda #$06                        ; 19fb  2
            sta final                       ; 19fd  4
be5         lda final                       ; 1a00  4
            sta $02                         ; 1a03  3
            jmp ende                        ; 1a05  3
ende        lda #<t_tomenu                  ; 1a08  2
            ldy #>t_tomenu                  ; 1a0a  2
            jsr print                       ; 1a0c  6
            lda #$07                        ; 1a0f  2
            jsr key                         ; 1a11  6
            jmp menu                        ; 1a14  3
final       .byte $00
chosen      .byte $00

; --- X Spuren ausgeben: 1 Spur, sonst n Spuren
spuren      stx anzahl                      ; 1a19  4
            jsr num                         ; 1a1c  6
            lda #<t_spur1                   ; 1a1f  2
            ldy #>t_spur1                   ; 1a21  2
            jsr print                       ; 1a23  6
            lda anzahl                      ; 1a26  4
            cmp #$01                        ; 1a29  2
            beq sp9                         ; 1a2b  2/3
            lda #<t_en                      ; 1a2d  2
            ldy #>t_en                      ; 1a2f  2
            jsr print                       ; 1a31  6
sp9         rts                             ; 1a34  6
anzahl      .byte $00

; --- X und Z = Zahl der Spuren mit Ergebnis A
count       sta $0d                         ; 1a36  3
            lda #$00                        ; 1a38  2
            sta $0f                         ; 1a3a  3
            ldx #$23                        ; 1a3c  2
co1         lda $02bf,x                     ; 1a3e  4/5
            cmp $0d                         ; 1a41  3
            bne co2                         ; 1a43  2/3
            inc $0f                         ; 1a45  5
co2         dex                             ; 1a47  2
            bne co1                         ; 1a48  2/3
            ldx $0f                         ; 1a4a  3
            rts                             ; 1a4c  6
list        sta lval                        ; 1a4d  4
            lda #$01                        ; 1a50  2
            sta $0f                         ; 1a52  3
li1         ldx $0f                         ; 1a54  3
            lda $02bf,x                     ; 1a56  4/5
            cmp lval                        ; 1a59  4
            bne li2                         ; 1a5c  2/3
            lda #$20                        ; 1a5e  2
            jsr out                         ; 1a60  6
            ldx $0f                         ; 1a63  3
            jsr num                         ; 1a65  6
li2         inc $0f                         ; 1a68  5
            lda #$23                        ; 1a6a  2
            cmp $0f                         ; 1a6c  3
            bcs li1                         ; 1a6e  2/3
            lda #$0d                        ; 1a70  2
            jmp out                         ; 1a72  3
lval        .byte $00                       ; nicht im Zeropage-Bereich: die Zahlenausgabe des BASIC benutzt $0D

; --- naechste offene Spur der Reihe nach; Carry = keine mehr
pick        ldx #$01                        ; 1a76  2
pi1         lda $02bf,x                     ; 1a78  4/5
            beq pi3                         ; 1a7b  2/3
            inx                             ; 1a7d  2
            cpx #$24                        ; 1a7e  2
            bne pi1                         ; 1a80  2/3
            sec                             ; 1a82  2
            rts                             ; 1a83  6
pi3         stx $02a8                       ; 1a84  4    SPUR
            clc                             ; 1a87  2
            rts                             ; 1a88  6

; --- Karte direkt in den Bildschirm: je Spur ein Zeichen, die Spalte steht in mcol (Trennstriche zwischen den Zonen)
; Gelb: Nummer der laufenden Spur (zwei Zeilen darueber) und darueber die Beschriftung ihrer Zone; SPUR = 0: nichts
map         ldx $02a8                       ; 1a89  4    SPUR
            lda mzone,x                     ; 1a8c  4/5
            sta mcur                        ; 1a8f  4
            ldx #$23                        ; 1a92  2
ma1         lda $02bf,x                     ; 1a94  4/5
            tay                             ; 1a97  2
            bne ma3                         ; 1a98  2/3
            cpx $02a8                       ; 1a9a  4    SPUR
            bne ma3                         ; 1a9d  2/3
            ldy #$04                        ; 1a9f  2
ma3         tya                             ; 1aa1  2
            clc                             ; 1aa2  2
            adc msel                        ; 1aa3  4
            tay                             ; 1aa6  2
            lda mch,y                       ; 1aa7  4/5
            sta $0d                         ; 1aaa  3
            lda mco,y                       ; 1aac  4/5
            pha                             ; 1aaf  3
            lda mcol,x                      ; 1ab0  4/5
            tay                             ; 1ab3  2
            pla                             ; 1ab4  4
            sta $d8c8,y                     ; 1ab5  5
            lda $0d                         ; 1ab8  3
            sta $04c8,y                     ; 1aba  5
            lda #$0e                        ; 1abd  2
            cpx $02a8                       ; 1abf  4    SPUR
            bne ma4                         ; 1ac2  2/3
            lda #$07                        ; 1ac4  2
ma4         sta $d878,y                     ; 1ac6  5
            sta $d8a0,y                     ; 1ac9  5
            lda mzone,x                     ; 1acc  4/5
            cmp mcur                        ; 1acf  4
            beq ma5                         ; 1ad2  2/3
            lda #$0e                        ; 1ad4  2
            bne ma6                         ; 1ad6  2/3
ma5         lda #$07                        ; 1ad8  2
ma6         sta $d850,y                     ; 1ada  5
            dex                             ; 1add  2
            beq ma7                         ; 1ade  2/3
            jmp ma1                         ; 1ae0  3
ma7         rts                             ; 1ae3  6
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
minutes     lda #$00                        ; 1b46  2
            jsr count                       ; 1b48  6
            stx $03                         ; 1b4b  3
            lda #$08                        ; 1b4d  2
            sta $fb                         ; 1b4f  3
            lda #$07                        ; 1b51  2
            sta $fc                         ; 1b53  3
            lda #$00                        ; 1b55  2
            sta $fd                         ; 1b57  3
mi1         lda $03                         ; 1b59  3
            beq mi2                         ; 1b5b  2/3
            clc                             ; 1b5d  2
            lda $fb                         ; 1b5e  3
            adc $02b8                       ; 1b60  4    DUR
            sta $fb                         ; 1b63  3
            lda $fc                         ; 1b65  3
            adc $02b9                       ; 1b67  4
            sta $fc                         ; 1b6a  3
            bcc mi3                         ; 1b6c  2/3
            inc $fd                         ; 1b6e  5
mi3         dec $03                         ; 1b70  5
            jmp mi1                         ; 1b72  3
mi2         ldx #$ff                        ; 1b75  2
mi4         inx                             ; 1b77  2
            sec                             ; 1b78  2
            lda $fb                         ; 1b79  3
            sbc #$10                        ; 1b7b  2
            sta $fb                         ; 1b7d  3
            lda $fc                         ; 1b7f  3
            sbc #$0e                        ; 1b81  2
            sta $fc                         ; 1b83  3
            lda $fd                         ; 1b85  3
            sbc #$00                        ; 1b87  2
            sta $fd                         ; 1b89  3
            bcs mi4                         ; 1b8b  2/3
            cpx #$00                        ; 1b8d  2
            bne mi5                         ; 1b8f  2/3
            inx                             ; 1b91  2
mi5         rts                             ; 1b92  6

; --- Menue, einzelne Spur, Batch-Lauf
moved       .byte $00

; --- nenc Sektoren ab Seite A wandeln
encode      sta $09                         ; 1b94  3    RAM unter dem BASIC lesbar
            lda #$36                        ; 1b96  2
            sta $01                         ; 1b98  3
            lda #$00                        ; 1b9a  2
            sta $04                         ; 1b9c  3
            sta $08                         ; 1b9e  3
            lda #$00                        ; 1ba0  2
            sta $0a                         ; 1ba2  3
            lda #$5c                        ; 1ba4  2
            sta $0b                         ; 1ba6  3
enc         lda #$00                        ; 1ba8  2
            sta $fb                         ; 1baa  3
            lda #$5a                        ; 1bac  2
            sta $fc                         ; 1bae  3
            lda #$08                        ; 1bb0  2
            sta $07                         ; 1bb2  3
            lda #$07                        ; 1bb4  2
            jsr byte                        ; 1bb6  6
            ldy #$00                        ; 1bb9  2
            sty $0c                         ; 1bbb  3
ed          lda ($08),y                     ; 1bbd  5/6
            eor $0c                         ; 1bbf  3
            sta $0c                         ; 1bc1  3
            lda ($08),y                     ; 1bc3  5/6
            jsr byte                        ; 1bc5  6
            iny                             ; 1bc8  2
            bne ed                          ; 1bc9  2/3
            lda $0c                         ; 1bcb  3
            jsr byte                        ; 1bcd  6
            lda #$00                        ; 1bd0  2
            jsr byte                        ; 1bd2  6
            lda #$00                        ; 1bd5  2
            jsr byte                        ; 1bd7  6
; verteilen nach Tabelle dest: 0-63 = Platz im Puffer, $FF = live, $FE = fest
            lda #$80                        ; 1bda  2
            sta $fd                         ; 1bdc  3
            lda #$61                        ; 1bde  2
            sta $fe                         ; 1be0  3
            lda #$00                        ; 1be2  2
            sta $fb                         ; 1be4  3
            lda #$5a                        ; 1be6  2
            sta $fc                         ; 1be8  3
            lda zdest                       ; 1bea  4
            sta $13                         ; 1bed  3
            lda zdest+1                     ; 1bef  4
            sta $14                         ; 1bf2  3
            lda #$45                        ; 1bf4  2
            sta $03                         ; 1bf6  3
            lda #$02                        ; 1bf8  2
            sta $0e                         ; 1bfa  3
dg          ldy #$00                        ; 1bfc  2
            lda ($fb),y                     ; 1bfe  5/6
            sta $06                         ; 1c00  3
            lda ($13),y                     ; 1c02  5/6
            cmp #$fe                        ; 1c04  2
            bne d0                          ; 1c06  2/3
            jmp dn                          ; 1c08  3
d0          bcs dl                          ; 1c0b  2/3
            tay                             ; 1c0d  2
            lda $06                         ; 1c0e  3
            sta ($0a),y                     ; 1c10  6
            jmp dn                          ; 1c12  3
dl          ldx #$07                        ; 1c15  2
            lda $06                         ; 1c17  3
            and #$80                        ; 1c19  2
            beq x0                          ; 1c1b  2/3
            ldx #$17                        ; 1c1d  2
x0          lda $06                         ; 1c1f  3
            and #$20                        ; 1c21  2
            beq y0                          ; 1c23  2/3
            txa                             ; 1c25  2
            ora #$27                        ; 1c26  2
            tax                             ; 1c28  2
y0          ldy #$00                        ; 1c29  2
            lda ($fd),y                     ; 1c2b  5/6
            sta $11                         ; 1c2d  3
            iny                             ; 1c2f  2
            lda ($fd),y                     ; 1c30  5/6
            ldy $04                         ; 1c32  3    Bit 15: zweites Paar, kommt nach Bit 7/6
            asl                             ; 1c34  2
            bcs v0                          ; 1c35  2/3
            lsr                             ; 1c37  2
            adc #$87                        ; 1c38  2
            sta $12                         ; 1c3a  3
            txa                             ; 1c3c  2
            sta ($11),y                     ; 1c3d  6
            jmp w0                          ; 1c3f  3
v0          lsr                             ; 1c42  2
            clc                             ; 1c43  2
            adc #$87                        ; 1c44  2
            sta $12                         ; 1c46  3
            txa                             ; 1c48  2
            and #$30                        ; 1c49  2
            asl                             ; 1c4b  2
            asl                             ; 1c4c  2
            ora ($11),y                     ; 1c4d  5/6
            sta ($11),y                     ; 1c4f  6
w0          clc                             ; 1c51  2
            lda $fd                         ; 1c52  3
            adc #$02                        ; 1c54  2
            sta $fd                         ; 1c56  3
            bcc z0                          ; 1c58  2/3
            inc $fe                         ; 1c5a  5
z0          ldx #$07                        ; 1c5c  2
            lda $06                         ; 1c5e  3
            and #$40                        ; 1c60  2
            beq x1                          ; 1c62  2/3
            ldx #$17                        ; 1c64  2
x1          lda $06                         ; 1c66  3
            and #$10                        ; 1c68  2
            beq y1                          ; 1c6a  2/3
            txa                             ; 1c6c  2
            ora #$27                        ; 1c6d  2
            tax                             ; 1c6f  2
y1          ldy #$00                        ; 1c70  2
            lda ($fd),y                     ; 1c72  5/6
            sta $11                         ; 1c74  3
            iny                             ; 1c76  2
            lda ($fd),y                     ; 1c77  5/6
            ldy $04                         ; 1c79  3
            asl                             ; 1c7b  2
            bcs v1                          ; 1c7c  2/3
            lsr                             ; 1c7e  2
            adc #$87                        ; 1c7f  2
            sta $12                         ; 1c81  3
            txa                             ; 1c83  2
            sta ($11),y                     ; 1c84  6
            jmp w1                          ; 1c86  3
v1          lsr                             ; 1c89  2
            clc                             ; 1c8a  2
            adc #$87                        ; 1c8b  2
            sta $12                         ; 1c8d  3
            txa                             ; 1c8f  2
            and #$30                        ; 1c90  2
            asl                             ; 1c92  2
            asl                             ; 1c93  2
            ora ($11),y                     ; 1c94  5/6
            sta ($11),y                     ; 1c96  6
w1          clc                             ; 1c98  2
            lda $fd                         ; 1c99  3
            adc #$02                        ; 1c9b  2
            sta $fd                         ; 1c9d  3
            bcc z1                          ; 1c9f  2/3
            inc $fe                         ; 1ca1  5
z1          ldx #$07                        ; 1ca3  2
            lda $06                         ; 1ca5  3
            and #$08                        ; 1ca7  2
            beq x2                          ; 1ca9  2/3
            ldx #$17                        ; 1cab  2
x2          lda $06                         ; 1cad  3
            and #$02                        ; 1caf  2
            beq y2                          ; 1cb1  2/3
            txa                             ; 1cb3  2
            ora #$27                        ; 1cb4  2
            tax                             ; 1cb6  2
y2          ldy #$00                        ; 1cb7  2
            lda ($fd),y                     ; 1cb9  5/6
            sta $11                         ; 1cbb  3
            iny                             ; 1cbd  2
            lda ($fd),y                     ; 1cbe  5/6
            ldy $04                         ; 1cc0  3
            asl                             ; 1cc2  2
            bcs v2                          ; 1cc3  2/3
            lsr                             ; 1cc5  2
            adc #$87                        ; 1cc6  2
            sta $12                         ; 1cc8  3
            txa                             ; 1cca  2
            sta ($11),y                     ; 1ccb  6
            jmp w2                          ; 1ccd  3
v2          lsr                             ; 1cd0  2
            clc                             ; 1cd1  2
            adc #$87                        ; 1cd2  2
            sta $12                         ; 1cd4  3
            txa                             ; 1cd6  2
            and #$30                        ; 1cd7  2
            asl                             ; 1cd9  2
            asl                             ; 1cda  2
            ora ($11),y                     ; 1cdb  5/6
            sta ($11),y                     ; 1cdd  6
w2          clc                             ; 1cdf  2
            lda $fd                         ; 1ce0  3
            adc #$02                        ; 1ce2  2
            sta $fd                         ; 1ce4  3
            bcc z2                          ; 1ce6  2/3
            inc $fe                         ; 1ce8  5
z2          ldx #$07                        ; 1cea  2
            lda $06                         ; 1cec  3
            and #$04                        ; 1cee  2
            beq x3                          ; 1cf0  2/3
            ldx #$17                        ; 1cf2  2
x3          lda $06                         ; 1cf4  3
            and #$01                        ; 1cf6  2
            beq y3                          ; 1cf8  2/3
            txa                             ; 1cfa  2
            ora #$27                        ; 1cfb  2
            tax                             ; 1cfd  2
y3          ldy #$00                        ; 1cfe  2
            lda ($fd),y                     ; 1d00  5/6
            sta $11                         ; 1d02  3
            iny                             ; 1d04  2
            lda ($fd),y                     ; 1d05  5/6
            ldy $04                         ; 1d07  3
            asl                             ; 1d09  2
            bcs v3                          ; 1d0a  2/3
            lsr                             ; 1d0c  2
            adc #$87                        ; 1d0d  2
            sta $12                         ; 1d0f  3
            txa                             ; 1d11  2
            sta ($11),y                     ; 1d12  6
            jmp w3                          ; 1d14  3
v3          lsr                             ; 1d17  2
            clc                             ; 1d18  2
            adc #$87                        ; 1d19  2
            sta $12                         ; 1d1b  3
            txa                             ; 1d1d  2
            and #$30                        ; 1d1e  2
            asl                             ; 1d20  2
            asl                             ; 1d21  2
            ora ($11),y                     ; 1d22  5/6
            sta ($11),y                     ; 1d24  6
w3          clc                             ; 1d26  2
            lda $fd                         ; 1d27  3
            adc #$02                        ; 1d29  2
            sta $fd                         ; 1d2b  3
            bcc z3                          ; 1d2d  2/3
            inc $fe                         ; 1d2f  5
z3
dn          inc $fb                         ; 1d31  5
            bne d1                          ; 1d33  2/3
            inc $fc                         ; 1d35  5
d1          inc $13                         ; 1d37  5
            bne d2                          ; 1d39  2/3
            inc $14                         ; 1d3b  5
d2          dec $03                         ; 1d3d  5
            beq dq                          ; 1d3f  2/3
            jmp dg                          ; 1d41  3
dq          dec $0e                         ; 1d44  5
            beq dr                          ; 1d46  2/3
            jmp dg                          ; 1d48  3
dr          clc                             ; 1d4b  2
            lda $0a                         ; 1d4c  3
            adc #$40                        ; 1d4e  2
            sta $0a                         ; 1d50  3
            bcc ds                          ; 1d52  2/3
            inc $0b                         ; 1d54  5
ds          inc $09                         ; 1d56  5
            inc $04                         ; 1d58  5
            lda $04                         ; 1d5a  3
            cmp nenc                        ; 1d5c  4
            beq encx                        ; 1d5f  2/3
            jmp enc                         ; 1d61  3
encx        lda #$37                        ; 1d64  2
            sta $01                         ; 1d66  3
            rts                             ; 1d68  6

; --- schreiben und pruefen; A = OK oder Fehler
dowrite     lda #$02                        ; 1d69  2
            jsr step                        ; 1d6b  6
            lda #<t_one                     ; 1d6e  2
            ldy #>t_one                     ; 1d70  2
            jsr print                       ; 1d72  6

; --- upload drive code with M-W, start with M-E
            jsr open15                      ; 1d75  6
            bcc wr2                         ; 1d78  2/3
wrx         jsr shut                        ; 1d7a  6
            lda #$03                        ; 1d7d  2
            rts                             ; 1d7f  6
wr2         lda $02a8                       ; 1d80  4    SPUR
            sta trk+7                       ; 1d83  4
            sta chkcmds+16                  ; 1d86  4
            lda zsect                       ; 1d89  4
            sta chkcmds+41                  ; 1d8c  4
            lda #$02                        ; 1d8f  2
            sta $10                         ; 1d91  3
            lda #<init                      ; 1d93  2
            ldy #>init                      ; 1d95  2
            jsr send                        ; 1d97  6
            bcs wrx2                        ; 1d9a  2/3
            lda #$c0                        ; 1d9c  2
            sta $fb                         ; 1d9e  3
            lda #$40                        ; 1da0  2
            sta $fc                         ; 1da2  3
            lda #$00                        ; 1da4  2
            ldx #$03                        ; 1da6  2
            ldy zcmdn                       ; 1da8  4
            jsr mwsend                      ; 1dab  6
            bcs wrx2                        ; 1dae  2/3
            lda #$40                        ; 1db0  2
            ldx #$06                        ; 1db2  2
            ldy #$09                        ; 1db4  2
            jsr mwsend                      ; 1db6  6
            bcs wrx2                        ; 1db9  2/3
            lda #$02                        ; 1dbb  2
            sta $10                         ; 1dbd  3
            lda #<trk                       ; 1dbf  2
            ldy #>trk                       ; 1dc1  2
            jsr send                        ; 1dc3  6
            bcc wr3                         ; 1dc6  2/3
wrx2        jmp wrx                         ; 1dc8  3
wr3

; --- quiet machine: no IRQ, screen or sprites
            sei                             ; 1dcb  2
            lda #$00                        ; 1dcc  2
            sta $d015                       ; 1dce  4    VIC: Sprites
            lda $d011                       ; 1dd1  4    VIC: Bildschirm
            and #$6f                        ; 1dd4  2
            sta $d011                       ; 1dd6  4    VIC: Bildschirm
            lda #$07                        ; 1dd9  2
            sta $dd00                       ; 1ddb  4    CIA 2: serielle Leitungen
            ldy #$28                        ; 1dde  2    > 1 frame, lets the DOS release the bus
dly         ldx #$00                        ; 1de0  2
dl2         dex                             ; 1de2  2
            bne dl2                         ; 1de3  2/3
            dey                             ; 1de5  2
            bne dly                         ; 1de6  2/3
rdy         bit $dd00                       ; 1de8  4    CIA 2: serielle Leitungen
            bvc wpr                         ; 1deb  2/4
            bmi rdy                         ; 1ded  2/3
            lda #$17                        ; 1def  2
            sta $dd00                       ; 1df1  4    CIA 2: serielle Leitungen
rd2         bit $dd00                       ; 1df4  4    CIA 2: serielle Leitungen
            bpl rd2                         ; 1df7  2/3
            lda #$07                        ; 1df9  2
            sta $dd00                       ; 1dfb  4    CIA 2: serielle Leitungen
            jmp pre                         ; 1dfe  3
wpr         lda #$27                        ; 1e01  2
            sta $dd00                       ; 1e03  4    CIA 2: serielle Leitungen
wp2         bit $dd00                       ; 1e06  4    CIA 2: serielle Leitungen
            bvc wp2                         ; 1e09  2/3
            lda #$03                        ; 1e0b  2
            jmp exit                        ; 1e0d  3

; --- 1344 Pufferbyte: Startimpuls auf CLK, 8 Datenbit im Abstand von 18 Takten, keine Quittung
pre         lda #$36                        ; 1e10  2    BASIC-ROM aus: dort liegen Tabellen
            sta $01                         ; 1e12  3
            lda #$00                        ; 1e14  2
            sta $0a                         ; 1e16  3
            lda #$5c                        ; 1e18  2
            sta $0b                         ; 1e1a  3
            lda zbuf+1                      ; 1e1c  4
            sta $0e                         ; 1e1f  3
            lda zbuf                        ; 1e21  4
            sta $03                         ; 1e24  3
            ldy #$28                        ; 1e26  2
pw          dey                             ; 1e28  2
            bne pw                          ; 1e29  2/3
pb          ldy #$00                        ; 1e2b  2
            lda ($0a),y                     ; 1e2d  5/6
            sta $06                         ; 1e2f  3
            lda #$17                        ; 1e31  2
            sta $dd00                       ; 1e33  4    CIA 2: serielle Leitungen
; 6 + 2 + 2 + 2 + 2 + 4 = 18 Takte
            lsr @w $06                      ; 1e36  6
            lda #$38                        ; 1e39  2
            ror                             ; 1e3b  2
            lsr                             ; 1e3c  2
            lsr                             ; 1e3d  2
            sta $dd00                       ; 1e3e  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e41  6
            lda #$38                        ; 1e44  2
            ror                             ; 1e46  2
            lsr                             ; 1e47  2
            lsr                             ; 1e48  2
            sta $dd00                       ; 1e49  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e4c  6
            lda #$38                        ; 1e4f  2
            ror                             ; 1e51  2
            lsr                             ; 1e52  2
            lsr                             ; 1e53  2
            sta $dd00                       ; 1e54  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e57  6
            lda #$38                        ; 1e5a  2
            ror                             ; 1e5c  2
            lsr                             ; 1e5d  2
            lsr                             ; 1e5e  2
            sta $dd00                       ; 1e5f  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e62  6
            lda #$38                        ; 1e65  2
            ror                             ; 1e67  2
            lsr                             ; 1e68  2
            lsr                             ; 1e69  2
            sta $dd00                       ; 1e6a  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e6d  6
            lda #$38                        ; 1e70  2
            ror                             ; 1e72  2
            lsr                             ; 1e73  2
            lsr                             ; 1e74  2
            sta $dd00                       ; 1e75  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e78  6
            lda #$38                        ; 1e7b  2
            ror                             ; 1e7d  2
            lsr                             ; 1e7e  2
            lsr                             ; 1e7f  2
            sta $dd00                       ; 1e80  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 1e83  6
            lda #$38                        ; 1e86  2
            ror                             ; 1e88  2
            lsr                             ; 1e89  2
            lsr                             ; 1e8a  2
            sta $dd00                       ; 1e8b  4    CIA 2: serielle Leitungen
            nop                             ; 1e8e  2
            nop                             ; 1e8f  2
            nop                             ; 1e90  2
            nop                             ; 1e91  2
            nop                             ; 1e92  2
            nop                             ; 1e93  2
            nop                             ; 1e94  2
            lda #$07                        ; 1e95  2
            sta $dd00                       ; 1e97  4    CIA 2: serielle Leitungen
            ldy #$08                        ; 1e9a  2    Zeit zum Ablegen
pg          dey                             ; 1e9c  2
            bne pg                          ; 1e9d  2/3
            inc $0a                         ; 1e9f  5
            bne pc                          ; 1ea1  2/3
            inc $0b                         ; 1ea3  5
pc          lda $03                         ; 1ea5  3
            bne pd                          ; 1ea7  2/3
            dec $0e                         ; 1ea9  5
pd          dec $03                         ; 1eab  5
            lda $03                         ; 1ead  3
            ora $0e                         ; 1eaf  3
            beq pe                          ; 1eb1  2/3
            jmp pb                          ; 1eb3  3
pe

; --- write phase: one pass of the unrolled sender per sector
            lda #$00                        ; 1eb6  2
            sta $04                         ; 1eb8  3
            lda #$38                        ; 1eba  2    nur ATN, CLK, DATA als Ausgang: ALR loescht Bit 0-2
            sta $dd02                       ; 1ebc  4    CIA 2: Richtung Port A
ws          ldy #$00                        ; 1ebf  2    coarse wait with timeout (~0.8 s)
            ldx #$00                        ; 1ec1  2
wc          bit $dd00                       ; 1ec3  4    CIA 2: serielle Leitungen
            bvc wg                          ; 1ec6  2/3
            dex                             ; 1ec8  2
            bne wc                          ; 1ec9  2/3
            dey                             ; 1ecb  2
            bne wc                          ; 1ecc  2/3
            lda #$02                        ; 1ece  2
            jmp (vtime)                     ; 1ed0  5
wg          ldy $04                         ; 1ed3  3
            bne fine                        ; 1ed5  2/3
            lda #$ff                        ; 1ed7  2    CIA 2 timers count the write phase
            sta $dd04                       ; 1ed9  4    CIA 2: Timer A
            sta $dd05                       ; 1edc  4    CIA 2: Timer A
            sta $dd06                       ; 1edf  4    CIA 2: Timer B
            sta $dd07                       ; 1ee2  4    CIA 2: Timer B
            lda #$59                        ; 1ee5  2
            sta $dd0f                       ; 1ee7  4    CIA 2: Steuerung B
            lda #$11                        ; 1eea  2
            sta $dd0e                       ; 1eec  4    CIA 2: Steuerung A
fine        nop                             ; 1eef  2    keep the timed branches below within one page
            nop                             ; 1ef0  2
            nop                             ; 1ef1  2
            nop                             ; 1ef2  2
            nop                             ; 1ef3  2
            nop                             ; 1ef4  2
            nop                             ; 1ef5  2
            nop                             ; 1ef6  2
            nop                             ; 1ef7  2
            nop                             ; 1ef8  2
            nop                             ; 1ef9  2
            nop                             ; 1efa  2
            nop                             ; 1efb  2
            nop                             ; 1efc  2
            nop                             ; 1efd  2
            nop                             ; 1efe  2
            nop                             ; 1eff  2
f0          bit $dd00                       ; 1f00  4    CIA 2: serielle Leitungen
            bmi f0                          ; 1f03  2/3
            nop                             ; 1f05  2
            nop                             ; 1f06  2
            nop                             ; 1f07  2
            nop                             ; 1f08  2
            bit $dd00                       ; 1f09  4    CIA 2: serielle Leitungen
            bmi s0                          ; 1f0c  2/3
            bit $24                         ; 1f0e  3
            nop                             ; 1f10  2
s0          bit $24                         ; 1f11  3
            nop                             ; 1f13  2
            bit $dd00                       ; 1f14  4    CIA 2: serielle Leitungen
            bpl s1                          ; 1f17  2/3
            bit $24                         ; 1f19  3
s1          nop                             ; 1f1b  2
            nop                             ; 1f1c  2
            nop                             ; 1f1d  2
            bit $dd00                       ; 1f1e  4    CIA 2: serielle Leitungen
            bmi s2                          ; 1f21  2/3
            nop                             ; 1f23  2
s2          nop                             ; 1f24  2
            nop                             ; 1f25  2
            nop                             ; 1f26  2
            bit $dd00                       ; 1f27  4    CIA 2: serielle Leitungen
            bpl s3                          ; 1f2a  2/3
            nop                             ; 1f2c  2
s3          iny                             ; 1f2d  2    Y = Sektor + 1
goslide     jmp $00                         ; 1f2e  3    Einsprung je nach Zone und Abgleich, siehe zslide
slide       .fill 58, $c9                   ; r Byte vor dem Ende: r + 1 Takte
            .byte $c5, $ea
slend       jmp $6a00                       ; 1f6d  3    vom C64 selbst erzeugt, siehe 'gen'
vback
            .word back1
vtime
            .word exit
back        jmp (vback)                     ; 1f74  5
back1       sty $04                         ; 1f77  3
            cpy zsect                       ; 1f79  4
            beq fin                         ; 1f7c  2/3
            jmp ws                          ; 1f7e  3
fin         lda #$00                        ; 1f81  2
            sta $dd0e                       ; 1f83  4    CIA 2: Steuerung A
            lda #$01                        ; 1f86  2
exit        pha                             ; 1f88  3
            lda #$37                        ; 1f89  2
            sta $01                         ; 1f8b  3
            lda $d011                       ; 1f8d  4    VIC: Bildschirm
            and #$7f                        ; 1f90  2
            ora #$10                        ; 1f92  2
            sta $d011                       ; 1f94  4    VIC: Bildschirm
            lda #$07                        ; 1f97  2
            sta $dd00                       ; 1f99  4    CIA 2: serielle Leitungen
            lda #$3f                        ; 1f9c  2
            sta $dd02                       ; 1f9e  4    CIA 2: Richtung Port A
            pla                             ; 1fa1  4
            cli                             ; 1fa2  2
            cmp #$01                        ; 1fa3  2
            beq verify                      ; 1fa5  2/3
            rts                             ; 1fa7  6
pause       lda $a2                         ; 1fa8  3    die Uhr nicht stellen, der Batch-Lauf misst damit
            sta pstart                      ; 1faa  4
pa1         bit $dd00                       ; 1fad  4    (bus access keeps the drive in step in VICE)
            lda $a2                         ; 1fb0  3
            sec                             ; 1fb2  2
            sbc pstart                      ; 1fb3  4
            cmp #$b4                        ; 1fb6  2
            bcc pa1                         ; 1fb8  2/3
            rts                             ; 1fba  6
pstart      .byte $00

; --- check the new track: GEOS gaps, then the data
verify      lda #$03                        ; 1fbc  2
            sta $02a7                       ; 1fbe  4    STAGE
            jsr pause                       ; 1fc1  6
            jsr done                        ; 1fc4  6
            lda #$03                        ; 1fc7  2
            jsr step                        ; 1fc9  6
            lda #$00                        ; 1fcc  2
            sta $90                         ; 1fce  3
            sta $0f                         ; 1fd0  3
            sta $06                         ; 1fd2  3
            jsr open15                      ; 1fd4  6
            bcs vf                          ; 1fd7  2/4
            lda #$09                        ; 1fd9  2
            sta $10                         ; 1fdb  3
            lda #<chkcmds                   ; 1fdd  2
            ldy #>chkcmds                   ; 1fdf  2
            jsr send                        ; 1fe1  6
            bcs vf                          ; 1fe4  2/4
            ldx #$0f                        ; 1fe6  2
            jsr $ffc6                       ; 1fe8  6    CHKIN
            bcs vf                          ; 1feb  2/4
            jsr $ffcf                       ; 1fed  6    CHRIN
            sta $03                         ; 1ff0  3
            jsr $ffcf                       ; 1ff2  6    gaps passed
            sta $0f                         ; 1ff5  3
            jsr $ffcf                       ; 1ff7  6    CHRIN
            sta $06                         ; 1ffa  3
            jsr $ffcc                       ; 1ffc  6    CLRCHN
            ldx $0f                         ; 1fff  3
            jsr num                         ; 2001  6
            lda #<t_of1                     ; 2004  2
            ldy #>t_of1                     ; 2006  2
            jsr print                       ; 2008  6
            ldx zchk                        ; 200b  4
            jsr num                         ; 200e  6
            lda #<t_of2                     ; 2011  2
            ldy #>t_of2                     ; 2013  2
            jsr print                       ; 2015  6
            lda $03                         ; 2018  3
            cmp #$01                        ; 201a  2
            bne vf                          ; 201c  2/3
            lda $0f                         ; 201e  3
            cmp zchk                        ; 2020  4
            beq vd                          ; 2023  2/3
vf          jsr shut                        ; 2025  6
            lda #$05                        ; 2028  2
            rts                             ; 202a  6
vd          jsr shut                        ; 202b  6
            jsr done                        ; 202e  6
            lda #$04                        ; 2031  2
            jsr step                        ; 2033  6
            lda #$01                        ; 2036  2
            sta $0e                         ; 2038  3
            jsr rdtrk                       ; 203a  6
            bcs ve                          ; 203d  2/3
            lda $07                         ; 203f  3
            beq good                        ; 2041  2/3
ve          lda #$06                        ; 2043  2
            rts                             ; 2045  6
good        jsr done                        ; 2046  6
            lda #$01                        ; 2049  2
            rts                             ; 204b  6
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
ztab        .byte $15, $16, $29, $4c, $00, $0b
            .byte $40, $05
            .word zc0
            .word zi0
            .word ze0
            .word zf0
            .word zd0
            .byte $13, $17, $25, $51, $00, $0c
            .byte $c0, $04
            .word zc1
            .word zi1
            .word ze1
            .word zf1
            .word zd1
            .byte $12, $18, $23, $63, $00, $0d
            .byte $80, $04
            .word zc2
            .word zi2
            .word ze2
            .word zf2
            .word zd2
            .byte $11, $19, $21, $3c, $00, $0e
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
            .fill 1745, $00
            .include "abgleich.asm"
            .logical $f500                  ; dorthin kopiert das Programm die Texte

; |{clr}
t_clr       .byte $0e, $93, $00

; |{home}{weiss}GEOS GAP REPAIR V0.95 by ZAK256{normal}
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
            .byte $d2, $20, $d6, $30, $2e, $39, $35, $20, $42, $59, $20, $da, $c1, $cb, $32, $35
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
t_menu2     .byte $0d, $0d, $20, $d3, $d4, $cf, $d0, $20, $3d, $20, $c5, $4e, $44, $45, $0d, $00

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

; |{weiss}GEOS GAP REPAIR V0.95{normal}
t_head      .byte $05, $c7, $c5, $cf, $d3, $20, $c7, $c1, $d0, $20, $d2, $c5, $d0, $c1, $c9, $d2
            .byte $20, $d6, $30, $2e, $39, $35, $9a, $0d, $00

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

; |{home}{weiss}GEOS GAP REPAIR V0.95{normal}
t_frame     .byte $13, $05, $c7, $c5, $cf, $d3, $20, $c7, $c1, $d0, $20, $d2, $c5, $d0, $c1, $c9
            .byte $d2, $20, $d6, $30, $2e, $39, $35, $9a, $20, $20, $20, $00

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
            .fill 1019, 0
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
