INCLUDE Irvine32.inc

; Win32 Beep from kernel32.lib for sound effects
Beep PROTO STDCALL, dwFreq:DWORD, dwDuration:DWORD

; CLAIMS

; LOCAL is used to declare variables inside a function (It must be placed right after the PROC line. The assembler creates these variables on the stack when the proc starts and removes them when it returns.)
; For displaying visulas on terminl the code was did by AI, the funcs used to display are did by me, but making a scecnery from those func is did by AI

; FUNCTION DEC

drawFilledRect PROTO, charToPrint:BYTE, xlen:BYTE, ylen:BYTE, xPosP:BYTE, yPosP:BYTE, color:BYTE

drawText PROTO, xPosP:BYTE, yPosP:BYTE, color:BYTE, pText:PTR BYTE

drawNumber PROTO, xPosP:BYTE, yPosP:BYTE, color:BYTE, num:DWORD

drawHLine PROTO, charToPrint:BYTE, lineLen:BYTE, xPosP:BYTE, yPosP:BYTE, color:BYTE

drawVLine PROTO, charToPrint:BYTE, lineLen:BYTE, xPosP:BYTE, yPosP:BYTE, color:BYTE

drawBox PROTO, charToPrint:BYTE, xlen:BYTE, ylen:BYTE, xPosP:BYTE, yPosP:BYTE, color:BYTE

eraseCar PROTO, xPosP:BYTE, yPosP:BYTE

drawCar PROTO, xPosP:BYTE, yPosP:BYTE, bodyColor:BYTE, badgeColor:BYTE

drawBigDigit PROTO, digit:BYTE, xPosP:BYTE, yPosP:BYTE

drawFinishLine PROTO

drawStartLine PROTO

drawCoin PROTO, xPosP:BYTE, yPosP:BYTE

cleanCoin PROTO, xPosP:BYTE, yPosP:BYTE

drawObstacle PROTO, xPosP:BYTE, yPosP:BYTE

cleanObstacle PROTO, xPosP:BYTE, yPosP:BYTE

drawBooster PROTO, xPosP:BYTE, yPosP:BYTE

cleanBooster PROTO, xPosP:BYTE, yPosP:BYTE

drawShield PROTO, xPosP:BYTE, yPosP:BYTE

drawOil PROTO, xPosP:BYTE, yPosP:BYTE

drawTree PROTO, xPosP:BYTE, yPosP:BYTE

drawBush PROTO, xPosP:BYTE, yPosP:BYTE

drawGrandstand PROTO, xPosP:BYTE, yPosP:BYTE

drawCactus PROTO, xPosP:BYTE, yPosP:BYTE

drawRock PROTO, xPosP:BYTE, yPosP:BYTE

drawPyramid PROTO, xPosP:BYTE, yPosP:BYTE

drawOasis PROTO, xPosP:BYTE, yPosP:BYTE

drawScenery PROTO, level:BYTE

drawTrack PROTO, level:BYTE

drawSidePanel PROTO

updateSidePanel PROTO

getPlayerRank PROTO

loadLevelSettings PROTO, level:BYTE

applyDifficulty PROTO

playSfx PROTO, kind:BYTE

playFinishAnim PROTO

resetGrid PROTO

placeObj PROTO, xArr:PTR BYTE, yArr:PTR BYTE, cntPtr:PTR BYTE, xPosP:BYTE, yPosP:BYTE, wid:BYTE, hgt:BYTE, markVal:BYTE

placeCoins PROTO

placeObstacles PROTO

placeBoosters PROTO

placeShields PROTO

placeOil PROTO

setupLevel PROTO, level:BYTE, lapNumber:BYTE

rebuildLapForPlayer PROTO

cleanObj PROTO, xArr:PTR BYTE, yArr:PTR BYTE, idx:BYTE, wid:BYTE, hgt:BYTE

fixMidLine PROTO, xPosP:BYTE, yPosP:BYTE, wid:BYTE, hgt:BYTE

drawHUD PROTO, level:BYTE, lapNumber:BYTE, tscore:DWORD

;FUNCTIONALITY

updateHUD PROTO, level:BYTE, lapNumber:BYTE, tscore:DWORD

spawnPlayers PROTO

movePlayer PROTO, key:BYTE, scan:BYTE

getSpeed PROTO, idx:BYTE

changeScore PROTO, idx:BYTE, val:DWORD, opert:BYTE

collectCoins PROTO, idx:BYTE, newX:BYTE, newY:BYTE

collectBoosters PROTO, idx:BYTE, newX:BYTE, newY:BYTE

collectShields PROTO, idx:BYTE, newX:BYTE, newY:BYTE

collectOil PROTO, idx:BYTE, newX:BYTE, newY:BYTE

smashObstacle PROTO, newX:BYTE, newY:BYTE

moveCar PROTO, idx:BYTE, newX:BYTE, newY:BYTE

moveOpponents PROTO

areaHas PROTO, xPosP:BYTE, yPosP:BYTE, wid:BYTE, hgt:BYTE, objVal:BYTE

markArea PROTO, xPosP:BYTE, yPosP:BYTE, wid:BYTE, hgt:BYTE, objVal:BYTE

findBlockingCar PROTO, idx:BYTE, newX:BYTE, newY:BYTE

respawnCar PROTO, idx:BYTE

crossFinish PROTO, idx:BYTE

resetRaceState PROTO

clearScores PROTO

recordPenalty PROTO, idx:BYTE, val:DWORD, kind:BYTE

rankRemaining PROTO

loadHighScore PROTO

saveHighScore PROTO

updateHighScore PROTO

showStart PROTO

showInstructions PROTO

getName PROTO

runGame PROTO

runRace PROTO, level:BYTE

runCountdown PROTO

redrawField PROTO

redrawObjects PROTO, xArr:PTR BYTE, yArr:PTR BYTE, cnt:BYTE, kind:BYTE

pauseRace PROTO

showResult PROTO, level:BYTE

;FUNC DEC_END

.data

; race settings and limits for laps, finish row, spawn row and bonuses
totalLaps BYTE 3
finishRow BYTE 1
spawnRow BYTE 22
lapBonus DWORD 50
carSize BYTE 3
carSpan BYTE 2
respawnLimitRow BYTE 25

; delay per frame in ms (changed by difficulty) and 1 sec delay for countdown
frameDelay DWORD 150
countdownDelay DWORD 1000

; frames for slow down (~2 sec) and speed boost (~3 sec), boostAdd is extra speed while boosted
slowFrames BYTE 13
boostFrames BYTE 20
boostAdd BYTE 2

; grid vals for objs: obs=1, coin=2, car=3, booster=4, shield=5, oil=6
boosterVal BYTE 4
shieldVal BYTE 5
oilVal BYTE 6

; difficulty val: 1 = EASY, 2 = NORMAL, 3 = HARD, laneChance is random range for lvl 2 lane change
difficulty BYTE 2
laneChance DWORD 13

; track dims and level settings, stored in vars so same procs work for both lvls
trackLeft BYTE 0
trackRight BYTE 0
trackWidth BYTE 0
trackMidX BYTE 0
levelCoins BYTE 9
levelObs BYTE 3
levelOil BYTE 2
levelLaneChange BYTE 0

; for HUD UPDATE and side panel verification, so only changed vals get redrew
lastLevel BYTE 0
lastLap BYTE 0
lastScore DWORD 0
lastShield BYTE 0FFh
lastRank BYTE 0FFh
lastSpd BYTE 0FFh
lastBoost BYTE 0FFh
lastSlow BYTE 0FFh

; HUD and side panel strings
hudLevel BYTE "LEVEL ",0
hudLap BYTE "LAP: ",0
hudSlash BYTE " / 3",0
hudScore BYTE "SCORE: ",0
hudName BYTE "NAME: ",0
hudShd BYTE "SHD: ",0
hudShdOn BYTE "ON ",0
hudShdOff BYTE "-- ",0
sideHdr BYTE " TELEMETRY ",0
sideRankLbl BYTE "RANK : ",0
sideRankEnd BYTE " / 5",0
sideSpdLbl BYTE "SPD  : ",0
sideShdLbl BYTE "SHD  : ",0
sideBstLbl BYTE "BST  : ",0
sideSlwLbl BYTE "SLW  : ",0

; object position arrays, We store the location coor for each obj for future erasing and gaining
coinArrX BYTE 15 DUP(0)
coinArrY BYTE 15 DUP(0)
obsArrX BYTE 6 DUP(0)
obsArrY BYTE 6 DUP(0)
boostArrX BYTE 2 DUP(0)
boostArrY BYTE 2 DUP(0)
shieldArrX BYTE 2 DUP(0)
shieldArrY BYTE 2 DUP(0)
oilArrX BYTE 4 DUP(0)
oilArrY BYTE 4 DUP(0)

; 120 x 30 grid is made, holds obj val where there is some obj, by using the grid we can match the overlap for each new adding elem in single arr not in multiple
; THE size is took whole term not the track only as both lvl have diff track widths so we would had to make two diff grids
gridMap BYTE 3600 DUP(0)

; counters for objs, used for tracking where to place the next obj in its respective loc arr
coinCount BYTE 0
obsCount BYTE 0
boostCount BYTE 0
shieldCount BYTE 0
oilCount BYTE 0

; car position arrays, index 0 = player, index 1-4 opponents
carX BYTE 5 DUP(0)
carY BYTE 5 DUP(0)

; speed of each car is in carSpeed, index 0 = player
carSpeed BYTE 2, 1, 2, 1, 2

; base speed of each car, copied back into carSpeed when a level starts
defaultSpeed BYTE 2, 1, 2, 1, 2

; frames left in the slow down / boost after hit or pickup, and shield state (1 = active)
carSlow BYTE 5 DUP(0)
carBoost BYTE 5 DUP(0)
carShield BYTE 5 DUP(0)

; key and scan code from ReadKey
inputChar BYTE 0
scanCode BYTE 0

; number of cars placed, used by placeObj for the car arrays
carCount BYTE 0

; colors of each car, index 0 = player
carBody BYTE black+(red*16), black+(blue*16), black+(green*16), black+(yellow*16), black+(magenta*16)
carBadge BYTE black+(yellow*16), black+(yellow*16), black+(yellow*16), black+(white*16), black+(yellow*16)

; direction of each car, 1 = right, -1 = left, index 0 = player
carDir BYTE 0, 1, -1, 1, -1

; score of each car, index 0 = player
carScore DWORD 5 DUP(0)

; race and lap tracking vars for all 5 cars, index 0 = player
; carContact is 1 while touching obstacle/car/wall so penalty is charged only once
carLap BYTE 5 DUP(0)
carDone BYTE 5 DUP(0)
carContact BYTE 5 DUP(0)
carFinishPos BYTE 5 DUP(0)
carFinishTime DWORD 5 DUP(0)
finishCount BYTE 0
raceTick DWORD 0
raceOver BYTE 0
currentLevel BYTE 1
finishBonus DWORD 200, 150, 100, 50, 0

; player stats for result screen
playerCoins DWORD 0
playerPenalties DWORD 0
playerCollisions DWORD 0
playerBoundary DWORD 0

; player name entered on name screen (16 chars + null)
playerName BYTE 17 DUP(0)
defaultName BYTE "PLAYER",0
noHolderText BYTE "NONE",0

; high score record (17 bytes name + 4 bytes DWORD score = 21 bytes stored together for single file read/write)
hsName BYTE 17 DUP(0)
hsScore DWORD 0
highScoreFile BYTE "highscore.txt",0
newHighFlag BYTE 0

; start screen ASCII title and menu text
artLine1 BYTE " ____    _    ____ ___ _   _  ____     ____    _    ____  ",0
artLine2 BYTE "|  _ \  / \  / ___|_ _| \ | |/ ___|   / ___|  / \  |  _ \ ",0
artLine3 BYTE "| |_) |/ _ \| |    | ||  \| | |  _   | |     / _ \ | |_) |",0
artLine4 BYTE "|  _ </ ___ \ |___ | || |\  | |_| |  | |___ / ___ \|  _ < ",0
artLine5 BYTE "|_| \_\_/   \_\____|___|_| \_|\____|  \____/_/   \_\_| \_\",0
startSub BYTE "ARCADE CONSOLE RACING   |   2 LEVELS   |   3 LAPS   |   5 CARS",0
startMenuHdr BYTE "  MENU  ",0
startOpt1 BYTE "  [ 1 ]  START RACE           ",0
startOpt2 BYTE "  [ 2 ]  INSTRUCTIONS         ",0
startOpt3 BYTE "  [ 3 ]  QUIT GAME            ",0
startOpt4 BYTE "  [ 4 ]  DIFFICULTY : ",0
diffEasy BYTE "EASY    ",0
diffNorm BYTE "NORMAL  ",0
diffHard BYTE "HARD    ",0
startNavHint BYTE "W/S or Arrows + Enter  (or press 1-4)",0
startHsHdr BYTE "  HIGH SCORE  ",0
startHigh BYTE "SCORE  : ",0
startBy BYTE "HOLDER : ",0
startRule1 BYTE "Coin +10  |  Lap +50  |  1st +200  |  Obs -10",0
startRule2 BYTE "Car -15 | Wall -5 | Boost ! | Shield S | Oil ~",0

; instructions screen text
instrTitle BYTE "  HOW TO PLAY  ",0
instrLine1 BYTE "A / D           : steer left / right",0
instrLine2 BYTE "W / S or Up/Dn  : speed up / slow down (1 to 4)",0
instrLine3 BYTE "P               : pause and resume race",0
instrLine4 BYTE "X               : quit race back to Start screen",0
instrLine5 BYTE "SCORING : Coin +10  |  Lap +50  |  1st +200 / 2nd +150 / 3rd +100 / 4th +50",0
instrLine6 BYTE "PENALTY : Obstacle -10  |  Car Hit -15  |  Boundary -5  (2s slowdown)",0
instrLine7 BYTE "ITEMS   : $ Coin  |  Brown Bar Obstacle  |  ! Speed Boost (3s)",0
instrLine8 BYTE "BONUS   : S Shield (smashes 1 obstacle or blocks 1 car hit)  |  ~ Oil Spill (slow)",0
instrLine9 BYTE "GOAL    : Finish 3 laps ahead of 4 opponents in Level 1 (Grass) & Level 2 (Desert)",0
instrBack BYTE "  Press any key to return to the Start screen  ",0

; name screen text
nameHdr BYTE "  DRIVER REGISTRATION  ",0
nameTitle BYTE "Enter your name (max 16 chars): ",0
nameHint BYTE "Press ENTER to confirm (blank defaults to PLAYER)",0

; pause screen text
pauseTitle BYTE "  PAUSED  ",0
pauseResume BYTE "  [ 1 / P ]  Resume Race    ",0
pauseQuit BYTE "  [ 2 ]      Quit to Start  ",0

; finish animation text
finishBanner BYTE "  FINISH!  ",0

; result screen text
resultBanner1 BYTE "  RACE COMPLETE  -  LEVEL ",0
resultBanner2 BYTE "  ",0
resultDriver BYTE "DRIVER: ",0
resultPlaceHdr BYTE "   |   PLACE: ",0
resultNewBest BYTE "   [NEW HIGH SCORE]",0
resultStatsHdr BYTE "  YOUR STATS  ",0
resultStandHdr BYTE "  FINAL STANDINGS  ",0
resultColHdr BYTE "POS    RACER              SCORE",0
resultLevelText BYTE "Level Completed  : ",0
resultPosText BYTE "Final Position   : ",0
resultScoreText BYTE "Final Score      : ",0
resultCoinsText BYTE "Coins Collected  : ",0
resultPenText BYTE "Total Penalties  : ",0
resultHitText BYTE "Collisions       : ",0
resultBoundText BYTE "Boundary Hits    : ",0
resultHighText BYTE "All-Time Best    : ",0
resultHoldText BYTE "Record Holder    : ",0
resultBonusInfo BYTE "Bonus: 1st +200 | 2nd +150 | 3rd +100 | 4th +50",0
resultNext BYTE "  [ 1 ] NEXT LEVEL  ",0
resultAgain BYTE "  [ 2 ] RACE AGAIN  ",0
resultAgainL2 BYTE "  [ 2 ] RACE AGAIN (LVL 1)  ",0
resultCancel BYTE "  [ 3 ] CANCEL (START)  ",0

; ordinal strings for 1st to 5th
ord1 BYTE "1st",0
ord2 BYTE "2nd",0
ord3 BYTE "3rd",0
ord4 BYTE "4th",0
ord5 BYTE "5th",0
ordTable DWORD OFFSET ord1, OFFSET ord2, OFFSET ord3, OFFSET ord4, OFFSET ord5
ofFiveText BYTE " of 5",0

; labels of each car on result screen, same order as car index
carLabelYou BYTE "Player (you)",0
carLabelBlue BYTE "Blue Racer",0
carLabelGreen BYTE "Green Racer",0
carLabelYellow BYTE "Yellow Racer",0
carLabelPurple BYTE "Purple Racer",0
carLabelTable DWORD OFFSET carLabelYou, OFFSET carLabelBlue, OFFSET carLabelGreen, OFFSET carLabelYellow, OFFSET carLabelPurple

