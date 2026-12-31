local s,id=GetID()
Duel.LoadScript("biome.lua")
local B=BiomeCustom
s.listed_series={B.SET}
function s.initial_effect(c)
 B.ritbase(c);B.pend(c);Ritual.AddWholeLevelTribute(c,B.rit)
 local f=function(tc) return tc:IsRace(RACE_PLANT) and tc:IsRitualMonster() and tc:IsAbleToHand() end
 B.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,0,true,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and f(chkc) end
  if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_GRAVE,0,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectTarget(tp,f,tp,LOCATION_GRAVE,0,1,1,nil);Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
 end,function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) then Duel.SendtoHand(tc,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,tc) end end,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET)
 B.pop(c,id,1,false)
 B.negate(c,id,2,function(e,tp) return Duel.IsTurnPlayer(1-tp) end,Cost.Discard(nil,false),false,true)
end
