.MODEL SMALL

input_ch MACRO inp ;inp variable will hold he single character that are being inputted
    
    push ax ; storing the value in stack so they dont get lost
    
    
    mov ah, 1
    int 21h
    sub al, 30h
    mov inp, al  
    
    pop ax   
    
ENDM

clear_screen MACRO
    push ax
    push bx
    push cx
    push dx

    mov ax, 0600h      ; Scroll up
    mov bh, 07h        ; Normal attribute
    mov cx, 0000h      ; Upper-left corner
    mov dx, 184Fh      ; Lower-right corner
    int 10h

    mov ax, 0200h      ; Set cursor position
    mov bx, 0000h
    mov dx, 0000h
    int 10h

    pop dx
    pop cx
    pop bx
    pop ax
ENDM


new_line MACRO
    push ax
    push dx

    mov ah, 02h
    mov dl, 0Dh        ; Carriage Return
    int 21h
    mov dl, 0Ah        ; Line Feed
    int 21h

    pop dx
    pop ax
ENDM    
    
print_char MACRO opt
    push ax
    push dx

    mov ah, 02h
    mov dl, ch
    add dl, 30h
    int 21h

    pop dx
    pop ax
ENDM

print_string MACRO str
    push ax
    push dx

    mov ah, 09h
    lea dx, str     ; load effective address of string
    int 21h

    pop dx
    pop ax
ENDM



show_tasks MACRO
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    print_string board_title
    new_line
    new_line

    cmp task_count, 0
    je no_task_macro

    xor si, si          ; offset into task_des
    xor di, di          ; offset into task_dates
    mov cl, task_count
    mov ch, 0           ; CX = task_count
    mov bl, 1           ; task number

show_loop_macro:
    ; --- print task number ---
    mov al, bl
    add al, 30h
    mov dl, al
    mov ah, 02h
    int 21h

    ; print ") "
    lea dx, dot_space
    mov ah, 09h
    int 21h

    ; --- print date ---
    lea dx, task_dates[di]
    mov ah, 09h
    int 21h

    ; space after date
    mov dl, ' '
    mov ah, 02h
    int 21h

    ; --- print description ---
    lea dx, task_des[si]
    mov ah, 09h
    int 21h

    new_line

    add si, 33       ; TASK_LEN
    add di, 5        ; DATE_LEN
    inc bl
    loop show_loop_macro

    jmp end_macro

no_task_macro:
    print_string no_task_available
    new_line

end_macro:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
ENDM


 
.STACK 100H

.DATA

; declare variables here 

inp db ? ; single char input by user 
opt db ?
str db 33 DUP(?) ;an array of size 32+$
enter_inp db "Enter the number of the task you want to perform$"
 
task_count db 0 ; highest 5 tasks 
task_dates db 5*5 dup(?) ; 5 task's date in DDMM$ format 
task_des db 5*33 dup(0)  ; 5 tasks with 33 characters and one $
e_buff db ?
history_des db 10*33 dup(0)
history_count db 0 
history_dates db 10*5 dup(0)
h_buff db ?

; interface strings 
menu1 db "1. Add Task$"
menu2 db "2. Mark Task as Done$"
menu3 db "3. Delete Task$"
menu4 db "4. View Done History$"
menu5 db "5. Sort Tasks (Ascending)$"
menu6 db "6. Sort Tasks (Descending)$"
menu7 db "7. Search Task$"
menu8 db "8. Edit a Task$"
menu9 db "9. Exit$"

 
; strings for show_board 
no_task_available db "You do not have anything on board. Enter 1 to add a task$" 
task_limit_reached db "You cannot have more than 5 pending tasks!$" 
board_title db "===== TO-DO BOARD =====$"
slash db "/$"  
dot_space   db ") $"
space       db " $"
   
   
; strings for adding_task
add_task_msg db "===== Add tasks to your board =====$"
enter_date db "Enter the date in DD/MM format(including 0): $"
enter_desc db "Enter small description(less than 32 char): $"
   
   
; strings for edit
edit_title db "===== Edit task =====$" 
enter_edit_num db "Enter the number you want to edit: $"
change_date db "Do you want to change the date? (y/n): $"
change_dsc db "Do you want to change the description? (y/n): $" 
     
     
     
; strings for mark done
markdone_title db "===== Mark task as done =====$"     
enter_markdone_num db "Enter the task you want to mark as done: $"     
     