.code ; *************************************************************************************************************************************************
main PROC
	call Randomize
	call Clrscr

	; start main game flow
	INVOKE runGame

	; reset console color and clear screen before exit
	mov eax, white + (black*16)
	call SetTextColor
	call Clrscr
	exit
main ENDP

; *************************************************************************************************************************************************

; ================================================================================================================================================================================================================
; =PROCS==========================================================================================================================================================================================================
; ================================================================================================================================================================================================================

; ========================================================================================================
; origin (0,0) is the top-left corner,
; Draw a filled rect of custom chars, rect will be made downwards and towards right
drawFilledRect PROC, charToPrint:BYTE, xlen:BYTE, ylen:BYTE, xPosP:BYTE, yPosP:BYTE, color:BYTE

	; nothing to draw if the size 0
	cmp xlen, 0
	je drawEnd
	cmp ylen, 0
	je drawEnd

	; set color
	movzx eax, color
	call SetTextColor

	; goto x,y
	mov dh, ylen
	mov al, charToPrint

	LoopR:
		; reset the x len after each row print
		mov dl, xlen
		; goto x, y+1
		push edx
		mov dl, xPosP
		mov dh, yPosP
		call Gotoxy
		pop edx

		LoopC:
			call WriteChar
			dec dl
			; write char automatically takes one right

			; cond check loopc
			cmp dl, 0
			jne LoopC

		inc yPosP
		dec dh
		; loopr cond check
		cmp dh, 0
		jne LoopR

	; exit cond
	drawEnd:
	ret
drawFilledRect ENDP

; ========================================================================================================
; Function for displaying a custom string with custom color at given pos
drawText PROC, xPosP:BYTE, yPosP:BYTE, color:BYTE, pText:PTR BYTE

	; set the color
	movzx eax, color
	call SetTextColor

	; goto x,y
	mov dl, xPosP
	mov dh, yPosP
	call Gotoxy

	; print the string
	mov edx, pText
	call WriteString

	ret
drawText ENDP

; ========================================================================================================
; Function for displaying a custom number with custom color at given pos
drawNumber PROC, xPosP:BYTE, yPosP:BYTE, color:BYTE, num:DWORD

	; set the color
	movzx eax, color
	call SetTextColor

	; goto x,y
	mov dl, xPosP
	mov dh, yPosP
	call Gotoxy

	; print the number
	mov eax, num
	call WriteDec

	ret
drawNumber ENDP

; ========================================================================================================
; Draw a line parallel to "X-axis" of custom chars, size and color, goes towards right
drawHLine PROC, charToPrint:BYTE, lineLen:BYTE, xPosP:BYTE, yPosP:BYTE, color:BYTE

	; draw rect of height 1
	pushad
	INVOKE drawFilledRect, charToPrint, lineLen, 1, xPosP, yPosP, color
	popad

	ret
drawHLine ENDP

; ========================================================================================================
; Draw a line parallel to y axis of custom chars, size and color, goes downwards
drawVLine PROC, charToPrint:BYTE, lineLen:BYTE, xPosP:BYTE, yPosP:BYTE, color:BYTE

	pushad
	; rect of width 1
	INVOKE drawFilledRect, charToPrint, 1, lineLen, xPosP, yPosP, color
	popad

	ret
drawVLine ENDP

; ========================================================================================================
; Draw a hollow rect of custom char and custom color, builds downwards and towards right
drawBox PROC, charToPrint:BYTE, xlen:BYTE, ylen:BYTE, xPosP:BYTE, yPosP:BYTE, color:BYTE

	LOCAL bottomY:BYTE, rightX:BYTE

	; save the bottom y coor for the block in bottomY
	mov al, yPosP
	add al, ylen
	dec al
	mov bottomY, al

	; save the right x coor for the block in rightX
	mov al, xPosP
	add al, xlen
	dec al
	mov rightX, al

	pushad
	; top line
	INVOKE drawHLine, charToPrint, xlen, xPosP, yPosP, color

	; bottom line
	INVOKE drawHLine, charToPrint, xlen, xPosP, bottomY, color

	; left line
	INVOKE drawVLine, charToPrint, ylen, xPosP, yPosP, color

	; right line
	INVOKE drawVLine, charToPrint, ylen, rightX, yPosP, color
	popad

	ret
drawBox ENDP

; ========================================================================================================
; Erase a car for redraw at given coors by painting it with road color and fixing mid line
eraseCar PROC, xPosP:BYTE, yPosP:BYTE

	INVOKE drawFilledRect, " ", carSize, carSize, xPosP, yPosP, black + (gray*16)
	INVOKE fixMidLine, xPosP, yPosP, carSize, carSize

	ret
eraseCar ENDP

; ========================================================================================================
; Draw a 3x3 car at given coor: top row has wheels + badge, mid row full body, bot row wheels + body
drawCar PROC, xPosP:BYTE, yPosP:BYTE, bodyColor:BYTE, badgeColor:BYTE

	LOCAL midX:BYTE, rightX:BYTE, midY:BYTE, lowY:BYTE

	; save x coors for mid and right cols of car
	mov al, xPosP
	inc al
	mov midX, al
	inc al
	mov rightX, al

	; save y coors for mid and bottom rows of car
	mov al, yPosP
	inc al
	mov midY, al
	inc al
	mov lowY, al

	; row 0: left wheel, badge, right wheel
	INVOKE drawFilledRect, " ", 1, 1, xPosP, yPosP, black + (black*16)
	INVOKE drawFilledRect, " ", 1, 1, midX, yPosP, badgeColor
	INVOKE drawFilledRect, " ", 1, 1, rightX, yPosP, black + (black*16)

	; row 1: full car body across 3 cols
	INVOKE drawFilledRect, " ", 3, 1, xPosP, midY, bodyColor

	; row 2: left wheel, body, right wheel
	INVOKE drawFilledRect, " ", 1, 1, xPosP, lowY, black + (black*16)
	INVOKE drawFilledRect, " ", 1, 1, midX, lowY, bodyColor
	INVOKE drawFilledRect, " ", 1, 1, rightX, lowY, black + (black*16)

	ret
drawCar ENDP

; ========================================================================================================
; Draw big 5x5 solid white block digits for countdown (digit 3, 2, 1, or 0 for GO!)
drawBigDigit PROC, digit:BYTE, xPosP:BYTE, yPosP:BYTE

	LOCAL x1:BYTE, x2:BYTE, x4:BYTE, y1:BYTE, y2:BYTE, y4:BYTE, ox:BYTE

	; calc offset x coors for 5x5 block
	mov al, xPosP
	inc al
	mov x1, al
	inc al
	mov x2, al
	add al, 2
	mov x4, al

	; calc offset y coors for 5x5 block
	mov al, yPosP
	inc al
	mov y1, al
	inc al
	mov y2, al
	add al, 2
	mov y4, al

	; check if digit is 3
	cmp digit, 3
	jne checkDig2

	; draw big block '3'
	INVOKE drawHLine, " ", 5, xPosP, yPosP, black + (white*16)
	INVOKE drawHLine, " ", 5, xPosP, y2, black + (white*16)
	INVOKE drawHLine, " ", 5, xPosP, y4, black + (white*16)
	INVOKE drawVLine, " ", 5, x4, yPosP, black + (white*16)
	jmp digDone

	; check if digit is 2
	checkDig2:
	cmp digit, 2
	jne checkDig1

	; draw big block '2'
	INVOKE drawHLine, " ", 5, xPosP, yPosP, black + (white*16)
	INVOKE drawHLine, " ", 5, xPosP, y2, black + (white*16)
	INVOKE drawHLine, " ", 5, xPosP, y4, black + (white*16)
	INVOKE drawVLine, " ", 3, x4, yPosP, black + (white*16)
	INVOKE drawVLine, " ", 3, xPosP, y2, black + (white*16)
	jmp digDone

	; check if digit is 1
	checkDig1:
	cmp digit, 1
	jne drawGoText

	; draw big block '1'
	INVOKE drawVLine, " ", 5, x2, yPosP, black + (white*16)
	INVOKE drawFilledRect, " ", 1, 1, x1, y1, black + (white*16)
	INVOKE drawHLine, " ", 3, x1, y4, black + (white*16)
	jmp digDone

	; if digit is 0 then draw big block GO
	drawGoText:
	; place 'G' at xPosP-3 and 'O' at xPosP+4
	mov al, xPosP
	sub al, 3
	mov x1, al
	add al, 4
	mov x4, al
	mov al, x1
	add al, 2
	mov x2, al

	; draw 'G'
	INVOKE drawHLine, " ", 5, x1, yPosP, black + (white*16)
	INVOKE drawVLine, " ", 5, x1, yPosP, black + (white*16)
	INVOKE drawHLine, " ", 5, x1, y4, black + (white*16)
	INVOKE drawVLine, " ", 3, x4, y2, black + (white*16)
	INVOKE drawHLine, " ", 3, x2, y2, black + (white*16)

	; draw 'O'
	mov al, xPosP
	add al, 4
	mov ox, al
	INVOKE drawBox, " ", 5, 5, ox, yPosP, black + (white*16)

	digDone:
	ret
drawBigDigit ENDP

; ========================================================================================================
; Play sound effects using Win32 Beep
; kind: 1=coin/menu, 2=boost/shield/go, 3=crash/oil, 4=lap done, 5=race finish, 6=countdown tick
playSfx PROC, kind:BYTE

	pushad

	; check sound kind 1 (coin or menu click)
	cmp kind, 1
	jne sfx2
	INVOKE Beep, 1000, 25
	jmp sfxEnd

	; check sound kind 2 (boost, shield or GO)
	sfx2:
	cmp kind, 2
	jne sfx3
	INVOKE Beep, 1320, 35
	jmp sfxEnd

	; check sound kind 3 (crash or oil hit)
	sfx3:
	cmp kind, 3
	jne sfx4
	INVOKE Beep, 220, 40
	jmp sfxEnd

	; check sound kind 4 (lap complete two-tone)
	sfx4:
	cmp kind, 4
	jne sfx5
	INVOKE Beep, 880, 50
	INVOKE Beep, 1175, 70
	jmp sfxEnd

	; check sound kind 5 (race finish fanfare)
	sfx5:
	cmp kind, 5
	jne sfx6
	INVOKE Beep, 784, 70
	INVOKE Beep, 988, 70
	INVOKE Beep, 1175, 110
	jmp sfxEnd

	; kind 6 (countdown tick)
	sfx6:
	INVOKE Beep, 650, 55

	sfxEnd:
	popad
	ret
playSfx ENDP

; ========================================================================================================
; Set frameDelay, laneChance and opponent speeds wrt difficulty var (1=EASY, 2=NORMAL, 3=HARD)
applyDifficulty PROC

	; check if EASY
	cmp difficulty, 1
	jne checkHard

	; easy mode: slower frames and slower opponents
	mov frameDelay, 180
	mov laneChance, 18
	mov BYTE PTR [defaultSpeed+1], 1
	mov BYTE PTR [defaultSpeed+2], 1
	mov BYTE PTR [defaultSpeed+3], 1
	mov BYTE PTR [defaultSpeed+4], 2
	jmp diffDone

	; check if HARD
	checkHard:
	cmp difficulty, 3
	jne setNormal

	; hard mode: faster frames, more lane changes and faster opponents
	mov frameDelay, 115
	mov laneChance, 8
	mov BYTE PTR [defaultSpeed+1], 2
	mov BYTE PTR [defaultSpeed+2], 2
	mov BYTE PTR [defaultSpeed+3], 2
	mov BYTE PTR [defaultSpeed+4], 3
	jmp diffDone

	; default NORMAL mode
	setNormal:
	mov frameDelay, 150
	mov laneChance, 13
	mov BYTE PTR [defaultSpeed+1], 1
	mov BYTE PTR [defaultSpeed+2], 2
	mov BYTE PTR [defaultSpeed+3], 1
	mov BYTE PTR [defaultSpeed+4], 2

	diffDone:
	ret
applyDifficulty ENDP

; ========================================================================================================
; Store lvl settings in vars so same race procs work for both lvls
loadLevelSettings PROC, level:BYTE

	; check if lvl 1
	cmp level, 1
	jne setLvlTwo

	; lvl 1 vals: wider track, fewer items, stay in lane
	mov trackWidth, 44
	mov levelCoins, 9
	mov levelObs, 3
	mov levelOil, 2
	mov levelLaneChange, 0
	jmp settingsDone

	; lvl 2 vals: narrower track, more items, random lane change enabled
	setLvlTwo:
	mov trackWidth, 32
	mov levelCoins, 15
	mov levelObs, 6
	mov levelOil, 3
	mov levelLaneChange, 1

	settingsDone:
	ret
loadLevelSettings ENDP

; ========================================================================================================
; Draw the track wrt level l1: 44px, l2: 32px with alternating red/white racing curbs
drawTrack PROC, level:BYTE
	LOCAL SepCnt:BYTE, curbRow:BYTE, curbCol:BYTE

	; load track width and level settings first
	INVOKE loadLevelSettings, level

	; LEFT LINE
	; (120 - track width) / 2
	mov al, 120
	sub al, trackWidth
	shr al, 1
	; Set global Left coor
	mov trackLeft, al

	; RIGHT LINE
	; left edge + track width - 1
	mov al, trackLeft
	add al, trackWidth
	dec al
	; Set global Right coor
	mov trackRight, al

	; For middle separators
	; left edge + track width / 2
	mov al, trackWidth
	shr al, 1
	add al, trackLeft
	mov trackMidX, al

	; TRACK ROAD: gray background
	INVOKE drawFilledRect, " ", trackWidth, 28, trackLeft, 1, black + (gray*16)

	; draw alternating red and white curbs on left and right track edges
	mov curbRow, 1
	curbLoop:
	cmp curbRow, 28
	ja curbDone
	; odd row = red curb, even row = white curb
	mov al, curbRow
	test al, 1
	jz curbWhite
	mov curbCol, black + (red*16)
	jmp drawCurbCell
	curbWhite:
	mov curbCol, black + (white*16)
	drawCurbCell:
	INVOKE drawFilledRect, " ", 1, 1, trackLeft, curbRow, curbCol
	INVOKE drawFilledRect, " ", 1, 1, trackRight, curbRow, curbCol
	inc curbRow
	jmp curbLoop

	curbDone:
	; middle separators, separated by 2
	mov SepCnt, 1
	sepLoop:
		INVOKE drawVLine, ":", 2, trackMidX, SepCnt, white + (gray*16)
		; add 4 as 2 will be occup by drawn chars and 2 will be a gap
		add SepCnt, 4
		cmp SepCnt, 27
		jbe sepLoop

	ret
drawTrack ENDP

; ========================================================================================================
; Finish Line at r1
drawFinishLine PROC
	LOCAL finishEnd:BYTE, finishStart:BYTE

	; l-x = Track_left + 1
	mov al, trackLeft
	inc al
	mov finishStart, al

	; r-x = Track_right - 1
	mov al, trackRight
	dec al
	mov finishEnd, al

	DrwLoop:
		mov al, finishStart
		cmp al, finishEnd
		ja exitcd

		; Even check, odd - bcell & even - wcell
		test al, 1

		; if even
		jz whiteCell

		; if odd, black draw
		INVOKE drawFilledRect, " ", 1, 1, finishStart, 1, black + (black*16)
		jmp nxtBlk

		; white draw
		whiteCell:
		INVOKE drawFilledRect, " ", 1, 1, finishStart, 1, black + (white*16)

		nxtBlk:
		inc finishStart
		jmp DrwLoop

	; if condition false
	exitcd:
	ret
drawFinishLine ENDP

; ========================================================================================================
; Animated finish-line wave and flashing FINISH! box when player completes lap 3
playFinishAnim PROC

	LOCAL stepCnt:BYTE, colX:BYTE, endX:BYTE, phase:BYTE

	; play finish fanfare
	INVOKE playSfx, 5

	; calc right end of finish line
	mov al, trackRight
	dec al
	mov endX, al
	mov stepCnt, 0

	; run 6 animation steps
	animLoop:
	cmp stepCnt, 6
	jae animEnd

	; flip phase between 0 and 1 each step so checkered cells wave
	mov al, stepCnt
	and al, 1
	mov phase, al

	mov al, trackLeft
	inc al
	mov colX, al

	; redraw finish line cells with current phase
	waveLoop:
	mov al, colX
	cmp al, endX
	ja showFinBox
	xor al, phase
	test al, 1
	jz animWhite
	INVOKE drawFilledRect, " ", 1, 1, colX, 1, black + (black*16)
	jmp nextAnimCol
	animWhite:
	INVOKE drawFilledRect, " ", 1, 1, colX, 1, black + (white*16)
	nextAnimCol:
	inc colX
	jmp waveLoop

	; flash the FINISH! box in the middle of the track
	showFinBox:
	cmp phase, 0
	jne altFinBox
	INVOKE drawFilledRect, " ", 19, 5, 51, 10, white + (black*16)
	INVOKE drawBox, " ", 19, 5, 51, 10, black + (white*16)
	INVOKE drawText, 55, 12, white + (black*16), ADDR finishBanner
	jmp animDelay

	; alternate colors for flash effect
	altFinBox:
	INVOKE drawFilledRect, " ", 19, 5, 51, 10, black + (white*16)
	INVOKE drawBox, " ", 19, 5, 51, 10, black + (gray*16)
	INVOKE drawText, 55, 12, black + (white*16), ADDR finishBanner

	; short pause between steps
	animDelay:
	mov eax, 160
	call Delay
	inc stepCnt
	jmp animLoop

	animEnd:
	ret
