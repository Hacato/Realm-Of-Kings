--Venom Poison & Antidote
local s,id=GetID()
Duel.LoadScript("venom-archive.lua")
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
    e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
    --Search
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
s.listed_series={0x50}
s.listed_names={54306223}
s.counter_list={COUNTER_VENOM}
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return VenomArchive.Swamp(tp)
end
function s.desfilter(c,tp)
	return c:IsDestructable() and (c:IsControler(tp) or (c:IsControler(1-tp) and c:GetCounter(COUNTER_VENOM)>0))
end
function s.filter(c)
	return c:GetCounter(COUNTER_VENOM)==0
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.desfilter(chkc,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local g=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,tp)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if not tc or not tc:IsRelateToEffect(e) or Duel.Destroy(tc,REASON_EFFECT)==0 then return end
    Duel.Destroy(Duel.GetMatchingGroup(s.filter,tp,0,LOCATION_MZONE,nil),REASON_EFFECT)
    local te=Effect.CreateEffect(e:GetHandler())
    te:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
    te:SetCode(EVENT_SUMMON_SUCCESS)
    te:SetOperation(s.ctop)
    te:SetReset(RESET_PHASE|PHASE_END|RESET_OPPO_TURN,Duel.GetTurnPlayer()==tp and 1 or 2)
    Duel.RegisterEffect(te,tp)
    local e2=te:Clone() e2:SetCode(EVENT_FLIP_SUMMON_SUCCESS) Duel.RegisterEffect(e2,tp)
    local e3=te:Clone() e3:SetCode(EVENT_SPSUMMON_SUCCESS) Duel.RegisterEffect(e3,tp)
end
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
    local g=Group.CreateGroup()
    for tc in aux.Next(eg) do
        if tc:IsSummonPlayer(1-tp) then VenomArchive.Add(tc,1,e,g) end
    end
    if #g>0 then Duel.RaiseEvent(g,EVENT_CUSTOM+54306223,e,0,0,0,0) end
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,0) and Duel.IsCanRemoveCounter(tp,1,1,COUNTER_VENOM,1,REASON_COST) end
	aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,1)
	Duel.RemoveCounter(tp,1,1,COUNTER_VENOM,1,REASON_COST)
end
function s.thfilter(c)
	return c:IsSetCard(0x50) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,3,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,0,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	if #g>=3 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local sg=g:Select(tp,3,3,nil)
		Duel.ConfirmCards(1-tp,sg)
				local tg=sg:Select(1-tp,1,1,nil)
		local tc=tg:GetFirst()
		if tc:IsAbleToHand() and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then sg:RemoveCard(tc) end
		Duel.SendtoGrave(sg,REASON_EFFECT)
	end
end