                                             ; multi-segment executable file template.

data segment
    
 x1 db 1,11,21,31,1,11,21,31,1,11,21,31,1,11,21,31 ;1,11,21,31
 x2 db 8,18,28,38,8,18,28,38,8,18,28,38,8,18,28,38 ;8,18,28,38
 y1 db 1,1,1,1,7,7,7,7,13,13,13,13,19,19,19,19
 y2 db 5,5,5,5,11,11,11,11,17,17,17,17,23,23,23,23
 char db "123456789ABCDEF "
 attribute db 0B0h, 0D0h, 0B0h, 0D0h, 0D0h, 0B0h, 0D0h, 0B0h, 0B0h, 0D0h, 0B0h, 0D0h, 0D0h, 0B0h, 0D0h, 0FFh
 
     shuffler db 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15 
 white_square db 15   
  swap_square db 15
         mode db 0,0; used for di, si in check
          win db 0
 
 solution db "123456789ABCDEF",
          db "FEDCBA987654321",
          db 0B0h, 0D0h, 0B0h, 0D0h, 0D0h, 0B0h, 0D0h, 0B0h, 0B0h, 0D0h, 0B0h, 0D0h, 0D0h, 0B0h, 0D0h 
          db 0B0H, 0B0h, 0D0h, 0D0h, 0B0H, 0B0h, 0D0h, 0D0h, 0B0H, 0B0h, 0D0h, 0D0h, 0B0H, 0B0h, 0D0h
                 
      move_count db 0                 
           time1 dw 0
           time2 dw 0
       time_asci db "$$$ $"
 move_count_asci db "$$$ $"                 
                                  
 down_t db 99,99,99,99,00,1,2,3,4,5,6,7,8,9,10,11
   up_t db 4,5,6,7,8,9,10,11,12,13,14,15,99,99,99,99
right_t db 99,0,1,2,99,4,5,6,99,8,9,10,99,12,13,14
 left_t db 1,2,3,99,5,6,7,99,9,10,11,99,13,14,15,99 
  
 menu db 10, 13
      db "  Welcome To Loveeeey's Slide Puzzle ",10,13,10,13,10,13
      db "How would you like to solve the Puzzle?",10,13,10,13
      db "1-Numbers in ascending order.          ",10,13,10,13
      db "2-Numbers in descending order.         ",10,13,10,13
      db "3-Quit.                                ",10,13
      db "Game Mode: $"                           
      
   loading db 10,13,10,13,10,13
           db "         LOADING PLEASE WAIT...            $"
      load db 0
load_count db 0
 load_perc db "    %$ "
      done db "                  DONE              $" 

goodluck db "         GOOD LUCK & GOD SPEED        $"

final0 db "        Loveeey's Slide Puzzle       ",10,13,10,13
       db "Congratulations! You finished the game.  ",10,13
       db "Number of moves:                        ",
       db "Time elapsed    :     min               ",10,13, "$"
       
final1 db 10,13,10,13
       db "Want to play again?(y/n) $"
final2 db 10,13,10,13,10,13
       db "               GOODBYE               $"
             
    pkey db "press any key...$"
ends

stack segment
    dw   128  dup(0)
ends

code segment
start:
; set segment registers:
    mov ax, data
    mov ds, ax
    mov es, ax   
    
;;;; resize screen ;;;;;
    mov ax, 00h
    int 10h
;;;; cursor settings ;;;    
    mov ch, 32
    mov ah, 1
    int 10h