playFinishAnim ENDP

; ========================================================================================================
; Start Line at r28
drawStartLine PROC
	LOCAL lineStart:BYTE, lineEnd:BYTE

	; l-x = Track_left + 1
	mov al, trackLeft
	inc al
	mov lineStart, al

	; lineEnd = Track_width - 2
	mov al, trackWidth
	sub al, 2
	mov lineEnd, al

	INVOKE drawHLine, "=", lineEnd, lineStart, 28, red + (gray*16)

	ret
drawStartLine ENDP

; ========================================================================================================
; Draw a coin at given coord
drawCoin PROC, xPosP:BYTE, yPosP:BYTE

	INVOKE drawFilledRect, "$", 1, 1, xPosP, yPosP, yellow + (gray*16)

	ret
drawCoin ENDP

; ========================================================================================================
; Clean a coin at given coor, paint it with the road color and fix mid line
cleanCoin PROC, xPosP:BYTE, yPosP:BYTE

	INVOKE drawFilledRect, " ", 1, 1, xPosP, yPosP, black + (gray*16)
	INVOKE fixMidLine, xPosP, yPosP, 1, 1

	ret
cleanCoin ENDP

; ========================================================================================================
; Draw obstacle 4x1 brown at given coor
drawObstacle PROC, xPosP:BYTE, yPosP:BYTE

	INVOKE drawFilledRect, " ", 4, 1, xPosP, yPosP, black + (brown*16)

	ret
drawObstacle ENDP

; ========================================================================================================
; Clean an obstacle at given coor, paint it with the road color and fix mid line
cleanObstacle PROC, xPosP:BYTE, yPosP:BYTE

	INVOKE drawFilledRect, " ", 4, 1, xPosP, yPosP, black + (gray*16)
	INVOKE fixMidLine, xPosP, yPosP, 4, 1

	ret
cleanObstacle ENDP

; ========================================================================================================
; Draw speed booster at given coor
drawBooster PROC, xPosP:BYTE, yPosP:BYTE

	INVOKE drawFilledRect, "!", 1, 1, xPosP, yPosP, lightCyan + (gray*16)

	ret
drawBooster ENDP

; ========================================================================================================
; Clean speed booster at given coor by painting it with the road color and fixing mid line
cleanBooster PROC, xPosP:BYTE, yPosP:BYTE

	INVOKE drawFilledRect, " ", 1, 1, xPosP, yPosP, black + (gray*16)
	INVOKE fixMidLine, xPosP, yPosP, 1, 1

	ret
cleanBooster ENDP

; ========================================================================================================
; Draw shield power-up (S) at given coor
drawShield PROC, xPosP:BYTE, yPosP:BYTE

	INVOKE drawFilledRect, "S", 1, 1, xPosP, yPosP, white + (blue*16)

	ret
drawShield ENDP

; ========================================================================================================
; Draw oil spill (2x1 dark patch) at given coor
drawOil PROC, xPosP:BYTE, yPosP:BYTE

	INVOKE drawFilledRect, "~", 2, 1, xPosP, yPosP, lightGray + (black*16)

	ret
drawOil ENDP

; ========================================================================================================
; Draw a block tree (green top + brown trunk) for lvl 1 grass side
drawTree PROC, xPosP:BYTE, yPosP:BYTE

	LOCAL midX:BYTE, midY:BYTE, lowY:BYTE

	; calc mid x and rows below yPosP
	mov al, xPosP
	inc al
	mov midX, al

	mov al, yPosP
	inc al
	mov midY, al
	inc al
	mov lowY, al

	; draw canopy and trunk blocks
	INVOKE drawFilledRect, " ", 1, 1, midX, yPosP, black + (green*16)
	INVOKE drawFilledRect, " ", 3, 1, xPosP, midY, black + (green*16)
	INVOKE drawFilledRect, " ", 1, 1, midX, lowY, black + (brown*16)

	ret
drawTree ENDP

; ========================================================================================================
; Draw a small green bush (3x1 base + 1x1 top) for lvl 1 grass side
drawBush PROC, xPosP:BYTE, yPosP:BYTE

	LOCAL midX:BYTE, botY:BYTE

	mov al, xPosP
	inc al
	mov midX, al
	mov al, yPosP
	inc al
	mov botY, al

	INVOKE drawFilledRect, " ", 1, 1, midX, yPosP, black + (green*16)
	INVOKE drawFilledRect, " ", 3, 1, xPosP, botY, black + (green*16)

	ret
drawBush ENDP

; ========================================================================================================
; Draw a spectator grandstand on lvl 1 right side (24x6 blocks)
drawGrandstand PROC, xPosP:BYTE, yPosP:BYTE

	LOCAL r1:BYTE, r2:BYTE, r3:BYTE, r4:BYTE, r5:BYTE, sx:BYTE

	; calc row y coors for the 6 rows of stand
	mov al, yPosP
	inc al
	mov r1, al
	inc al
	mov r2, al
	inc al
	mov r3, al
	inc al
	mov r4, al
	inc al
	mov r5, al

	; draw gray stand base and white roof/bottom beams
	INVOKE drawFilledRect, " ", 24, 6, xPosP, yPosP, black + (gray*16)
	INVOKE drawHLine, " ", 24, xPosP, yPosP, black + (white*16)
	INVOKE drawHLine, " ", 24, xPosP, r5, black + (white*16)

	; dark shadow line under roof
	INVOKE drawHLine, " ", 22, xPosP, r1, black + (black*16)

	; draw colored crowd blocks on row r2
	mov al, xPosP
	add al, 2
	mov sx, al
	INVOKE drawFilledRect, " ", 2, 1, sx, r2, black + (red*16)
	add sx, 4
	INVOKE drawFilledRect, " ", 2, 1, sx, r2, black + (yellow*16)
	add sx, 4
	INVOKE drawFilledRect, " ", 2, 1, sx, r2, black + (blue*16)
	add sx, 4
	INVOKE drawFilledRect, " ", 2, 1, sx, r2, black + (white*16)
	add sx, 4
	INVOKE drawFilledRect, " ", 2, 1, sx, r2, black + (magenta*16)

	; draw colored crowd blocks on row r3
	mov al, xPosP
	add al, 3
	mov sx, al
	INVOKE drawFilledRect, " ", 2, 1, sx, r3, black + (white*16)
	add sx, 4
	INVOKE drawFilledRect, " ", 2, 1, sx, r3, black + (red*16)
	add sx, 4
	INVOKE drawFilledRect, " ", 2, 1, sx, r3, black + (cyan*16)
	add sx, 4
	INVOKE drawFilledRect, " ", 2, 1, sx, r3, black + (yellow*16)
	add sx, 4
	INVOKE drawFilledRect, " ", 2, 1, sx, r3, black + (blue*16)

	; front wall stripe
	INVOKE drawHLine, " ", 24, xPosP, r4, black + (lightGray*16)

	ret
drawGrandstand ENDP

; ========================================================================================================
; Draw a green block cactus for lvl 2 desert side
drawCactus PROC, xPosP:BYTE, yPosP:BYTE

	LOCAL midX:BYTE, rightX:BYTE, midY:BYTE

	mov al, xPosP
	inc al
	mov midX, al
	inc al
	mov rightX, al

	mov al, yPosP
	inc al
	mov midY, al

	; center stem and left/right arms
	INVOKE drawFilledRect, " ", 1, 3, midX, yPosP, black + (green*16)
	INVOKE drawFilledRect, " ", 1, 1, xPosP, midY, black + (green*16)
	INVOKE drawFilledRect, " ", 1, 1, rightX, midY, black + (green*16)

	ret
drawCactus ENDP

; ========================================================================================================
; Draw a brown block rock for lvl 2 desert side
drawRock PROC, xPosP:BYTE, yPosP:BYTE

	INVOKE drawFilledRect, " ", 3, 1, xPosP, yPosP, black + (brown*16)

	ret
drawRock ENDP

; ========================================================================================================
; Draw a stepped pyramid (17x5 brown blocks) on lvl 2 right side
drawPyramid PROC, xPosP:BYTE, yPosP:BYTE

	LOCAL curX:BYTE, curY:BYTE, wid:BYTE, stepCnt:BYTE

	; start from top tip and widen each row down
	mov al, xPosP
	add al, 8
	mov curX, al
	mov al, yPosP
	mov curY, al
	mov wid, 1
	mov stepCnt, 0

	pyrLoop:
	cmp stepCnt, 5
	jae pyrDone
	INVOKE drawFilledRect, " ", wid, 1, curX, curY, black + (brown*16)
	; light edge on left side of pyramid
	INVOKE drawFilledRect, " ", 1, 1, curX, curY, black + (gray*16)
	sub curX, 2
	add wid, 4
	inc curY
	inc stepCnt
	jmp pyrLoop

	pyrDone:
	ret
drawPyramid ENDP

; ========================================================================================================
; ========================================================================================================
; Draw a desert oasis pool (12x5 green shore + blue water) on lvl 2 left side
drawOasis PROC, xPosP:BYTE, yPosP:BYTE

	LOCAL wx:BYTE, wy:BYTE, hx:BYTE, hy:BYTE

	; green shore around the pool
	INVOKE drawFilledRect, " ", 12, 5, xPosP, yPosP, black + (green*16)

	; blue water inside
	mov al, xPosP
	add al, 2
	mov wx, al
	mov al, yPosP
	inc al
	mov wy, al
	INVOKE drawFilledRect, " ", 8, 3, wx, wy, black + (blue*16)

	; bright cyan water center
	mov al, wx
	add al, 2
	mov hx, al
	mov al, wy
	inc al
	mov hy, al
	INVOKE drawFilledRect, " ", 4, 1, hx, hy, black + (lightCyan*16)

	ret
drawOasis ENDP

; ========================================================================================================
; Draw the scenery outside the track, grass for lvl 1 and sand for lvl 2 (keeps left telemetry box clear)
drawScenery PROC, level:BYTE

	; skip if lvl 2
	cmp level, 1
	jne sceneryTwo

	; LVL 1 SCENERY ======
	; grass on the whole field
	INVOKE drawFilledRect, " ", 120, 28, 0, 1, black + (lightGreen*16)

	; trees and bushes, left side ----------------------------------------------
	INVOKE drawTree, 26, 4
	INVOKE drawBush, 25, 10
	INVOKE drawTree, 6, 13
	INVOKE drawTree, 18, 17
	INVOKE drawBush, 26, 16
	INVOKE drawTree, 28, 22
	INVOKE drawTree, 7, 23
	INVOKE drawBush, 16, 24

	; grandstand, trees and bushes, right side ---------------------------------
	INVOKE drawGrandstand, 88, 3
	INVOKE drawTree, 86, 12
	INVOKE drawBush, 96, 12
	INVOKE drawTree, 106, 13
	INVOKE drawTree, 95, 19
	INVOKE drawBush, 106, 19
	INVOKE drawTree, 112, 22
	INVOKE drawTree, 85, 23

	; end draw
	jmp sceneryEnd

	; SCENERY LVL 2 =======================================================
	sceneryTwo:
	; sand on the whole field
	INVOKE drawFilledRect, " ", 120, 28, 0, 1, black + (yellow*16)

	; cacti, rocks and oasis, left side ----------------------------------------
	INVOKE drawCactus, 28, 4
	INVOKE drawCactus, 36, 10
	INVOKE drawRock, 26, 12
	INVOKE drawCactus, 8, 13
	INVOKE drawCactus, 22, 16
	INVOKE drawOasis, 5, 20
	INVOKE drawCactus, 34, 21
	INVOKE drawRock, 24, 24

	; pyramid, cacti and rocks, right side -------------------------------------
	INVOKE drawPyramid, 82, 3
	INVOKE drawCactus, 106, 6
	INVOKE drawCactus, 82, 13
	INVOKE drawRock, 94, 12
	INVOKE drawCactus, 104, 15
	INVOKE drawCactus, 92, 21
	INVOKE drawRock, 82, 24
	INVOKE drawCactus, 111, 22
	INVOKE drawRock, 102, 24

	; dir for jumping at the end of func
	sceneryEnd:
	ret
drawScenery ENDP

; ========================================================================================================
; Calc player live rank (1 to 5) using carLap, carY and carDone, returns rank in eax
getPlayerRank PROC

	LOCAL rank:BYTE, cIdx:BYTE, pLap:BYTE, pY:BYTE

	; start assuming player is 1st, inc for every opponent ahead
	mov rank, 1
	mov al, BYTE PTR [carLap]
	mov pLap, al
	mov al, BYTE PTR [carY]
	mov pY, al

	mov cIdx, 1
	rkLoop:
	cmp cIdx, 5
	jae rkDone
	movzx ebx, cIdx

	; if opponent already finished all laps then it is ahead
	cmp BYTE PTR [carDone+ebx], 1
	je opAhead

	; compare laps done, more laps = ahead
	mov al, [carLap+ebx]
	cmp al, pLap
	ja opAhead
	jb nextRk

	; same lap: smaller Y (closer to top finish line) = ahead
	cmp BYTE PTR [carX+ebx], -1
	je nextRk
	cmp BYTE PTR [carX], -1
	je opAhead
	mov al, [carY+ebx]
	cmp al, pY
	jae nextRk

	opAhead:
	inc rank

	nextRk:
	inc cIdx
	jmp rkLoop

	rkDone:
	movzx eax, rank
	ret
getPlayerRank ENDP

; ========================================================================================================
; Draw left-side telemetry box (x=2..21, y=2..10) showing live rank, speed, shield, boost, slow
drawSidePanel PROC

	; black box with gray border and white top header bar
	INVOKE drawFilledRect, " ", 20, 9, 2, 2, white + (black*16)
	INVOKE drawBox, " ", 20, 9, 2, 2, black + (gray*16)
	INVOKE drawHLine, " ", 20, 2, 2, black + (white*16)
	INVOKE drawText, 6, 2, black + (white*16), ADDR sideHdr

	; static labels inside telemetry card
	INVOKE drawText, 4, 4, lightGray + (black*16), ADDR sideRankLbl
	INVOKE drawText, 12, 4, lightGray + (black*16), ADDR sideRankEnd
	INVOKE drawText, 4, 5, lightGray + (black*16), ADDR sideSpdLbl
	INVOKE drawText, 4, 7, lightGray + (black*16), ADDR sideShdLbl
	INVOKE drawText, 4, 8, lightGray + (black*16), ADDR sideBstLbl
	INVOKE drawText, 4, 9, lightGray + (black*16), ADDR sideSlwLbl

	; set cached vals to 0FFh so first updateSidePanel draws all fields
	mov lastRank, 0FFh
	mov lastSpd, 0FFh
	mov lastShield, 0FFh
	mov lastBoost, 0FFh
	mov lastSlow, 0FFh

	INVOKE updateSidePanel
	ret
drawSidePanel ENDP

; ========================================================================================================
; Update left telemetry box vals only when they change so there is no flicker
updateSidePanel PROC

	LOCAL curRank:BYTE, curSpd:BYTE, barIdx:BYTE, barX:BYTE, curFlag:BYTE

	; rank chck =============
	INVOKE getPlayerRank
	mov curRank, al
	cmp al, lastRank
	je chkSpdBar
	mov lastRank, al
	movzx eax, curRank
	INVOKE drawNumber, 11, 4, white + (black*16), eax

	; speed bar chck =============
	chkSpdBar:
	mov al, BYTE PTR [carSpeed]
	mov curSpd, al
	cmp al, lastSpd
	je chkSideShd
	mov lastSpd, al

	; draw 4 blocks for carSpeed 1 to 4
	mov barIdx, 1
	mov barX, 11
	spdBarLoop:
	cmp barIdx, 4
	ja chkSideShd
	mov al, barIdx
	cmp al, curSpd
	ja spdEmpty
	INVOKE drawFilledRect, " ", 2, 1, barX, 5, black + (white*16)
	jmp nextSpdBar
	spdEmpty:
	INVOKE drawFilledRect, " ", 2, 1, barX, 5, black + (gray*16)
	nextSpdBar:
	add barX, 2
	inc barIdx
	jmp spdBarLoop

	; shield chck =============
	chkSideShd:
	mov al, BYTE PTR [carShield]
	cmp al, lastShield
	je chkSideBst
	mov lastShield, al
	cmp al, 1
	jne sideShdNo
	INVOKE drawText, 11, 7, black + (white*16), ADDR hudShdOn
	INVOKE drawText, 69, 0, black + (white*16), ADDR hudShdOn
	jmp chkSideBst
	sideShdNo:
	INVOKE drawText, 11, 7, lightGray + (black*16), ADDR hudShdOff
	INVOKE drawText, 69, 0, lightGray + (black*16), ADDR hudShdOff

	; boost chck =============
	chkSideBst:
	mov curFlag, 0
	cmp BYTE PTR [carBoost], 0
	je cmpBstFlag
	mov curFlag, 1
	cmpBstFlag:
	mov al, curFlag
	cmp al, lastBoost
	je chkSideSlw
	mov lastBoost, al
	cmp al, 1
	jne sideBstNo
	INVOKE drawText, 11, 8, black + (white*16), ADDR hudShdOn
	jmp chkSideSlw
	sideBstNo:
	INVOKE drawText, 11, 8, lightGray + (black*16), ADDR hudShdOff

	; slow down chck =============
	chkSideSlw:
	mov curFlag, 0
	cmp BYTE PTR [carSlow], 0
	je cmpSlwFlag
	mov curFlag, 1
	cmpSlwFlag:
	mov al, curFlag
	cmp al, lastSlow
	je sideUpdEnd
	mov lastSlow, al
	cmp al, 1
	jne sideSlwNo
	INVOKE drawText, 11, 9, black + (white*16), ADDR hudShdOn
	jmp sideUpdEnd
	sideSlwNo:
	INVOKE drawText, 11, 9, lightGray + (black*16), ADDR hudShdOff

	sideUpdEnd:
	ret
