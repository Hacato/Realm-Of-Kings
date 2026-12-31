local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.pendulum(c)
 W.pdestroysearch(c,true,2,W.mon,LOCATION_DECK)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return #W.pzones(tp,true)>0 end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);local g=W.pzones(tp,true):Select(tp,1,1,nil);Duel.SetTargetCard(g)
 end,function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) and tc:IsLocation(LOCATION_PZONE) then W.swap(tc) end end,nil,nil,nil,EFFECT_FLAG_CARD_TARGET)
 W.mat(c,function(rc) W.grant(rc,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_SPSUMMON_SUCCESS,nil,nil,nil,function(e,tp) Duel.Draw(tp,1,REASON_EFFECT) end,function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ) end,nil,CATEGORY_DRAW) end)
end
