; C64: Abgleichmodul
;
; GEOS GAP REPAIR V0.96
; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.
; GENERATED FILE, do not edit. The source is in src/.
; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
; Hinter jedem Befehl: Adresse, Takte, Kommentar.
;
; Automatischer Abgleich: misst vor dem Lesen, bei welcher Verschiebung (ganze C64-Takte) die
; Uebertragung zwischen genau diesem C64 und diesem Laufwerk fehlerfrei ist, und nimmt die Mitte.
;
; Das Laufwerk fuehrt dafuer dieselbe Schleife wie beim Schreiben aus (build.timed_part), legt die
; Live-Bytes aber in 16 RAM-Zellen statt in $1C01. Der Kopf bleibt aus. Sichtbar sind jeweils die letzten
; 16 Live-Bytes; 17 Durchlaeufe mit 1 bis 17 Zeilen decken deshalb den ganzen Sektor ab.
;
; Davor misst der C64 den Takt des Laufwerks (drive_clock): einmal beim Rechnen, einmal bei Zugriffen auf $1800. Nur wenn
; beide Werte bei 1 MHz liegen, folgt der Abgleich. Grund eines Abbruchs in build.WHY, die Werte in kHz in build.KHZ.
;
; C64-Teil, liegt ab build.MODULE. L = Labels des Hauptprogramms. Rueckgabe in A: 0 = gut.

abgleich .block
            .logical $4500
            jmp start                       ; 4500  3    MODULE = messen, MODULE + 3 = Messwerte zeigen
            jmp show                        ; 4503  3
            lda #$01                        ; 4506  2    MODULE + 6 = nur der Laufwerkstest (Takt), braucht keine Diskette
            bne st1                         ; 4508  2/3
start       lda #$00                        ; 450a  2
st1         sta only                        ; 450c  4
            lda #$ff                        ; 450f  2    $FF = keine Lage gewaehlt
            sta $02a9                       ; 4511  4    LAGE
            lda #$00                        ; 4514  2
            ldx #$0d                        ; 4516  2
z0          sta $02e3,x                     ; 4518  5    GOODT
            dex                             ; 451b  2
            bpl z0                          ; 451c  2/3
            sta $15                         ; 451e  3
            tsx                             ; 4520  2
            stx $14                         ; 4521  3
            jsr prog.open15                 ; 4523  6
            bcs nodrv                       ; 4526  2/3
            lda #$01                        ; 4528  2
            sta $10                         ; 452a  3
            lda #<prog.init                 ; 452c  2
            ldy #>prog.init                 ; 452e  2
            jsr prog.send                   ; 4530  6
            bcs nodrv                       ; 4533  2/3
            lda #<clock                     ; 4535  2
            sta $fb                         ; 4537  3
            lda #>clock                     ; 4539  2
            sta $fc                         ; 453b  3
            ldy #$03                        ; 453d  2
            lda #$00                        ; 453f  2
            ldx #$03                        ; 4541  2
            jsr prog.mwsend                 ; 4543  6
            bcs nodrv                       ; 4546  2/3
            lda #$01                        ; 4548  2
            sta $10                         ; 454a  3
            lda #<me                        ; 454c  2
            ldy #>me                        ; 454e  2
            jsr prog.send                   ; 4550  6
            bcs nodrv                       ; 4553  2/3
            jsr quiet                       ; 4555  6
            jmp measure                     ; 4558  3
nodrv       lda #$04                        ; 455b  2
            sta result                      ; 455d  4
            jmp le1                         ; 4560  3

; --- Ruhe wie beim Schreiben: kein IRQ, Bildschirm aus. Dann warten, bis das Laufwerk bereit ist
quiet       sei                             ; 4563  2
            lda #$00                        ; 4564  2
            sta $d015                       ; 4566  4    VIC: Sprites
            lda $d011                       ; 4569  4    VIC: Bildschirm
            and #$6f                        ; 456c  2
            sta $d011                       ; 456e  4    VIC: Bildschirm
            lda #$07                        ; 4571  2
            sta $dd00                       ; 4573  4    CIA 2: serielle Leitungen
            lda #<mret                      ; 4576  2
            sta prog.vback                  ; 4578  4
            lda #>mret                      ; 457b  2
            sta prog.vback+1                ; 457d  4
            lda #<broken                    ; 4580  2
            sta prog.vtime                  ; 4582  4
            lda #>broken                    ; 4585  2
            sta prog.vtime+1                ; 4587  4
            ldy #$28                        ; 458a  2
q1          ldx #$00                        ; 458c  2
q2          dex                             ; 458e  2
            bne q2                          ; 458f  2/3
            dey                             ; 4591  2
            bne q1                          ; 4592  2/3
q3          dex                             ; 4594  2
            bne q4                          ; 4595  2/3
            dey                             ; 4597  2
            beq qx                          ; 4598  2/3
q4          bit $dd00                       ; 459a  4    CIA 2: serielle Leitungen
            bmi q3                          ; 459d  2/3
            lda #$17                        ; 459f  2
            sta $dd00                       ; 45a1  4    CIA 2: serielle Leitungen
q5          dex                             ; 45a4  2
            bne q7                          ; 45a5  2/3
            dey                             ; 45a7  2
            beq qx                          ; 45a8  2/3
q7          bit $dd00                       ; 45aa  4    CIA 2: serielle Leitungen
            bpl q5                          ; 45ad  2/3
            lda #$07                        ; 45af  2
            sta $dd00                       ; 45b1  4    CIA 2: serielle Leitungen
            rts                             ; 45b4  6