updateSidePanel ENDP

; ========================================================================================================
; Draw HUD as           LEVEL | NAME | LAP | SHD | SCORE
drawHUD PROC, level:BYTE, lapNumber:BYTE, tscore:DWORD

	; make black BG for HUD
	INVOKE drawFilledRect, " ", 120, 1, 0, 0, white + (black*16)

	; display LEVEL x
	INVOKE drawText, 0, 0, white + (black*16), ADDR hudLevel
	movzx eax, level
	INVOKE drawNumber, 6, 0, white + (black*16), eax

	; display player name
	INVOKE drawText, 12, 0, lightGray + (black*16), ADDR hudName
	INVOKE drawText, 18, 0, white + (black*16), ADDR playerName

	; Show LAP x/3
	INVOKE drawText, 44, 0, lightGray + (black*16), ADDR hudLap
	movzx eax, lapNumber
	INVOKE drawNumber, 49, 0, white + (black*16), eax
	INVOKE drawText, 50, 0, lightGray + (black*16), ADDR hudSlash

	; Show shield status
	INVOKE drawText, 64, 0, lightGray + (black*16), ADDR hudShd
	cmp BYTE PTR [carShield], 1
	jne hudShdNo
	INVOKE drawText, 69, 0, black + (white*16), ADDR hudShdOn
	jmp hudScorePart
	hudShdNo:
	INVOKE drawText, 69, 0, lightGray + (black*16), ADDR hudShdOff

	; Tell SCORE x
	hudScorePart:
	INVOKE drawText, 100, 0, lightGray + (black*16), ADDR hudScore
	INVOKE drawNumber, 107, 0, white + (black*16), tscore

	ret
drawHUD ENDP

; ========================================================================================================
; ========================================= FUNCTIONALITY ================================================
; ========================================================================================================

; ========================================================================================================
; use prev vals of hud vars and by cmp only update the one that deserves to get changed, used to not display the whole HUD again
updateHUD PROC, level:BYTE, lapNumber:BYTE, tscore:DWORD

	; level chck =============
	mov al, level
	cmp al, lastLevel
	; if not changed
	je lapCheck

	; if changed then do update at col 0 - 9
	INVOKE drawFilledRect, " ", 10, 1, 0, 0, white + (black*16)
	INVOKE drawText, 0, 0, white + (black*16), ADDR hudLevel
	movzx eax, level
	INVOKE drawNumber, 6, 0, white + (black*16), eax
	; update last level
	mov al, level
	mov lastLevel, al

	; lap chck ==============
	lapCheck:
	mov al, lapNumber
	cmp al, lastLap
	; if not changed
	je scoreCheck

	; if changed then do update at col 44 - 54
	INVOKE drawFilledRect, " ", 11, 1, 44, 0, white + (black*16)
	INVOKE drawText, 44, 0, lightGray + (black*16), ADDR hudLap
	movzx eax, lapNumber
	INVOKE drawNumber, 49, 0, white + (black*16), eax
	INVOKE drawText, 50, 0, lightGray + (black*16), ADDR hudSlash
	; update last lap
	mov al, lapNumber
	mov lastLap, al

	; score chck ================
	scoreCheck:
	mov eax, tscore
	cmp eax, lastScore
	; if not changed
	je sideTelemetryUpd

	; if changed then do update at col 100 - 119
	INVOKE drawFilledRect, " ", 20, 1, 100, 0, white + (black*16)
	INVOKE drawText, 100, 0, lightGray + (black*16), ADDR hudScore
	INVOKE drawNumber, 107, 0, white + (black*16), tscore
	; update last score
	mov eax, tscore
	mov lastScore, eax

	; also refresh side panel vals if changed
	sideTelemetryUpd:
	INVOKE updateSidePanel
	ret
updateHUD ENDP

; ========================================================================================================
; Clear the occupancy grid, call it at the start of every lap before placing objects in the scene for fresh check of overlaps
resetGrid PROC

	mov edi, OFFSET gridMap
	mov ecx, 3600
	mov al, 0
	rep stosb

	ret
resetGrid ENDP

; ========================================================================================================
; Search the grid for desired coor, if coor already in grid skip, if not then mark it with markVal and update obj pos arr
; takes the address of arr to modify, the x and y pos of obj in scene, wid and hgt obj size, and markVal for grid
placeObj PROC, xArr:PTR BYTE, yArr:PTR BYTE, cntPtr:PTR BYTE, xPosP:BYTE, yPosP:BYTE, wid:BYTE, hgt:BYTE, markVal:BYTE

	; by 2d arr accessing we access a cell = y * 120 + x
	movzx eax, yPosP
	imul eax, eax, 120
	movzx ebx, xPosP
	add eax, ebx

	; check every cell obj is free or not ------------------------
	mov esi, OFFSET gridMap
	; mov to desired cell start
	add esi, eax
	movzx ecx, hgt

	checkRow:
		mov edi, esi
		movzx edx, wid
		checkCol:
			; cell chck
			cmp BYTE PTR [edi], 0
			jne notFree
			inc edi
			; cntr, unless num of cols 0
			dec edx
			jnz checkCol

		; move to next row with analogous loc
		add esi, 120
		dec ecx
		jnz checkRow

	; All empty check passed, now set all the cells as markVal, use exact same loop ----------------------------------
	mov esi, OFFSET gridMap
	add esi, eax
	movzx ecx, hgt
	mov bl, markVal
	markRow:
		mov edi, esi
		movzx edx, wid
		markCol:
			mov BYTE PTR [edi], bl
			inc edi
			dec edx
			jnz markCol
		add esi, 120
		dec ecx
		jnz markRow

	; next free slot is the current value of the counter
	mov esi, cntPtr
	movzx ebx, BYTE PTR [esi]

	; store the position of obj in its respective arr at the counter slot
	mov esi, xArr
	mov al, xPosP
	mov [esi+ebx], al
	mov esi, yArr
	mov al, yPosP
	mov [esi+ebx], al

	; move the counter to the next slot
	mov esi, cntPtr
	inc BYTE PTR [esi]

	; ret val is placed in eax for check that pos was available or not
	mov eax, 1
	ret

	notFree:
	mov eax, 0
	ret
placeObj ENDP

; ========================================================================================================
; Place coins at random coor using levelCoins var
placeCoins PROC

	LOCAL rndX:BYTE, rndY:BYTE

	coinLoop:
	mov al, coinCount
	cmp al, levelCoins
	jae coinEnd

	; random x, range must be bw trackWidth - 2 starts at trackLeft + 1 ----------------------
	mov eax, 0
	mov al, trackWidth
	sub al, 2
	call RandomRange
	add al, trackLeft
	inc al
	mov rndX, al

	; random y, range = 20 rows, starts at row 2 so coins do not spawn on car spawn row -------------------
	mov eax, 20
	call RandomRange
	add al, 2
	mov rndY, al

	; if spot taken, try another spot (coin grid val = 2)
	INVOKE placeObj, OFFSET coinArrX, OFFSET coinArrY, OFFSET coinCount, rndX, rndY, 1, 1, 2
	cmp eax, 0
	je coinLoop

	; as valid space so draw it
	INVOKE drawCoin, rndX, rndY
	jmp coinLoop

	; end of func dir
	coinEnd:
	ret
placeCoins ENDP

; ========================================================================================================
; Place obstacles at random coor using levelObs var
placeObstacles PROC

	LOCAL rndX:BYTE, rndY:BYTE

	obsLoop:
	mov al, obsCount
	cmp al, levelObs
	jae obsEnd

	; random x, obstacle is 4 wide so range is trackWidth - 5 to keep inside boundaries ----------------------
	mov eax, 0
	mov al, trackWidth
	sub al, 5
	call RandomRange
	add al, trackLeft
	inc al
	mov rndX, al

	; random y, range = 20 rows, starts at row 2 -------------------
	mov eax, 20
	call RandomRange
	add al, 2
	mov rndY, al

	; if spot taken, try another spot (obs grid val = 1)
	INVOKE placeObj, OFFSET obsArrX, OFFSET obsArrY, OFFSET obsCount, rndX, rndY, 4, 1, 1
	cmp eax, 0
	je obsLoop

	; as valid space so draw it
	INVOKE drawObstacle, rndX, rndY
	jmp obsLoop

	; end of func dir
	obsEnd:
	ret
placeObstacles ENDP

; ========================================================================================================
; Place speed boosters at random coor (2 per lap)
placeBoosters PROC

	LOCAL rndX:BYTE, rndY:BYTE

	boostLoop:
	; 2 boosters per lap
	mov al, boostCount
	cmp al, 2
	jae boostEnd

	; random x bw trackLeft + 1 and trackRight - 1 ----------------------
	mov eax, 0
	mov al, trackWidth
	sub al, 2
	call RandomRange
	add al, trackLeft
	inc al
	mov rndX, al

	; random y, range = 20 rows, starts at row 2 -------------------
	mov eax, 20
	call RandomRange
	add al, 2
	mov rndY, al

	; if spot taken, try another spot (booster grid val = 4)
	INVOKE placeObj, OFFSET boostArrX, OFFSET boostArrY, OFFSET boostCount, rndX, rndY, 1, 1, boosterVal
	cmp eax, 0
	je boostLoop

	; as valid space so draw it
	INVOKE drawBooster, rndX, rndY
	jmp boostLoop

	; end of func dir
	boostEnd:
	ret
placeBoosters ENDP

; ========================================================================================================
; Place 1 shield power-up per lap at random coor
placeShields PROC

	LOCAL rndX:BYTE, rndY:BYTE

	shieldLoop:
	; 1 shield per lap
	mov al, shieldCount
	cmp al, 1
	jae shieldEnd

	; random x inside track ----------------------
	mov eax, 0
	mov al, trackWidth
	sub al, 2
	call RandomRange
	add al, trackLeft
	inc al
	mov rndX, al

	; random y bw rows 2 and 21 -------------------
	mov eax, 20
	call RandomRange
	add al, 2
	mov rndY, al

	; if spot taken, try another spot (shield grid val = 5)
	INVOKE placeObj, OFFSET shieldArrX, OFFSET shieldArrY, OFFSET shieldCount, rndX, rndY, 1, 1, shieldVal
	cmp eax, 0
	je shieldLoop

	; valid space so draw shield
	INVOKE drawShield, rndX, rndY
	jmp shieldLoop

	shieldEnd:
	ret
placeShields ENDP

; ========================================================================================================
; Place oil spills at random coor using levelOil var
placeOil PROC

	LOCAL rndX:BYTE, rndY:BYTE

	oilLoop:
	mov al, oilCount
	cmp al, levelOil
	jae oilEnd

	; random x, oil is 2 wide so range is trackWidth - 3 ----------------------
	mov eax, 0
	mov al, trackWidth
	sub al, 3
	call RandomRange
	add al, trackLeft
	inc al
	mov rndX, al

	; random y bw rows 2 and 21 -------------------
	mov eax, 20
	call RandomRange
	add al, 2
	mov rndY, al

	; if spot taken, try another spot (oil grid val = 6)
	INVOKE placeObj, OFFSET oilArrX, OFFSET oilArrY, OFFSET oilCount, rndX, rndY, 2, 1, oilVal
	cmp eax, 0
	je oilLoop

	; valid space so draw oil spill
	INVOKE drawOil, rndX, rndY
	jmp oilLoop

	oilEnd:
	ret
placeOil ENDP

; ========================================================================================================
; Set wrt lap & lvl {clear the grid, reset the object counters, draw the level and place objects}
setupLevel PROC, level:BYTE, lapNumber:BYTE

	; clear the grid and the obj cntrs for the new lap
	INVOKE resetGrid
	mov coinCount, 0
	mov obsCount, 0
	mov boostCount, 0
	mov shieldCount, 0
	mov oilCount, 0

	; load settings, draw scenery, track and lines
	INVOKE loadLevelSettings, level
	INVOKE drawScenery, level
	INVOKE drawTrack, level
	INVOKE drawFinishLine
	INVOKE drawStartLine

	; place all objects at random spots using track dims
	INVOKE placeCoins
	INVOKE placeObstacles
	INVOKE placeBoosters
	INVOKE placeShields
	INVOKE placeOil

	; draw the top bar and save its values for updateHUD
	INVOKE drawHUD, level, lapNumber, carScore
	mov al, level
	mov lastLevel, al
	mov al, lapNumber
	mov lastLap, al
	mov eax, carScore
	mov lastScore, eax
	; draw left telemetry box
	INVOKE drawSidePanel

	ret
setupLevel ENDP

; ========================================================================================================
; Rebuild track and fresh objs when player finishes a lap, keeping opponents at their current positions
rebuildLapForPlayer PROC

	LOCAL cIdx:BYTE, opX:BYTE, opY:BYTE, bodyCol:BYTE, badgeCol:BYTE

	; clear grid and reset item counters
	INVOKE resetGrid
	mov coinCount, 0
	mov obsCount, 0
	mov boostCount, 0
	mov shieldCount, 0
	mov oilCount, 0

	; redraw track and start/finish lines
	INVOKE drawTrack, currentLevel
	INVOKE drawFinishLine
	INVOKE drawStartLine

	; keep all active opponents on grid and redraw them so new items do not overlap them
	mov cIdx, 1
	keepOpLoop:
	cmp cIdx, 5
	jae keepOpDone
	movzx ebx, cIdx
	cmp BYTE PTR [carDone+ebx], 1
	je nextKeepOp
	cmp BYTE PTR [carX+ebx], -1
	je nextKeepOp

	mov al, [carX+ebx]
	mov opX, al
	mov al, [carY+ebx]
	mov opY, al
	mov al, [carBody+ebx]
	mov bodyCol, al
	mov al, [carBadge+ebx]
	; if opponent has shield, show cyan badge
	cmp BYTE PTR [carShield+ebx], 1
	jne keepNormalBadge
	mov al, black + (lightCyan*16)
	keepNormalBadge:
	mov badgeCol, al

	INVOKE markArea, opX, opY, carSize, carSize, 3
	INVOKE drawCar, opX, opY, bodyCol, badgeCol

	nextKeepOp:
	inc cIdx
	jmp keepOpLoop

	; place fresh items for the new lap
	keepOpDone:
	INVOKE placeCoins
	INVOKE placeObstacles
	INVOKE placeBoosters
	INVOKE placeShields
	INVOKE placeOil

	; respawn player car at start row and update HUD lap counter
	INVOKE respawnCar, 0
	movzx eax, carLap
	INVOKE updateHUD, currentLevel, al, carScore

	ret
rebuildLapForPlayer ENDP

; ========================================================================================================
; Redraw middle separators (:) or finish line cell inside a given rect after an obj is cleaned
fixMidLine PROC, xPosP:BYTE, yPosP:BYTE, wid:BYTE, hgt:BYTE

	LOCAL rowCnt:BYTE, rowY:BYTE

	; skip if rect does not touch trackMidX
	mov al, trackMidX
	cmp al, xPosP
	jb fixEnd
	mov dl, xPosP
	add dl, wid
	cmp al, dl
	jae fixEnd

	; loop over each row of the cleaned rect
	mov al, yPosP
	mov rowY, al
	mov al, hgt
	mov rowCnt, al

	fixLoop:
		mov al, rowY

		; if row is finishRow then restore checkered cell
		cmp al, finishRow
		jne checkDashRow
		mov dl, trackMidX
		test dl, 1
		jz finishWhiteCell
		INVOKE drawFilledRect, " ", 1, 1, trackMidX, rowY, black + (black*16)
		jmp nextFixRow
		finishWhiteCell:
		INVOKE drawFilledRect, " ", 1, 1, trackMidX, rowY, black + (white*16)
		jmp nextFixRow

		; otherwise check if this row had a ':' dash (pattern 2 on, 2 off from row 1)
		checkDashRow:
		cmp al, 2
		jb nextFixRow
		cmp al, 26
		ja nextFixRow

		dec al
		and al, 3
		cmp al, 2
		jae nextFixRow

		INVOKE drawFilledRect, ":", 1, 1, trackMidX, rowY, white + (gray*16)

		nextFixRow:
		inc rowY
		dec rowCnt
		jnz fixLoop

	fixEnd:
	ret
