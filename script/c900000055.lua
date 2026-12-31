-- Ritual Of the Dovakin
local s,id=GetID()
s.listed_series={0x2411}
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetTarget(s.target)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
end
function s.matfilter(c)
 return c:IsMonster() and c:HasLevel() and c:GetLevel()>0 and c:IsAbleToGrave()
end
function s.ritualfilter(c,e,tp,mg)
 return c:IsSetCard(0x2411) and c:IsRitualMonster()
  and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
  and mg:CheckWithSumGreater(Card.GetLevel,c:GetLevel())
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local mg=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_EXTRA,0,nil)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
  and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.ritualfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp,mg) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE)
 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_EXTRA)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 local mg=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_EXTRA,0,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.ritualfilter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp,mg):GetFirst()
 if not tc then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=mg:SelectWithSumGreater(tp,Card.GetLevel,tc:GetLevel())
 if #g==0 then return end
 tc:SetMaterial(g)
 if Duel.SendtoGrave(g,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)~= #g then return end
 if g:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)~=#g then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then tc:CompleteProcedure() end
end
