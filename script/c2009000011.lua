local s,id=GetID()
Duel.LoadScript("abyssal_dread.lua")
local A=AbyssalDread
s.listed_series={A.SET}
function s.initial_effect(c)
 local f=function(tc) return A.sea(tc) and tc:IsAbleToHand() end
 local tg,op=A.search(f)
 A.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and tg(e,tp,eg,ep,ev,re,r,rp,0) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,LOCATION_HAND);tg(e,tp,eg,ep,ev,re,r,rp,1)
 end,function(e,tp)
  if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then A.lock(e,tp);op(e,tp) end
 end,nil,Cost.Discard(A.disc,true),CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND)
 local ff=function(tc) return tc:IsRace(RACE_AQUA) and tc:IsAbleToGrave() end
 A.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,1,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(ff,tp,LOCATION_DECK,0,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
 end,function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE);local g=Duel.SelectMatchingCard(tp,ff,tp,LOCATION_DECK,0,1,1,nil);if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end
 end,function(e) return c:IsReason(REASON_SYNCHRO|REASON_LINK) and c:GetReasonCard() and A.sea(c:GetReasonCard()) end,nil,CATEGORY_TOGRAVE,EFFECT_FLAG_DELAY)
end