;strings for history
history_title db "===== DONE HISTORY =====$"
no_history    db "No completed tasks yet.$"
press_any_key_to_return db "Press any key to return to board$"
 
 
 
;sorting feature data
; Sorting arrays
date_numeric dw 5 dup(0)     ; Store dates as numbers (MMDD format)
date_buffer db 5 dup(0)      ; Temporary buffer for date conversion 
 
; Input buffers

search_buffer db 33 dup('$') 
 
; Sorting messages
sort_asc_msg db "Tasks sorted in ascending order!$"
sort_dsc_msg db "Tasks sorted in descending order!$"
no_sort_msg db "Need at least 2 tasks to sort!$"

; Search messages
search_prompt db "Enter search word: $"
search_found db "Found in task(s): $"
search_not_found db "No tasks found with that word.$"
tasks_found_msg db " task(s) found.$"
press_any_key db "Press any key to continue...$" 
enter_delete_num db "Enter the task you want to delete: $"

; Temporary buffers
temp_date_str db 6 dup('$')
temp_desc_str db 33 dup('$')
     
.CODE
MAIN PROC

; initialize DS

MOV AX,@DATA
MOV DS,AX
 
; enter your code here 
loop1:

clear_screen
call show_board ; print out the board 
new_line      

call interface  ; show the number interface
new_line 

print_string enter_inp ; ask input 
new_line


input_ch inp  ; take input

mov al, inp


    cmp al, 1
    je  CALL_ADD

    cmp al, 2
    je  CALL_DONE

    cmp al, 3
    je  CALL_DELETE

    cmp al, 4
    je  CALL_HISTORY

    cmp al, 5
    je  CALL_ASC

    cmp al, 6
    je  CALL_DSC

    cmp al, 7
    je  CALL_SEARCH 
    
    cmp al, 8
    je  CALL_EDIT
    
    cmp al,9
    je exit

    jmp loop1        ; invalid input ? loop   
    
    

CALL_ADD:
    call adding_task
    jmp loop1

CALL_DONE:                
    call mark_as_done
    jmp loop1

CALL_DELETE:
    call delete_task
    jmp loop1

CALL_HISTORY:
    call history
    jmp loop1

CALL_ASC:
    call sort_by_asc
    jmp loop1

CALL_DSC:
    call sort_by_dsc
    jmp loop1

CALL_SEARCH:
    call search_by_word
    jmp loop1  
    
CALL_EDIT:
    call edit_task
    jmp loop1    
    
    

exit: 

;exit to DOS
               
MOV AX,4C00H
INT 21H

MAIN ENDP    


show_board PROC ;show the tasks 
    
    ;print_string board_title
    new_line
    new_line
    
    mov bl, task_count
    cmp bl,0
    je no_task 
    
    
    show_tasks

    cmp bl, 5
    je max_task
    
    
    RET   
    
    no_task:
    print_string no_task_available 
    RET
    
    max_task:
    print_string task_limit_reached
    
     
      
    RET
    
    ;code here
    show_board ENDP


interface PROC ;show the main interface
  
    new_line
    new_line

    print_string menu1
    new_line

    print_string menu2
    new_line

    print_string menu3
    new_line

    print_string menu4
    new_line

    print_string menu5
    new_line

    print_string menu6
    new_line

    print_string menu7
    new_line

    print_string menu8
    new_line
    
    print_string menu9
    new_line
 
    RET
    
    ;code here
    interface ENDP


                   
adding_task PROC ;adding task work here
    ;code here                   
    clear_screen
    mov bl, task_count
    cmp bl,5
    je a_end
    
    mov ah,0
    mov al,task_count 
    mov cl,5
    mul cl
    mov si, ax
    
    ;entering date
    print_string add_task_msg
    new_line
    print_string enter_date
    
    input_ch inp
    mov dl, inp 
    add dl, 30h
    mov task_dates[si], dl 
    inc si   
    
    input_ch inp
    mov dl, inp  
    add dl, 30h
    mov task_dates[si], dl  
   
    inc si
    
    print_string slash
    
    input_ch inp
    mov dl, inp  
    add dl, 30h
    mov task_dates[si], dl 
    
    inc si
    
    input_ch inp
    mov dl, inp  
    add dl, 30h
    mov task_dates[si], dl
    
    inc si
    
    mov dl, "$"
    mov task_dates[si], dl 
    
     
    
    new_line
    print_string enter_desc
    ;taking description
    mov al,task_count 
    mov cl,33
    mul cl
    mov si, ax
    
    mov cx, 32
    
    add_desc_loop:
    input_ch inp
    mov bl, inp
    add bl, 30h ; because the saved inp is not in ascii
    cmp bl, "$" 
    je found_dollar
    ;if not dollar 
    mov dl, inp 
    add dl, 30h
    mov task_des[si], dl 
    inc si   
    loop add_desc_loop
    
    
    ;if dollar
    found_dollar:
    mov dl, "$"
    mov task_des[si], dl 
                            
    
    mov dl, task_count
    inc dl
    mov task_count,dl
    
    a_end:
    
    RET
    
    adding_task ENDP



