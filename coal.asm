
INCLUDE Irvine32.inc

; ---------- box & drawing characters (code page 437) ----------
C_TL   = 0C9h
C_TR   = 0BBh
C_BL   = 0C8h
C_BR   = 0BCh
C_H    = 0CDh
C_V    = 0BAh
S_TL   = 0DAh
S_TR   = 0BFh
S_BL   = 0C0h
S_BR   = 0D9h
S_H    = 0C4h
S_V    = 0B3h
SOLID  = 0DBh
SHADE  = 0B0h
HEART  = 003h
SPARK  = 00Fh

; ---------- helper macros ----------
; NOTE: every macro now uses GotoC (centred Gotoxy) instead of Gotoxy
mAt MACRO col, row
    mov dl, col
    mov dh, row
    call GotoC
ENDM

mText MACRO col, row, clr, msg
    mov dl, col
    mov dh, row
    call GotoC
    mov eax, clr
    call SetTextColor
    mov edx, OFFSET msg
    call WriteString
ENDM

mList MACRO col, row, list
    mov dl, col
    mov dh, row
    call GotoC
    mov edx, list[esi]
    call WriteString
ENDM

; NEW: prints a string centred horizontally on the given row
mCenter MACRO row, clr, msg
    mov ebx, OFFSET msg
    mov dh, row
    mov eax, clr
    call CenterStr
ENDM

mBox MACRO pX, pY, pW, pH, pC
    mov boxX, pX
    mov boxY, pY
    mov boxW, pW
    mov boxH, pH
    mov boxColor, pC
    call DrawBox
ENDM

mPix MACRO list, col, row
    mov esi, OFFSET list
    mov ecx, LENGTHOF list
    mov bl, col
    mov bh, row
    call DrawPixels
ENDM

.data
; ---------- game variables ----------
round     DWORD 1
score     DWORD 0
points    DWORD 100
attempts  DWORD 3
passed    DWORD 0
unlocked  DWORD 0
mathAns   DWORD 0
answer    BYTE 31 DUP(0)
answerLen DWORD 0
scrambled BYTE 10 DUP(0)
tileCount DWORD 0
levelName DWORD 0

; ---------- NEW: screen centring ----------
offX    BYTE 0                       ; added to every column
offY    BYTE 0                       ; added to every row
winW    DWORD 0                      ; visible window width
winH    DWORD 0                      ; visible window height
conInfo CONSOLE_SCREEN_BUFFER_INFO <>

smallT1 BYTE "Your terminal window is too small: ",0
smallT2 BYTE " x ",0
smallT3 BYTE "This game needs at least 80 columns x 25 rows.",0
smallT4 BYTE "Drag the window edges to make it bigger, or right-click the",0
smallT5 BYTE "title bar > Properties > Font and pick a smaller size. Then press any key.",0

; NEW: rectangles used to resize the console window to 80x25
tinyRect SMALL_RECT <0,0,0,0>
gameRect SMALL_RECT <0,0,79,24>

; pixel drawing helpers
pxTop     DWORD 0
pxBot     DWORD 0
pxCol     BYTE 0
pxRowCnt  DWORD 0
pxCellIdx DWORD 0
topC      DWORD 0
botC      DWORD 0

; box drawing parameters
boxX     DWORD 0
boxY     DWORD 0
boxW     DWORD 0
boxH     DWORD 0
boxColor DWORD 0

; ---------- Level 1: riddles ----------
r1a BYTE "I have a face and two hands,",0
r1b BYTE "never wash them, tick all day.",0
r1c BYTE "What am I?",0
r2a BYTE "Many keys, yet I open no doors.",0
r2b BYTE "Hit when code won't run. What?",0
r2c BYTE "Type your answer below:",0
r3a BYTE "Take from me and I grow bigger.",0
r3b BYTE "Not your homework folder.",0
r3c BYTE "What am I?",0
a1 BYTE "CLOCK",0
a2 BYTE "KEYBOARD",0
a3 BYTE "HOLE",0
riddleA   DWORD OFFSET r1a, OFFSET r2a, OFFSET r3a
riddleB   DWORD OFFSET r1b, OFFSET r2b, OFFSET r3b
riddleC   DWORD OFFSET r1c, OFFSET r2c, OFFSET r3c
riddleAns DWORD OFFSET a1, OFFSET a2, OFFSET a3

; ---------- Level 2: maths ----------
m1a BYTE "Ate 15 samosas, then 12 more.",0
m1b BYTE "How many samosas in total?",0
m2a BYTE "64 memes saved; you delete 27.",0
m2b BYTE "How many memes are left?",0
m3a BYTE "48 + 76 - 39 = ?",0
m3b BYTE "No calculator allowed!",0
mathA    DWORD OFFSET m1a, OFFSET m2a, OFFSET m3a
mathB    DWORD OFFSET m1b, OFFSET m2b, OFFSET m3b
startNum DWORD 15, 64, 48
addNum   DWORD 12,  0, 76
subNum   DWORD  0, 27, 39

; ---------- Level 3: words ----------
w1 BYTE "CHAI",0
w2 BYTE "PIZZA",0
w3 BYTE "MANGO",0
h1 BYTE "Hint: no student survives without it.",0
h2 BYTE "Hint: cheesy, friends steal a slice.",0
h3 BYTE "Hint: the king of fruits.",0
wordList DWORD OFFSET w1, OFFSET w2, OFFSET w3
hintList DWORD OFFSET h1, OFFSET h2, OFFSET h3
tileTop  BYTE S_TL,S_H,S_H,S_H,S_TR,' ',0
tileBot  BYTE S_BL,S_H,S_H,S_H,S_BR,' ',0

; ---------- clean dividers & bars ----------
trackT BYTE 30 DUP(SHADE),0
barT   BYTE "|  |  |  |",0

