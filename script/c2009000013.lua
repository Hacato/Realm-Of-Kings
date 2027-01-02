local s,id=GetID()
Duel.LoadScript("abyssal_dread.lua")
local A=AbyssalDread
s.listed_series={A.SET}
function s.initial_effect(c)
 local tg,op=A.search(function(tc) return tc:IsSetCard(A.SET) and not tc:IsCode(id) and tc:IsAbleToHand() end)
 A.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,0,id,tg,function(e,tp)
  if not op(e,tp) then return end
  A.lock(e,tp)
  if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(A.spf,tp,LOCATION_HAND,0,1,nil,e,tp,A.RACE) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then Duel.BreakEffect();A.sp(e,tp,LOCATION_HAND,A.RACE) end
 end,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return c:IsDiscardable() and c:IsAbleToGraveAsCost() end
  Duel.SendtoGrave(c,REASON_COST|REASON_DISCARD)
 end,CATEGORY_TOHAND|CATEGORY_SPECIAL_SUMMON)
 local e=A.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SUMMON_SUCCESS,nil,2,{id,1},A.sptg(LOCATION_GRAVE|LOCATION_REMOVED,RACE_SEASERPENT),function(e,tp) A.sp(e,tp,LOCATION_GRAVE|LOCATION_REMOVED,RACE_SEASERPENT) end,nil,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
 local e2=e:Clone();e2:SetCode(EVENT_SPSUMMON_SUCCESS);e2:SetCondition(function() return c:IsPreviousLocation(LOCATION_DECK|LOCATION_GRAVE) end);c:RegisterEffect(e2)
end