mark_as_done PROC
    clear_screen
    call show_board

    print_string markdone_title
    new_line
    new_line

    ; --- Ask for task number ---
    print_string enter_markdone_num
    input_ch inp

    ; convert to 0-based index
    mov al, inp
    dec al
    mov e_buff, al              ; e_buff = task index (0-based)

;COPY DATE TO HISTORY

    ; SI = task_dates[e_buff]
    mov al, e_buff
    mov ah, 0
    mov cl, 5
    mul cl
    mov si, ax

    ; DI = history_dates[history_count]
    mov al, history_count
    mov ah, 0
    mov cl, 5
    mul cl
    mov di, ax

    mov cx, 5
copy_date:
    mov dl, task_dates[si]
    mov history_dates[di], dl
    inc si
    inc di
    loop copy_date

;COPY DESCRIPTION TO HISTORY

    ; SI = task_des[e_buff]
    mov al, e_buff
    mov ah, 0
    mov cl, 33
    mul cl
    mov si, ax

    ; DI = history_des[history_count]
    mov al, history_count
    mov ah, 0
    mov cl, 33
    mul cl
    mov di, ax

    mov cx, 33
copy_desc:
    mov dl, task_des[si]
    mov history_des[di], dl
    inc si
    inc di
    loop copy_desc

    ; increase history count
    inc history_count

;CHECK IF SHIFT NEEDED
; If task is last one, no shift required

    mov al, task_count
    dec al
    cmp e_buff, al
    je done_shift

; LEFT SHIFT TASK_DATES

    ; DI = destination (current task)
    mov al, e_buff
    mov ah, 0
    mov cl, 5
    mul cl
    mov di, ax

    ; SI = source (next task)
    mov al, e_buff
    inc al
    mov ah, 0
    mov cl, 5
    mul cl
    mov si, ax

    ; number of tasks to shift
    mov al, task_count
    dec al
    sub al, e_buff
    mov bl, al                  ; BL = how many tasks

shift_dates_outer:
    mov cx, 5
shift_dates_inner:
    mov dl, task_dates[si]
    mov task_dates[di], dl
    inc si
    inc di
    loop shift_dates_inner

    dec bl
    jnz shift_dates_outer

;LEFT SHIFT TASK_DES

    ; DI = destination
    mov al, e_buff
    mov ah, 0
    mov cl, 33
    mul cl
    mov di, ax

    ; SI = source
    mov al, e_buff
    inc al
    mov ah, 0
    mov cl, 33
    mul cl
    mov si, ax

    mov al, task_count
    dec al
    sub al, e_buff
    mov bl, al

shift_desc_outer:
    mov cx, 33
shift_desc_inner:
    mov dl, task_des[si]
    mov task_des[di], dl
    inc si
    inc di
    loop shift_desc_inner

    dec bl
    jnz shift_desc_outer

done_shift:
    dec task_count

    RET
mark_as_done ENDP

 


    
delete_task PROC
    clear_screen  
    
    cmp task_count,0
    je d_go_here    
    
    call show_board

    new_line
    

    print_string enter_delete_num
    input_ch inp

    ;convert to 0-based index
    mov al, inp
    dec al
    mov e_buff, al          ; task index (0-based)

    ;if last task, no shift
    mov al, task_count
    dec al
    cmp e_buff, al
    je delete_done


; LEFT SHIFT TASK_DATES


    ; DI = destination = e_buff * 5
    mov al, e_buff
    mov ah, 0
    mov cl, 5
    mul cl
    mov di, ax

    ; SI = source = (e_buff+1) * 5
    mov al, e_buff
    inc al
    mov ah, 0
    mov cl, 5
    mul cl
    mov si, ax

    ; number of tasks to shift
    mov al, task_count
    dec al
    sub al, e_buff
    mov bl, al