; ---------- big block title ('#' becomes a solid block) ----------
t1 BYTE "#### "," ### "," ### "," ##  ","###  ","####   ","###  "," ##  "," ##  ","#   #",0
t2 BYTE "#    ","#    ","#    ","#  # ","#  # ","#      ","#  # ","#  # ","#  # ","## ##",0
t3 BYTE "###  "," ##  ","#    ","#### ","###  ","###    ","###  ","#  # ","#  # ","# # #",0
t4 BYTE "#    ","   # ","#    ","#  # ","#    ","#      ","# #  ","#  # ","#  # ","#   #",0
t5 BYTE "#### ","###  "," ### ","#  # ","#    ","####   ","#  # "," ##  "," ##  ","#   #",0
titleRows   DWORD OFFSET t1, OFFSET t2, OFFSET t3, OFFSET t4, OFFSET t5
titleColors DWORD lightMagenta, lightRed, yellow, lightGreen, lightCyan

; ---------- night-sky wallpaper: stars & ground flowers ----------
starChars    BYTE 0FAh, '.', '*', '+'
starColors   DWORD gray, white, yellow, lightMagenta
flowerChars  BYTE '"', ',', '*', '*'
flowerColors DWORD (green*16)+lightGreen, (green*16)+lightGreen,
                   (green*16)+lightMagenta, (green*16)+yellow

; ==========================================================
;   SPRITE PIXEL ART
;   0 black, 1 blue, 2 green, 4 red, 6 brown, 7 lt gray, 8 gray,
;   9 lt blue, A lt green, B lt cyan, C lt red, D lt magenta,
;   E yellow, F white, '.' transparent
; ==========================================================

; ---------- cute bat (purple wings, big eyes) 12 x 6 ----------
bt0 BYTE "5...D..D...5",0
bt1 BYTE "55..DDDD..55",0
bt2 BYTE "555DFDDFD555",0
bt3 BYTE "5555DDDD5555",0
bt4 BYTE ".5.5.DD.5.5.",0
bt5 BYTE "............",0
batPx DWORD OFFSET bt0, OFFSET bt1, OFFSET bt2, OFFSET bt3, OFFSET bt4, OFFSET bt5

; ---------- sleepy moon with rosy cheeks 12 x 10 ----------
mn0 BYTE "...EEEEEE...",0
mn1 BYTE ".EEEEEEEEEE.",0
mn2 BYTE "EEEEEEEEEEEE",0
mn3 BYTE "EE00EEEE00EE",0
mn4 BYTE "EEEEEEEEEEEE",0
mn5 BYTE "EDDEE00EEDDE",0
mn6 BYTE "EEEEEEEEEEEE",0
mn7 BYTE ".EEEEEEEEEE.",0
mn8 BYTE "...EEEEEE...",0
mn9 BYTE "............",0
moonPx DWORD OFFSET mn0, OFFSET mn1, OFFSET mn2, OFFSET mn3, OFFSET mn4,
             OFFSET mn5, OFFSET mn6, OFFSET mn7, OFFSET mn8, OFFSET mn9

; ---------- little skull with blush 10 x 8 ----------
sk30 BYTE "..FFFFFF..",0
sk31 BYTE ".FFFFFFFF.",0
sk32 BYTE "FF00FF00FF",0
sk33 BYTE "FF00FF00FF",0
sk34 BYTE "FDFFFFFFDF",0
sk35 BYTE ".FFF00FFF.",0
sk36 BYTE "..F0FF0F..",0
sk37 BYTE "..........",0
skullIconPx DWORD OFFSET sk30, OFFSET sk31, OFFSET sk32, OFFSET sk33, OFFSET sk34, OFFSET sk35,
                  OFFSET sk36, OFFSET sk37

; ---------- friendly ghost 14 x 14 ----------
gh0  BYTE "....FFFFFF....",0
gh1  BYTE "..FFFFFFFFFF..",0
gh2  BYTE ".FFFFFFFFFFFF.",0
gh3  BYTE ".FF00FFFF00FF.",0
gh4  BYTE "FFF00FFFF00FFF",0
gh5  BYTE "FDDFFFFFFFFDDF",0
gh6  BYTE "FFFFFF00FFFFFF",0
gh7  BYTE "FFFFFF00FFFFFF",0
gh8  BYTE "FFFFFFFFFFFFFF",0
gh9  BYTE "FFFFFFFFFFFFFF",0
gh10 BYTE "FFFFFFFFFFFFFF",0
gh11 BYTE "FFFF.FFFF.FFFF",0
gh12 BYTE ".BB...BB...BB.",0
gh13 BYTE "..............",0
ghostPx DWORD OFFSET gh0, OFFSET gh1, OFFSET gh2, OFFSET gh3, OFFSET gh4,
              OFFSET gh5, OFFSET gh6, OFFSET gh7, OFFSET gh8, OFFSET gh9,
              OFFSET gh10, OFFSET gh11, OFFSET gh12, OFFSET gh13

; ---------- happy jack-o-lantern 12 x 10 ----------
pk0 BYTE ".....22AA...",0
pk1 BYTE "..CCC22CCC..",0
pk2 BYTE ".CCCCCCCCCC.",0
pk3 BYTE "CCEECCCCEECC",0
pk4 BYTE "CCEECCCCEECC",0
pk5 BYTE "CCCCCCCCCCCC",0
pk6 BYTE "CCEEEEEEEECC",0
pk7 BYTE ".CCEECCEECC.",0
pk8 BYTE "..CCCCCCCC..",0
pk9 BYTE "............",0
pumpkinPx DWORD OFFSET pk0, OFFSET pk1, OFFSET pk2, OFFSET pk3, OFFSET pk4,
                OFFSET pk5, OFFSET pk6, OFFSET pk7, OFFSET pk8, OFFSET pk9