qx          jmp broken                      ; 45b5  3

; --- Takt des Laufwerks: Dauer beider Schleifen mit CIA 2 messen, Ergebnis nach el0 und el1 (je 3 Byte)
measure     ldx #$00                        ; 45b8  2
            jsr meas                        ; 45ba  6
            ldx #$03                        ; 45bd  2
            jsr meas                        ; 45bf  6
            ldx #$00                        ; 45c2  2
            ldy #$00                        ; 45c4  2
            jsr khz                         ; 45c6  6
            lda $11                         ; 45c9  3
            sta $02ed                       ; 45cb  4    KHZ
            lda $12                         ; 45ce  3
            sta $02ee                       ; 45d0  4
            ldx #$03                        ; 45d3  2
            ldy #$04                        ; 45d5  2
            jsr khz                         ; 45d7  6
            lda $11                         ; 45da  3
            sta $02ef                       ; 45dc  4
            lda $12                         ; 45df  3
            sta $02f0                       ; 45e1  4
            ldx #$02                        ; 45e4  2    beide zwischen KHZ_MIN und KHZ_MAX?
v1          sec                             ; 45e6  2
            lda $02ed,x                     ; 45e7  4/5  KHZ
            sbc #$de                        ; 45ea  2
            tay                             ; 45ec  2
            lda $02ee,x                     ; 45ed  4/5
            sbc #$03                        ; 45f0  2
            bne v2                          ; 45f2  2/3
            cpy #$15                        ; 45f4  2
            bcs v2                          ; 45f6  2/3
            dex                             ; 45f8  2
            dex                             ; 45f9  2
            bpl v1                          ; 45fa  2/3
            bmi v3                          ; 45fc  2/4
v2          lda #$02                        ; 45fe  2
            jmp fail                        ; 4600  3
v3          lda only                        ; 4603  4
            beq v5                          ; 4606  2/3
            lda #$00                        ; 4608  2
            jmp leave                       ; 460a  3
v5          lda #<head                      ; 460d  2
            sta $fb                         ; 460f  3
            lda #>head                      ; 4611  2
            sta $fc                         ; 4613  3
            ldy #$03                        ; 4615  2
            lda #$00                        ; 4617  2
            ldx #$03                        ; 4619  2
            jsr prog.mwsend                 ; 461b  6
            bcs nodrv2                      ; 461e  2/3
            ldx prog.zidx                   ; 4620  4
            lda tlo,x                       ; 4623  4/5
            sta $fb                         ; 4626  3
            lda thi,x                       ; 4628  4/5
            sta $fc                         ; 462b  3
            lda tn,x                        ; 462d  4/5
            tay                             ; 4630  2
            lda #$60                        ; 4631  2
            ldx #$03                        ; 4633  2
            jsr prog.mwsend                 ; 4635  6
            bcs nodrv2                      ; 4638  2/3
            lda #$01                        ; 463a  2
            sta $10                         ; 463c  3
            lda #<me                        ; 463e  2
            ldy #>me                        ; 4640  2
            jsr prog.send                   ; 4642  6
            bcc v4                          ; 4645  2/3
nodrv2      jmp nodrv                       ; 4647  3
v4          inc $15                         ; 464a  5
            jsr quiet                       ; 464c  6
            lda #$36                        ; 464f  2
            sta $01                         ; 4651  3
            ldy #$28                        ; 4653  2
q6          dey                             ; 4655  2
            bne q6                          ; 4656  2/3
            jmp values                      ; 4658  3
meas        lda #$00                        ; 465b  2
            sta $dd0e                       ; 465d  4    CIA 2: Steuerung A
            lda #$ff                        ; 4660  2
            sta $dd04                       ; 4662  4    CIA 2: Timer A
            sta $dd05                       ; 4665  4    CIA 2: Timer A
            sta $dd06                       ; 4668  4    CIA 2: Timer B
            sta $dd07                       ; 466b  4    CIA 2: Timer B
            lda #$59                        ; 466e  2    Timer B zaehlt die Unterlaeufe von Timer A
            sta $dd0f                       ; 4670  4    CIA 2: Steuerung B
            stx $0f                         ; 4673  3
            ldx #$00                        ; 4675  2
            ldy #$00                        ; 4677  2
            lda #$11                        ; 4679  2
t0          bit $dd00                       ; 467b  4    CIA 2: serielle Leitungen
            bvc t3                          ; 467e  2/3
            dex                             ; 4680  2
            bne t0                          ; 4681  2/3
            dey                             ; 4683  2
            bne t0                          ; 4684  2/3
t9          jmp broken                      ; 4686  3
t3          sta $dd0e                       ; 4689  4    CIA 2: Steuerung A
            lda #$00                        ; 468c  2
t4          bit $dd00                       ; 468e  4    CIA 2: serielle Leitungen
            bvs t5                          ; 4691  2/3
            dex                             ; 4693  2
            bne t4                          ; 4694  2/3
            dey                             ; 4696  2
            bne t4                          ; 4697  2/3
            beq t9                          ; 4699  2/3
t5          sta $dd0e                       ; 469b  4    CIA 2: Steuerung A
            ldx $0f                         ; 469e  3
            lda $dd04                       ; 46a0  4    CIA 2: Timer A
            eor #$ff                        ; 46a3  2
            sta el,x                        ; 46a5  5
            lda $dd05                       ; 46a8  4    CIA 2: Timer A
            eor #$ff                        ; 46ab  2
            sta el+1,x                      ; 46ad  5
            lda $dd06                       ; 46b0  4    CIA 2: Timer B
            eor #$ff                        ; 46b3  2
            sta el+2,x                      ; 46b5  5
            rts                             ; 46b8  6

