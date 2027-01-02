--The Best Friend: Walui-Oh !
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	Fusion.AddProcMixRep(c,true,true,aux.FilterBoolFunctionEx(Card.IsSetCard,0x704),2,2)
	--Protect your other named Walui monsters from being attacked
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.atktg)
	e1:SetValue(aux.imval2)
	c:RegisterEffect(e1)
	--Shuffle the opponent's surviving battle opponent into the Deck
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_DAMAGE_STEP_END)
	e2:SetCondition(s.tdcon)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
end
s.listed_series={0x704}
function s.atktg(e,c)
	return c:IsFaceup() and c:IsSetCard(0x704) and not c:IsCode(id)
end
function s.battleopponent(e,tp)
	local bc=e:GetHandler():GetBattleTarget()
	if bc and bc:IsControler(1-tp) and bc:IsLocation(LOCATION_MZONE)
		and bc:IsRelateToBattle() and not bc:IsStatus(STATUS_BATTLE_DESTROYED) then return bc end
	return nil
end
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return s.battleopponent(e,tp)~=nil
end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local bc=s.battleopponent(e,tp)
	if bc then Duel.SetOperationInfo(0,CATEGORY_TODECK,bc,1,0,0) end
end
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local bc=s.battleopponent(e,tp)
	if bc then Duel.SendtoDeck(bc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
end