; ---------- "Skelly" the cute skeleton with a bow tie 18 x 24 ----------
sl0  BYTE "....FFFFFFFFFF....",0
sl1  BYTE "..FFFFFFFFFFFFFF..",0
sl2  BYTE ".FFFFFFFFFFFFFFFF.",0
sl3  BYTE ".FF0000FFFF0000FF.",0
sl4  BYTE ".FF0F00FFFF0F00FF.",0
sl5  BYTE ".FF0000FFFF0000FF.",0
sl6  BYTE ".FDF00FFFFFF00FDF.",0
sl7  BYTE "..FFFFFF00FFFFFF..",0
sl8  BYTE "..FFF0FFFFFF0FFF..",0
sl9  BYTE "...FFF000000FFF...",0
sl10 BYTE "....FFFFFFFFFF....",0
sl11 BYTE "......DD77DD......",0
sl12 BYTE "..7FFFFFFFFFFFF7..",0
sl13 BYTE ".F7...FFFFFF...7F.",0
sl14 BYTE "F7....F0FF0F....7F",0
sl15 BYTE "F.....FFFFFF.....F",0
sl16 BYTE "FF.....F00F.....FF",0
sl17 BYTE "......FFFFFF......",0
sl18 BYTE "......FF..FF......",0
sl19 BYTE "......F7..7F......",0
sl20 BYTE "......F....F......",0
sl21 BYTE "......F....F......",0
sl22 BYTE ".....FF....FF.....",0
sl23 BYTE "....FFF....FFF....",0
skelPx DWORD OFFSET sl0, OFFSET sl1, OFFSET sl2, OFFSET sl3, OFFSET sl4, OFFSET sl5,
             OFFSET sl6, OFFSET sl7, OFFSET sl8, OFFSET sl9, OFFSET sl10, OFFSET sl11,
             OFFSET sl12, OFFSET sl13, OFFSET sl14, OFFSET sl15, OFFSET sl16, OFFSET sl17,
             OFFSET sl18, OFFSET sl19, OFFSET sl20, OFFSET sl21, OFFSET sl22, OFFSET sl23

; ---------- NEW: full arched door, 16 wide x 24 pixel rows ----------
; (24 pixel rows = 12 console rows, because each cell shows 2 pixels)
; shared rows (frame, threshold step, empty)
dA0 BYTE "....88888888....",0
dFr BYTE "8888888888888888",0
dSt BYTE "7777777777777777",0
dNo BYTE "................",0

; LOCKED door: brown wood (6) with dark red panels (4)
dA1 BYTE "..888666666888..",0
dA2 BYTE ".88666666666688.",0
dA3 BYTE ".86666666666668.",0
dWd BYTE "8666666666666668",0
dPn BYTE "8664444664444668",0
dKb BYTE "86666666666EE668",0
doorClosed DWORD OFFSET dA0, OFFSET dA1, OFFSET dA2, OFFSET dA3,
                 OFFSET dWd, OFFSET dPn, OFFSET dPn, OFFSET dPn,
                 OFFSET dPn, OFFSET dWd, OFFSET dWd, OFFSET dKb,
                 OFFSET dKb, OFFSET dWd, OFFSET dPn, OFFSET dPn,
                 OFFSET dPn, OFFSET dPn, OFFSET dPn, OFFSET dWd,
                 OFFSET dWd, OFFSET dFr, OFFSET dSt, OFFSET dNo

; UNLOCKED door: same shape, green wood (2) with light green panels (A)
gA1 BYTE "..888222222888..",0
gA2 BYTE ".88222222222288.",0
gA3 BYTE ".82222222222228.",0
gWd BYTE "8222222222222228",0
gPn BYTE "822AAAA22AAAA228",0
gKb BYTE "82222222222EE228",0
doorOpen DWORD OFFSET dA0, OFFSET gA1, OFFSET gA2, OFFSET gA3,
               OFFSET gWd, OFFSET gPn, OFFSET gPn, OFFSET gPn,
               OFFSET gPn, OFFSET gWd, OFFSET gWd, OFFSET gKb,
               OFFSET gKb, OFFSET gWd, OFFSET gPn, OFFSET gPn,
               OFFSET gPn, OFFSET gPn, OFFSET gPn, OFFSET gWd,
               OFFSET gWd, OFFSET dFr, OFFSET dSt, OFFSET dNo

tp0 BYTE "..EEEEEEEEEEEE..",0
tp1 BYTE "EEEFFEEEEEEEE6EE",0
tp2 BYTE "E.EFEEEEEEEEE6.E",0
tp3 BYTE "EE.EEEEEEEEE6.EE",0
tp4 BYTE "..EEEEEEEEEE66..",0
tp5 BYTE "...EEEEEEEE66...",0
tp6 BYTE "....EEEEEE6.....",0
tp7 BYTE "......EEE6......",0
tp8 BYTE "......EEE6......",0
tp9 BYTE ".....EEEEE6.....",0
tp10 BYTE "...6666666666...",0
tp11 BYTE "...6EEEEEEEE6...",0
tp12 BYTE "...6666666666...",0
tp13 BYTE "................",0
trophyPx DWORD OFFSET tp0, OFFSET tp1, OFFSET tp2, OFFSET tp3, OFFSET tp4, OFFSET tp5,
               OFFSET tp6, OFFSET tp7, OFFSET tp8, OFFSET tp9, OFFSET tp10, OFFSET tp11,
               OFFSET tp12, OFFSET tp13

; ---------- text strings ----------
spookyTitle BYTE "ESCAPE ROOM: THE CODE BREAKER",0
spookySub   BYTE "~ a spooky-cute puzzle adventure ~",0
tailT       BYTE C_H, C_H, 0B9h, 0      ; speech-bubble tail
story1      BYTE "You wake up in haunted woods...",0
story2      BYTE "Three locks guard the only exit.",0
story3      BYTE "Crack all three or stay forever.",0
anyKeyT     BYTE "[ press any key ]",0

subT     BYTE "* * *  T H E   C O D E   B R E A K E R  * * *",0
menuHead BYTE "o=o  MAIN MENU  o=o",0
o1       BYTE "[1]  Start Game ",0
o2       BYTE "[2]  How to Play",0
o3       BYTE "[3]  Exit       ",0
menuHint BYTE "Press 1, 2 or 3",0
nextT    BYTE "Round: ",0
creditT  BYTE "Ailah Manal Malik & Zainab Khan",0