shift_dates_outer_del:
    mov cx, 5
shift_dates_inner_del:
    mov dl, task_dates[si]
    mov task_dates[di], dl
    inc si
    inc di
    loop shift_dates_inner_del

    dec bl
    jnz shift_dates_outer_del


; LEFT SHIFT TASK_DES


    ; DI = destination = e_buff * 33
    mov al, e_buff
    mov ah, 0
    mov cl, 33
    mul cl
    mov di, ax

    ; SI = source = (e_buff+1) * 33
    mov al, e_buff
    inc al
    mov ah, 0
    mov cl, 33
    mul cl
    mov si, ax

    mov al, task_count
    dec al
    sub al, e_buff
    mov bl, al

shift_desc_outer_del:
    mov cx, 33
shift_desc_inner_del:
    mov dl, task_des[si]
    mov task_des[di], dl
    inc si
    inc di
    loop shift_desc_inner_del

    dec bl
    jnz shift_desc_outer_del


; FINALIZE DELETE


delete_done:
    dec task_count

    new_line
    print_string press_any_key_to_return
    mov ah, 01h
    int 21h
    jmp skip_later 
    
d_go_here:
    new_line
    print_string press_any_key_to_return
    mov ah, 01h
    int 21h
        
        
    skip_later:    
    RET
delete_task ENDP

             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
             
    
history PROC
    clear_screen

    ; ----- Title -----
    print_string history_title
    new_line
    new_line

    mov al, history_count
    cmp al, 0
    jne history_show

    ; ----- No history -----
    print_string no_history
    new_line
    jmp h_go_last

; Show history

history_show:
    xor si, si              ; offset for history_des
    xor di, di              ; offset for history_dates

    mov cl, history_count
    mov ch, 0               ; CX = history_count
    mov bl, 1               ; numbering

history_loop:
    ; print number
    mov al, bl
    add al, 30h
    mov dl, al
    mov ah, 02h
    int 21h

    ; ") "
    lea dx, dot_space
    mov ah, 09h
    int 21h

    ; print date
    lea dx, history_dates[di]
    mov ah, 09h
    int 21h

    ; space
    mov dl, ' '
    mov ah, 02h
    int 21h

    ; print description
    lea dx, history_des[si]
    mov ah, 09h
    int 21h

    new_line

    add di, 5               ; next date
    add si, 33              ; next description
    inc bl
    loop history_loop 
    
    h_go_last:
    
    print_string press_any_key_to_return
    input_ch inp
    

    RET
history ENDP

    
















                 
                 
                 
                 
                 
; DATE CONVERSION 
convert_date_to_numeric PROC
    ; Converts DDMM string to numeric value for comparison
    ; Format: (MM * 100) + DD
    ; This ensures month is compared first, then day
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    
    mov cl, task_count
    mov ch, 0
    jcxz convert_done
    
    mov si, 0      ; Date string index (increments by 5)
    mov di, 0      ; Numeric array index (increments by 2)
    
convert_loop:
    ; Extract month from positions 2-3 of DDMM
    mov al, task_dates[si+2]    ; First digit of month
    sub al, '0'
    mov bl, 10
    mul bl                       ; al = first_digit * 10
    mov dl, al                   ; Save in dl
    
    mov al, task_dates[si+3]    ; Second digit of month
    sub al, '0'
    add dl, al                   ; dl = month value (01-12)
    
    ; Month * 100 (to make it most significant)
    mov al, dl
    mov ah, 0
    mov bx, 100
    mul bx                       ; ax = month * 100
    push ax                      ; Save month*100
    
    ; Extract day from positions 0-1 of DDMM
    mov al, task_dates[si]      ; First digit of day
    sub al, '0'
    mov bl, 10
    mul bl                       ; al = first_digit * 10
    mov dl, al                   ; Save in dl
    
    mov al, task_dates[si+1]    ; Second digit of day
    sub al, '0'
    add dl, al                   ; dl = day value (01-31)
    
    ; Combine: (Month * 100) + Day
    mov ah, 0
    mov al, dl
    pop bx                       ; Retrieve month*100
    add ax, bx                   ; ax = (month*100) + day
    
    ; Store the numeric value
    mov date_numeric[di], ax
    
    ; Move to next task
    add si, 5                    ; Next date string
    add di, 2                    ; Next word in array
    loop convert_loop
    
convert_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    RET
convert_date_to_numeric ENDP
                 
                 
                 
                 
                 
                 
                 
                 
                 
                 
                 
                 
                 
                 
                 
                 
                 
