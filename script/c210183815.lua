--Full Psychic Armor Gravitation
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
    e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
    --Salvage
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,{id,1})
	e2:SetCondition(aux.exccon)
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
s.listed_names={210183801}
s.listed_series={0xf102}
function s.tgfilter(c)
	return c:IsFaceup() and c:IsCode(210183801)
end
function s.thfilter(c) return c:IsSetCard(0xf102) and c:IsAbleToHand() end
function s.eqfilter(c,tp)
    return c:IsSetCard(0xf102) and not c:IsForbidden() and c:CheckUniqueOnField(tp,LOCATION_SZONE)
end
function s.groupcheck(g)
    local seen={}
    for c in g:Iter() do
        local code=c:GetCode()
        if (code>=210183801 and code<=210183811) or code==210183816 or code==210183820 then
            if seen[code] then return false end
            seen[code]=true
        end
    end
    return true
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.tgfilter(chkc) end
    if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=5
        and Duel.IsExistingTarget(s.tgfilter,tp,LOCATION_MZONE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
    Duel.SelectTarget(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
    Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
    Duel.SetPossibleOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local tc=Duel.GetFirstTarget()
    if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<5 then return end
    Duel.ConfirmDecktop(tp,5)
    local g=Duel.GetDecktopGroup(tp,5)
    local sg=g:Filter(s.thfilter,nil)
    Duel.DisableShuffleCheck()
    if #sg>0 then Duel.SendtoHand(sg,nil,REASON_EFFECT) end
    local rest=g:Filter(Card.IsLocation,nil,LOCATION_DECK)
    if #rest>0 then
        Duel.DisableShuffleCheck()
        Duel.Remove(rest,POS_FACEDOWN,REASON_EFFECT)
    end
    if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or not tc:IsLocation(LOCATION_MZONE) then return end
    local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
    local pool=Duel.GetMatchingGroup(s.eqfilter,tp,LOCATION_HAND,0,nil,tp)
    if ft<=0 or #pool==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
    Duel.BreakEffect()
    local eqs=aux.SelectUnselectGroup(pool,e,tp,1,ft,s.groupcheck,1,tp,HINTMSG_EQUIP)
    for eq in eqs:Iter() do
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
function s.eqlimit(e,c) return c==e:GetLabelObject() end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToDeckAsCost() end
	Duel.SendtoDeck(e:GetHandler(),nil,2,REASON_COST)
end
function s.filter(c)
	return c:IsSetCard(0xf102) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.filter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	local loc=0
    if Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) then loc=loc|LOCATION_DECK end
    if Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,1,nil) then loc=loc|LOCATION_GRAVE end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,loc)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
    end
end