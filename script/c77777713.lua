local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.pendulum(c)
 W.pdestroysearch(c,true,2,W.mon,LOCATION_DECK)
 W.single(c,EFFECT_ONLY_BE_ATTACKED)
 W.field(c,EFFECT_ONLY_ATTACK_MONSTER,LOCATION_MZONE,0,LOCATION_MZONE)
 local function f(tc) return tc:IsFaceup() and W.xyz(tc) end
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,1,nil) and not c:IsType(TYPE_TOKEN) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,nil)
 end,function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() and c:IsRelateToEffect(e) then Duel.Overlay(tc,c) end end,nil,nil,nil,EFFECT_FLAG_CARD_TARGET)
end