helpHead BYTE "o=o  HOW TO PLAY  o=o",0
hp1 BYTE "Crack 3 locks to escape the room.",0
hp2 BYTE "Lock 1 - Mystery Door : solve a riddle",0
hp3 BYTE "Lock 2 - Number Lock  : solve a math sum",0
hp4 BYTE "Lock 3 - Word Lock    : unscramble word",0
hp5 BYTE "3 lives per lock (red hearts).",0
hp6 BYTE "100 pts per lock; wrong = -25 pts.",0
hp7 BYTE "Win = next round. Lose = back to EASY.",0
hp8 BYTE "Case-insensitive. Max score: 300.",0
helpList DWORD OFFSET hp1, OFFSET hp2, OFFSET hp3, OFFSET hp4,
               OFFSET hp5, OFFSET hp6, OFFSET hp7, OFFSET hp8
backT BYTE "Press any key for menu...",0

easyT BYTE "EASY",0
medT  BYTE "MEDIUM",0
hardT BYTE "HARD",0
roundList DWORD OFFSET easyT, OFFSET medT, OFFSET hardT

lv1T BYTE "LOCK 1 : MYSTERY DOOR",0
lv2T BYTE "LOCK 2 : NUMBER PUZZLE",0
lv3T BYTE "LOCK 3 : SCRAMBLED CODE",0
riddleHead BYTE "RIDDLE",0
mathHead   BYTE "NUMBER LOCK",0
wordHead   BYTE "WORD SCRAMBLE",0
typeT      BYTE "Type answer and press ENTER:",0

roundT BYTE "ROUND: ",0
scoreT BYTE "SCORE: ",0
livesT BYTE "LIVES: ",0
escT   BYTE "ESCAPE [",0
askT   BYTE "Answer > ",0
tipT   BYTE "Wrong = -1 life & -25 pts | Case-insensitive",0
lockedT BYTE "[ LOCKED ]",0
openT   BYTE "[ UNLOCKED ]",0
rightT  BYTE "CORRECT! Lock popped open.",0
wrongT  BYTE "WRONG! (-25 pts, -1 life)",0
noLivesT BYTE "No lives left... game over!",0
unlockT BYTE "UNLOCKING ",0

winT       BYTE "* YOU ESCAPED *",0
overT      BYTE "GAME OVER",0
homeT      BYTE "You belong to the haunted woods.",0
tryT       BYTE "Back to EASY... try again!",0
finalT     BYTE "SCORE: ",0
outOfT     BYTE " / 300",0
rate1      BYTE "MASTER ESCAPER",0
rate2      BYTE "HAUNTED SURVIVOR",0
rate3      BYTE "BARELY ESCAPED",0
pressMenuT BYTE "Press any key for menu...",0
byeT       BYTE "Farewell... until next time.",0

.code
main PROC
    call Randomize
    call SetupConsole       ; NEW: force the window to 80 x 25
    call Intro
Menu:
    call TitleScreen
    call ReadChar
    cmp al, '1'
    je  Start
    cmp al, '2'
    je  Help
    cmp al, '3'
    je  Quit
    jmp Menu
Start:
    call PlayGame
    jmp Menu
Help:
    call HelpScreen
    jmp Menu
Quit:
    call ByeScreen
    exit
main ENDP

; ==========================================================
;   NEW: SCREEN CENTRING
; ==========================================================

; NEW: resizes the console to exactly 80 columns x 25 rows.
; Order matters: the window can never be bigger than the buffer,
; so shrink the window first, then set the buffer, then grow the window.
SetupConsole PROC USES eax ebx ecx edx
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    mov ebx, eax
    INVOKE SetConsoleWindowInfo, ebx, TRUE, ADDR tinyRect  ; 1) tiny window
    push 00190050h                  ; COORD by value: X = 80 (50h), Y = 25 (19h)
    push ebx                        ; console handle
    call SetConsoleScreenBufferSize ; 2) buffer = 80 x 25
    INVOKE SetConsoleWindowInfo, ebx, TRUE, ADDR gameRect  ; 3) window = 80 x 25
    ret
SetupConsole ENDP

; Reads the real console window size and works out how far the
; 80x25 layout must be shifted to sit in the middle.
CalcOffsets PROC USES eax ebx ecx edx
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    mov ebx, eax
    INVOKE GetConsoleScreenBufferInfo, ebx, ADDR conInfo

    movzx eax, conInfo.srWindow.Right    ; width = Right - Left + 1
    movzx ecx, conInfo.srWindow.Left
    sub eax, ecx
    inc eax
    mov winW, eax

    movzx eax, conInfo.srWindow.Bottom   ; height = Bottom - Top + 1
    movzx ecx, conInfo.srWindow.Top      ; ecx keeps the window top
    sub eax, ecx
    inc eax
    mov winH, eax

    ; offX = (width - 80) / 2, or 0 if not wider than 80
    mov offX, 0
    mov eax, winW
    cmp eax, 80
    jbe NoX
    sub eax, 80
    shr eax, 1
    mov offX, al
NoX:
    ; offY = top + (height - 25) / 2, or just top if not taller than 25
    mov eax, winH
    cmp eax, 25
    jbe NoY
    sub eax, 25
    shr eax, 1
    jmp SetY
NoY:
    mov eax, 0
SetY:
    add eax, ecx
    mov offY, al
    ret
CalcOffsets ENDP

; Centred Gotoxy: same inputs as Gotoxy (DL = col, DH = row),
; adds the offsets, and keeps EDX unchanged for the caller.
GotoC PROC USES edx
    add dl, offX
    add dh, offY
    call Gotoxy
    ret
GotoC ENDP

; Clears the screen, measures the window, and if it is smaller
; than 80x25 asks the player to enlarge it (repeats until OK).
NewScreen PROC USES eax edx
CheckSize:
    mov eax, black
    call SetTextColor
    call Clrscr
    call CalcOffsets
    cmp winW, 80
    jb  TooSmall
    cmp winH, 25
    jb  TooSmall
    ret
TooSmall:
    mov eax, yellow
    call SetTextColor
    mov edx, OFFSET smallT1
    call WriteString
    mov eax, winW
    call WriteDec
    mov edx, OFFSET smallT2
    call WriteString
    mov eax, winH
    call WriteDec
    call Crlf
    mov eax, lightGray
    call SetTextColor
    mov edx, OFFSET smallT3
    call WriteString
    call Crlf
    mov edx, OFFSET smallT4
    call WriteString
    call Crlf
    mov edx, OFFSET smallT5
    call WriteString
    call ReadChar
    jmp CheckSize
