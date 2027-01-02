local s,id=GetID()
Duel.LoadScript("nemleria_custom.lua")
local N=NemleriaCustom
s.listed_series={N.SET}
s.listed_names={N.DREAM}
function s.initial_effect(c)
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND|LOCATION_GRAVE,0,nil,N.spself,function(e,tp) N.spselfop(e,tp);N.lock(e,tp,N.never) end,nil,N.banishcost(3),CATEGORY_SPECIAL_SUMMON)
 local function f(tc) return tc:IsLevel(10) and tc:IsRace(RACE_BEAST) and tc:IsAbleToGrave() and (tc:IsLocation(LOCATION_HAND) or tc:IsFaceup()) end
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetMZoneCount(tp)>0 and Duel.IsExistingMatchingCard(f,tp,LOCATION_HAND|LOCATION_MZONE,0,1,c) and Duel.IsExistingMatchingCard(N.summonf,tp,LOCATION_DECK,0,1,nil,e,tp) end
 end,function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE);local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_HAND|LOCATION_MZONE,0,1,1,c)
  if #g>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local sg=Duel.SelectMatchingCard(tp,N.summonf,tp,LOCATION_DECK,0,1,1,nil,e,tp);if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end end
 end,nil,nil,CATEGORY_TOGRAVE|CATEGORY_SPECIAL_SUMMON)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_UPDATE_ATTACK);e:SetRange(LOCATION_MZONE);e:SetTargetRange(LOCATION_MZONE,0);e:SetTarget(function(e,tc) return N.mon(tc) end);e:SetValue(function(e) return N.fd(e:GetHandlerPlayer())*100 end);c:RegisterEffect(e)
end
