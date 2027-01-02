--Water Combination of Love
local s,id=GetID()
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_DESTROYED)
 e1:SetCondition(s.condition)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
end
s.listed_names={50000320,50000324}
function s.desfilter(c)
 return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousTypeOnField(TYPE_LINK) and c:IsLinkAbove(4)
end
function s.condition(e,tp,eg)
 return eg:IsExists(s.desfilter,1,nil)
end
function s.filter(c,e,tp,code)
 return c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>=2 and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT)
  and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_HAND|LOCATION_GRAVE,0,1,nil,e,tp,50000320)
  and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_HAND|LOCATION_GRAVE,0,1,nil,e,tp,50000324) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_HAND|LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then return end
 local g1=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.filter),tp,LOCATION_HAND|LOCATION_GRAVE,0,nil,e,tp,50000320)
 local g2=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.filter),tp,LOCATION_HAND|LOCATION_GRAVE,0,nil,e,tp,50000324)
 if #g1==0 or #g2==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local sg=g1:Select(tp,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 sg:Merge(g2:Select(tp,1,1,nil))
 Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
end
