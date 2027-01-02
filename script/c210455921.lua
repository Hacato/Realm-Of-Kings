--Hope for the Future
local s,id=GetID()
function s.initial_effect(c)
	--Activate
	local e1=Fusion.CreateSummonEff{handler=c,fusfilter=aux.FilterBoolFunction(Card.IsSetCard,SET_HERO),matfilter=s.matfilter,extrafil=s.fextra,value=0,chkf=FUSPROC_NOTFUSION|FUSPROC_LISTEDMATS,extratg=s.extratg}
    e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e1:SetCondition(s.condition)
    e1:SetCost(s.cost)
	c:RegisterEffect(e1)
end
s.listed_names={CARD_NEOS,CARD_POLYMERIZATION}
s.listed_series={0x8}
function s.matfilter(c,e,tp)
    return c:IsControler(tp) and c:IsLocation(LOCATION_HAND|LOCATION_MZONE|LOCATION_EXTRA|LOCATION_DECK) and c:IsAbleToGrave()
end
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetPossibleOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK|LOCATION_EXTRA)
end
function s.fextra(e,tp,mg)
	return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(Card.IsAbleToGrave),tp,LOCATION_DECK+LOCATION_EXTRA,0,nil)
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,CARD_NEOS),tp,LOCATION_ONFIELD,0,1,nil)
end
function s.cfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsDiscardable()
end
function s.polyfilter(c)
    return c:IsCode(CARD_POLYMERIZATION) and c:IsAbleToGraveAsCost()
end
function s.polyok(tp)
    local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
    return #g==1 and g:GetFirst():IsFaceup() and g:GetFirst():IsCode(CARD_NEOS)
        and Duel.IsExistingMatchingCard(s.polyfilter,tp,LOCATION_DECK,0,1,nil)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local canDiscard=Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,e:GetHandler())
    local canPoly=s.polyok(tp)
    if chk==0 then return canDiscard or canPoly end
    if canPoly and (not canDiscard or Duel.SelectYesNo(tp,aux.Stringid(id,0))) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
        local g=Duel.SelectMatchingCard(tp,s.polyfilter,tp,LOCATION_DECK,0,1,1,nil)
        Duel.SendtoGrave(g,REASON_COST)
    elseif canDiscard then
        Duel.DiscardHand(tp,s.cfilter,1,1,REASON_COST|REASON_DISCARD,e:GetHandler())
    end
end