;;;;;;;;;;;;;;;;;;;;;;;;
    
    restart:
    
    mov white_square[0], 15   
    mov swap_square[0], 99
    mov mode[0], 0
    mov mode[1], 0
    mov win[0], 0                  
    mov move_count[0], 0                 
    mov time1[0], 0
    mov time2[0], 0
    mov load[0], 0
    mov load_count[0], 0
    mov load_perc[0]," "
    mov load_perc[1]," "
    
    mov ah, 06h
    mov al, 00h
    mov cl, 0
    mov dl, 39
    mov ch, 0
    mov dh, 24 
    mov bh, 07h
    int 10h
    
    call display_menu
    call shuffle
    call display_board
    
    mov ah, 0
    int 1ah
    mov time1[0], dx
    
    mov cx, 0
    again:
    
    call mouse_input
    call keyboard_input
    call swap_function
    call check_game
    
    cmp win[0],1
    je we_have_a_winner
    
    loop again
    
    we_have_a_winner:
    
    
    mov ah, 0
    int 1ah
    mov time2[0], dx
    
    call congrat
    
    jmp restart
    
    quit:
    
    mov al, 0
    mov ah, 6
    mov bh, 00
    mov bl, 0
    mov cl, 0
    mov dl, 40
    mov ch, 0
    mov dh, 80
    int 10h
    
    mov ax, 4c00h ; exit to operating system.
    int 21h    
ends     

; ... [previous code remains the same until the congrat proc] ...

congrat proc near
    pusha
    
    ;time computation in min
    mov bx, time1[0]
    mov dx, time2[0]    
    sub dx, bx
    
    mov ax, dx
    mov dx, 0
    mov bx, 18  ; 18.2 ticks per second
    div bx      ; convert ticks to seconds
    mov dx, 0
    mov bx, 60
    div bx      ; convert seconds to minutes (AX = minutes)
    
    ; Convert minutes to ASCII (time_asci)
    mov di, 2
    mov cx, 3
    mov bx, 10
   
    convertc:
       mov ah, 0
       div bl
       add ah, 30h
       mov time_asci[di], ah
       dec di 
    loop convertc:
    
    ; Remove leading zeros for time
    cmp time_asci[0], "0"
    jne skip0
    mov time_asci[0]," "
    
    cmp time_asci[1], "0"
    jne skip1
    mov time_asci[1]," "
    skip0:
    skip1:    
    
    ; Convert move count to ASCII (move_count_asci)
    mov al, move_count[0]
    mov di, 2
    mov cx, 3
    mov bx, 10
   
    convertb:
       mov ah, 0
       div bl
       add ah, 30h
       mov move_count_asci[di], ah
       dec di 
    loop convertb:
    
    ; Remove leading zeros for move count
    cmp move_count_asci[0], "0"
    jne skip0b
    mov move_count_asci[0]," "
    
    cmp move_count_asci[1], "0"
    jne skip1b
    mov move_count_asci[1]," "
    skip0b:
    skip1b:
    
    ; Clear screen
    mov ah, 06h
    mov al, 00h
    mov cl, 0
    mov dl, 39
    mov ch, 0
    mov dh, 24 
    mov bh, 07h
    int 10h    

    ; Display congratulation message
    mov dl, 0
    mov dh, 0
	mov bh, 0
	mov ah, 2
	int 10h
            
    lea dx, final0
    mov ah, 9
    int 21h     
    
    ; Display move count at correct position (row 5)
    mov dl, 17
    mov dh, 5
	mov bh, 0
	mov ah, 2
	int 10h
    
    lea dx, move_count_asci
    mov ah, 9
    int 21h
    
    ; Display time elapsed at correct position (row 6)
    mov dl, 17
    mov dh, 6
	mov bh, 0
	mov ah, 2
	int 10h
    
    lea dx, time_asci
    mov ah, 9
    int 21h 
    
    ; Ask to play again
    lea dx, final1
    mov ah, 9
    int 21h
    
    ; Get user input
    mov ah, 1
    int 21h
    
    cmp al, "n"
    je gameover:
    cmp al, "N"
    je gameover:
    jmp play_again
    
    gameover:
    lea dx, final2
    mov ah, 9
    int 21h
    jmp quit
    
    play_again: 
    
    popa
    ret
congrat endp

