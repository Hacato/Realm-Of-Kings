--Loox the Underground Victim
local COUNTER_LV=0x1950
local s,id=GetID()
function s.initial_effect(c)
	--To hand
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
    --Counter
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_COUNTER)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
    e3:SetCode(EVENT_BE_BATTLE_TARGET)
    e3:SetCondition(s.ctcon)
	e3:SetTarget(s.cttg)
	e3:SetOperation(s.ctop)
	c:RegisterEffect(e3)
end
s.counter_place_list={COUNTER_LV}
s.listed_names={210144001}
s.listed_series={0x0f4a}
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    local ct=Duel.GetMatchingGroupCount(aux.FaceupFilter(Card.IsSetCard,0x0f4a),tp,LOCATION_MZONE,0,nil)+2
    if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=ct end
    Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thfilter(c) return c:IsSetCard(0xf4a) and c:IsAbleToHand() end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    local ct=Duel.GetMatchingGroupCount(aux.FaceupFilter(Card.IsSetCard,0x0f4a),tp,LOCATION_MZONE,0,nil)+2
    if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<ct then return end
    Duel.ConfirmDecktop(tp,ct)
    local g=Duel.GetDecktopGroup(tp,ct)
    if g:IsExists(s.thfilter,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local sg=g:FilterSelect(tp,s.thfilter,1,1,nil)
        Duel.DisableShuffleCheck()
        if Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,sg) end
    end
    local rem=g:Filter(Card.IsLocation,nil,LOCATION_DECK)
    if #rem>1 then Duel.SortDecktop(tp,tp,#rem) end
end

function s.ctcon(e,tp,eg,ep,ev,re,r,rp)
    local at=Duel.GetAttacker()
    return at and at:IsCode(210144001)
end
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
    local at=Duel.GetAttacker()
    if chk==0 then return at and at:IsFaceup() and at:IsRelateToBattle() end
end
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
    local at=Duel.GetAttacker()
    if not at or not at:IsFaceup() or not at:IsLocation(LOCATION_MZONE) or not at:IsRelateToBattle() then return end
    local n=math.min(2,19-at:GetCounter(COUNTER_LV))
    while n>0 and not at:IsCanAddCounter(COUNTER_LV,n) do n=n-1 end
    if n>0 then Duel.Hint(HINT_CARD,tp,id) at:AddCounter(COUNTER_LV,n) end
end
