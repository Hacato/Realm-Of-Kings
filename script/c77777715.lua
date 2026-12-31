local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.xyzbase(c,4,2);W.selfsp(c);W.place(c,true)
 local f=Card.IsAbleToHand
 W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,nil,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingTarget(f,tp,0,LOCATION_ONFIELD,1,nil) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND);Duel.SelectTarget(tp,f,tp,0,LOCATION_ONFIELD,1,1,nil)
 end,function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) then Duel.SendtoHand(tc,nil,REASON_EFFECT) end end,function(e) return c:IsSummonType(SUMMON_TYPE_XYZ) end,nil,CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET)
 local tg,op=W.summon(LOCATION_GRAVE,true);W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,{id,1},tg,op,nil,Cost.DetachFromSelf(1),CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_CARD_TARGET)
end