fixMidLine ENDP

; ========================================================================================================
; Clear drew obj from the scene and grid, calls premade cleaner funcs wrt obj type
; takes its arr of storage, its index, the width and height it took
cleanObj PROC, xArr:PTR BYTE, yArr:PTR BYTE, idx:BYTE, wid:BYTE, hgt:BYTE

	LOCAL cleanX:BYTE, cleanY:BYTE

	; get the X&Y vals of the object
	movzx ebx, idx
	mov esi, xArr
	mov al, [esi+ebx]
	mov cleanX, al
	mov esi, yArr
	mov al, [esi+ebx]
	mov cleanY, al

	; flat index of the top-left cell = y * 120 + x
	movzx eax, cleanY
	imul eax, eax, 120
	movzx ebx, cleanX
	add eax, ebx

	; set every cell of the area back to 0, same loop as placeObj
	mov esi, OFFSET gridMap
	add esi, eax
	movzx ecx, hgt
	freeRow:
		mov edi, esi
		movzx edx, wid
		freeCol:
			mov BYTE PTR [edi], 0
			inc edi
			dec edx
			jnz freeCol
		add esi, 120
		dec ecx
		jnz freeRow

	; repaint using premade cleaner func wrt which obj arr was passed
	mov eax, xArr
	cmp eax, OFFSET carX
	jne chkCleanCoin
	INVOKE eraseCar, cleanX, cleanY
	jmp markRemoved

	chkCleanCoin:
	cmp eax, OFFSET coinArrX
	jne chkCleanObs
	INVOKE cleanCoin, cleanX, cleanY
	jmp markRemoved

	chkCleanObs:
	cmp eax, OFFSET obsArrX
	jne chkCleanBoost
	INVOKE cleanObstacle, cleanX, cleanY
	jmp markRemoved

	chkCleanBoost:
	cmp eax, OFFSET boostArrX
	jne cleanGeneric
	INVOKE cleanBooster, cleanX, cleanY
	jmp markRemoved

	; for shields and oil spills repaint directly and fix mid line
	cleanGeneric:
	INVOKE drawFilledRect, " ", wid, hgt, cleanX, cleanY, black + (gray*16)
	INVOKE fixMidLine, cleanX, cleanY, wid, hgt

	; mark the array slot as removed
	markRemoved:
	movzx ebx, idx
	mov esi, xArr
	mov BYTE PTR [esi+ebx], -1
	mov esi, yArr
	mov BYTE PTR [esi+ebx], -1

	ret
cleanObj ENDP

; ========================================================================================================
; Place a car at its start lane on spawnRow, ret 1 if placed or 0 if done/blocked
respawnCar PROC, idx:BYTE

	LOCAL spawnX:BYTE, step:BYTE, bodyCol:BYTE, badgeCol:BYTE

	; do not respawn if car already finished all laps
	movzx ebx, idx
	cmp BYTE PTR [carDone+ebx], 1
	je spawnBlocked

	; spacing step formula used for placing 5 cars: (trackWidth - (carSize + 2)) / 4
	mov al, trackWidth
	mov dl, carSize
	add dl, 2
	sub al, dl
	shr al, 2
	mov step, al

	; calc lane x = trackLeft + 1 + idx * step
	movzx eax, idx
	movzx ebx, step
	imul eax, ebx
	movzx ebx, trackLeft
	add eax, ebx
	inc eax
	mov spawnX, al

	; set carCount to idx so placeObj writes into carX[idx]/carY[idx]
	mov al, idx
	mov carCount, al
	INVOKE placeObj, OFFSET carX, OFFSET carY, OFFSET carCount, spawnX, spawnRow, carSize, carSize, 3
	cmp eax, 1
	jne spawnBlocked

	; clear slow, contact and boost timers on fresh spawn
	movzx ebx, idx
	mov BYTE PTR [carSlow+ebx], 0
	mov BYTE PTR [carContact+ebx], 0
	mov BYTE PTR [carBoost+ebx], 0

	; draw car with its body and badge color (cyan badge if shielded)
	mov al, [carBody+ebx]
	mov bodyCol, al
	mov al, [carBadge+ebx]
	cmp BYTE PTR [carShield+ebx], 1
	jne respNormalBadge
	mov al, black + (lightCyan*16)
	respNormalBadge:
	mov badgeCol, al
	INVOKE drawCar, spawnX, spawnRow, bodyCol, badgeCol

	mov eax, 1
	ret

	spawnBlocked:
	mov eax, 0
	ret
respawnCar ENDP

; ========================================================================================================
; Place all 5 cars on start spots on r22, player is red (car 0)
spawnPlayers PROC

	LOCAL cIdx:BYTE

	mov cIdx, 0
	spawnLoop:
	cmp cIdx, 5
	jae spawnEnd
	INVOKE respawnCar, cIdx
	inc cIdx
	jmp spawnLoop

	spawnEnd:
	ret
spawnPlayers ENDP

; ========================================================================================================
; the carSlow arr slows car to speed 1 while > 0 (after collision or oil spill)
; if not slowed, returns carSpeed + boostAdd while carBoost > 0, else normal carSpeed
getSpeed PROC, idx:BYTE

	movzx ebx, idx
	cmp BYTE PTR [carSlow+ebx], 0
	je normalSpeed
	dec BYTE PTR [carSlow+ebx]
	mov al, 1
	ret

	normalSpeed:
	mov al, [carSpeed+ebx]
	cmp BYTE PTR [carBoost+ebx], 0
	je speedDone
	dec BYTE PTR [carBoost+ebx]
	add al, boostAdd

	speedDone:
	ret
getSpeed ENDP

; ========================================================================================================
; adds or subs the val from car score based on opert, if opert 0 it adds and if 1 then it subs
changeScore PROC, idx:BYTE, val:DWORD, opert:BYTE

	movzx ebx, idx
	mov eax, [carScore+ebx*4]

	cmp opert, 0
	je addScore

	sub eax, val
	jmp checkScore

	addScore:
	add eax, val

	checkScore:
	; neg check, if yes then set score to min, 0
	jns storeScore
	mov eax, 0

	storeScore:
	mov [carScore+ebx*4], eax
	ret
changeScore ENDP

; ========================================================================================================
; Check all the coins coor, if any coin overlaps with car area remove it and give +10
collectCoins PROC, idx:BYTE, newX:BYTE, newY:BYTE

	LOCAL coinIdx:BYTE, coinPosX:BYTE, coinPosY:BYTE

	; coin index for coin arr scanning
	mov coinIdx, 0

	coinScan:
	mov al, coinIdx
	cmp al, coinCount
	jae coinScanEnd

	; store the position of coin, skip if already collected (-1)
	movzx ebx, coinIdx
	mov al, [coinArrX+ebx]
	mov coinPosX, al
	cmp al, -1
	je nextCoin
	mov al, [coinArrY+ebx]
	mov coinPosY, al

	; checking that the coin is inside newX to newX+carSpan
	mov al, coinPosX
	cmp al, newX
	jb nextCoin
	mov dl, newX
	add dl, carSpan
	cmp al, dl
	ja nextCoin

	; coin y must be inside newY to newY+carSpan
	mov al, coinPosY
	cmp al, newY
	jb nextCoin
	mov dl, newY
	add dl, carSpan
	cmp al, dl
	ja nextCoin

	; coin is inside the car area, remove it and add +10 to car score
	INVOKE cleanObj, OFFSET coinArrX, OFFSET coinArrY, coinIdx, 1, 1
	INVOKE changeScore, idx, 10, 0

	; if picked by player car, inc stats and play sound
	cmp idx, 0
	jne nextCoin
	inc playerCoins
	INVOKE playSfx, 1

	nextCoin:
	inc coinIdx
	jmp coinScan

	coinScanEnd:
	ret
collectCoins ENDP

; ========================================================================================================
; Check all speed boosters, first car to hit takes it and it disappears
; if car is slowed then booster cancels slow down back to normal speed
collectBoosters PROC, idx:BYTE, newX:BYTE, newY:BYTE

	LOCAL boostIdx:BYTE, boostPosX:BYTE, boostPosY:BYTE

	mov boostIdx, 0

	boostScan:
	mov al, boostIdx
	cmp al, boostCount
	jae boostScanEnd

	; get booster coor, skip if already taken
	movzx ebx, boostIdx
	mov al, [boostArrX+ebx]
	mov boostPosX, al
	cmp al, -1
	je nextBoost
	mov al, [boostArrY+ebx]
	mov boostPosY, al

	; check x overlap with car
	mov al, boostPosX
	cmp al, newX
	jb nextBoost
	mov dl, newX
	add dl, carSpan
	cmp al, dl
	ja nextBoost

	; check y overlap with car
	mov al, boostPosY
	cmp al, newY
	jb nextBoost
	mov dl, newY
	add dl, carSpan
	cmp al, dl
	ja nextBoost

	; remove booster so no other car gets it
	INVOKE cleanObj, OFFSET boostArrX, OFFSET boostArrY, boostIdx, 1, 1

	; if car is slowed, cancel slow down so speed returns to normal
	movzx ebx, idx
	cmp BYTE PTR [carSlow+ebx], 0
	je applyBoost
	mov BYTE PTR [carSlow+ebx], 0
	mov BYTE PTR [carBoost+ebx], 0
	jmp boostSound

	; otherwise give speed boost for ~3 sec
	applyBoost:
	mov al, boostFrames
	mov BYTE PTR [carBoost+ebx], al

	boostSound:
	cmp idx, 0
	jne nextBoost
	INVOKE playSfx, 2

	nextBoost:
	inc boostIdx
	jmp boostScan

	boostScanEnd:
	ret
collectBoosters ENDP

; ========================================================================================================
; Check shield power-ups, gives carShield = 1 to first car that grabs it
collectShields PROC, idx:BYTE, newX:BYTE, newY:BYTE

	LOCAL sIdx:BYTE, sPosX:BYTE, sPosY:BYTE

	mov sIdx, 0

	shieldScan:
	mov al, sIdx
	cmp al, shieldCount
	jae shieldScanEnd

	; get shield coor, skip if already taken
	movzx ebx, sIdx
	mov al, [shieldArrX+ebx]
	mov sPosX, al
	cmp al, -1
	je nextShield
	mov al, [shieldArrY+ebx]
	mov sPosY, al

	; check x overlap
	mov al, sPosX
	cmp al, newX
	jb nextShield
	mov dl, newX
	add dl, carSpan
	cmp al, dl
	ja nextShield

	; check y overlap
	mov al, sPosY
	cmp al, newY
	jb nextShield
	mov dl, newY
	add dl, carSpan
	cmp al, dl
	ja nextShield

	; remove shield and turn on carShield
	INVOKE cleanObj, OFFSET shieldArrX, OFFSET shieldArrY, sIdx, 1, 1
	movzx ebx, idx
	mov BYTE PTR [carShield+ebx], 1

	cmp idx, 0
	jne nextShield
	INVOKE playSfx, 2

	nextShield:
	inc sIdx
	jmp shieldScan

	shieldScanEnd:
	ret
collectShields ENDP

; ========================================================================================================
; Check oil spills (2x1), driving over one slows car down without score penalty
collectOil PROC, idx:BYTE, newX:BYTE, newY:BYTE

	LOCAL oIdx:BYTE, oPosX:BYTE, oPosY:BYTE

	mov oIdx, 0

	oilScan:
	mov al, oIdx
	cmp al, oilCount
	jae oilScanEnd

	; get oil coor, skip if already cleared
	movzx ebx, oIdx
	mov al, [oilArrX+ebx]
	mov oPosX, al
	cmp al, -1
	je nextOil
	mov al, [oilArrY+ebx]
	mov oPosY, al

	; oil is 2 wide so check [oPosX..oPosX+1] against [newX..newX+carSpan]
	mov al, oPosX
	inc al
	cmp al, newX
	jb nextOil
	mov dl, newX
	add dl, carSpan
	mov al, oPosX
	cmp al, dl
	ja nextOil

	; check y overlap
	mov al, oPosY
	cmp al, newY
	jb nextOil
	mov dl, newY
	add dl, carSpan
	cmp al, dl
	ja nextOil

	; remove oil and slow the car down
	INVOKE cleanObj, OFFSET oilArrX, OFFSET oilArrY, oIdx, 2, 1
	movzx ebx, idx
	mov al, slowFrames
	mov BYTE PTR [carSlow+ebx], al

	cmp idx, 0
	jne nextOil
	INVOKE playSfx, 3

	nextOil:
	inc oIdx
	jmp oilScan

	oilScanEnd:
	ret
collectOil ENDP

; ========================================================================================================
; Remove any obstacle overlapping car area when a shielded car smashes through it
smashObstacle PROC, newX:BYTE, newY:BYTE

	LOCAL oIdx:BYTE, oPosX:BYTE, oPosY:BYTE

	mov oIdx, 0

	smashScan:
	mov al, oIdx
	cmp al, obsCount
	jae smashEnd

	; get obstacle coor, skip if already removed
	movzx ebx, oIdx
	mov al, [obsArrX+ebx]
	mov oPosX, al
	cmp al, -1
	je nextSmash
	mov al, [obsArrY+ebx]
	mov oPosY, al

	; obstacle is 4 wide so check [oPosX..oPosX+3] against [newX..newX+carSpan]
	mov al, oPosX
	add al, 3
	cmp al, newX
	jb nextSmash
	mov dl, newX
	add dl, carSpan
	mov al, oPosX
	cmp al, dl
	ja nextSmash

	; check y overlap
	mov al, oPosY
	cmp al, newY
	jb nextSmash
	mov dl, newY
	add dl, carSpan
	cmp al, dl
	ja nextSmash

	; smash obstacle using cleanObj (calls cleanObstacle)
	INVOKE cleanObj, OFFSET obsArrX, OFFSET obsArrY, oIdx, 4, 1

	nextSmash:
	inc oIdx
	jmp smashScan

	smashEnd:
	ret
smashObstacle ENDP

; ========================================================================================================
; Check if a desired object value exists inside a given rectangular area
; EAX = 1 if found, EAX = 0 if not found
; objVal is the type of obj to find: obstacles (1), coins (2), cars (3), boosters (4), shields (5), oil (6)
areaHas PROC, xPosP:BYTE, yPosP:BYTE, wid:BYTE, hgt:BYTE, objVal:BYTE

	; i_cell of the obj = yPos * 120 + xPos, 120 is the wid y times at x pos
	movzx eax, yPosP
	imul eax, eax, 120
	movzx ebx, xPosP
	add eax, ebx

	; move to starting position in gridMap
	mov esi, OFFSET gridMap
	add esi, eax

	; number of rows to check
	movzx ecx, hgt

	checkAreaRow:
		; start checking columns of current row
		mov edi, esi
		movzx edx, wid

		checkAreaCol:
			; check if current cell contains desired object
			mov al, BYTE PTR [edi]
			cmp al, objVal
			je areaFound

			; if no, move to next column
			inc edi
			dec edx
			jnz checkAreaCol

		; move to next row
		add esi, 120
		dec ecx
		jnz checkAreaRow

	; if not found
	areaNotFound:
	mov eax, 0
	ret

	; if found
	areaFound:
	mov eax, 1
	ret
areaHas ENDP

; ========================================================================================================
; SAME logic as areaHas, it just marks all cells of the area with our given val
markArea PROC, xPosP:BYTE, yPosP:BYTE, wid:BYTE, hgt:BYTE, objVal:BYTE

	; calculate starting cell = y * 120 + x
	movzx eax, yPosP
	imul eax, eax, 120
	movzx ebx, xPosP
	add eax, ebx

	; move to starting position in gridMap
	mov esi, OFFSET gridMap
	add esi, eax

	; number of rows
	movzx ecx, hgt

	markRow:
		mov edi, esi
		movzx edx, wid

		markCol:
			mov al, objVal
			mov BYTE PTR [edi], al
			inc edi
			dec edx
			jnz markCol

		add esi, 120
		dec ecx
		jnz markRow

	ret
markArea ENDP