; ... [rest of the code remains the same] ...   
 
 
check_game proc near
    pusha 
    
    mov al, 15
    mul mode[0]
    mov ah, 0   
    mov di,ax
             
    mov ax, 0
    mov al, mode[1]         
    mov si, ax
    
    mov cx, 15
    check:
    
    mov al, solution[di]
    cmp al, char[si]
    jne check_done  

    inc di
    inc si
    loop check
    
    mov win[0],1 

    check_done:
    popa
    ret
check_game endp


keyboard_input proc near
    pusha
    
    mov ah, 1
    int 16h
    
    
    JZ no_keyboard         
      
    cmp al, "q"
    je q
    cmp al, "Q"
    je q 
    
    mov al, white_square[0]
             
    cmp ah, 48h
    je up
    cmp ah, 50h
    je down
    cmp ah, 4bh
    je left
    cmp ah, 4dh
    je right

    
    jmp invalid
    
    up:
    lea bx, up_t
    xlatb
    mov swap_square[0],al 
    jmp keyboard_done:
     
    down:
    lea bx, down_t
    xlatb
    mov swap_square[0],al
    jmp keyboard_done:
        
    left:
    lea bx, left_t
    xlatb
    mov swap_square[0],al
    jmp keyboard_done:
    
    
    right:
    lea bx, right_t
    xlatb
    mov swap_square[0],al
    jmp keyboard_done:
    
    q:
    jmp quit    
    
    keyboard_done:
    invalid:
    ;flush the keyboard buffer
    Mov Ah, 0Ch
    Mov Al, 0h
    int 21H
       
    no_keyboard:
    
    popa
    ret        
keyboard_input endp