NewScreen ENDP

; Prints a string centred on an 80-column line.
; Receives: EBX = string offset, DH = row, EAX = colour
CenterStr PROC USES eax ebx ecx edx
    call SetTextColor
    mov cl, dh              ; save the row
    mov edx, ebx
    call StrLength          ; EAX = length
    shr eax, 1
    mov dh, cl
    mov dl, 40              ; column = 40 - length/2
    sub dl, al
    call GotoC
    mov edx, ebx
    call WriteString
    ret
CenterStr ENDP

; ==========================================================
;   DRAWING TOOLS
; ==========================================================

DrawBox PROC USES eax ebx ecx edx
    mov eax, boxColor
    call SetTextColor
    mov dl, BYTE PTR boxX
    mov dh, BYTE PTR boxY
    call GotoC
    mov al, C_TL
    call WriteChar
    mov ecx, boxW
    sub ecx, 2
BoxTop:
    mov al, C_H
    call WriteChar
    loop BoxTop
    mov al, C_TR
    call WriteChar

    mov ebx, boxH
    sub ebx, 2
BoxRow:
    inc dh
    mov dl, BYTE PTR boxX
    call GotoC
    mov al, C_V
    call WriteChar
    mov ecx, boxW
    sub ecx, 2
BoxFill:
    mov al, ' '
    call WriteChar
    loop BoxFill
    mov al, C_V
    call WriteChar
    dec ebx
    jnz BoxRow

    inc dh
    mov dl, BYTE PTR boxX
    call GotoC
    mov al, C_BL
    call WriteChar
    mov ecx, boxW
    sub ecx, 2
BoxBot:
    mov al, C_H
    call WriteChar
    loop BoxBot
    mov al, C_BR
    call WriteChar
    ret
DrawBox ENDP

PixColor PROC
    cmp al, '.'
    je SeeThrough
    cmp al, '9'
    jbe PixDigit
    sub al, 'A' - 10
    movzx eax, al
    ret
PixDigit:
    sub al, '0'
    movzx eax, al
    ret
SeeThrough:
    mov eax, 16
    ret
PixColor ENDP

; Draws a sprite 2 pixel rows per console row using the upper-half
; block (0DFh): foreground = top pixel, background = bottom pixel.
DrawPixels PROC USES eax ebx ecx edx esi edi
    shr ecx, 1
    mov pxRowCnt, ecx
    mov pxCol, bl
PixRow:
    mov eax, [esi]
    mov pxTop, eax
    mov eax, [esi+4]
    mov pxBot, eax
    mov pxCellIdx, 0
PixCell:
    mov ecx, pxCellIdx
    mov edi, pxTop
    mov al, [edi+ecx]
    cmp al, 0
    je PixRowDone
    call PixColor
    mov topC, eax
    mov edi, pxBot
    mov al, [edi+ecx]
    call PixColor
    mov botC, eax
    cmp topC, 16
    jne PixDraw
    cmp botC, 16
    je PixSkip
PixDraw:
    cmp topC, 16
    jne TopOK
    mov topC, 0
TopOK:
    cmp botC, 16
    jne BotOK
    mov botC, 0
BotOK:
    mov eax, botC
    shl eax, 4
    add eax, topC
    call SetTextColor
    mov dl, pxCol
    add dl, BYTE PTR pxCellIdx
    mov dh, bh
    call GotoC
    mov al, 0DFh
    call WriteChar
PixSkip:
    inc pxCellIdx
    jmp PixCell
PixRowDone:
    add esi, 8
    inc bh
    dec pxRowCnt
    jnz PixRow
    ret
DrawPixels ENDP

; Stretches a spooky wallpaper across rows 0..24, cols 0..79
DrawSpookyWallpaper PROC USES eax ebx ecx edx
    mov dh, 0
WpRow:
    mov dl, 0
WpCol:
    ; skip the very last cell so the console never scrolls by one line
    cmp dh, 24
    jne WpGo
    cmp dl, 79
    je  WpNext
WpGo:
    ; scatter number from (col,row): col*row + col*7 + row*13, kept 0..63
    movzx eax, dl
    movzx ebx, dh
    imul eax, ebx
    movzx ecx, dl
    imul ecx, 7
    add eax, ecx
    imul ebx, 13
    add eax, ebx
    and eax, 63
    mov ebx, eax                ; EBX = scatter number
    cmp dh, 21
    je  WpGrass
    ja  WpGround

    ; ---- night sky: black, with a few twinkly stars ----
    cmp ebx, 3
    ja  WpNext                  ; empty sky (screen is already black)
    call GotoC
    mov eax, starColors[ebx*4]
    call SetTextColor
    mov al, starChars[ebx]
    jmp WpPut

WpGrass:                        ; row 21: top edge of the grass
    call GotoC
    mov eax, (black * 16) + green
    call SetTextColor
    mov al, 0DCh                ; lower half block
    jmp WpPut

WpGround:                       ; rows 22-24: green grass with flowers
    call GotoC
    and ebx, 31
    cmp ebx, 3
    ja  WpPlain
    mov eax, flowerColors[ebx*4]
    call SetTextColor
    mov al, flowerChars[ebx]
    jmp WpPut
WpPlain:
    mov eax, (green * 16) + green
    call SetTextColor
    mov al, ' '

WpPut:
    call WriteChar
WpNext:
    inc dl
    cmp dl, 80
    jb WpCol
    inc dh
    cmp dh, 25
    jb WpRow
    ret
DrawSpookyWallpaper ENDP

BlockText PROC USES eax ebx ecx edx esi
    call SetTextColor
    mov esi, edx
BlockNext:
    mov al, [esi]
    cmp al, 0
    je BlockDone
    cmp al, '#'
    jne BlockSkip
    mov dl, bl
    mov dh, bh
    call GotoC
    mov al, cl
    call WriteChar
BlockSkip:
    inc esi
    inc bl
    jmp BlockNext
