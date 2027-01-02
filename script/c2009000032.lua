local s,id=GetID()
Duel.LoadScript("rose_custom.lua")
local R=RoseCustom
s.listed_series={R.SET}
function s.initial_effect(c)
 R.sync(c)
 local f=function(tc) return tc:IsRace(RACE_PLANT) and tc:IsAbleToGrave() end
 R.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK,0,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
 end,function(e,tp) Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE);local g=Duel.SelectMatchingCard(tp,f,tp,LOCATION_DECK,0,1,1,nil);if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end end,nil,nil,CATEGORY_TOGRAVE,EFFECT_FLAG_DELAY)
 R.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE|LOCATION_REMOVED) and R.spf(chkc,e,tp) end
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(aux.NecroValleyFilter(R.spf),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil,e,tp) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(R.spf),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil,e,tp);Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
 end,function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end end,nil,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_CARD_TARGET)
end
