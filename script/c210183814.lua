--Phoenix Psychic Armor Gravitation
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
    --Salvage
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,id)
	e2:SetCondition(aux.exccon)
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
s.listed_names={210183801,210183813}
s.listed_series={0xf102}
function s.tgfilter(c)
	return c:IsFaceup() and c:IsCode(210183801)
end
function s.eqfilter(c,tp)
    return c:IsMonster() and c:IsSetCard(0xf102) and not c:IsForbidden() and c:CheckUniqueOnField(tp,LOCATION_SZONE)
end
function s.groupcheck(g)
    local seen={}
    for c in g:Iter() do
        local code=c:GetCode()
        if code>=210183801 and code<=210183811 then
            if seen[code] then return false end
            seen[code]=true
        end
    end
    return true
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.tgfilter(chkc) end
    local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
    if e:GetHandler():IsLocation(LOCATION_HAND) then ft=ft-1 end
    if chk==0 then return ft>0 and Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,0,1,nil)
        and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_GRAVE,0,1,nil,tp) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
    Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
    Duel.SetOperationInfo(0,CATEGORY_EQUIP,nil,1,tp,LOCATION_GRAVE)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local ep=Effect.CreateEffect(c)
    ep:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
    ep:SetCode(EVENT_PHASE+PHASE_END)
    ep:SetReset(RESET_PHASE+PHASE_END)
    ep:SetCountLimit(1)
    ep:SetOperation(s.desop)
    Duel.RegisterEffect(ep,tp)
    local tc=Duel.GetFirstTarget()
    local ft=math.min(Duel.GetLocationCount(tp,LOCATION_SZONE),4)
    if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or not tc:IsLocation(LOCATION_MZONE) then return end
    local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_GRAVE,0,nil,tp)
    if ft>0 and #g>0 then
        local sg=aux.SelectUnselectGroup(g,e,tp,1,ft,s.groupcheck,1,tp,HINTMSG_EQUIP)
        for eq in sg:Iter() do
            if eq:CheckUniqueOnField(tp,LOCATION_SZONE) and Duel.Equip(tp,eq,tc,true) then
                if not eq:IsHasEffect(EFFECT_EQUIP_LIMIT) then
                    local el=Effect.CreateEffect(c)
                    el:SetType(EFFECT_TYPE_SINGLE)
                    el:SetCode(EFFECT_EQUIP_LIMIT)
                    el:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
                    el:SetReset(RESET_EVENT+RESETS_STANDARD)
                    el:SetValue(s.eqlimit)
                    el:SetLabelObject(tc)
                    eq:RegisterEffect(el)
                end
            end
        end
    end

end
function s.eqlimit(e,c) return c==e:GetLabelObject() end
function s.epfilter(c) return c:IsFaceup() and c:IsSetCard(0xf102) and not c:IsLocation(LOCATION_FZONE) end
function s.desop(e,tp)
    local g=Duel.GetMatchingGroup(s.epfilter,tp,LOCATION_SZONE,0,nil)
    if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToDeckAsCost() end
	Duel.SendtoDeck(e:GetHandler(),nil,2,REASON_COST)
end
function s.filter(c)
	return c:IsCode(210183813) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
    end
end