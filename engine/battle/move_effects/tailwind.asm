BattleCommand_Tailwind:
; tailwind
; Start a tailwind on the user's side. It fails while one still blows.

	ldh a, [hBattleTurn]
	and a
	ld hl, wPlayerTailwindCount
	ld de, PlayerTailwindBlewText
	jr z, .got_side
	ld hl, wEnemyTailwindCount
	ld de, EnemyTailwindBlewText
.got_side
	ld a, [hl]
	and a
	jr nz, .failed
	ld [hl], TAILWIND_TURNS
	push de
	call AnimateCurrentMove
	pop hl
	jp StdBattleTextbox

.failed
	call AnimateFailedMove
	jp PrintButItFailed
