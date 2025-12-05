; Autor reseni: rastislav sery xseryra00
; Projekt 2 - INP 2025
; Souhlaskove modulovana samohlaskova sifra na architekture MIPS64

; DATA SEGMENT
                .data
msg:            .asciiz "rastislavsery" ; sem doplnte vase "jmenoprijmeni"
cipher:         .space  31 ; misto pro zapis zasifrovaneho textu


; zde si muzete nadefinovat vlastni promenne ci konstanty,
; napr. hodnoty posuvu pro jednotlive znaky sifrovacho klice
vowels:         .asciiz "aeiyou" 
asciiOffset:    .byte 96
overflowSub:    .byte 26


params_sys5:    .space  8 ; misto pro ulozeni adresy pocatku
                          ; retezce pro vypis pomoci syscall 5
                          ; (viz nize "funkce" print_string)

; CODE SEGMENT
                .text


main:           ; ZDE NAHRADTE KOD VASIM RESENIM
                daddi   r1, r0, msg
                daddi   r2, r0, cipher
                daddi   r5, r0, 122        ; 'z' = 122
                lbu     r8, asciiOffset(r0)
                dsubu   r5, r5, r8
                daddi   r6, r0, 122        ; r6 = 'z'

loop:           
                ;check if we are at end of the encrypted word
                lbu     r8, 0(r1)
                beqz    r8, end

                ;setup registers for next iteration
                lbu     r3, 0(r1)
                daddi   r10, r0, vowels

check_vowel:
                ;check if processed char is vowel
                lbu     r9, 0(r10)
                dsubu   r9, r3, r9
                beqz    r9, got_vowel
                
                daddi   r10, r10, 1
                lbu     r8, 0(r10)
                beqz    r8, got_consonant
                j       check_vowel

got_vowel:
                daddu   r3, r3, r5
                slti    r8, r3, 123        
                beqz    r8, overflowed     ; if result is more than ascii value of z , if r3 < 123 == false
                j       add_to_out

overflowed: 
                ;if the result is beyond z substact 26 - amount of letters in alphabet
                lbu     r8, overflowSub(r0)
                dsubu   r3, r3, r8
                j       add_to_out


got_consonant:
                lbu     r8, asciiOffset(r0)
                dsubu   r5, r3, r8         ;put offset for next vowel into register
                j       add_to_out

add_to_out:     
                sb      r3, 0(r2)
                daddi   r2, r2, 1
                daddi   r1, r1, 1
                j       loop

end:
                daddi   r4, r0, cipher
                jal     print_string
; NASLEDUJICI KOD NEMODIFIKUJTE!

                syscall 0   ; halt

print_string:   ; adresa retezce se ocekava v r4
                sw      r4, params_sys5(r0)
                daddi   r14, r0, params_sys5    ; adr pro syscall 5 musi do r14
                syscall 5   ; systemova procedura - vypis retezce na terminal
                jr      r31 ; return - r31 je urcen na return address
