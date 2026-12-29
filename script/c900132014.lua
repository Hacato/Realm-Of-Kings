-- YuYuYu - Great Mankai Awaken
-- scripted by AsahiRei; compatibility correction by Maren Vale
local s,id=GetID()
local SET=0x902
s.listed_series={SET}
s.listed_names={900132013}
function s.initial_effect(c)
    local e=Effect.CreateEffect(c)
    e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK)
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e:SetTarget(s.target)
    e:SetOperation(s.activate)
    c:RegisterEffect(e)
end
function s.tdfilter(c)
    return c:IsRitualMonster() and c:IsLevel(6) and c:IsSetCard(SET) and c:IsAbleToDeck()
        and (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup())
end
function s.spfilter(c,e,tp)
    return c:IsCode(900132013) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
function s.gcheck(sg,e,tp)
    return sg:GetClassCount(Card.GetAttribute)==#sg and Duel.GetMZoneCount(tp,sg,tp)>0
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_GRAVE|LOCATION_MZONE|LOCATION_EXTRA,0,nil)
        return #g>=5 and aux.SelectUnselectGroup(g,e,tp,5,5,s.gcheck,0)
            and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil,e,tp)
    end
    Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,5,tp,LOCATION_GRAVE|LOCATION_MZONE|LOCATION_EXTRA)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK)
end
function s.activate(e,tp)
    local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_GRAVE|LOCATION_MZONE|LOCATION_EXTRA,0,nil)
    if not aux.SelectUnselectGroup(g,e,tp,5,5,s.gcheck,0) then return end
    local sg=aux.SelectUnselectGroup(g,e,tp,5,5,s.gcheck,1,tp,HINTMSG_TODECK)
    if #sg==5 and Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==5 then
        if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,nil,e,tp):GetFirst()
        if tc and Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)>0 then tc:CompleteProcedure() end
    end
end
