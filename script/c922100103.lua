-- Realm of Kings: local Saint Seiya set codes, independent of global initialization.
local SET_SAINT=0x1d7
local SET_CLOTH=0x1d8
--The Pope's Verdict
--[==[
-- ID: 922100103
-- Type: Trap / Counter Trap
--
-- Archetypes:
-- (setcode 0 — not in a named ProjectIgnis archetype series)
-- Effect (EN):
-- When your opponent activates a Spell/Trap Card or effect, while you control a "Saint" monster equipped with a "Cloth" card: Negate the activation, and if you do, Set that card in your opponent's Spell & Trap Zone, and it cannot be activated until the end of the next turn.
-- You can only activate 1 "The Pope's Verdict" per turn.
--]==]
--The Pope's Verdict
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.negcon)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)
end

s.listed_series={SET_SAINT,SET_CLOTH}

function s.equipped_filter(c)
	if not (c:IsFaceup() and c:IsSetCard(SET_SAINT)) then return false end
	return c:GetEquipGroup():IsExists(Card.IsSetCard,1,nil,SET_CLOTH)
end
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not Duel.IsChainNegatable(ev) then return false end
	if not re:IsActiveType(TYPE_SPELL+TYPE_TRAP) then return false end
	return Duel.IsExistingMatchingCard(s.equipped_filter,tp,LOCATION_MZONE,0,1,nil)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if not Duel.NegateActivation(ev) or not rc or not rc:IsRelateToEffect(re) then return end
	if not rc:IsSSetable(true) then return end
	rc:CancelToGrave()
	Duel.ChangePosition(rc,POS_FACEDOWN)
	rc:SetStatus(STATUS_ACTIVATE_DISABLED,false)
	rc:SetStatus(STATUS_SET_TURN,false)
	Duel.RaiseEvent(rc,EVENT_SSET,e,REASON_EFFECT,tp,1-tp,0)
	if not rc:IsFacedown() then return end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(0,1)
	e1:SetLabelObject(rc)
	e1:SetLabel(rc:GetFieldID())
	e1:SetValue(function(e,re,tp)
		local c=re:GetHandler()
		return c==e:GetLabelObject() and c:GetFieldID()==e:GetLabel() and re:IsHasType(EFFECT_TYPE_ACTIVATE)
	end)
	e1:SetReset(RESET_PHASE|PHASE_END,2)
	Duel.RegisterEffect(e1,tp)
end
