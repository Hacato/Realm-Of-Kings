local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 local f=function(tc) return W.pend(tc) and not tc:IsForbidden() end
 W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,id,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return W.pfree(tp)>0 and Duel.IsExistingMatchingCard(f,tp,LOCATION_DECK,0,1,nil) end end,function(e,tp) local n=W.pfree(tp);if n==0 then return end;local g=Duel.GetMatchingGroup(f,tp,LOCATION_DECK,0,nil);if #g==0 then return end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD);local sg=g:Select(tp,1,math.min(n,#g),nil);for tc in sg:Iter() do if W.pfree(tp)>0 then Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end end end)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_GRAVE,nil,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(function(tc) return W.rankspell(tc) and tc:IsAbleToDeck() end,tp,LOCATION_HAND,0,1,nil) and Duel.IsPlayerCanDraw(tp,1) end end,function(e,tp) local g=Duel.GetMatchingGroup(function(tc) return W.rankspell(tc) and tc:IsAbleToDeck() end,tp,LOCATION_HAND,0,nil);local n=Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT);if n>0 then Duel.Draw(tp,n,REASON_EFFECT) end end,nil,Cost.SelfBanish,CATEGORY_TODECK|CATEGORY_DRAW)
end