;BUBBLE SORT
bubble_sort PROC
    ; Input: direction in CF (0=ascending, 1=descending)
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    pushf           ; Save carry flag
    
    mov cl, task_count
    cmp cl, 2
    jl sort_done
    
    ; Convert dates to numeric first
    call convert_date_to_numeric
    
    dec cl          ; outer loops = n-1
    mov ch, 0
    
outer_loop:
    mov bl, cl      ; inner loop counter
    mov bh, 0       ; current task index
    
inner_loop:
    ; Get current and next numeric dates
    mov al, bh
    mov ah, 0
    mov si, ax
    shl si, 1       ; si = bh * 2 (word index for date_numeric)
    
    mov ax, date_numeric[si]
    mov dx, date_numeric[si+2]
    
    ; Check sort direction (CF flag)
    popf
    pushf
    jc sort_descending
    
    ; Ascending order
    cmp ax, dx
    jle no_swap
    jmp perform_swap
    
sort_descending:
    ; Descending order
    cmp ax, dx
    jge no_swap
    
perform_swap:
    ; Swap numeric values
    mov date_numeric[si], dx
    mov date_numeric[si+2], ax
    
    ; Save registers
    push bx
    push cx
    
    ; Swap date strings (5 bytes each)
    ; Current date offset = bh * 5
    mov al, bh
    mov ah, 5
    mul ah
    mov si, ax          ; si = current date offset
    mov di, ax
    add di, 5           ; di = next date offset
    
    mov cx, 5
swap_dates_loop:
    mov al, task_dates[si]
    mov dl, task_dates[di]
    mov task_dates[si], dl
    mov task_dates[di], al
    inc si
    inc di
    loop swap_dates_loop
    
    ; Swap descriptions (33 bytes each)
    ; Current desc offset = bh * 33
    mov al, bh
    mov ah, 33
    mul ah
    mov si, ax          ; si = current desc offset
    mov di, ax
    add di, 33          ; di = next desc offset
    
    mov cx, 33
swap_desc_loop:
    mov al, task_des[si]
    mov dl, task_des[di]
    mov task_des[si], dl
    mov task_des[di], al
    inc si
    inc di
    loop swap_desc_loop
    
    ; Restore registers
    pop cx
    pop bx
    
no_swap:
    inc bh          ; next task index
    dec bl
    jnz inner_loop
    
    loop outer_loop
    
sort_done:
    popf            ; Restore flags
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    RET
bubble_sort ENDP

sort_by_asc PROC
    clear_screen
    cmp task_count, 2
    jl not_enough
    
    clc             ; Clear carry for ascending
    call bubble_sort
    
    print_string sort_asc_msg
    jmp sort_complete
    
not_enough:
    print_string no_sort_msg
    
sort_complete:
    new_line
    print_string press_any_key
    mov ah, 01h
    int 21h
    RET
sort_by_asc ENDP

sort_by_dsc PROC
    clear_screen
    cmp task_count, 2
    jl not_enough2
    
    stc             ; Set carry for descending
    call bubble_sort
    
    print_string sort_dsc_msg
    jmp sort_complete2
    
not_enough2:
    print_string no_sort_msg
    
sort_complete2:
    new_line
    print_string press_any_key
    mov ah, 01h
    int 21h
    RET
sort_by_dsc ENDP
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
                  
;SEARCH PROCEDURE
search_by_word PROC
    clear_screen
    
    cmp task_count, 0
    je no_tasks
    
    ; Get search string
    print_string search_prompt
    new_line
    
    ; Clear buffer
    mov cx, 32
    mov di, offset search_buffer
clear_buf:
    mov byte ptr [di], '$'
    inc di
    loop clear_buf
    
    ; Read search string
    mov di, offset search_buffer
    mov cx, 32
read_search:
    mov ah, 01h
    int 21h
    cmp al, 0Dh
    je search_read_done
    mov [di], al
    inc di
    loop read_search
    
search_read_done:
    mov byte ptr [di], '$'
    new_line
    
    ; Check if search string is empty
    mov si, offset search_buffer
    cmp byte ptr [si], '$'
    je empty_search
    
    ; Start searching
    mov cl, task_count
    mov ch, 0
    mov bl, 0          ; task index
    mov bh, 0          ; found count
    
    print_string search_found
    new_line
    
