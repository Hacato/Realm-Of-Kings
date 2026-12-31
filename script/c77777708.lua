local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.pendulum(c)
 W.pendboost(c)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return W.pzones(tp):IsExists(W.card,1,nil) and Duel.IsExistingMatchingCard(function(x) return W.st(x) and x:IsAbleToHand() end,tp,LOCATION_DECK,0,1,nil) end
 end,function(e,tp) local g=W.pzones(tp):Filter(W.card,nil);if #g>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);if Duel.Destroy(g:Select(tp,1,1,nil),REASON_EFFECT)>0 then W.add(tp,W.st,LOCATION_DECK) end end end,nil,nil,CATEGORY_DESTROY|CATEGORY_TOHAND)
end
