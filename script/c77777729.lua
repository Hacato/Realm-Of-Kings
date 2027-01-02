local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN)
 W.field(c,EFFECT_UPDATE_ATTACK,LOCATION_FZONE,LOCATION_MZONE,LOCATION_MZONE,function(e,tc) return tc:GetOverlayCount()*200 end,function(e,tc) return tc:IsXyzMonster() end)
 local tg,op=W.search(W.rankspell,LOCATION_DECK)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_FZONE,nil,true,tg,op,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_BOTH_SIDE)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_FZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return W.pzones(tp):IsExists(W.card,1,nil) and Duel.IsExistingMatchingCard(function(tc) return W.mon(tc) and tc:IsAbleToHand() end,tp,LOCATION_DECK,0,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);Duel.SetTargetCard(W.pzones(tp):Filter(W.card,nil):Select(tp,1,1,nil))
 end,function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)>0 then W.add(tp,W.mon,LOCATION_DECK) end end,nil,nil,CATEGORY_DESTROY|CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET)
end