search_outer:
    ; Calculate description offset = bl * 33
    mov al, bl
    mov ah, 33
    mul ah
    mov di, ax          ; DI = description offset
    
    ; Point to search buffer
    mov si, offset search_buffer
    
    ; Check if search string is in description
    push di
compare_strings:
    mov al, [si]
    cmp al, '$'
    je found_substring   ; End of search string reached
    
    cmp al, task_des[di]
    jne next_position
    
    ; Characters match
    inc si
    inc di
    jmp compare_strings
    
next_position:
    ; Reset search pointer
    mov si, offset search_buffer
    ; Move to next character in description
    pop di
    inc di
    push di
    
    ; Check if end of description
    cmp byte ptr task_des[di], '$'
    je not_found_in_current
    
    ; Continue with new starting position
    jmp compare_strings
    
found_substring:
    pop di
    inc bh              ; Increment found count
    
    ; Display task info
    push bx
    
    ; Task number
    mov dl, bl
    add dl, '1'
    mov ah, 02h
    int 21h
    mov dl, ')'
    int 21h
    mov dl, ' '
    int 21h
    
    ; Date
    mov al, bl
    mov ah, 5
    mul ah
    mov si, ax
    lea dx, task_dates[si]
    mov ah, 09h
    int 21h
    
    mov dl, ' '
    mov ah, 02h
    int 21h
    
    ; Description
    mov al, bl
    mov ah, 33
    mul ah
    mov si, ax
    lea dx, task_des[si]
    mov ah, 09h
    int 21h
    
    new_line
    pop bx
    jmp continue_search
    
not_found_in_current:
    pop di
    
continue_search:
    inc bl
    cmp bl, task_count
    jb search_outer
    
    ; Display results summary
    cmp bh, 0
    jne show_results
    
    print_string search_not_found
    jmp search_end
    
show_results:
    new_line
    mov dl, bh
    add dl, '0'
    mov ah, 02h
    int 21h
    print_string tasks_found_msg
    jmp search_end
    
no_tasks:
    print_string no_task_available
    jmp search_end
    
empty_search:
    print_string search_not_found
    
search_end:
    new_line
    print_string press_any_key
    mov ah, 01h
    int 21h
    RET
search_by_word ENDP

                 
                 
                 
                 
                 
                 
                 
                 
                 
                 
edit_task PROC ; edit a task
    ;code here 
    clear_screen
    call show_board 
    new_line
    print_string edit_title
    
    new_line
    new_line 
    
    ; --- Ask for task number ---
    print_string enter_edit_num
                     
    input_ch inp
    
    mov ah,0
    mov al,inp
    
    dec al 
    ;e_buff is storing current offset 
    mov e_buff, al
    
    mov cl,5
    mul cl
    mov si, ax 
    new_line
    ;do they want to change date?
    print_string change_date
    input_ch inp 
    mov bl,inp
    add bl, 30h
    cmp bl, "y"
    jne e_skip
    
    ;entering date
    new_line
    print_string enter_date
    
    input_ch inp
    mov dl, inp 
    add dl, 30h
    mov task_dates[si], dl 
    inc si   
    
    input_ch inp
    mov dl, inp  
    add dl, 30h
    mov task_dates[si], dl  
   
    inc si
    
    print_string slash
    
    input_ch inp
    mov dl, inp  
    add dl, 30h
    mov task_dates[si], dl 
    
    inc si
    
    input_ch inp
    mov dl, inp  
    add dl, 30h
    mov task_dates[si], dl
    
    inc si
    
    mov dl, "$"
    mov task_dates[si], dl 
    
    e_skip: 
    new_line
    print_string change_dsc
    input_ch inp 
    mov bl,inp
    add bl, 30h
    cmp bl, "y" 
    jne e_skip2 
    
    new_line
    print_string enter_desc
    ;taking description
    mov al,e_buff 
    mov cl,33
    mul cl
    mov si, ax 
    
    mov cx, 32  
    
    
    
    e_loop:
    input_ch inp
    mov bl, inp
    add bl, 30h ; because the saved inp is not in ascii
    cmp bl, "$" 
    je e_found_dollar
    ;if not dollar 
    mov dl, inp 
    add dl, 30h
    mov task_des[si], dl 
    inc si   
    loop e_loop
    
    
    ;if dollar
    e_found_dollar:
    mov dl, "$"
    mov task_des[si], dl 
                            

    e_skip2: 
    
    
    RET
    edit_task ENDP 

    
 
    
    END MAIN
