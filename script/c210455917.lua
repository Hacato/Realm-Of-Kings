--NEX II
local s,id=GetID()
function s.initial_effect(c)
    Duel.EnableGlobalFlag(GLOBALFLAG_DECK_REVERSE_CHECK)
    aux.GlobalCheck(s,function()
        local ge=Effect.CreateEffect(c)
        ge:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
        ge:SetCode(EVENT_STARTUP)
        ge:SetOperation(s.markorigin)
        Duel.RegisterEffect(ge,0)
    end)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
    e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
    --To deck
    local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(s.tdcon)
	e2:SetCost(s.tdcost)
    e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_NEO_SPACIAN,SET_HERO}
s.listed_names={81913510}
function s.markorigin(e,tp)
    local g=Duel.GetFieldGroup(0,LOCATION_DECK,LOCATION_DECK)
    for tc in g:Iter() do tc:RegisterFlagEffect(id,0,0,1) end
    e:Reset()
end
function s.attr(c)
    if c:IsFacedown() then return c:GetOriginalAttribute() end
    return c:GetAttribute()
end
function s.tfilter(c,att,e,tp,mc)
	return c:IsSetCard(0x1f) and c:IsAttribute(att) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0 and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.filter(c,e,tp)
	return (c:IsSetCard(0x8) or c:IsSetCard(0x1f))
		and Duel.IsExistingMatchingCard(s.tfilter,tp,LOCATION_EXTRA,0,1,nil,s.attr(c),e,tp,c)
end
function s.chkfilter(c,att)
	return (c:IsSetCard(0x8) or c:IsSetCard(0x1f)) and (s.attr(c)&att)~=0
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc,e,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local att=s.attr(tc)
	if Duel.SendtoGrave(tc,REASON_EFFECT)==0 or tc:IsOnField() then return end
	local g=Duel.GetMatchingGroup(s.tfilter,tp,LOCATION_EXTRA,0,nil,att,e,tp)
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local sg=g:Select(tp,1,1,nil)
	if #sg>0 then
		Duel.BreakEffect()
		if Duel.SpecialSummon(sg,0,tp,tp,true,false,POS_FACEUP)>0 then sg:GetFirst():CompleteProcedure() end
	end
end
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetAttacker()
	if tc:IsControler(1-tp) then tc=Duel.GetAttackTarget() end
	return tc and tc~=e:GetHandler() and tc:IsFaceup() and tc:IsControler(tp) and (tc:IsSetCard(0x1f) or tc:IsSetCard(0x8))
end
function s.tdcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToDeckAsCost() end
	Duel.SendtoDeck(e:GetHandler(),nil,SEQ_DECKBOTTOM,REASON_COST)
end
function s.tdfilter(c)
	return c:GetFlagEffect(id)>0 and c:IsAbleToDeck()
end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and s.tdfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,e:GetHandler()) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,e:GetHandler())
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if not tc:IsRelateToEffect(e) or Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_DECK) then return end
    tc:ReverseInDeck()
    local em=Effect.CreateEffect(e:GetHandler())
    em:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
    em:SetCode(EVENT_TO_HAND)
    em:SetLabel(tp)
    em:SetOperation(s.markop)
    em:SetReset(RESET_EVENT|(RESETS_STANDARD&~RESET_TOHAND))
    tc:RegisterEffect(em)
end
function s.markop(e,tp,eg,ep,ev,re,r,rp)
    local tc=e:GetHandler()
    if tc:IsPreviousLocation(LOCATION_DECK) and tc:IsReason(REASON_EFFECT) then
        Duel.Damage(1-e:GetLabel(),2000,REASON_EFFECT)
    end
    e:Reset()
end
