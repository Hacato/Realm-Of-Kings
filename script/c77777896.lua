local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.pendulum(c)
 W.pop(c,"destroy",true,LOCATION_ONFIELD,"both",nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
 local f=function(tc) return W.mon(tc) and tc:IsAbleToRemoveAsCost() end;if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);Duel.Remove(Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil),POS_FACEUP,REASON_COST) end,true,LOCATION_PZONE)
 local function f(tc) return W.card(tc) end
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
  local tg=W.summon(LOCATION_HAND)
  if chk==0 then return W.pzones(tp):IsExists(f,1,nil) and tg(e,tp,eg,ep,ev,re,r,rp,0) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);Duel.SetTargetCard(W.pzones(tp):Filter(f,nil):Select(tp,1,1,nil))
 end,function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) then Duel.Destroy(tc,REASON_EFFECT) end;local tg,op=W.summon(LOCATION_HAND);op(e,tp) end,nil,nil,CATEGORY_DESTROY|CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_CARD_TARGET)
end