; --- kHz = (Takte der Schleife * C64-Takt in kHz) / gemessene C64-Takte, durch Abziehen. Ergebnis in row/rep
khz         lda el,x                        ; 46b9  4/5
            sta $03                         ; 46bc  3
            lda el+1,x                      ; 46be  4/5
            sta $04                         ; 46c1  3
            lda el+2,x                      ; 46c3  4/5
            sta $06                         ; 46c6  3
            lda $02a6                       ; 46c8  4    0 = NTSC
            bne d0                          ; 46cb  2/3
            tya                             ; 46cd  2
            ora #$08                        ; 46ce  2
            tay                             ; 46d0  2
d0          lda konst,y                     ; 46d1  4/5
            sta $fb                         ; 46d4  3
            lda konst+1,y                   ; 46d6  4/5
            sta $fc                         ; 46d9  3
            lda konst+2,y                   ; 46db  4/5
            sta $fd                         ; 46de  3
            lda konst+3,y                   ; 46e0  4/5
            sta $fe                         ; 46e3  3
            lda #$00                        ; 46e5  2
            sta $11                         ; 46e7  3
            sta $12                         ; 46e9  3
d1          sec                             ; 46eb  2
            lda $fb                         ; 46ec  3
            sbc $03                         ; 46ee  3
            sta $fb                         ; 46f0  3
            lda $fc                         ; 46f2  3
            sbc $04                         ; 46f4  3
            sta $fc                         ; 46f6  3
            lda $fd                         ; 46f8  3
            sbc $06                         ; 46fa  3
            sta $fd                         ; 46fc  3
            lda $fe                         ; 46fe  3
            sbc #$00                        ; 4700  2
            sta $fe                         ; 4702  3
            bcc d9                          ; 4704  2/3
            inc $11                         ; 4706  5    hoechstens 9984
            bne d1                          ; 4708  2/4
            inc $12                         ; 470a  5
            lda $12                         ; 470c  3
            cmp #$27                        ; 470e  2
            bne d1                          ; 4710  2/4
d9          rts                             ; 4712  6
values

; --- Sollwerte senden
            ldx prog.zidx                   ; 4713  4
            lda elo,x                       ; 4716  4/5
            sta $fb                         ; 4719  3
            lda ehi,x                       ; 471b  4/5
            sta $fc                         ; 471e  3
            lda #$20                        ; 4720  2
            sta $03                         ; 4722  3
            lda #$02                        ; 4724  2
            sta $10                         ; 4726  3
e1          ldy #$00                        ; 4728  2
            lda ($fb),y                     ; 472a  5/6
            jsr tx                          ; 472c  6
            inc $fb                         ; 472f  5
            bne e2                          ; 4731  2/3
            inc $fc                         ; 4733  5
e2          lda $03                         ; 4735  3
            bne e3                          ; 4737  2/3
            dec $10                         ; 4739  5
e3          dec $03                         ; 473b  5
            lda $03                         ; 473d  3
            ora $10                         ; 473f  3
            bne e1                          ; 4741  2/3
            lda #$38                        ; 4743  2
            sta $dd02                       ; 4745  4    CIA 2: Richtung Port A

; --- alle Lagen durchprobieren
            lda #$08                        ; 4748  2
            sta $13                         ; 474a  3
s1          lda #$02                        ; 474c  2
            jsr try                         ; 474e  6
            ldx $13                         ; 4751  3
            sta $02e3,x                     ; 4753  5    GOODT
            dec $13                         ; 4756  5
            bpl s1                          ; 4758  2/3
; laengste Folge guter Lagen: pos = Ende + 1, blk = Laenge
            ldx #$00                        ; 475a  2
            stx $10                         ; 475c  3
            stx $03                         ; 475e  3
            stx $0f                         ; 4760  3
f1          lda $02e3,x                     ; 4762  4/5  GOODT
            bne f2                          ; 4765  2/3
            sta $03                         ; 4767  3
            beq f3                          ; 4769  2/3
f2          inc $03                         ; 476b  5
            lda $03                         ; 476d  3
            cmp $10                         ; 476f  3
            bcc f3                          ; 4771  2/3
            beq f3                          ; 4773  2/3
            sta $10                         ; 4775  3
            stx $0f                         ; 4777  3
f3          inx                             ; 4779  2
            cpx #$09                        ; 477a  2
            bne f1                          ; 477c  2/3
            lda $10                         ; 477e  3
            cmp #$02                        ; 4780  2
            bcc few                         ; 4782  2/3
; Mitte = Ende - (Laenge - 1) / 2; bei gerader Laenge die Lage, die naeher an 0 ist
            sec                             ; 4784  2
            sbc #$01                        ; 4785  2
            lsr                             ; 4787  2
            sta $03                         ; 4788  3
            bcc g1                          ; 478a  2/3
            lda $0f                         ; 478c  3
            sec                             ; 478e  2
            sbc $03                         ; 478f  3
            cmp #$05                        ; 4791  2
            bcc g1                          ; 4793  2/3
            inc $03                         ; 4795  5
g1          lda $0f                         ; 4797  3
            sec                             ; 4799  2
            sbc $03                         ; 479a  3
            sta $13                         ; 479c  3
            lda #$04                        ; 479e  2
            jsr try                         ; 47a0  6
            beq few                         ; 47a3  2/3
            lda #$00                        ; 47a5  2
            beq leave                       ; 47a7  2/3
few         lda #$03                        ; 47a9  2
            bne fail                        ; 47ab  2/3