; ========================================================================================================
; Find index of other car overlapping newX, newY so both cars get collision penalty, ret 0FFh if none
findBlockingCar PROC, idx:BYTE, newX:BYTE, newY:BYTE

	LOCAL otherIdx:BYTE

	mov otherIdx, 0

	otherLoop:
	cmp otherIdx, 5
	jae noBlocker

	; skip self and cars not currently on track
	movzx ebx, otherIdx
	mov al, otherIdx
	cmp al, idx
	je nextOther
	cmp BYTE PTR [carX+ebx], -1
	je nextOther

	; check if x distance is within [-carSpan, +carSpan]
	movzx eax, newX
	movzx ecx, BYTE PTR [carX+ebx]
	sub eax, ecx
	movzx edx, carSpan
	neg edx
	cmp eax, edx
	jl nextOther
	movzx edx, carSpan
	cmp eax, edx
	jg nextOther

	; check if y distance is within [-carSpan, +carSpan]
	movzx eax, newY
	movzx ecx, BYTE PTR [carY+ebx]
	sub eax, ecx
	movzx edx, carSpan
	neg edx
	cmp eax, edx
	jl nextOther
	movzx edx, carSpan
	cmp eax, edx
	jg nextOther

	; found blocking car index
	movzx eax, otherIdx
	ret

	nextOther:
	inc otherIdx
	jmp otherLoop

	noBlocker:
	mov eax, 0FFh
	ret
findBlockingCar ENDP

; ========================================================================================================
; Track player penalty stats for result screen (kind 1 = obs/car hit, kind 2 = boundary hit)
recordPenalty PROC, idx:BYTE, val:DWORD, kind:BYTE

	; only track stats for player car (idx 0)
	cmp idx, 0
	jne penaltyEnd

	mov eax, val
	add playerPenalties, eax

	cmp kind, 2
	je boundaryStat
	inc playerCollisions
	jmp penaltyEnd

	boundaryStat:
	inc playerBoundary

	penaltyEnd:
	ret
recordPenalty ENDP

; ========================================================================================================
; Move car to new coor wrt rules:
; returns in eax: 1 if moved, 0 obstacle hit, 2 blocked car, 3 boundary hit (if blocked car stays on old place)
; generic func used by both movePlayer and moveOpponents
moveCar PROC, idx:BYTE, newX:BYTE, newY:BYTE

	LOCAL oldX:BYTE, oldY:BYTE, bodyCol:BYTE, badgeCol:BYTE, retVal:BYTE, blockIdx:BYTE

	; locally store the old position and body color of car
	movzx ebx, idx
	mov al, [carX+ebx]
	mov oldX, al
	mov al, [carY+ebx]
	mov oldY, al
	mov al, [carBody+ebx]
	mov bodyCol, al

	; del the car at its old coors so it does not overlap with itself
	INVOKE cleanObj, OFFSET carX, OFFSET carY, idx, carSize, carSize

	; boundary check --------------------------------------------
	; left cell must be trackLeft+1 or more
	movzx eax, newX
	cmp al, trackLeft
	jbe boundaryHit

	; right cell must be trackRight-1 or less
	movzx edx, carSpan
	add eax, edx
	movzx ecx, trackRight
	cmp eax, ecx
	jae boundaryHit

	; obstacle cells have value 1, check if car overlapped them
	INVOKE areaHas, newX, newY, carSize, carSize, 1
	cmp eax, 1
	jne checkCarBlock

	; if car has shield, smash through obstacle with no penalty
	movzx ebx, idx
	cmp BYTE PTR [carShield+ebx], 1
	jne obstacleHit
	mov BYTE PTR [carShield+ebx], 0
	INVOKE smashObstacle, newX, newY
	cmp idx, 0
	jne checkCarBlock
	INVOKE playSfx, 2

	; other car cells have value 3, check that overlap
	checkCarBlock:
	INVOKE areaHas, newX, newY, carSize, carSize, 3
	cmp eax, 1
	je carBlocked

	; coin cells have value 2, collect if overlapped
	INVOKE areaHas, newX, newY, carSize, carSize, 2
	cmp eax, 1
	jne checkBooster
	INVOKE collectCoins, idx, newX, newY

	; booster cells have value 4, collect if overlapped
	checkBooster:
	INVOKE areaHas, newX, newY, carSize, carSize, boosterVal
	cmp eax, 1
	jne checkShieldItem
	INVOKE collectBoosters, idx, newX, newY

	; shield cells have value 5, collect if overlapped
	checkShieldItem:
	INVOKE areaHas, newX, newY, carSize, carSize, shieldVal
	cmp eax, 1
	jne checkOilItem
	INVOKE collectShields, idx, newX, newY

	; oil cells have value 6, trigger slow down if overlapped
	checkOilItem:
	INVOKE areaHas, newX, newY, carSize, carSize, oilVal
	cmp eax, 1
	jne moveNow
	INVOKE collectOil, idx, newX, newY

	; if the new loc has no blockage then move car there
	moveNow:
	movzx ebx, idx
	mov BYTE PTR [carContact+ebx], 0
	mov al, newX
	mov [carX+ebx], al
	mov al, newY
	mov [carY+ebx], al

	; show glowing cyan badge if shield is active, else normal badge
	mov al, [carBadge+ebx]
	cmp BYTE PTR [carShield+ebx], 1
	jne moveNormalBadge
	mov al, black + (lightCyan*16)
	moveNormalBadge:
	mov badgeCol, al

	; update grid and draw car at new pos
	INVOKE markArea, newX, newY, carSize, carSize, 3
	INVOKE drawCar, newX, newY, bodyCol, badgeCol

	; ret 1 as move was successful
	mov retVal, 1
	jmp endfunc

	; obst hit rets 0, slows car and subs 10 once per contact
	obstacleHit:
	mov retVal, 0
	movzx ebx, idx
	cmp BYTE PTR [carContact+ebx], 1
	je restoreOld
	mov BYTE PTR [carContact+ebx], 1
	mov al, slowFrames
	mov BYTE PTR [carSlow+ebx], al
	INVOKE changeScore, idx, 10, 1
	INVOKE recordPenalty, idx, 10, 1
	cmp idx, 0
	jne restoreOld
	INVOKE playSfx, 3
	jmp restoreOld

	; boundary hit rets 3, slows car and subs 5 once per contact
	boundaryHit:
	mov retVal, 3
	movzx ebx, idx
	cmp BYTE PTR [carContact+ebx], 1
	je restoreOld
	mov BYTE PTR [carContact+ebx], 1
	mov al, slowFrames
	mov BYTE PTR [carSlow+ebx], al
	INVOKE changeScore, idx, 5, 1
	INVOKE recordPenalty, idx, 5, 2
	cmp idx, 0
	jne restoreOld
	INVOKE playSfx, 3
	jmp restoreOld

	; car collision rets 2, shield blocks penalty once, else subs 15 from both cars
	carBlocked:
	mov retVal, 2
	movzx ebx, idx
	cmp BYTE PTR [carShield+ebx], 1
	jne carHitPenalty
	mov BYTE PTR [carShield+ebx], 0
	cmp idx, 0
	jne restoreOld
	INVOKE playSfx, 2
	jmp restoreOld

	carHitPenalty:
	cmp BYTE PTR [carContact+ebx], 1
	je restoreOld
	mov BYTE PTR [carContact+ebx], 1
	mov al, slowFrames
	mov BYTE PTR [carSlow+ebx], al
	INVOKE changeScore, idx, 15, 1
	INVOKE recordPenalty, idx, 15, 1
	cmp idx, 0
	jne penalizeOtherCar
	INVOKE playSfx, 3

	; also find and penalize the other car hit in the collision
	penalizeOtherCar:
	INVOKE findBlockingCar, idx, newX, newY
	mov blockIdx, al
	cmp blockIdx, 0FFh
	je restoreOld
	movzx ebx, blockIdx
	cmp BYTE PTR [carShield+ebx], 1
	jne otherCarHit
	mov BYTE PTR [carShield+ebx], 0
	jmp restoreOld

	otherCarHit:
	cmp BYTE PTR [carContact+ebx], 1
	je restoreOld
	mov BYTE PTR [carContact+ebx], 1
	mov al, slowFrames
	mov BYTE PTR [carSlow+ebx], al
	INVOKE changeScore, blockIdx, 15, 1
	INVOKE recordPenalty, blockIdx, 15, 1
	cmp blockIdx, 0
	jne restoreOld
	INVOKE playSfx, 3
	jmp restoreOld

	; put the car back on its old area if blocked
	restoreOld:
	movzx ebx, idx
	mov al, oldX
	mov [carX+ebx], al
	mov al, oldY
	mov [carY+ebx], al

	mov al, [carBadge+ebx]
	cmp BYTE PTR [carShield+ebx], 1
	jne restNormalBadge
	mov al, black + (lightCyan*16)
	restNormalBadge:
	mov badgeCol, al

	; remark old area on grid and redraw car at old pos
	INVOKE markArea, oldX, oldY, carSize, carSize, 3
	INVOKE drawCar, oldX, oldY, bodyCol, badgeCol

	endfunc:
	movzx eax, retVal
	ret
moveCar ENDP

; ========================================================================================================
; Motion control of PLAYER CAR, automatic acceleration forward
; A/D steer left/right, W/S or Up/Down arrows change speed (1 to 4)
movePlayer PROC, key:BYTE, scan:BYTE

	LOCAL newX:BYTE, newY:BYTE, spd:BYTE, lowerKey:BYTE

	; do nothing if race already over
	cmp raceOver, 1
	je moveEnd

	; if player car waiting to respawn, try respawning
	cmp BYTE PTR [carX], -1
	jne playerOnTrack
	INVOKE respawnCar, 0
	jmp moveEnd

	playerOnTrack:
	; convert key to lowercase so both upper and lower work
	mov al, key
	or al, 20h
	mov lowerKey, al

	; 48h is scan code for up arrow, w or up increases speed
	cmp lowerKey, 'w'
	je doFaster
	cmp scan, 48h
	je doFaster
	jmp checkSlower

	; inc speed by 1, max 4
	doFaster:
	cmp BYTE PTR [carSpeed], 4
	jae checkSteer
	inc BYTE PTR [carSpeed]
	jmp checkSteer

	; 50h is scan code for down arrow, s or down decreases speed
	checkSlower:
	cmp lowerKey, 's'
	je doSlower
	cmp scan, 50h
	je doSlower
	jmp checkSteer

	; dec speed by 1, min 1
	doSlower:
	cmp BYTE PTR [carSpeed], 1
	jbe checkSteer
	dec BYTE PTR [carSpeed]

	checkSteer:
	; get final speed of player after slow/boost check
	INVOKE getSpeed, 0
	mov spd, al

	; store curr coor of car in temp vars
	mov al, [carX]
	mov newX, al
	mov al, [carY]
	mov newY, al

	; a moves left, d moves right
	cmp lowerKey, 'a'
	jne checkRight
	dec newX
	jmp forward

	checkRight:
	cmp lowerKey, 'd'
	jne forward
	inc newX

	; move forward up the screen by subtracting speed from Y
	forward:
	movzx ebx, newY
	movzx ecx, spd
	sub ebx, ecx

	; check if crossing finishRow
	movzx edx, finishRow
	cmp ebx, edx
	jle playerCrossed

	; try moving car using moveCar helper
	mov newY, bl
	INVOKE moveCar, 0, newX, newY
	; if player hit obstacle (eax == 0), respawn at start row with slowdown so car does not stay stuck
	cmp eax, 0
	jne moveEnd
	INVOKE cleanObj, OFFSET carX, OFFSET carY, 0, carSize, carSize
	INVOKE respawnCar, 0
	mov al, slowFrames
	mov BYTE PTR [carSlow], al
	jmp moveEnd

	; player crossed finish line
	playerCrossed:
	INVOKE crossFinish, 0

	moveEnd:
	ret
movePlayer ENDP

; ========================================================================================================
; Move opponents up by their speed, use levelLaneChange flag and laneChance for lvl 2 lane change
; on obstacle hit back up 4 rows and flip dir, if blocked respawn at start row
moveOpponents PROC

	LOCAL opIdx:BYTE, opX:BYTE, opY:BYTE, newX:BYTE, newY:BYTE, respY:BYTE, spd:BYTE

	; start from opponent 1, player car is at index 0
	mov opIdx, 1

	opLoop:
		; if index reaches 5 then all opponents are processed
		cmp opIdx, 5
		jae opEnd

		; skip opponent if it already finished all laps
		movzx ebx, opIdx
		cmp BYTE PTR [carDone+ebx], 1
		je nextOp

		; if opponent waiting to respawn, try spawning it
		cmp BYTE PTR [carX+ebx], -1
		jne onTrack
		INVOKE respawnCar, opIdx
		jmp nextOp

		onTrack:
		; get curr opponent X and Y coors
		movzx ebx, opIdx
		mov al, [carX+ebx]
		mov opX, al
		mov newX, al
		mov al, [carY+ebx]
		mov opY, al

		; get actual speed after slow/boost check
		INVOKE getSpeed, opIdx
		mov spd, al

		; move opponent upward by subtracting speed from Y
		movzx ebx, opY
		movzx ecx, spd
		sub ebx, ecx

		; check if crossing finish line
		movzx edx, finishRow
		cmp ebx, edx
		jle opCrossed

		mov newY, bl

		; check if lane changing is enabled (lvl 2)
		cmp levelLaneChange, 1
		jne moveStraight

		; random lane change check using laneChance
		mov eax, laneChance
		call RandomRange
		cmp eax, 3
		jne moveStraight

		; shift lane left or right by 6 using carDir
		movzx ebx, opIdx
		movsx eax, BYTE PTR [carDir+ebx]
		imul eax, eax, 6
		movzx ecx, opX
		add eax, ecx
		mov newX, al

	moveStraight:
		; move opponent car
		INVOKE moveCar, opIdx, newX, newY

		; if result is 0 then opponent hit an obstacle
		cmp eax, 0
		je RespawnCarOnCollosion

		; if result is 3 then opponent hit a boundary
		cmp eax, 3
		jne nextOp

		; reverse opponent dir after hitting boundary
		movzx ebx, opIdx
		neg BYTE PTR [carDir+ebx]
		jmp nextOp

	RespawnCarOnCollosion:
		; move opponent 4 rows back so it does not keep hitting the same obstacle
		mov al, opY
		add al, 4
		cmp al, respawnLimitRow
		ja respawnFromStart

		mov respY, al
		movzx ebx, opIdx
		neg BYTE PTR [carDir+ebx]

		INVOKE moveCar, opIdx, opX, respY
		cmp eax, 1
		je nextOp

		; if back-up move also failed, flip dir back and respawn from start row
		movzx ebx, opIdx
		neg BYTE PTR [carDir+ebx]

	respawnFromStart:
		INVOKE cleanObj, OFFSET carX, OFFSET carY, opIdx, carSize, carSize
		INVOKE respawnCar, opIdx
		movzx ebx, opIdx
		mov al, slowFrames
		mov BYTE PTR [carSlow+ebx], al
		jmp nextOp

	opCrossed:
		INVOKE crossFinish, opIdx

	nextOp:
		inc opIdx
		jmp opLoop

	opEnd:
	ret
moveOpponents ENDP

; ========================================================================================================
; Called when a car crosses finishRow: gives +50 bonus, inc carLap, checks if all 3 laps done
crossFinish PROC, idx:BYTE

	LOCAL place:BYTE

	; remove car from finish area
	INVOKE cleanObj, OFFSET carX, OFFSET carY, idx, carSize, carSize

	; inc lap counter and award +50 lap bonus
	movzx ebx, idx
	inc BYTE PTR [carLap+ebx]
	INVOKE changeScore, idx, lapBonus, 0

	; check if car finished all laps
	movzx ebx, idx
	mov al, totalLaps
	cmp BYTE PTR [carLap+ebx], al
	jb notFinished

	; car finished the race: assign next finish place and finish bonus
	inc finishCount
	mov al, finishCount
	mov place, al
	mov [carFinishPos+ebx], al
	mov eax, raceTick
	mov [carFinishTime+ebx*4], eax
	mov BYTE PTR [carDone+ebx], 1

	movzx eax, place
	dec eax
	mov eax, [finishBonus+eax*4]
	INVOKE changeScore, idx, eax, 0

	; if player finished, mark raceOver = 1
	cmp idx, 0
	jne crossEnd
	mov raceOver, 1
	jmp crossEnd

	; still more laps left
	notFinished:
	cmp idx, 0
	jne opponentBack
	; player finished a lap: play lap sound and rebuild track with fresh items
	INVOKE playSfx, 4
	INVOKE rebuildLapForPlayer
	jmp crossEnd

	; opponent starts next lap from spawnRow
	opponentBack:
	INVOKE respawnCar, idx

	crossEnd:
	ret
crossFinish ENDP

