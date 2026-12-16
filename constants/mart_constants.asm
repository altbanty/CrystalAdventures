; mart types (see engine/items/mart.asm)
	const_def
	const MARTTYPE_STANDARD
	const MARTTYPE_BITTER
	const MARTTYPE_BARGAIN
	const MARTTYPE_PHARMACY
	const MARTTYPE_ROOFTOP

; Marts indexes (see data/items/marts.asm)
	const_def
	const MART_CHERRYGROVE
	const MART_CHERRYGROVE_DEX
	const MART_VIOLET
	const MART_AZALEA
	const MART_CIANWOOD
	const MART_GOLDENROD_2F_1
	const MART_GOLDENROD_2F_2
	const MART_GOLDENROD_3F
	const MART_GOLDENROD_4F
	const MART_GOLDENROD_5F_1
	const MART_GOLDENROD_5F_2
	const MART_GOLDENROD_5F_3
	const MART_GOLDENROD_5F_4
	const MART_OLIVINE
	const MART_ECRUTEAK
	const MART_MAHOGANY
	const MART_BLACKTHORN
	const MART_VIRIDIAN
	const MART_PEWTER
	const MART_CERULEAN
	const MART_LAVENDER
	const MART_VERMILION
	const MART_CELADON_2F_1
	const MART_CELADON_2F_2
	const MART_CELADON_3F
	const MART_CELADON_3F_2
	const MART_CELADON_4F
	const MART_CELADON_5F_1
	const MART_CELADON_5F_1_2
	const MART_CELADON_5F_2
	const MART_CELADON_5F_2_2
	const MART_FUCHSIA
	const MART_SAFFRON
	const MART_MT_MOON
	const MART_INDIGO_PLATEAU
	const MART_UNDERGROUND
	const MART_BERRYS
	const MART_BERRYS_2
NUM_MARTS EQU const_value

; Shop TM slots: each save rolls one TM per slot (wMartTMChoices) and the
; slot's shop sells it once, as the first item of its list (BuildMartWithTM),
; at MART_TIER*_SALE_PRICE. Bit MART_TM_BOUGHT_F of the slot's byte is set
; when the save has bought it.
; Slots up to MARTTM_ECRUTEAK roll from Tier 3, up to MARTTM_CIANWOOD from
; Tier 2, and MARTTM_BLACKTHORN from Tier 1.
	const_def 1
	const MARTTM_CHERRYGROVE ; 1
	const MARTTM_VIOLET      ; 2
	const MARTTM_AZALEA      ; 3
	const MARTTM_ECRUTEAK    ; 4
	const MARTTM_OLIVINE     ; 5
	const MARTTM_MAHOGANY    ; 6 (still rolled; no shop sells it)
	const MARTTM_CIANWOOD    ; 7
	const MARTTM_BLACKTHORN  ; 8
NUM_MART_TM_SLOTS EQU const_value - 1

; Shop TM tiers (MartTier*TMs in engine/events/overworld.asm). Tier 3 is the
; cheapest. A save stores, for each slot, the index it rolled within that
; slot's tier (MART_TM_INDEX_MASK; bit 7 marks byte 0 as rolled, and a slot's
; TM as bought), so a TM may only ever be added to the END of a tier: anything
; else changes what existing saves are sold. NUM_MART_TIER*_TMS is how many a
; new save can roll.
MART_TM_INDEX_MASK EQU %00111111
MART_TM_BOUGHT_F   EQU 7
NUM_MART_TIER3_TMS EQU 35
NUM_MART_TIER2_TMS EQU 28
NUM_MART_TIER1_TMS EQU 17

; What a shop charges for a TM of each tier. Shops read the item's own price,
; so mart_tier_tms checks every TM it lists against data/items/attributes.asm.
MART_TIER3_COUNTER_PRICE EQU 1000
MART_TIER2_COUNTER_PRICE EQU 2000
MART_TIER1_COUNTER_PRICE EQU 3000

; What a town shop charges for its slot's TM, which it sells once per save
; (GetShopTMPrice in engine/items/mart.asm).
MART_TIER3_SALE_PRICE EQU 2500
MART_TIER2_SALE_PRICE EQU 5000
MART_TIER1_SALE_PRICE EQU 10000

; The grandmother's stock at Mahogany Mart: MartMahogany's fixed items, then
; two TMs and two items picked per save (BuildMahoganyMart).
MAHOGANY_MART_FIXED_ITEMS EQU 5
MAHOGANY_MART_PICKS EQU 4