BlockDone:
    ret
BlockText ENDP

DrawTitle PROC USES eax ebx ecx edx edi
    mov edi, 0
ShadowRow:
    mov edx, titleRows[edi*4]
    mov eax, edi
    add eax, 4
    mov bh, al
    mov bl, 15
    mov cl, SOLID
    mov eax, magenta            ; purple 3D drop shadow
    call BlockText
    inc edi
    cmp edi, 5
    jb ShadowRow

    mov edi, 0
TitleRow:
    mov edx, titleRows[edi*4]
    mov eax, edi
    add eax, 3
    mov bh, al
    mov bl, 14
    mov cl, SOLID
    mov eax, titleColors[edi*4]
    call BlockText
    mov eax, 15
    call Delay
    inc edi
    cmp edi, 5
    jb TitleRow
    ret
DrawTitle ENDP

DrawHauntedBackdrop PROC USES eax ebx ecx edx esi
    call NewScreen
    call DrawSpookyWallpaper

    mPix moonPx, 67, 0
    mPix batPx, 1, 2
    mPix batPx, 13, 0
    ret
DrawHauntedBackdrop ENDP

TypeText PROC USES eax edx
TypeNext:
    mov al, [edx]
    cmp al, 0
    je TypeDone
    call WriteChar
    mov eax, 8
    call Delay
    inc edx
    jmp TypeNext
TypeDone:
    ret
TypeText ENDP

GetIndex PROC
    mov esi, round
    dec esi
    add esi, esi
    add esi, esi
    ret
GetIndex ENDP

; ==========================================================
;   SCREENS (text placed right on top of the wallpaper)
; ==========================================================

; Skelly the skeleton tells the story in a speech bubble
Intro PROC
    call DrawHauntedBackdrop
    mCenter 2, yellow, spookyTitle
    mCenter 3, lightMagenta, spookySub

    mPix skelPx, 3, 9
    mPix ghostPx, 62, 13
    mPix pumpkinPx, 46, 16

    mBox 24, 6, 50, 7, lightMagenta     ; speech bubble
    mText 22, 11, lightMagenta, tailT   ; tail pointing at Skelly

    mAt 27, 8
    mov eax, white
    call SetTextColor
    mov edx, OFFSET story1
    call TypeText

    mAt 27, 9
    mov eax, lightCyan
    call SetTextColor
    mov edx, OFFSET story2
    call TypeText

    mAt 27, 10
    mov eax, lightRed
    call SetTextColor
    mov edx, OFFSET story3
    call TypeText

    mCenter 15, yellow, anyKeyT
    call ReadChar
    ret
Intro ENDP

TitleScreen PROC
    call DrawHauntedBackdrop
    call DrawTitle
    mCenter 9, lightMagenta, spookySub

    mPix skelPx, 4, 9                   ; Skelly on the left
    mPix ghostPx, 60, 9                 ; ghost floating on the right
    mPix pumpkinPx, 63, 16              ; pumpkin under the ghost

    mBox 26, 10, 28, 10, lightCyan      ; menu panel
    mCenter 11, lightMagenta, menuHead
    mCenter 13, lightGreen, o1
    mCenter 14, lightCyan, o2
    mCenter 15, lightRed, o3
    mCenter 17, yellow, menuHint

    ; centre "Round: EASY" as one line: column = 40 - (7 + len) / 2
    call GetIndex
    mov edx, roundList[esi]
    call StrLength          ; EAX = length of EASY / MEDIUM / HARD
    add eax, LENGTHOF nextT - 1
    shr eax, 1
    mov dl, 40
    sub dl, al
    mov dh, 18
    call GotoC
    mov eax, lightGray
    call SetTextColor
    mov edx, OFFSET nextT
    call WriteString
    mov eax, yellow
    call SetTextColor
    mov edx, roundList[esi]
    call WriteString

    mCenter 23, (green * 16) + white, creditT
    mAt 48, 17
    ret
TitleScreen ENDP

HelpScreen PROC
    call DrawHauntedBackdrop
    mPix skelPx, 0, 9
    mPix ghostPx, 64, 6
    mPix pumpkinPx, 65, 16
    mBox 18, 4, 46, 15, lightMagenta
    mCenter 5, lightMagenta, helpHead
    mov edi, 0
HelpLine:
    mov dl, 20
    mov eax, edi
    add eax, 7
    mov dh, al
    call GotoC
    mov eax, lightCyan
    call SetTextColor
    mov al, 0AFh
    call WriteChar
    mov dl, 22
    call GotoC
    mov eax, white
    call SetTextColor
    mov edx, helpList[edi*4]
    call WriteString
    inc edi
    cmp edi, LENGTHOF helpList
    jb HelpLine
    mCenter 16, yellow, backT
    call ReadChar
    ret
HelpScreen ENDP

DrawHUD PROC USES eax ebx ecx edx esi
    mBox 2, 1, 76, 4, lightMagenta
    mAt 4, 2
    mov eax, lightRed
    call SetTextColor
    mov edx, levelName
    call WriteString
    mText 54, 2, lightGray, roundT
    mov eax, yellow
    call SetTextColor
    call GetIndex
    mov edx, roundList[esi]
    call WriteString

    mText 4, 3, yellow, scoreT
    mov eax, score
    call WriteDec

    mText 18, 3, white, livesT
    mov ebx, 0
LifeLoop:
    mov eax, gray
    cmp ebx, attempts
    jae LifeDraw
    mov eax, lightRed
LifeDraw:
    call SetTextColor
    mov al, HEART
    call WriteChar
    mov al, ' '
    call WriteChar
    inc ebx
    cmp ebx, 3
    jb LifeLoop

    mText 34, 3, white, escT
    mov eax, unlocked
    mov ebx, 10
    mul ebx
    mov ebx, eax
    mov ecx, 0
BarLoop:
    cmp ecx, ebx
    jae BarEmpty
    mov eax, lightGreen
    call SetTextColor
    mov al, SOLID
    jmp BarPut
BarEmpty:
    mov eax, gray
    call SetTextColor
    mov al, SHADE