; ========================================================================================================
; Rank cars still racing when player finishes (sorted by laps done then how high on track)
rankRemaining PROC

	LOCAL bestIdx:BYTE, bestKey:DWORD, cIdx:BYTE

	; loop until all 5 cars have a finish position
	rankLoop:
	cmp finishCount, 5
	jae rankEnd

	mov bestKey, -1000
	mov bestIdx, 0FFh
	mov cIdx, 0

	; scan all 5 cars to find the unranked car with highest progress
	scanLoop:
	cmp cIdx, 5
	jae pickDone

	movzx ebx, cIdx
	cmp BYTE PTR [carFinishPos+ebx], 0
	jne nextScan

	; progress key = carLap * 100 + (100 - carY)
	movzx eax, BYTE PTR [carLap+ebx]
	imul eax, eax, 100
	cmp BYTE PTR [carX+ebx], -1
	je keyReady
	movzx ecx, BYTE PTR [carY+ebx]
	mov edx, 100
	sub edx, ecx
	add eax, edx

	keyReady:
	cmp eax, bestKey
	jle nextScan
	mov bestKey, eax
	mov al, cIdx
	mov bestIdx, al

	nextScan:
	inc cIdx
	jmp scanLoop

	; assign next finish place and bonus to the best remaining car
	pickDone:
	cmp bestIdx, 0FFh
	je rankEnd

	inc finishCount
	movzx ebx, bestIdx
	mov al, finishCount
	mov [carFinishPos+ebx], al
	mov BYTE PTR [carDone+ebx], 1
	mov eax, raceTick
	mov [carFinishTime+ebx*4], eax

	movzx eax, finishCount
	dec eax
	mov eax, [finishBonus+eax*4]
	INVOKE changeScore, bestIdx, eax, 0
	jmp rankLoop

	rankEnd:
	ret
rankRemaining ENDP

; ========================================================================================================
; Reset lap, finish, contact, speed, shield and player stats before a level starts
resetRaceState PROC

	LOCAL cIdx:BYTE

	; apply chosen difficulty to speeds and frame delay
	INVOKE applyDifficulty

	; reset all 5 car arrays
	mov cIdx, 0
	resetLoop:
	cmp cIdx, 5
	jae resetEnd

	movzx ebx, cIdx
	mov BYTE PTR [carLap+ebx], 0
	mov BYTE PTR [carDone+ebx], 0
	mov BYTE PTR [carContact+ebx], 0
	mov BYTE PTR [carFinishPos+ebx], 0
	mov DWORD PTR [carFinishTime+ebx*4], 0
	mov BYTE PTR [carSlow+ebx], 0
	mov BYTE PTR [carBoost+ebx], 0
	mov BYTE PTR [carShield+ebx], 0
	mov al, [defaultSpeed+ebx]
	mov [carSpeed+ebx], al
	inc cIdx
	jmp resetLoop

	; reset race counters and player stats
	resetEnd:
	mov finishCount, 0
	mov raceOver, 0
	mov raceTick, 0
	mov playerCoins, 0
	mov playerPenalties, 0
	mov playerCollisions, 0
	mov playerBoundary, 0
	mov newHighFlag, 0
	ret
resetRaceState ENDP

; ========================================================================================================
; Set all 5 car scores back to 0
clearScores PROC

	LOCAL cIdx:BYTE

	mov cIdx, 0
	clearLoop:
	cmp cIdx, 5
	jae clearEnd
	movzx ebx, cIdx
	mov DWORD PTR [carScore+ebx*4], 0
	inc cIdx
	jmp clearLoop

	clearEnd:
	ret
clearScores ENDP

; ========================================================================================================
; Read high score record (17 byte name + 4 byte score = 21 bytes) from highscore.txt
loadHighScore PROC

	LOCAL fileHnd:DWORD

	; open highscore.txt, if file does not exist keep default 0
	mov edx, OFFSET highScoreFile
	call OpenInputFile
	cmp eax, -1
	je loadEnd
	mov fileHnd, eax

	; read 21 bytes straight into hsName + hsScore
	mov eax, fileHnd
	mov edx, OFFSET hsName
	mov ecx, 21
	call ReadFromFile

	; force null terminator at end of name
	mov BYTE PTR [hsName+16], 0

	mov eax, fileHnd
	call CloseFile

	loadEnd:
	ret
loadHighScore ENDP

; ========================================================================================================
; Write high score record (21 bytes) to highscore.txt
saveHighScore PROC

	LOCAL fileHnd:DWORD

	; create or overwrite highscore.txt
	mov edx, OFFSET highScoreFile
	call CreateOutputFile
	cmp eax, -1
	je saveEnd
	mov fileHnd, eax

	; write 21 bytes (hsName + hsScore)
	mov eax, fileHnd
	mov edx, OFFSET hsName
	mov ecx, 21
	call WriteToFile

	mov eax, fileHnd
	call CloseFile

	saveEnd:
	ret
saveHighScore ENDP

; ========================================================================================================
; Update high score in mem and file only if player beat hsScore
updateHighScore PROC

	mov newHighFlag, 0
	mov eax, carScore
	cmp eax, hsScore
	jbe hsEnd

	; save new high score and copy playerName to hsName
	mov hsScore, eax
	mov newHighFlag, 1

	mov esi, OFFSET playerName
	mov edi, OFFSET hsName
	mov ecx, 17
	rep movsb

	INVOKE saveHighScore

	hsEnd:
	ret
updateHighScore ENDP

; ========================================================================================================
; Start screen with interactive W/S + Arrow highlight bar and 1-4 shortcuts
showStart PROC

	LOCAL sel:BYTE, c0:BYTE, c1:BYTE, c2:BYTE, c3:BYTE

	mov sel, 0

	; draw outer frame, title banner, preview road and right panel once so nav does not flicker
	INVOKE drawFilledRect, " ", 120, 29, 0, 0, white + (black*16)
	INVOKE drawBox, " ", 120, 29, 0, 0, black + (white*16)
	INVOKE drawHLine, " ", 116, 2, 1, black + (gray*16)
	INVOKE drawHLine, " ", 116, 2, 27, black + (gray*16)

	; ASCII title header (rows 2..8)
	INVOKE drawBox, " ", 96, 7, 12, 2, black + (gray*16)
	INVOKE drawVLine, " ", 7, 12, 2, black + (white*16)
	INVOKE drawVLine, " ", 7, 107, 2, black + (white*16)
	INVOKE drawText, 31, 3, white + (black*16), ADDR artLine1
	INVOKE drawText, 31, 4, white + (black*16), ADDR artLine2
	INVOKE drawText, 31, 5, lightGray + (black*16), ADDR artLine3
	INVOKE drawText, 31, 6, lightGray + (black*16), ADDR artLine4
	INVOKE drawText, 31, 7, white + (black*16), ADDR artLine5

	INVOKE drawText, 29, 10, lightGray + (black*16), ADDR startSub

	; preview track strip showing all 5 cars and items (rows 12..16)
	INVOKE drawFilledRect, " ", 108, 5, 6, 12, black + (gray*16)
	INVOKE drawHLine, " ", 108, 6, 12, black + (white*16)
	INVOKE drawHLine, " ", 108, 6, 16, black + (white*16)

	; mini checkered flag on right end of preview strip
	INVOKE drawFilledRect, " ", 2, 1, 108, 13, black + (white*16)
	INVOKE drawFilledRect, " ", 2, 1, 110, 13, black + (black*16)
	INVOKE drawFilledRect, " ", 2, 1, 108, 14, black + (black*16)
	INVOKE drawFilledRect, " ", 2, 1, 110, 14, black + (white*16)
	INVOKE drawFilledRect, " ", 2, 1, 108, 15, black + (white*16)
	INVOKE drawFilledRect, " ", 2, 1, 110, 15, black + (black*16)

	INVOKE drawCar, 14, 13, black + (red*16), black + (yellow*16)
	INVOKE drawCoin, 26, 14
	INVOKE drawCar, 34, 13, black + (blue*16), black + (yellow*16)
	INVOKE drawBooster, 46, 14
	INVOKE drawCar, 54, 13, black + (green*16), black + (yellow*16)
	INVOKE drawShield, 66, 14
	INVOKE drawCar, 74, 13, black + (yellow*16), black + (white*16)
	INVOKE drawCar, 92, 13, black + (magenta*16), black + (yellow*16)

	; LEFT PANEL: MENU box (x=6..57, rows 18..26)
	INVOKE drawBox, " ", 52, 9, 6, 18, black + (gray*16)
	INVOKE drawHLine, " ", 52, 6, 18, black + (white*16)
	INVOKE drawText, 28, 18, black + (white*16), ADDR startMenuHdr
	INVOKE drawText, 12, 25, lightGray + (black*16), ADDR startNavHint

	; RIGHT PANEL: HIGH SCORE & RULES box (x=62..113, rows 18..26)
	INVOKE drawBox, " ", 52, 9, 62, 18, black + (gray*16)
	INVOKE drawHLine, " ", 52, 62, 18, black + (white*16)
	INVOKE drawText, 81, 18, black + (white*16), ADDR startHsHdr
	INVOKE drawText, 67, 20, lightGray + (black*16), ADDR startHigh
	INVOKE drawNumber, 76, 20, white + (black*16), hsScore
	INVOKE drawText, 67, 21, lightGray + (black*16), ADDR startBy

	; show holder name or NONE if no high score yet
	cmp BYTE PTR [hsName], 0
	jne showHolderName
	INVOKE drawText, 76, 21, lightGray + (black*16), ADDR noHolderText
	jmp showStartRules

	showHolderName:
	INVOKE drawText, 76, 21, white + (black*16), ADDR hsName

	showStartRules:
	INVOKE drawHLine, " ", 46, 65, 22, black + (gray*16)
	INVOKE drawText, 66, 23, lightGray + (black*16), ADDR startRule1
	INVOKE drawText, 66, 24, lightGray + (black*16), ADDR startRule2

	; redraw only the 4 menu rows when sel or difficulty changes
	drawStartMenu:
	mov c0, white + (black*16)
	mov c1, white + (black*16)
	mov c2, white + (black*16)
	mov c3, white + (black*16)

	cmp sel, 0
	jne chkS1
	mov c0, black + (white*16)
	jmp paintStartOpts
	chkS1:
	cmp sel, 1
	jne chkS2
	mov c1, black + (white*16)
	jmp paintStartOpts
	chkS2:
	cmp sel, 2
	jne chkS3
	mov c2, black + (white*16)
	jmp paintStartOpts
	chkS3:
	mov c3, black + (white*16)

	paintStartOpts:
	INVOKE drawText, 12, 20, c0, ADDR startOpt1
	INVOKE drawText, 12, 21, c1, ADDR startOpt2
	INVOKE drawText, 12, 22, c2, ADDR startOpt3
	INVOKE drawText, 12, 23, c3, ADDR startOpt4

	; print current difficulty text next to option 4
	cmp difficulty, 1
	jne showDiffNorm
	INVOKE drawText, 34, 23, c3, ADDR diffEasy
	jmp startWait
	showDiffNorm:
	cmp difficulty, 2
	jne showDiffHard
	INVOKE drawText, 34, 23, c3, ADDR diffNorm
	jmp startWait
	showDiffHard:
	INVOKE drawText, 34, 23, c3, ADDR diffHard

	; wait for menu key
	startWait:
	call ReadChar
	; arrow keys have AL=0 or 0E0h and scan code in AH
	cmp al, 0
	je startArrow
	cmp al, 0E0h
	je startArrow

	cmp al, 0Dh
	je startConfirm
	cmp al, '1'
	je startNewKey
	cmp al, '2'
	je startInstrKey
	cmp al, '3'
	je startQuitKey
	cmp al, '4'
	je cycleDiff

	or al, 20h
	cmp al, 'w'
	je startUp
	cmp al, 's'
	je startDown
	jmp startWait

	startArrow:
	cmp ah, 48h
	je startUp
	cmp ah, 50h
	je startDown
	jmp startWait

	startUp:
	cmp sel, 0
	jne decStartSel
	mov sel, 3
	jmp startMoveSfx
	decStartSel:
	dec sel
	jmp startMoveSfx

	startDown:
	inc sel
	cmp sel, 3
	jbe startMoveSfx
	mov sel, 0

	startMoveSfx:
	INVOKE playSfx, 1
	jmp drawStartMenu

	startConfirm:
	cmp sel, 0
	je startNewKey
	cmp sel, 1
	je startInstrKey
	cmp sel, 2
	je startQuitKey

	; cycle difficulty 1 -> 2 -> 3 -> 1
	cycleDiff:
	inc difficulty
	cmp difficulty, 3
	jbe diffCycleOk
	mov difficulty, 1
	diffCycleOk:
	INVOKE playSfx, 2
	jmp drawStartMenu

	startNewKey:
	mov eax, 1
	ret

	startInstrKey:
	mov eax, 2
	ret

	startQuitKey:
	mov eax, 3
	ret
showStart ENDP

; ========================================================================================================
; Instructions screen showing controls, scoring, penalties, items and goal, any key returns
showInstructions PROC

	INVOKE drawFilledRect, " ", 120, 29, 0, 0, white + (black*16)
	INVOKE drawBox, " ", 120, 29, 0, 0, black + (white*16)

	INVOKE drawBox, " ", 96, 21, 12, 4, black + (gray*16)
	INVOKE drawHLine, " ", 96, 12, 4, black + (white*16)
	INVOKE drawText, 52, 4, black + (white*16), ADDR instrTitle

	; controls section
	INVOKE drawText, 18, 7, white + (black*16), ADDR instrLine1
	INVOKE drawText, 18, 8, white + (black*16), ADDR instrLine2
	INVOKE drawText, 18, 9, white + (black*16), ADDR instrLine3
	INVOKE drawText, 18, 10, white + (black*16), ADDR instrLine4

	; scoring, penalties and items section
	INVOKE drawHLine, " ", 88, 16, 12, black + (gray*16)
	INVOKE drawText, 18, 14, white + (black*16), ADDR instrLine5
	INVOKE drawText, 18, 15, lightGray + (black*16), ADDR instrLine6
	INVOKE drawText, 18, 17, white + (black*16), ADDR instrLine7
	INVOKE drawText, 18, 18, lightGray + (black*16), ADDR instrLine8
	INVOKE drawText, 18, 20, white + (black*16), ADDR instrLine9

	INVOKE drawText, 36, 23, black + (white*16), ADDR instrBack

	; wait for any key to go back
	call ReadChar
	ret
showInstructions ENDP

; ========================================================================================================
; Name input screen, stores up to 16 chars in playerName (defaults to PLAYER if empty)
getName PROC

	INVOKE drawFilledRect, " ", 120, 29, 0, 0, white + (black*16)
	INVOKE drawBox, " ", 120, 29, 0, 0, black + (white*16)

	INVOKE drawBox, " ", 72, 9, 24, 9, black + (gray*16)
	INVOKE drawHLine, " ", 72, 24, 9, black + (white*16)
	INVOKE drawText, 48, 9, black + (white*16), ADDR nameHdr
	INVOKE drawText, 30, 12, white + (black*16), ADDR nameTitle
	INVOKE drawText, 35, 15, lightGray + (black*16), ADDR nameHint

	; move cursor next to prompt and read name
	mov dl, 62
	mov dh, 12
	call Gotoxy
	mov eax, white + (black*16)
	call SetTextColor

	mov edx, OFFSET playerName
	mov ecx, 17
	call ReadString

	; if user pressed enter without typing, copy defaultName
	cmp eax, 0
	jne nameDone

	mov esi, OFFSET defaultName
	mov edi, OFFSET playerName
	mov ecx, 7
	rep movsb

	nameDone:
	ret
getName ENDP

; ========================================================================================================
; Big 5x5 solid white block 3-2-1-GO! countdown over track, then redraws field
runCountdown PROC

	LOCAL count:BYTE

	mov count, 3

	; count down 3, 2, 1 with 1 sec delay each
	countLoop:
	INVOKE drawFilledRect, " ", 21, 9, 51, 10, black + (gray*16)
	INVOKE drawFilledRect, " ", 21, 9, 50, 9, white + (black*16)
	INVOKE drawBox, " ", 21, 9, 50, 9, black + (white*16)
	INVOKE drawBigDigit, count, 58, 11
	INVOKE playSfx, 6
	mov eax, countdownDelay
	call Delay
	dec count
	cmp count, 0
	jne countLoop

	; brief GO! flash
	INVOKE drawFilledRect, " ", 21, 9, 50, 9, white + (black*16)
	INVOKE drawBox, " ", 21, 9, 50, 9, black + (white*16)
	INVOKE drawBigDigit, 0, 58, 11
	INVOKE playSfx, 2
	mov eax, 450
	call Delay

	; restore full track cleanly
	INVOKE redrawField
	ret
runCountdown ENDP

; ========================================================================================================
; Redraw active objs from one array (kind 1=coin, 2=obs, 3=booster, 4=shield, 5=oil)
redrawObjects PROC, xArr:PTR BYTE, yArr:PTR BYTE, cnt:BYTE, kind:BYTE

	LOCAL objIdx:BYTE, objX:BYTE, objY:BYTE

	mov objIdx, 0

	objLoop:
	mov al, objIdx
	cmp al, cnt
	jae objEnd

	movzx ebx, objIdx
	mov esi, xArr
	mov al, [esi+ebx]
	mov objX, al
	mov esi, yArr
	mov al, [esi+ebx]
	mov objY, al

	; skip removed objs
	cmp objX, -1
	je nextObj

	; draw wrt kind
	cmp kind, 1
	jne notCoin
	INVOKE drawCoin, objX, objY
	jmp nextObj

	notCoin:
	cmp kind, 2
	jne notObstacle
	INVOKE drawObstacle, objX, objY
	jmp nextObj

	notObstacle:
	cmp kind, 3
	jne notBooster
	INVOKE drawBooster, objX, objY
	jmp nextObj

	notBooster:
	cmp kind, 4
	jne notShield
	INVOKE drawShield, objX, objY
	jmp nextObj

	notShield:
	INVOKE drawOil, objX, objY

	nextObj:
	inc objIdx
	jmp objLoop

	objEnd:
	ret