broken      lda #$01                        ; 47ad  2
fail        sta $02ec                       ; 47af  4    WHY
            ldx $14                         ; 47b2  3
            txs                             ; 47b4  2
            lda #$08                        ; 47b5  2
leave       sta result                      ; 47b7  4
            lda #$3f                        ; 47ba  2
            sta $dd02                       ; 47bc  4    CIA 2: Richtung Port A
            lda #$07                        ; 47bf  2
            sta $dd00                       ; 47c1  4    CIA 2: serielle Leitungen
            ldy #$c8                        ; 47c4  2
l0          nop                             ; 47c6  2
            nop                             ; 47c7  2
            nop                             ; 47c8  2
            dey                             ; 47c9  2
            bne l0                          ; 47ca  2/3
            lda $15                         ; 47cc  3
            beq le1                         ; 47ce  2/3
            lda #$ff                        ; 47d0  2
            jsr tx                          ; 47d2  6
le1         lda #$37                        ; 47d5  2
            sta $01                         ; 47d7  3
            lda #<prog.back1                ; 47d9  2
            sta prog.vback                  ; 47db  4
            lda #>prog.back1                ; 47de  2
            sta prog.vback+1                ; 47e0  4
            lda #<prog.exit                 ; 47e3  2
            sta prog.vtime                  ; 47e5  4
            lda #>prog.exit                 ; 47e8  2
            sta prog.vtime+1                ; 47ea  4
            lda $d011                       ; 47ed  4    VIC: Bildschirm
            and #$7f                        ; 47f0  2
            ora #$10                        ; 47f2  2
            sta $d011                       ; 47f4  4    VIC: Bildschirm
            cli                             ; 47f7  2
; Antwortet das Laufwerk nicht, wuerde das KERNAL beim Schliessen endlos warten: nur die Dateitabelle leeren
            lda $02ec                       ; 47f8  4    WHY
            cmp #$01                        ; 47fb  2
            beq le2                         ; 47fd  2/4
            jsr prog.shut                   ; 47ff  6
            jmp le3                         ; 4802  3
le2         jsr $ffe7                       ; 4805  6    CLALL
le3         lda result                      ; 4808  4
            bne l9                          ; 480b  2/3

; --- Ergebnis fuer Anzeige und Fehlersuche: PEEK(681) = Lage + 4, PEEK(682) = Zahl der guten Lagen
            lda $13                         ; 480d  3
            sta $02a9                       ; 480f  4    LAGE
            lda $10                         ; 4812  3
            sta $02aa                       ; 4814  4    GUTE
            lda #$00                        ; 4817  2
l9          rts                             ; 4819  6

; --- Lage 'shift' (0 = -4) mit A Wiederholungen pruefen: A = 1 gut, 0 schlecht
try         sta $12                         ; 481a  3
            lda prog.zslide                 ; 481c  4
            sec                             ; 481f  2
            sbc $13                         ; 4820  3
            clc                             ; 4822  2
            adc #$04                        ; 4823  2
            sta prog.goslide+1              ; 4825  4
            lda #>prog.slide                ; 4828  2
            sta prog.goslide+2              ; 482a  4
y0          lda #$01                        ; 482d  2
            sta $0f                         ; 482f  3
y1          lda #$10                        ; 4831  2
            sta $11                         ; 4833  3
y2          jsr run                         ; 4835  6
            bcs y9                          ; 4838  2/3
            dec $11                         ; 483a  5
            bpl y2                          ; 483c  2/3
            dec $0f                         ; 483e  5
            bpl y1                          ; 4840  2/3
            dec $12                         ; 4842  5
            bne y0                          ; 4844  2/3
            lda #$01                        ; 4846  2
            rts                             ; 4848  6
y9          lda #$00                        ; 4849  2
            rts                             ; 484b  6

; --- ein Durchlauf mit Testsektor pos und Startwert row; Carry = falsch
run         ldy #$00                        ; 484c  2
            ldx #$00                        ; 484e  2
r1          bit $dd00                       ; 4850  4    CIA 2: serielle Leitungen
            bvs r2                          ; 4853  2/3
            dex                             ; 4855  2
            bne r1                          ; 4856  2/3
            dey                             ; 4858  2
            bne r1                          ; 4859  2/3
            jmp broken                      ; 485b  3
r2          ldy #$14                        ; 485e  2
r3          dey                             ; 4860  2
            bne r3                          ; 4861  2/3
            lda $11                         ; 4863  3
            jsr tx                          ; 4865  6
            lda $11                         ; 4868  3
            asl                             ; 486a  2
            asl                             ; 486b  2
            asl                             ; 486c  2
            asl                             ; 486d  2
            sta $fd                         ; 486e  3
            lda #$00                        ; 4870  2
            adc #$00                        ; 4872  2
            sta $fe                         ; 4874  3
            ldx $0f                         ; 4876  3
            clc                             ; 4878  2
            lda $fd                         ; 4879  3
            adc plo,x                       ; 487b  4/5
            php                             ; 487e  3
            jsr tx                          ; 487f  6
            plp                             ; 4882  4
            lda $fe                         ; 4883  3
            adc phi,x                       ; 4885  4/5
            jsr tx                          ; 4888  6
            lda $0f                         ; 488b  3
            sta $04                         ; 488d  3
            jmp prog.ws                     ; 488f  3
mret        ldy #$00                        ; 4892  2
            ldx #$00                        ; 4894  2