BarPut:
    call WriteChar
    inc ecx
    cmp ecx, 30
    jb BarLoop
    mov eax, white
    call SetTextColor
    mov al, ']'
    call WriteChar
    ret
DrawHUD ENDP

; Draws the left panel and a door inside it.
; Receives: ESI = door sprite table, BL = door column
; The panel is rows 6..20; the door fills rows 7..18 and
; the LOCKED / UNLOCKED label sits on row 19.
DoorPanel PROC USES eax ebx ecx edx esi
    mBox 2, 6, 22, 15, cyan
    mov ecx, LENGTHOF doorClosed
    mov bh, 7
    call DrawPixels
    ret
DoorPanel ENDP

DrawLevel PROC
    call NewScreen
    call DrawHUD
    mov esi, OFFSET doorClosed
    mov bl, 5
    call DoorPanel
    mText 8, 19, lightRed, lockedT
    mBox 25, 6, 53, 9, lightCyan
    mBox 25, 16, 53, 5, lightMagenta
    mCenter 22, lightGray, tipT
    ret
DrawLevel ENDP

DrawTiles PROC USES eax ebx ecx edx
    mov ecx, 0
CountLetters:
    cmp scrambled[ecx], 0
    je Counted
    inc ecx
    jmp CountLetters
Counted:
    mov tileCount, ecx

    mAt 28, 9
    mov eax, lightRed
    call SetTextColor
    mov ecx, tileCount
    mov edx, OFFSET tileTop
TileTopLoop:
    call WriteString
    loop TileTopLoop

    mAt 28, 10
    mov ebx, 0
TileMid:
    mov eax, lightRed
    call SetTextColor
    mov al, S_V
    call WriteChar
    mov al, ' '
    call WriteChar
    mov eax, yellow
    call SetTextColor
    mov al, scrambled[ebx]
    call WriteChar
    mov eax, lightRed
    call SetTextColor
    mov al, ' '
    call WriteChar
    mov al, S_V
    call WriteChar
    mov al, ' '
    call WriteChar
    inc ebx
    cmp ebx, tileCount
    jb TileMid

    mAt 28, 11
    mov ecx, tileCount
    mov edx, OFFSET tileBot
TileBotLoop:
    call WriteString
    loop TileBotLoop
    ret
DrawTiles ENDP

WinScreen PROC
    call DrawHauntedBackdrop
    mPix trophyPx, 32, 3
    mPix skelPx, 0, 9                   ; Skelly celebrates
    mPix ghostPx, 64, 9
    mCenter 11, yellow, winT
    mText 32, 13, white, finalT
    mov eax, score
    call WriteDec
    mov edx, OFFSET outOfT
    call WriteString

    mov ebx, OFFSET rate1
    cmp score, 250
    jae GotRate
    mov ebx, OFFSET rate2
    cmp score, 200
    jae GotRate
    mov ebx, OFFSET rate3
GotRate:
    mov dh, 14
    mov eax, lightGreen
    call CenterStr

    mCenter 17, yellow, pressMenuT
    call Sparkles
    call ReadChar
    ret
WinScreen ENDP

LoseScreen PROC
    call DrawHauntedBackdrop
    mPix skullIconPx, 35, 5
    mPix ghostPx, 0, 12
    mPix pumpkinPx, 66, 16
    mCenter 11, lightRed, overT
    mCenter 12, white, homeT
    mText 32, 14, white, finalT
    mov eax, score
    call WriteDec
    mov edx, OFFSET outOfT
    call WriteString
    mCenter 15, yellow, tryT
    mCenter 17, lightCyan, pressMenuT
    call DropBars
    call ReadChar
    ret
LoseScreen ENDP

ByeScreen PROC
    call DrawHauntedBackdrop
    mPix skelPx, 4, 9                   ; Skelly waves goodbye
    mPix ghostPx, 62, 9
    mPix pumpkinPx, 63, 16
    mCenter 11, yellow, byeT
    mov eax, 1000
    call Delay
    mAt 0, 24
    mov eax, lightGray
    call SetTextColor
    ret
ByeScreen ENDP

; ==========================================================
;   ANIMATIONS
; ==========================================================

Sparkles PROC USES eax ebx ecx edx
    mov ecx, 40
SparkLoop:
    mov eax, 6
    call RandomRange
    add eax, 9
    call SetTextColor
    mov eax, 8
    call RandomRange
    add eax, 16
    mov bl, al
    mov eax, 2
    call RandomRange
    cmp eax, 0
    je SparkRow
    add bl, 40
SparkRow:
    mov eax, 13
    call RandomRange
    add eax, 4
    mov dh, al
    mov dl, bl
    call GotoC
    mov al, SPARK
    call WriteChar
    mov eax, 20
    call Delay
    dec ecx
    jnz SparkLoop
    ret
Sparkles ENDP

DropBars PROC USES eax ecx edx
    mov ecx, 4
BarRow:
    mov eax, lightGray
    call SetTextColor
    mov dl, 15
    mov dh, cl
    call GotoC
    mov edx, OFFSET barT
    call WriteString
    mov dl, 55
    mov dh, cl
    call GotoC
    mov edx, OFFSET barT
    call WriteString
    mov eax, 30
    call Delay
    inc ecx
    cmp ecx, 19
    jb BarRow
    ret
DropBars ENDP

; Door wobbles left (col 3) and right (col 7), then settles at col 5
ShakeDoor PROC USES eax ebx ecx edx esi
    mov esi, OFFSET doorClosed
    mov ecx, 2
Shake:
    mov bl, 3
    call DoorPanel
    mov eax, 60
    call Delay
    mov bl, 7
    call DoorPanel
    mov eax, 60
    call Delay
    dec ecx
    jnz Shake
    mov bl, 5
    call DoorPanel
    mText 8, 19, lightRed, lockedT
    ret
ShakeDoor ENDP

FlashBox PROC USES eax ecx
    mov ecx, 3
Flash:
    mBox 25, 16, 53, 5, lightRed
    mov eax, 80
    call Delay
    mBox 25, 16, 53, 5, lightMagenta
    mov eax, 80
    call Delay
    dec ecx
    jnz Flash
    ret