Mouse_input Proc Near
   PushA
   
   mov ax, 3
   int 33h             

   Cmp Bx,0h
   JE  Done_Mouse
   
   ;check0
        Cmp Cx, 9h 
        JL mouse1
        Cmp Cx, 45h
        JG mouse1
        
        Cmp Dx, 9h
        JL mouse1
        Cmp Dx, 2dh
        JG mouse1
        
        Mov swap_square[0], 0   
        Jmp Done_Mouse

   mouse1:
        Cmp Cx, 5ah
        JL mouse2
        Cmp Cx, 95h
        JG mouse2
        
        Cmp Dx, 9h
        JL mouse2
        Cmp Dx, 2dh
        JG mouse2
        
        Mov swap_square[0], 1   
        Jmp Done_Mouse   
                 
   mouse2:
        Cmp Cx, 0aah
        JL mouse3
        Cmp Cx, 0e5h
        JG mouse3
        
        Cmp Dx, 9h
        JL mouse3
        Cmp Dx, 2dh
        JG mouse3
        
        Mov swap_square[0], 2   
        Jmp Done_Mouse    

   mouse3:
        Cmp Cx, 0fah
        JL mouse4
        Cmp Cx, 135h
        JG mouse4
        
        Cmp Dx, 9h
        JL mouse4
        Cmp Dx, 2dh
        JG mouse4
        
        Mov swap_square[0], 3   
        Jmp Done_Mouse   

   mouse4:
        Cmp Cx, 09h
        JL mouse5
        Cmp Cx, 045h
        JG mouse5
        
        Cmp Dx, 39h 
        JL mouse5
        Cmp Dx, 5dh
        JG mouse5
        
        Mov swap_square[0], 4   
        Jmp Done_Mouse

   mouse5:
        Cmp Cx, 5ah
        JL mouse6
        Cmp Cx, 95h
        JG mouse6
        
        Cmp Dx, 39h
        JL mouse6
        Cmp Dx, 5dh
        JG mouse6
        
        Mov swap_square[0], 5   
        Jmp Done_Mouse
        
   mouse6:
        Cmp Cx, 0aah
        JL mouse7
        Cmp Cx, 0e5h
        JG mouse7
        
        Cmp Dx, 39h
        JL mouse7
        Cmp Dx, 5dh
        JG mouse7
        
        Mov swap_square[0], 6   
        Jmp Done_Mouse

   mouse7:
        Cmp Cx, 0fah
        JL mouse8
        Cmp Cx, 135h
        JG mouse8
        
        Cmp Dx, 39h
        JL mouse8
        Cmp Dx, 5dh
        JG mouse8
        
        Mov swap_square[0], 7   
        Jmp Done_Mouse
        
   mouse8:
        Cmp Cx, 09h
        JL mouse9
        Cmp Cx, 45h
        JG mouse9
        
        Cmp Dx, 69h
        JL mouse9
        Cmp Dx, 8dh
        JG mouse9
        
        Mov swap_square[0], 8   
        Jmp Done_Mouse

   mouse9:
        Cmp Cx, 5ah
        JL mouse10
        Cmp Cx, 95h
        JG mouse10
        
        Cmp Dx, 69h
        JL mouse10
        Cmp Dx, 8dh
        JG mouse10
        
        Mov swap_square[0], 9   
        Jmp Done_Mouse   
                 
   mouse10:
        Cmp Cx, 0aah
        JL mouse11
        Cmp Cx, 0e5h
        JG mouse11
        
        Cmp Dx, 69h
        JL mouse11
        Cmp Dx, 8dh
        JG mouse11
        
        Mov swap_square[0], 10   
        Jmp Done_Mouse    

   mouse11:
        Cmp Cx, 0fah
        JL mouse12
        Cmp Cx, 135h
        JG mouse12
        
        Cmp Dx, 69h
        JL mouse12
        Cmp Dx, 8dh
        JG mouse12
        
        Mov swap_square[0], 11   
        Jmp Done_Mouse   

   mouse12:
        Cmp Cx, 09h
        JL mouse13
        Cmp Cx, 45h
        JG mouse13
        
        Cmp Dx, 99h
        JL mouse13
        Cmp Dx, 0bdh
        JG mouse13
        
        Mov swap_square[0], 12   
        Jmp Done_Mouse

   mouse13:
        Cmp Cx, 05ah
        JL mouse14
        Cmp Cx, 95h
        JG mouse14
        
        Cmp Dx, 99h
        JL mouse14
        Cmp Dx, 0bdh
        JG mouse14
        
        Mov swap_square[0], 13   
        Jmp Done_Mouse
        
   mouse14:
        Cmp Cx, 0aah
        JL mouse15
        Cmp Cx, 0e5h
        JG mouse15
        
        Cmp Dx, 99h
        JL mouse15
        Cmp Dx, 0bdh
        JG mouse15
        
        Mov swap_square[0], 14   
        Jmp Done_Mouse

   mouse15:
        Cmp Cx, 0fah
        JL Done_Mouse
        Cmp Cx, 135h
        JG Done_Mouse
        
        Cmp Dx, 99h
        JL Done_Mouse
        Cmp Dx, 0bdh
        JG Done_Mouse
        
        Mov swap_square[0], 15   
        Jmp Done_Mouse        
                                      

   Done_Mouse:
   
   PopA                 
   Ret
Mouse_input EndP


display_menu proc near
    pusha
                      
    mov dl, 0
    mov dh, 0
	mov bh, 0
	mov ah, 2
	int 10h
            
    lea dx, menu
    mov ah, 9
    int 21h        
        
    mov ah, 1
    int 21h                      
    
    cmp al, "3"
    je quit
    
    push ax
    sub al, 30h
    dec al
    mov mode[0], al
    pop ax
    
    cmp al, "1"
    je set_si0
    cmp al, "2"
    je set_si0
    
    set_si0:
    mov mode[1], 0
    jmp set_done
    
    set_si1:
    mov mode[1],16
    jmp set_done
    
    
    set_done:
   
    lea dx, loading
    mov ah, 9
    int 21h

    mov ah, 06h
    mov al, 00h
    mov cl, 0
    mov dl, 39
    mov ch, 21
    mov dh, 23 
    mov bh, 090h 
    int 10h    

    mov ah, 06h
    mov al, 00h
    mov cl, 1
    mov dl, 38
    mov ch, 22
    mov dh, 22 
    mov bh, 00fh 
    int 10h     
                                      
    popa
    ret
