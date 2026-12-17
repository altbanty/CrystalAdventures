; Tailwind: a side's Speed counts double for TAILWIND_TURNS turns.
; The battle core reaches these by farcall; the AI calls them directly.

CompareBattleSpeeds::
; Compare the player's Speed with the enemy's, doubling the Speed of a side
; whose tailwind is blowing.
; Returns z on a tie, nc if the player is at least as fast, c if the enemy
; is faster. Preserves bc, de and hl.
	push hl
	push de
	push bc
	ld hl, wBattleMonSpeed
	ld a, [wPlayerTailwindCount]
	call .GetSpeed
	ld d, b
	ld e, c
	ld hl, wEnemyMonSpeed
	ld a, [wEnemyTailwindCount]
	call .GetSpeed
	ld a, d
	cp b
	jr nz, .done
	ld a, e
	cp c
.done
	pop bc
	pop de
	pop hl
	ret

.GetSpeed:
; bc = the big-endian stat at hl, doubled if a is nonzero
	ld b, [hl]
	inc hl
	ld c, [hl]
	and a
	ret z
	sla c
	rl b
	ret

HandleTailwind::
; Between turns: count each side's tailwind down and say when it dies away.
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	jr z, .enemy_first
	call .Player
	jr .Enemy

.enemy_first
	call .Enemy
.Player:
	ld hl, wPlayerTailwindCount
	ld de, PlayerTailwindPeteredOutText
	jr .tick

.Enemy:
	ld hl, wEnemyTailwindCount
	ld de, EnemyTailwindPeteredOutText
.tick
	ld a, [hl]
	and a
	ret z
	dec [hl]
	ret nz
	ld h, d
	ld l, e
	jp StdBattleTextbox