FlashBox ENDP

UnlockAnim PROC USES eax ecx edx
    mText 27, 19, lightGreen, unlockT
    mText 37, 19, gray, trackT
    mAt 37, 19
    mov eax, lightGreen
    call SetTextColor
    mov ecx, 30
Fill:
    mov al, SOLID
    call WriteChar
    mov eax, 20
    call Delay
    loop Fill
    ret
UnlockAnim ENDP

; ==========================================================
;   GAME LOGIC
; ==========================================================

; CHANGED: difficulty only goes up when you win.
;   win  on EASY   -> MEDIUM
;   win  on MEDIUM -> HARD
;   win  on HARD   -> stays HARD
;   lose on any    -> back to EASY
PlayGame PROC
    mov score, 0
    mov unlocked, 0
    mov passed, 0
    call Level1
    cmp passed, 1
    jne Failed
    call Level2
    cmp passed, 1
    jne Failed
    call Level3
    cmp passed, 1
    jne Failed
    call WinScreen
    cmp round, 3            ; already on HARD?
    jae Done                ; yes -> stay on HARD
    inc round               ; no  -> next difficulty
    jmp Done
Failed:
    call LoseScreen
    mov round, 1            ; any loss -> back to EASY
Done:
    ret
PlayGame ENDP

ReadAnswer PROC USES ecx edx
AskAgain:
    mText 27, 17, yellow, askT
    mov eax, white
    call SetTextColor
    mov edx, OFFSET answer
    mov ecx, 30
    call ReadString
    mov answerLen, eax
    cmp eax, 0
    je AskAgain
    ret
ReadAnswer ENDP

Level1 PROC
    mov levelName, OFFSET lv1T
    mov attempts, 3
    mov points, 100
Ask1:
    call DrawLevel
    mPix skullIconPx, 65, 8
    mText 27, 7, lightRed, riddleHead
    mov eax, white
    call SetTextColor
    call GetIndex
    mList 27, 9, riddleA
    mList 27, 10, riddleB
    mList 27, 11, riddleC
    mText 27, 13, yellow, typeT
    call ReadAnswer
    call GetIndex
    mov edi, riddleAns[esi]
    call CheckWord
    cmp eax, 1
    je  Win1
    call WrongAnswer
    cmp attempts, 0
    jne Ask1
    mov passed, 0
    ret
Win1:
    call RightAnswer
    ret
Level1 ENDP

Level2 PROC
    mov levelName, OFFSET lv2T
    mov attempts, 3
    mov points, 100
    call GetIndex
    mov eax, startNum[esi]
    add eax, addNum[esi]
    sub eax, subNum[esi]
    mov mathAns, eax
Ask2:
    call DrawLevel
    mPix ghostPx, 62, 7
    mText 27, 7, lightRed, mathHead
    mov eax, white
    call SetTextColor
    call GetIndex
    mList 27, 9, mathA
    mList 27, 10, mathB
    mText 27, 13, yellow, typeT
    call ReadAnswer
    mov edx, OFFSET answer
    mov ecx, answerLen
    call ParseDecimal32
    cmp eax, mathAns
    je  Win2
    call WrongAnswer
    cmp attempts, 0
    jne Ask2
    mov passed, 0
    ret
Win2:
    call RightAnswer
    ret
Level2 ENDP

Level3 PROC
    mov levelName, OFFSET lv3T
    mov attempts, 3
    mov points, 100
    call Scramble
Ask3:
    call DrawLevel
    mPix pumpkinPx, 64, 8
    mText 27, 7, lightRed, wordHead
    call DrawTiles
    mov eax, lightGray
    call SetTextColor
    call GetIndex
    mList 27, 13, hintList
    call ReadAnswer
    call GetIndex
    mov edi, wordList[esi]
    call CheckWord
    cmp eax, 1
    je  Win3
    call WrongAnswer
    cmp attempts, 0
    jne Ask3
    mov passed, 0
    ret
Win3:
    call RightAnswer
    ret
Level3 ENDP

Scramble PROC
    call GetIndex
    mov esi, wordList[esi]
    mov edi, OFFSET scrambled
CopyNext:
    mov al, [esi]
    mov [edi], al
    inc esi
    inc edi
    cmp al, 0
    jne CopyNext

    mov al, scrambled[0]
    mov bl, scrambled[2]
    xor al, bl
    xor bl, al
    xor al, bl
    mov scrambled[0], al
    mov scrambled[2], bl

    mov al, scrambled[1]
    mov bl, scrambled[3]
    xor al, bl
    xor bl, al
    xor al, bl
    mov scrambled[1], al
    mov scrambled[3], bl
    ret
Scramble ENDP

CheckWord PROC
    mov esi, OFFSET answer
NextChar:
    mov al, [esi]
    cmp al, 'a'
    jl  Compare
    cmp al, 'z'
    jg  Compare
    sub al, 32
Compare:
    cmp al, [edi]
    jne Different
    cmp al, 0
    je  Same
    inc esi
    inc edi
    jmp NextChar
Same:
    mov eax, 1
     
    ret
Different:
    mov eax, 0
    ret
CheckWord ENDP

; CHANGED: door turns green and the label is centred under it
RightAnswer PROC
    mov passed, 1
    mov eax, points
    add score, eax
    inc unlocked
    mov esi, OFFSET doorOpen
    mov bl, 5
    call DoorPanel
    mText 7, 19, lightGreen, openT
    mText 27, 18, lightGreen, rightT
    call UnlockAnim
    call DrawHUD
    call ReadChar
    ret
RightAnswer ENDP

WrongAnswer PROC
    dec attempts
    sub points, 25
    call DrawHUD
    call ShakeDoor
    call FlashBox
    mText 27, 17, yellow, askT
    mov eax, lightGray
    call SetTextColor
    mov edx, OFFSET answer
    call WriteString
    mText 27, 18, lightRed, wrongT
    cmp attempts, 0
    jne StillAlive
    mText 27, 19, lightRed, noLivesT
StillAlive:
    call ReadChar
    ret
WrongAnswer ENDP

END main
Displaying main.asm.