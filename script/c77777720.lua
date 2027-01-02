local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.xyzbase(c,3,2);W.place(c);W.single(c,EFFECT_DIRECT_ATTACK,1)
 local function f(tc) return tc:IsFaceup() and W.mon(tc) end
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,1,nil) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,nil) end,function(e,tp) local tc=Duel.GetFirstTarget();if c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) then W.single(tc,EFFECT_UPDATE_ATTACK,1000,nil,W.ENDRESET) end end,nil,nil,CATEGORY_ATKCHANGE,EFFECT_FLAG_CARD_TARGET)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,nil) end end,function(e,tp)
  local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil);local ct=0
  for tc in g:Iter() do if not tc:IsImmuneToEffect(e) then Duel.NegateRelatedChain(tc,RESET_TURN_SET);W.single(tc,EFFECT_DISABLE,1,nil,W.ENDRESET);W.single(tc,EFFECT_DISABLE_EFFECT,1,nil,W.ENDRESET);ct=ct+1 end end
  if ct>0 then W.single(c,EFFECT_UPDATE_ATTACK,#g*400,nil,W.ENDRESET);W.lockattack(e,tp,c) end
 end,nil,Cost.DetachFromSelf(1),CATEGORY_DISABLE)
end
