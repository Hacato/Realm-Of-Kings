--Cross Change
local s,id=GetID()
function s.initial_effect(c)
    local e=Effect.CreateEffect(c)
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e:SetCost(s.cost)
    e:SetTarget(s.target)
    e:SetOperation(s.operation)
    c:RegisterEffect(e)
end
s.listed_names={CARD_NEOS}
s.listed_series={SET_NEO_SPACIAN,SET_HERO}
function s.tdfilter(c,sc,neos)
    if not c:IsMonster() or not c:IsSetCard(sc) then return false end
    if neos then return c:IsAbleToDeckOrExtraAsCost() end
    return c:IsLocation(LOCATION_MZONE) and not c:IsOriginalType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK|TYPE_TOKEN)
        and c:IsAbleToDeckAsCost()
end
function s.spfilter(c,e,tp,sc)
    return c:IsMonster() and c:IsSetCard(sc) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.groups(e,tp,sc1,sc2,neos)
    local g=Duel.GetMatchingGroup(s.tdfilter,tp,neos and (LOCATION_MZONE|LOCATION_GRAVE) or LOCATION_MZONE,0,nil,sc1,neos)
    local sp=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK,0,nil,e,tp,sc2)
    return g,sp
end
function s.check(sp,tp)
    return function(g)
        return #g<=sp:GetClassCount(Card.GetCode) and Duel.GetMZoneCount(tp,g)>=#g
            and (not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) or #g==1)
    end
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local neos=Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,CARD_NEOS),tp,LOCATION_MZONE,0,1,nil)
    local g1,sp1=s.groups(e,tp,SET_NEO_SPACIAN,SET_HERO,neos)
    local g2,sp2=s.groups(e,tp,SET_HERO,SET_NEO_SPACIAN,neos)
    local b1=aux.SelectUnselectGroup(g1,e,tp,1,3,s.check(sp1,tp),0)
    local b2=aux.SelectUnselectGroup(g2,e,tp,1,3,s.check(sp2,tp),0)
    if chk==0 then return b1 or b2 end
    local op=Duel.SelectEffect(tp,{b1,aux.Stringid(id,0)},{b2,aux.Stringid(id,1)})
    local g,sp
    if op==1 then g,sp=g1,sp1 else g,sp=g2,sp2 end
    local sg=aux.SelectUnselectGroup(g,e,tp,1,3,s.check(sp,tp),1,tp,HINTMSG_TODECK)
    e:SetLabel(op,#sg)
    local hidden=sg:Filter(Card.IsFacedown,nil)
    if #hidden>0 then Duel.ConfirmCards(1-tp,hidden) end
    Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    local op,ct=e:GetLabel()
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,ct,tp,LOCATION_DECK)
end
function s.operation(e,tp)
    local op,ct=e:GetLabel()
    if ct==0 or Duel.GetLocationCount(tp,LOCATION_MZONE)<ct then return end
    if ct>1 and Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then return end
    local sc=op==1 and SET_HERO or SET_NEO_SPACIAN
    local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK,0,nil,e,tp,sc)
    if g:GetClassCount(Card.GetCode)<ct then return end
    local sg=aux.SelectUnselectGroup(g,e,tp,ct,ct,aux.dncheck,1,tp,HINTMSG_SPSUMMON)
    if #sg==ct then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP_DEFENSE) end
end