redrawObjects ENDP

; ========================================================================================================
; Redraw whole race field from curr state (used after countdown and pause so nothing is left over)
redrawField PROC

	LOCAL cIdx:BYTE, carPosX:BYTE, carPosY:BYTE, bodyCol:BYTE, badgeCol:BYTE

	; redraw scenery, track and lines
	INVOKE drawScenery, currentLevel
	INVOKE drawTrack, currentLevel
	INVOKE drawFinishLine
	INVOKE drawStartLine

	; redraw all active items
	INVOKE redrawObjects, OFFSET coinArrX, OFFSET coinArrY, coinCount, 1
	INVOKE redrawObjects, OFFSET obsArrX, OFFSET obsArrY, obsCount, 2
	INVOKE redrawObjects, OFFSET boostArrX, OFFSET boostArrY, boostCount, 3
	INVOKE redrawObjects, OFFSET shieldArrX, OFFSET shieldArrY, shieldCount, 4
	INVOKE redrawObjects, OFFSET oilArrX, OFFSET oilArrY, oilCount, 5

	; redraw all active cars
	mov cIdx, 0
	carRedraw:
	cmp cIdx, 5
	jae carRedrawEnd
	movzx ebx, cIdx
	cmp BYTE PTR [carX+ebx], -1
	je nextCarRedraw

	mov al, [carX+ebx]
	mov carPosX, al
	mov al, [carY+ebx]
	mov carPosY, al
	mov al, [carBody+ebx]
	mov bodyCol, al
	mov al, [carBadge+ebx]
	cmp BYTE PTR [carShield+ebx], 1
	jne redrawNormalBadge
	mov al, black + (lightCyan*16)
	redrawNormalBadge:
	mov badgeCol, al
	INVOKE drawCar, carPosX, carPosY, bodyCol, badgeCol

	nextCarRedraw:
	inc cIdx
	jmp carRedraw

	; redraw HUD and side panel
	carRedrawEnd:
	movzx eax, carLap
	INVOKE drawHUD, currentLevel, al, carScore
	INVOKE drawSidePanel
	ret
redrawField ENDP

; ========================================================================================================
; Pause box over track with W/S + Arrow highlight bar (and 1/P/2 shortcuts)
pauseRace PROC

	LOCAL sel:BYTE, c0:BYTE, c1:BYTE

	mov sel, 0

	; draw drop shadow and pause modal box
	INVOKE drawFilledRect, " ", 34, 8, 44, 11, black + (gray*16)
	INVOKE drawFilledRect, " ", 34, 8, 43, 10, white + (black*16)
	INVOKE drawBox, " ", 34, 8, 43, 10, black + (gray*16)
	INVOKE drawHLine, " ", 34, 43, 10, black + (white*16)
	INVOKE drawText, 55, 10, black + (white*16), ADDR pauseTitle

	; paint highlighted option
	drawPauseMenu:
	mov c0, white + (black*16)
	mov c1, white + (black*16)
	cmp sel, 0
	jne pauseSel1
	mov c0, black + (white*16)
	jmp paintPauseOpts
	pauseSel1:
	mov c1, black + (white*16)

	paintPauseOpts:
	INVOKE drawText, 46, 13, c0, ADDR pauseResume
	INVOKE drawText, 46, 15, c1, ADDR pauseQuit

	; freeze race here using ReadChar until player resumes or quits
	pauseWait:
	call ReadChar
	cmp al, 0
	je pauseArrow
	cmp al, 0E0h
	je pauseArrow

	cmp al, 0Dh
	je pauseConfirm

	or al, 20h
	cmp al, '1'
	je pauseResumeKey
	cmp al, 'p'
	je pauseResumeKey
	cmp al, '2'
	je pauseQuitKey
	cmp al, 'w'
	je pauseToggle
	cmp al, 's'
	je pauseToggle
	jmp pauseWait

	pauseArrow:
	cmp ah, 48h
	je pauseToggle
	cmp ah, 50h
	je pauseToggle
	jmp pauseWait

	pauseToggle:
	xor sel, 1
	INVOKE playSfx, 1
	jmp drawPauseMenu

	pauseConfirm:
	cmp sel, 0
	je pauseResumeKey
	jmp pauseQuitKey

	; resume cleanly without new countdown
	pauseResumeKey:
	INVOKE redrawField
	mov eax, 1
	ret

	; quit back to Start screen
	pauseQuitKey:
	mov eax, 2
	ret
pauseRace ENDP

; ========================================================================================================
; Run one level: setup, spawn, countdown, non-blocking frame loop, finish animation
runRace PROC, level:BYTE

	mov al, level
	mov currentLevel, al

	call Clrscr
	INVOKE resetRaceState
	INVOKE setupLevel, level, 0
	INVOKE spawnPlayers
	INVOKE runCountdown

	; main non-blocking game loop (ReadKey + Delay)
	gameLoop:
	cmp raceOver, 1
	je raceFinished

	call ReadKey
	jz noKey
	mov inputChar, al
	mov scanCode, ah

	; check X for quit or P for pause
	or al, 20h
	cmp al, 'x'
	je quitRace
	cmp al, 'p'
	jne frameUpdate
	INVOKE pauseRace
	cmp eax, 2
	je quitRace
	mov inputChar, 0
	mov scanCode, 0
	jmp gameLoop

	noKey:
	mov inputChar, 0
	mov scanCode, 0

	; move player and opponents, then update HUD
	frameUpdate:
	INVOKE movePlayer, inputChar, scanCode
	INVOKE moveOpponents

	movzx eax, carLap
	INVOKE updateHUD, currentLevel, al, carScore

	; wait one frame and inc tick counter
	mov eax, frameDelay
	call Delay
	inc raceTick
	jmp gameLoop

	; player finished all 3 laps
	raceFinished:
	INVOKE rankRemaining
	INVOKE playFinishAnim
	mov eax, 1
	ret

	; player quit early
	quitRace:
	mov eax, 0
	ret
runRace ENDP

; ========================================================================================================
; Result screen showing player stats, sorted standings and Next Level / Race Again / Cancel bar
showResult PROC, level:BYTE

	LOCAL placeNum:BYTE, cIdx:BYTE, rowY:BYTE, labelPtr:DWORD, ordPtr:DWORD, rowCol:BYTE, sel:BYTE, maxSel:BYTE, b0:BYTE, b1:BYTE, b2:BYTE

	call Clrscr

	; outer frame
	INVOKE drawFilledRect, " ", 120, 29, 0, 0, white + (black*16)
	INVOKE drawBox, " ", 120, 29, 0, 0, black + (white*16)

	; top header box (x=6..113, rows 2..5)
	INVOKE drawBox, " ", 108, 4, 6, 2, black + (gray*16)
	INVOKE drawHLine, " ", 108, 6, 2, black + (white*16)
	INVOKE drawText, 44, 2, black + (white*16), ADDR resultBanner1
	movzx eax, level
	INVOKE drawNumber, 70, 2, black + (white*16), eax
	INVOKE drawText, 71, 2, black + (white*16), ADDR resultBanner2

	INVOKE drawText, 12, 4, lightGray + (black*16), ADDR resultDriver
	INVOKE drawText, 20, 4, white + (black*16), ADDR playerName
	INVOKE drawText, 38, 4, lightGray + (black*16), ADDR resultPlaceHdr

	; get ordinal string (1st..5th) for player place
	movzx ebx, BYTE PTR [carFinishPos]
	dec ebx
	mov eax, [ordTable+ebx*4]
	mov ordPtr, eax
	INVOKE drawText, 52, 4, white + (black*16), ordPtr
	INVOKE drawText, 55, 4, white + (black*16), ADDR ofFiveText

	; show NEW HIGH SCORE tag if player beat record
	cmp newHighFlag, 1
	jne drawResultCards
	INVOKE drawText, 64, 4, black + (white*16), ADDR resultNewBest

	drawResultCards:
	; LEFT CARD: YOUR STATS
	INVOKE drawBox, " ", 52, 15, 6, 7, black + (gray*16)
	INVOKE drawHLine, " ", 52, 6, 7, black + (white*16)
	INVOKE drawText, 25, 7, black + (white*16), ADDR resultStatsHdr

	INVOKE drawText, 11, 9, lightGray + (black*16), ADDR resultLevelText
	movzx eax, level
	INVOKE drawNumber, 30, 9, white + (black*16), eax

	INVOKE drawText, 11, 10, lightGray + (black*16), ADDR resultPosText
	INVOKE drawText, 30, 10, white + (black*16), ordPtr
	INVOKE drawText, 33, 10, white + (black*16), ADDR ofFiveText

	INVOKE drawText, 11, 11, lightGray + (black*16), ADDR resultScoreText
	INVOKE drawNumber, 30, 11, white + (black*16), carScore

	INVOKE drawText, 11, 12, lightGray + (black*16), ADDR resultCoinsText
	INVOKE drawNumber, 30, 12, white + (black*16), playerCoins

	INVOKE drawText, 11, 13, lightGray + (black*16), ADDR resultPenText
	INVOKE drawNumber, 30, 13, white + (black*16), playerPenalties

	INVOKE drawText, 11, 14, lightGray + (black*16), ADDR resultHitText
	INVOKE drawNumber, 30, 14, white + (black*16), playerCollisions

	INVOKE drawText, 11, 15, lightGray + (black*16), ADDR resultBoundText
	INVOKE drawNumber, 30, 15, white + (black*16), playerBoundary

	INVOKE drawHLine, " ", 46, 9, 17, black + (gray*16)

	INVOKE drawText, 11, 18, lightGray + (black*16), ADDR resultHighText
	INVOKE drawNumber, 30, 18, white + (black*16), hsScore

	INVOKE drawText, 11, 19, lightGray + (black*16), ADDR resultHoldText
	cmp BYTE PTR [hsName], 0
	jne showResHolder
	INVOKE drawText, 30, 19, lightGray + (black*16), ADDR noHolderText
	jmp drawStandingsCard

	showResHolder:
	INVOKE drawText, 30, 19, white + (black*16), ADDR hsName

	drawStandingsCard:
	; RIGHT CARD: SORTED FINAL STANDINGS (1st to 5th)
	INVOKE drawBox, " ", 52, 15, 62, 7, black + (gray*16)
	INVOKE drawHLine, " ", 52, 62, 7, black + (white*16)
	INVOKE drawText, 78, 7, black + (white*16), ADDR resultStandHdr
	INVOKE drawText, 67, 9, lightGray + (black*16), ADDR resultColHdr
	INVOKE drawHLine, " ", 46, 65, 10, black + (gray*16)

	mov placeNum, 1
	mov rowY, 12

	; loop places 1 to 5 and find which car finished in each place
	placeLoop:
	cmp placeNum, 5
	ja placeEnd

	mov cIdx, 0
	findCarPlace:
	cmp cIdx, 5
	jae nextPlaceRow
	movzx ebx, cIdx
	mov al, [carFinishPos+ebx]
	cmp al, placeNum
	je foundCarPlace
	inc cIdx
	jmp findCarPlace

	; highlight player row in bright white
	foundCarPlace:
	mov rowCol, lightGray + (black*16)
	cmp cIdx, 0
	jne drawStandingRow
	mov rowCol, white + (black*16)

	drawStandingRow:
	movzx ebx, placeNum
	dec ebx
	mov eax, [ordTable+ebx*4]
	mov ordPtr, eax
	INVOKE drawText, 67, rowY, rowCol, ordPtr

	movzx ebx, cIdx
	mov eax, [carLabelTable+ebx*4]
	mov labelPtr, eax
	INVOKE drawText, 74, rowY, rowCol, labelPtr

	movzx ebx, cIdx
	mov eax, [carScore+ebx*4]
	INVOKE drawNumber, 93, rowY, rowCol, eax

	nextPlaceRow:
	inc rowY
	inc placeNum
	jmp placeLoop

	placeEnd:
	INVOKE drawHLine, " ", 46, 65, 18, black + (gray*16)
	INVOKE drawText, 65, 19, lightGray + (black*16), ADDR resultBonusInfo

	; BOTTOM OPTIONS BAR
	INVOKE drawBox, " ", 108, 4, 6, 23, black + (gray*16)
	INVOKE drawHLine, " ", 108, 6, 23, black + (white*16)

	; lvl 1 has 3 buttons (0..2), lvl 2 has 2 buttons (0..1)
	mov sel, 0
	mov maxSel, 2
	cmp level, 1
	je drawResBtns
	mov maxSel, 1

	drawResBtns:
	mov b0, white + (black*16)
	mov b1, white + (black*16)
	mov b2, white + (black*16)
	cmp sel, 0
	jne chkResS1
	mov b0, black + (white*16)
	jmp paintResBtns
	chkResS1:
	cmp sel, 1
	jne chkResS2
	mov b1, black + (white*16)
	jmp paintResBtns
	chkResS2:
	mov b2, black + (white*16)

	paintResBtns:
	cmp level, 1
	jne lvlTwoOptions

	INVOKE drawText, 14, 25, b0, ADDR resultNext
	INVOKE drawText, 48, 25, b1, ADDR resultAgain
	INVOKE drawText, 80, 25, b2, ADDR resultCancel
	jmp waitResultKey

	lvlTwoOptions:
	INVOKE drawText, 24, 25, b0, ADDR resultAgainL2
	INVOKE drawText, 68, 25, b1, ADDR resultCancel

	; wait for option selection
	waitResultKey:
	call ReadChar
	cmp al, 0
	je resArrow
	cmp al, 0E0h
	je resArrow

	cmp al, 0Dh
	je resConfirm
	cmp al, '1'
	je resKey1
	cmp al, '2'
	je resKey2
	cmp al, '3'
	je resKey3

	or al, 20h
	cmp al, 'a'
	je resPrev
	cmp al, 'w'
	je resPrev
	cmp al, 'd'
	je resNext
	cmp al, 's'
	je resNext
	jmp waitResultKey

	resArrow:
	cmp ah, 4Bh
	je resPrev
	cmp ah, 48h
	je resPrev
	cmp ah, 4Dh
	je resNext
	cmp ah, 50h
	je resNext
	jmp waitResultKey

	resPrev:
	cmp sel, 0
	jne decResSel
	mov al, maxSel
	mov sel, al
	jmp resMoveSfx
	decResSel:
	dec sel
	jmp resMoveSfx

	resNext:
	inc sel
	mov al, maxSel
	cmp sel, al
	jbe resMoveSfx
	mov sel, 0

	resMoveSfx:
	INVOKE playSfx, 1
	jmp drawResBtns

	resConfirm:
	cmp level, 1
	jne resConfirmL2
	cmp sel, 0
	je resKey1
	cmp sel, 1
	je resKey2
	jmp resKey3

	resConfirmL2:
	cmp sel, 0
	je resKey2
	jmp resKey3

	resKey1:
	cmp level, 1
	jne waitResultKey
	mov eax, 1
	ret

	resKey2:
	mov eax, 2
	ret

	resKey3:
	mov eax, 3
	ret
showResult ENDP

; ========================================================================================================
; Main game flow: Start -> Name -> Level 1 -> Result -> Next Level / Race Again / Cancel
runGame PROC

	LOCAL level:BYTE

	; load saved high score once at launch
	INVOKE loadHighScore

	menuStart:
	call Clrscr
	INVOKE showStart
	cmp eax, 1
	je newGame
	cmp eax, 2
	jne gameEnd
	INVOKE showInstructions
	jmp menuStart

	; ask player name and clear scores before lvl 1
	newGame:
	INVOKE getName
	INVOKE clearScores
	mov level, 1

	; run current level
	raceStart:
	INVOKE runRace, level
	cmp eax, 1
	jne menuStart

	; update high score file before showing result screen
	INVOKE updateHighScore
	INVOKE showResult, level
	cmp eax, 1
	je goNextLevel
	cmp eax, 2
	je goRaceAgain
	jmp menuStart

	; Next Level: keep score and move to lvl 2
	goNextLevel:
	mov level, 2
	jmp raceStart

	; Race Again: reset to lvl 1 and score 0 with same player name
	goRaceAgain:
	mov level, 1
	INVOKE clearScores
	jmp raceStart

	gameEnd:
	ret
runGame ENDP

; ================================================================================================================================================================================================================
; =PROC_END========================================================================================================================================================================================================
; ================================================================================================================================================================================================================

END main

; WriteChar uses AL.
; WriteString uses EDX, holds the string address.
; SetTextColor uses EAX. Only bits 0 to 3 (text color) and bits 4 to 7 (background color) are used set else to 0
; WriteDec uses EAX the number goes in EAX.