m1          bit $dd00                       ; 4896  4    CIA 2: serielle Leitungen
            bvc m2                          ; 4899  2/3
            dex                             ; 489b  2
            bne m1                          ; 489c  2/3
            dey                             ; 489e  2
            bne m1                          ; 489f  2/3
            jmp broken                      ; 48a1  3
m2          nop                             ; 48a4  2
            nop                             ; 48a5  2
            nop                             ; 48a6  2
            nop                             ; 48a7  2
            lda $dd00                       ; 48a8  4    CIA 2: serielle Leitungen
            eor #$80                        ; 48ab  2
            asl                             ; 48ad  2
            rts                             ; 48ae  6

; --- ein Byte senden wie beim Vorpuffer; X bleibt
tx          sta $06                         ; 48af  3
            lda #$17                        ; 48b1  2
            sta $dd00                       ; 48b3  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 48b6  6
            lda #$38                        ; 48b9  2
            ror                             ; 48bb  2
            lsr                             ; 48bc  2
            lsr                             ; 48bd  2
            sta $dd00                       ; 48be  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 48c1  6
            lda #$38                        ; 48c4  2
            ror                             ; 48c6  2
            lsr                             ; 48c7  2
            lsr                             ; 48c8  2
            sta $dd00                       ; 48c9  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 48cc  6
            lda #$38                        ; 48cf  2
            ror                             ; 48d1  2
            lsr                             ; 48d2  2
            lsr                             ; 48d3  2
            sta $dd00                       ; 48d4  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 48d7  6
            lda #$38                        ; 48da  2
            ror                             ; 48dc  2
            lsr                             ; 48dd  2
            lsr                             ; 48de  2
            sta $dd00                       ; 48df  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 48e2  6
            lda #$38                        ; 48e5  2
            ror                             ; 48e7  2
            lsr                             ; 48e8  2
            lsr                             ; 48e9  2
            sta $dd00                       ; 48ea  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 48ed  6
            lda #$38                        ; 48f0  2
            ror                             ; 48f2  2
            lsr                             ; 48f3  2
            lsr                             ; 48f4  2
            sta $dd00                       ; 48f5  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 48f8  6
            lda #$38                        ; 48fb  2
            ror                             ; 48fd  2
            lsr                             ; 48fe  2
            lsr                             ; 48ff  2
            sta $dd00                       ; 4900  4    CIA 2: serielle Leitungen
            lsr @w $06                      ; 4903  6
            lda #$38                        ; 4906  2
            ror                             ; 4908  2
            lsr                             ; 4909  2
            lsr                             ; 490a  2
            sta $dd00                       ; 490b  4    CIA 2: serielle Leitungen
            nop                             ; 490e  2
            nop                             ; 490f  2
            nop                             ; 4910  2
            nop                             ; 4911  2
            nop                             ; 4912  2
            nop                             ; 4913  2
            nop                             ; 4914  2
            lda #$07                        ; 4915  2
            sta $dd00                       ; 4917  4    CIA 2: serielle Leitungen
            ldy #$0e                        ; 491a  2
tg          dey                             ; 491c  2
            bne tg                          ; 491d  2/3
            rts                             ; 491f  6
me          .byte $05, $4d, $2d, $45, $00, $03
result      .byte $00
only        .byte $00
el          .byte $00, $00, $00, $00, $00, $00
konst       .byte $36, $12, $d9, $03        ; PAL, NTSC; eine halbe Einheit dazu, damit gerundet wird
            .byte $b7, $22, $cc, $03
            .byte $3f, $86, $fe, $03
            .byte $d8, $18, $f1, $03

; --- Zeile mit den Messwerten ab dem Cursor; ohne Messung nichts
show        lda $02ef                       ; 493e  4
            ora $02f0                       ; 4941  4
            beq h9                          ; 4944  2/3
            lda #<t_takt                    ; 4946  2
            ldy #>t_takt                    ; 4948  2
            jsr prog.print                  ; 494a  6
            ldx #$00                        ; 494d  2
            jsr mhz                         ; 494f  6
            lda #<t_bus                     ; 4952  2
            ldy #>t_bus                     ; 4954  2
            jsr prog.print                  ; 4956  6
            ldx #$02                        ; 4959  2
            jsr mhz                         ; 495b  6
            lda #<t_mhz                     ; 495e  2
            ldy #>t_mhz                     ; 4960  2
            jsr prog.print                  ; 4962  6
h9          rts                             ; 4965  6
mhz         lda $02ed,x                     ; 4966  4/5  1,234 aus kHz (unter 10000) in KHZ + X
            sta $03                         ; 4969  3
            lda $02ee,x                     ; 496b  4/5
            sta $04                         ; 496e  3
            ldx #$03                        ; 4970  2
h1          ldy #$30                        ; 4972  2
h2          sec                             ; 4974  2
            lda $03                         ; 4975  3
            sbc zlo,x                       ; 4977  4/5
            pha                             ; 497a  3
            lda $04                         ; 497b  3
            sbc zhi,x                       ; 497d  4/5
            bcc h3                          ; 4980  2/3
            sta $04                         ; 4982  3
            pla                             ; 4984  4
            sta $03                         ; 4985  3
            iny                             ; 4987  2
            bne h2                          ; 4988  2/3
h3          pla                             ; 498a  4
            tya                             ; 498b  2
            jsr $ffd2                       ; 498c  6    CHROUT
            cpx #$03                        ; 498f  2
            bne h4                          ; 4991  2/3
            lda #$2c                        ; 4993  2
            jsr $ffd2                       ; 4995  6    CHROUT
h4          dex                             ; 4998  2
            bpl h1                          ; 4999  2/3
            rts                             ; 499b  6