display_menu endp        
    
    


display_board proc near
    pusha                  
   
    mov ah, 06h
    mov al, 00h
    mov cl, 0
    mov dl, 39
    mov ch, 0
    mov dh, 24 
    mov bh, 07h
    int 10h   
   
   
    mov cx, 16
    mov bx, 0
    
    display:
    
    push cx 
    
    mov ah, 06h
    mov al, 00h
    mov cl, x1[bx]
    mov dl, x2[bx]
    mov ch, y1[bx]
    mov dh, y2[bx] 
    mov bh, attribute[bx] 
    int 10h
    
    mov bh, 0
    mov dl, x1[bx]
    mov dh, y1[bx]
    add dl, 3
	add dh, 2
	mov bh, 0
	mov ah, 2
	int 10h
	
	mov bh, 0
	mov al, char[bx]
	mov bh, 0
	mov ah, 0Ah
	mov cx, 1
	INT 10h 
    
    inc bx
    pop cx
    
    loop display
    
                      
    popa
    ret              
display_board endp



swap_function proc near
    pusha
    
    mov al, white_square[0]
    cmp al, swap_square[0]
    je dont_swap
     
    mov al, swap_square[0]
    cmp al, 99
    je dont_swap
            
    inc move_count[0]
    
    mov dl, white_square[0]
    mov cl, swap_square[0]
    mov dh,0
    mov ch,0
    mov di, dx
    mov si, cx 
    mov white_square[0], cl
    mov swap_square[0], dl
    
    mov dl, attribute[di]
    mov dh, char[di]

    xchg dl, attribute[si]
    xchg dh, char[si]
    
    mov attribute[di], dl
    mov char[di], dh
    
    mov ah, 06h
    mov al, 00h
    mov cl, x1[si]
    mov dl, x2[si]
    mov ch, y1[si]
    mov dh, y2[si] 
    mov bh, attribute[si] 
    int 10h
    
    mov bh, 0
    mov dl, x1[si]
    mov dh, y1[si]
    add dl, 3
	add dh, 2
	mov bh, 0
	mov ah, 2
	int 10h
	
	mov bh, 0
	mov al, char[si]
	mov bh, 0
	mov ah, 0Ah
	mov cx, 1
	INT 10h
	
	mov ah, 06h
    mov al, 00h
    mov cl, x1[di]
    mov dl, x2[di]
    mov ch, y1[di]
    mov dh, y2[di] 
    mov bh, attribute[di] 
    int 10h
    
    mov bh, 0
    mov dl, x1[di]
    mov dh, y1[di]
    add dl, 3
	add dh, 2
	mov bh, 0
	mov ah, 2
	int 10h
	
	mov bh, 0
	mov al, char[di]
	mov bh, 0
	mov ah, 0Ah
	mov cx, 1
	INT 10h        
    
    mov al, white_square[0]
    mov swap_square, al
    
    dont_swap:

    popa
    ret
swap_function endp    



