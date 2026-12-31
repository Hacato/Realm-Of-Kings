local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 local function f(tc) return W.mon(tc) and tc:IsAbleToDeck() and (not tc:IsLocation(LOCATION_MZONE) or tc:IsFaceup()) end
 local function eligible(tp,sg)
  return Duel.GetMatchingGroupCount(function(tc) return W.mon(tc) and tc:IsAbleToHand() end,tp,LOCATION_DECK,0,nil)+sg:FilterCount(function(tc) return tc:IsAbleToHand() and not tc:IsOriginalType(TYPE_EXTRA) end,nil)>=2
 end
 W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(f),tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil);return aux.SelectUnselectGroup(g,e,tp,4,4,function(sg) return eligible(tp,sg) end,0) end
 end,function(e,tp)
 local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(f),tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil)
 local g=aux.SelectUnselectGroup(mg,e,tp,4,4,function(sg) return eligible(tp,sg) end,1,tp,HINTMSG_TODECK)
 if #g==4 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==4 then W.add(tp,W.mon,LOCATION_DECK,2,2) end end,nil,nil,CATEGORY_TODECK|CATEGORY_TOHAND)
 local tg,op=W.search(W.rankspell,LOCATION_GRAVE);W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_GRAVE,nil,id,tg,op,nil,Cost.SelfBanish,CATEGORY_TOHAND)
end