zlo         .byte $01, $0a, $64, $e8
zhi         .byte $00, $00, $00, $03
t_takt      .byte $d4, $41, $4b, $54, $20, $00
t_bus       .byte $20, $cd, $c8, $5a, $2c, $20, $c2, $55, $53, $5a, $55, $47, $52, $49, $46, $46
            .byte $20, $00
t_mhz       .byte $20, $cd, $c8, $5a, $00
clock
            .include "floppy-takt.asm"
            .fill 10, 0                     ; auf volle 32 Byte
head
            .include "floppy-abgleich-kopf.asm"
plo         .byte $e0, $f0
phi         .byte $05, $06
tn          .byte $11, $11, $12, $13
tlo         .byte $d9, $f9, $19, $59
thi         .byte $4e, $50, $53, $55
elo         .byte $99, $99, $b9, $99
ehi         .byte $4a, $4a, $4c, $4a
            .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $de, $f7
            .byte $bb, $5a, $df, $67, $f7, $79, $ec, $f9, $ad, $b7, $65, $59, $f6, $ce, $df, $9a
            .byte $ee, $b7, $67, $7d, $7a, $be, $dc, $ea, $ea, $bd, $d3, $6d, $3d, $3e, $ef, $9e
            .byte $d7, $da, $b3, $77, $fa, $cf, $a7, $d5, $75, $32, $f3, $57, $4a, $db, $ee, $e4
            .byte $fa, $e9, $f5, $5b, $bd, $f9, $95, $75, $3b, $2f, $55, $77, $bb, $4d, $db, $2f
            .byte $6b, $bb, $67, $66, $fa, $bd, $6a, $e4, $ce, $5d, $7d, $bf, $65, $cd, $a6, $e6
            .byte $ad, $ba, $d5, $ad, $be, $c9, $64, $fa, $ef, $4a, $bc, $fa, $c9, $7e, $73, $79
            .byte $6e, $bb, $e7, $64, $d9, $55, $6e, $df, $3a, $f7, $5b, $7a, $ee, $ea, $ad, $79
            .byte $2e, $f3, $65, $7d, $ef, $6f, $bd, $2b, $65, $aa, $bb, $5c, $f7, $3a, $a6, $f7
            .byte $59, $aa, $5b, $9b, $29, $f7, $ef, $5f, $5a, $6b, $6f, $de, $ca, $ed, $d5, $de
            .byte $e6, $d9, $6b, $ee, $b9, $a9, $fa, $9e, $f9, $b6, $db, $dd, $fa, $b7, $b7, $e6
            .byte $d6, $b6, $92, $d4, $cb, $b9, $d7, $7e, $c9, $f2, $9e, $dd, $7a, $fa, $a7, $9b
            .byte $3d, $4d, $ab, $6b, $3b, $b6, $b3, $d5, $59, $f5, $af, $d6, $e7, $39, $5d, $9c
            .byte $ce, $bd, $9f, $9a, $b5, $2f, $b7, $74, $be, $ce, $9e, $f9, $55, $2f, $fd, $3f
            .byte $65, $be, $72, $f5, $db, $cf, $74, $e9, $f5, $73, $9d, $3b, $be, $f6, $bd, $d7
            .byte $e7, $ae, $ad, $da, $ce, $5b, $fb, $39, $27, $2f, $af, $d5, $ad, $72, $ac, $b7
            .byte $55, $2f, $bd, $77, $be, $7b, $db, $6f, $4e, $db, $a5, $79, $fb, $2d, $bd, $b5
            .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $ed, $59
            .byte $2f, $5d, $97, $96, $f7, $d6, $65, $7d, $26, $ca, $97, $5f, $77, $b5, $7d, $e9
            .byte $37, $b3, $df, $b9, $4a, $dd, $a5, $eb, $d7, $3b, $b7, $3c, $cd, $4b, $96, $9c
            .byte $e6, $aa, $da, $d9, $fa, $b5, $9b, $99, $ba, $5d, $ec, $f7, $3e, $5b, $77, $b9
            .byte $29, $b9, $76, $da, $b5, $5d, $d4, $9f, $4a, $59, $f5, $76, $cb, $7d, $92, $97
            .byte $6d, $d6, $e7, $57, $66, $a9, $a7, $65, $39, $cf, $6d, $dd, $4a, $de, $bd, $3a
            .byte $b5, $39, $73, $ba, $af, $5d, $55, $27, $65, $7d, $b3, $d5, $b7, $76, $6b, $d9
            .byte $57, $d6, $e7, $e9, $6f, $db, $66, $a7, $cd, $fd, $a6, $a9, $5b, $4f, $9d, $bd
            .byte $de, $ab, $74, $9d, $3a, $6b, $dd, $5a, $eb, $bd, $f3, $e9, $d5, $52, $dd, $bb
            .byte $ca, $4e, $65, $39, $bb, $af, $d5, $b9, $5a, $e9, $ad, $24, $f9, $ad, $ad, $a4
            .byte $e9, $eb, $fd, $a6, $f7, $4a, $6a, $95, $ad, $52, $fb, $b7, $2b, $7e, $ef, $99
            .byte $2f, $2d, $b7, $7b, $de, $ab, $5e, $f4, $cf, $db, $6b, $e9, $f6, $eb, $aa, $9b
            .byte $6d, $55, $a7, $dc, $b5, $f6, $e4, $fe, $cb, $79, $6f, $b7, $57, $dd, $5b, $2b
            .byte $2e, $cd, $a7, $59, $ce, $5d, $bb, $99, $ca, $cf, $7c, $fd, $de, $7a, $d7, $a4
            .byte $cb, $ad, $66, $b5, $d9, $6e, $52, $b9, $49, $4f, $fd, $a7, $26, $b3, $db, $d9
            .byte $77, $d9, $65, $55, $b9, $db, $fb, $77, $4e, $ea, $ad, $dd, $69, $b7, $57, $ee
            .byte $fb, $5e, $d2, $fe, $a9, $bb, $9a, $d7, $da, $d6, $77, $6b, $3d, $7b, $fc, $d5
            .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $55, $de, $f7
            .byte $bb, $7c, $df, $67, $f7, $cb, $ec, $f9, $ad, $7b, $65, $59, $f6, $eb, $df, $9a
            .byte $ee, $f5, $67, $7d, $7a, $ea, $dc, $ea, $ea, $ae, $d3, $6d, $3d, $ac, $ef, $9e
            .byte $d7, $72, $b3, $77, $fa, $7f, $a7, $d5, $75, $dc, $f3, $57, $4a, $9a, $ee, $e4
            .byte $fa, $52, $f5, $5b, $bd, $52, $95, $75, $3b, $4e, $55, $77, $bb, $de, $db, $2f
            .byte $6b, $97, $67, $66, $fa, $9e, $6a, $e4, $ce, $9b, $7d, $bf, $65, $97, $a6, $e6
            .byte $ad, $5d, $d5, $ad, $be, $4b, $64, $fa, $ef, $95, $bc, $fa, $c9, $7b, $73, $79
            .byte $6e, $dc, $e7, $64, $d9, $ce, $6e, $df, $3a, $7e, $5b, $7a, $ee, $7b, $ad, $79
            .byte $2e, $7f, $65, $7d, $ef, $d7, $bd, $2b, $65, $7b, $bb, $5c, $f7, $6f, $a6, $f7
            .byte $59, $cd, $5b, $9b, $29, $92, $ef, $5f, $5a, $9d, $6f, $de, $ca, $4d, $d5, $de
            .byte $e6, $4f, $6b, $ee, $b9, $9c, $fa, $9e, $f9, $9c, $db, $dd, $fa, $6c, $b7, $e6
            .byte $d6, $aa, $92, $d4, $cb, $7e, $d7, $7e, $c9, $4b, $9e, $dd, $7a, $b5, $a7, $9b
            .byte $3d, $4e, $ab, $6b, $3b, $72, $b3, $d5, $59, $f6, $af, $d6, $e7, $b5, $5d, $9c
            .byte $ce, $5a, $9f, $9a, $b5, $aa, $b7, $74, $be, $95, $9e, $f9, $55, $9b, $fd, $3f
            .byte $65, $9b, $72, $f5, $db, $72, $74, $e9, $f5, $9b, $9d, $3b, $be, $bd, $bd, $d7
            .byte $e7, $6b, $ad, $da, $ce, $b6, $fb, $39, $27, $db, $af, $d5, $ad, $5e, $ac, $b7
            .byte $55, $77, $bd, $77, $be, $4b, $db, $6f, $4e, $6f, $a5, $79, $fb, $b6, $bd, $b5
            .byte $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $55, $ed, $59
            .byte $2f, $9f, $97, $96, $f7, $b5, $65, $7d, $26, $d3, $97, $5f, $77, $7e, $7d, $e9
            .byte $37, $f3, $df, $b9, $4a, $aa, $a5, $eb, $d7, $d6, $b7, $3c, $cd, $5b, $96, $9c
            .byte $e6, $bc, $da, $d9, $fa, $ba, $9b, $99, $ba, $7d, $ec, $f7, $3e, $cb, $77, $b9
            .byte $29, $b3, $76, $da, $b5, $b6, $d4, $9f, $4a, $dd, $f5, $76, $cb, $cf, $92, $97
            .byte $6d, $53, $e7, $57, $66, $ef, $a7, $65, $39, $bf, $6d, $dd, $4a, $df, $bd, $3a
            .byte $b5, $d7, $73, $ba, $af, $b3, $55, $27, $65, $ea, $b3, $d5, $b7, $cd, $6b, $d9
            .byte $57, $93, $e7, $e9, $6f, $5b, $66, $a7, $cd, $4c, $a6, $a9, $5b, $f6, $9d, $bd
            .byte $de, $aa, $74, $9d, $3a, $b6, $dd, $5a, $eb, $76, $f3, $e9, $d5, $75, $dd, $bb
            .byte $ca, $ed, $65, $39, $bb, $dc, $d5, $b9, $5a, $5a, $ad, $24, $f9, $cb, $ad, $a4
            .byte $e9, $52, $fd, $a6, $f7, $db, $6a, $95, $ad, $ab, $fb, $b7, $2b, $4c, $ef, $99
            .byte $2f, $eb, $b7, $7b, $de, $ba, $5e, $f4, $cf, $5a, $6b, $e9, $f6, $5a, $aa, $9b
            .byte $6d, $ef, $a7, $dc, $b5, $dd, $e4, $fe, $cb, $96, $6f, $b7, $57, $77, $5b, $2b
            .byte $2e, $7d, $a7, $59, $ce, $7f, $bb, $99, $ca, $9b, $7c, $fd, $de, $ca, $d7, $a4
            .byte $cb, $db, $66, $b5, $d9, $bb, $52, $b9, $49, $b3, $fd, $a7, $26, $b6, $db, $d9
            .byte $77, $af, $65, $55, $b9, $f4, $fb, $77, $4e, $6f, $ad, $dd, $69, $b6, $57, $ee
            .byte $fb, $d6, $d2, $fe, $a9, $5c, $9a, $d7, $da, $ae, $77, $6b, $3d, $75, $fc, $d5
            .include "floppy-abgleich-zone1.asm"
            .fill 25, 0                     ; auf volle 32 Byte
            .include "floppy-abgleich-zone2.asm"
            .include "floppy-abgleich-zone3.asm"
            .fill 23, 0                     ; auf volle 32 Byte
            .include "floppy-abgleich-zone4.asm"
            .fill 14, 0                     ; auf volle 32 Byte
            .fill 71, $00
            .byte $55, $54, $aa, $53, $56, $5d, $b9, $95, $65, $31, $c7, $5c, $2f, $3d, $64, $d5
            .byte $59, $fb, $f7, $ef, $37, $ae, $fe, $d1, $44, $fa, $fd, $fb, $86, $a5, $8e, $f3
            .byte $79, $df, $ea, $40, $97, $5e, $65, $5e, $3d, $0d, $82, $b3, $9f, $42, $6b, $31
            .byte $74, $8e, $78, $01, $af, $75, $59, $00, $07, $04, $95, $89, $07, $54, $ac, $bb
            .byte $c2, $ea, $db, $2d, $36, $ce, $fd, $39, $f4, $83, $2d, $3c, $eb, $e9, $4c, $2e
            .byte $34, $c1, $ca, $17, $0a, $b5, $68, $8c, $25, $fb, $a0, $26, $e5, $f2, $1e, $5c
            .byte $97, $2b, $fb, $b3, $36, $86, $0f, $99, $7c, $e4, $77, $59, $c7, $fb, $70, $54
            .byte $67, $21, $73, $5d, $27, $bb, $b5, $ae, $e2, $69, $c0, $54, $df, $9d, $9a, $ce
            .byte $35, $46, $c0, $9f, $c9, $60, $57, $21, $7f, $e6, $31, $3f, $7d, $d2, $7c, $87
            .byte $0d, $d9, $69, $8d, $fe, $d4, $c8, $33, $d8, $de, $c6, $33, $cd, $be, $f7, $c2
            .byte $be, $cf, $f6, $f0, $8c, $82, $d9, $5b, $17, $d2, $52, $84, $5c, $ae, $7a, $66
            .byte $39, $65, $0c, $8a, $f6, $64, $d6, $40, $9d, $06, $5f, $ea, $7d, $c9, $99, $6f
            .byte $49, $93, $fd, $10, $59, $fc, $85, $f0, $b7, $85, $64, $26, $55, $2f, $85, $35
            .byte $e3, $e9, $ce, $3c, $95, $16, $e5, $48, $a4, $3d, $13, $34, $43, $75, $76, $76
            .byte $ed, $59, $d4, $c4, $6d, $f3, $2b, $6b, $d3, $28, $95, $b4, $7d, $11, $12, $1a
            .byte $61, $4f, $85, $4e, $e7, $55, $3b, $85, $c6, $e3, $6b, $ce, $27, $3e, $9c, $6a
            .byte $6f, $21, $ad, $3e, $19, $cd, $e6, $6f, $27, $a8, $60, $a4, $1f, $ed, $df, $59
            .byte $ee, $2c, $d3, $e5, $5b, $22, $6d, $f0, $2e, $7f, $9b, $aa, $b3, $93, $01, $14
            .byte $18, $99, $f0, $73, $cc, $3e, $ff, $70, $c9, $34, $2d, $57, $65, $45, $2b, $9c
            .byte $bb, $20, $c9, $6c, $bc, $fc, $0d, $6b, $08, $e2, $29, $b7, $a7, $c2, $bd, $9e
            .byte $88, $4b, $46, $05, $3f, $49, $f8, $de, $36, $04, $45, $7d, $6d, $a2, $6e, $be
            .byte $e3, $fc, $89, $ad, $9b, $f1, $ad, $6c, $02, $49, $1d, $d0, $9d, $1c, $b6, $9f
            .byte $fd, $2f, $e6, $25, $3e, $2b, $eb, $1c, $30, $53, $5d, $82, $30, $26, $a5, $ea
            .byte $4b, $b7, $f1, $f8, $a8, $a4, $31, $6b, $4f, $fa, $dd, $4b, $9e, $3f, $02, $47
            .byte $4b, $72, $24, $df, $23, $34, $d5, $b3, $0b, $26, $78, $10, $62, $8e, $cc, $94
            .byte $6a, $8a, $51, $01, $ea, $cd, $a0, $bc, $f8, $11, $02, $f5, $db, $40, $be, $83
            .byte $79, $21, $9c, $d4, $b7, $77, $f1, $78, $55, $83, $eb, $18, $fe, $3d, $71, $10
            .byte $f8, $6b, $0f, $de, $3d, $9c, $56, $b7, $25, $d2, $b9, $29, $7b, $4f, $ed, $4d
            .byte $c2, $61, $6c, $56, $3f, $33, $2d, $5e, $d9, $32, $65, $3c, $e5, $b7, $3a, $91
            .byte $1a, $82, $dc, $bc, $31, $16, $14, $7c, $81, $22, $05, $65, $ea, $48, $f3, $6b
            .byte $cd, $2d, $e9, $fd, $2f, $14, $4b, $e3, $d7, $43, $70, $ce, $6d, $aa, $c7, $69
            .byte $1e, $de, $ae, $ab, $85, $d0, $cb, $12, $cc, $56, $66, $f9, $b6, $65, $1b, $47
            .here
            .bend