shuffle proc near
    pusha
                   
    mov cx, 16
    mov bx, 0     
    swap1: 
    
    push cx                
        mov di, bx
        
        mov ah, 0
        int 1ah
        mov dh, 0            
        back:
        cmp dx, 16
        jl pass
        sub dx, 10
        jmp back
        pass:   
        mov si, dx
                                
    mov dl, shuffler[di]   
    xchg shuffler[si], dl
    mov shuffler[di], dl              
    pop cx
    inc bx
    
    cmp cx,6
    jl swap1_skip               
    call loadbar  
    swap1_skip:
    
    loop swap1  
    ;;;;;;;;;;;;;;;;;;;;;;;
            inc load[0]
            mov ah, 06h
            mov al, 00h
            mov cl, 1
            mov dl, load[0]
            mov ch, 22
            mov dh, 22 
            mov bh, 0E0h 
            int 10h                      
    ;;;;;;;;;;;;;;;;;;;;;;;   
    mov cx, 16
    mov di, 0
    mov si, 0  
    swap2: 
          
    mov al, shuffler[di]
    mov ah, 0      
    mov si, ax
    
    mov dl, attribute[di]
    mov dh, char[di]

    xchg dl, attribute[si]
    xchg dh, char[si]
    
    mov attribute[di], dl
    mov char[di], dh
      
    inc di
    
    cmp cx,6
    jl swap2_skip               
    call loadbar  
    swap2_skip:
    
    loop swap2 
    ;;;;;;;;;;;;;;;;;;;;
    mov cx, 2
    adjust_disp:
    push cx       
            inc load[0]
            mov ah, 06h
            mov al, 00h
            mov cl, 1
            mov dl, load[0]
            mov ch, 22
            mov dh, 22 
            mov bh, 0E0h 
            int 10h
    pop cx 
    loop adjust_disp:
    ;;;;;;;;;;;;;;;;;;;;
    mov cx, 16
    mov bx, 0
    findsquare:
    
    mov al, attribute[bx]
    
    cmp al, 0ffh
    jne not_square
    
    mov white_square[0], bl
    jmp done_findsquare
    
    not_square:
    
    inc bx
    
    cmp cx,6
    jl swap3_skip               
    call loadbar  
    swap3_skip:
    
    loop findsquare  
    done_findsquare:
    
    mov ah, 06h
    mov al, 00h
    mov cl, 1
    mov dl, 38
    mov ch, 22
    mov dh, 22 
    mov bh, 0E0h 
    int 10h
    
    mov load_count[0], 100
    
    mov al, load_count[0]
    mov di, 2
    mov cx, 3
    mov bx, 10
   
    convert:
       mov ah, 0
       div bl
       add ah, 30h
       mov load_perc[di], ah
       dec di 
    loop convert:
    
    mov dl, 18
    mov dh, 23
	mov bh, 0
	mov ah, 2
	int 10h
	
	lea dx, load_perc
    mov ah, 9
    int 21h
    
    mov dl, 0
    mov dh, 20
	mov bh, 0
	mov ah, 2
	int 10h
            
    lea dx, done
    mov ah, 9
    int 21h
    
    mov bh, 0
    mov dl, 0
    mov dh, 19
	mov bh, 0
	mov ah, 2
	int 10h
    
    lea dx, goodluck
    mov ah, 9
    int 21h        ; output string at ds:dx 
    
    mov cx,40
    delay:
    mov al, bl
    mov bl, al
    loop delay
              
    popa        
    ret                   
shuffle endp

loadbar proc near
    pusha 
    
    inc load[0]
    add load_count[0], 3
    
    mov ah, 06h
    mov al, 00h
    mov cl, 1
    mov dl, load[0]
    mov ch, 22
    mov dh, 22 
    mov bh, 0E0h 
    int 10h

    
    mov al, load_count[0]
    mov di, 2
    mov cx, 3
    mov bx, 10
   
    convert2:
       mov ah, 0
       div bl 
       
       cmp cx, 3
       je continue_convert 
       cmp ah, 0
       je done_convert
       continue_convert:
      
       add ah, 30h
       mov load_perc[di], ah
       
       dec di 
    loop convert2:
    done_convert:
    
    mov dl, 18
    mov dh, 23
	mov bh, 0
	mov ah, 2
	int 10h
	
	lea dx, load_perc
    mov ah, 9
    int 21h 
    
    
    popa
    ret
loadbar endp    
                                                                                             
                                                   
end start ; set entry point and stop the assembler.