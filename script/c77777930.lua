local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 local e=W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return W.pzones(tp):IsExists(W.card,1,nil) and Duel.IsExistingMatchingCard(function(tc) return W.rankspell(tc) and tc:IsAbleToHand() end,tp,LOCATION_DECK,0,1,nil) end end,function(e,tp) local g=W.pzones(tp):Filter(W.card,nil);if #g>0 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);if Duel.Destroy(g:Select(tp,1,1,nil),REASON_EFFECT)>0 then W.add(tp,W.rankspell,LOCATION_DECK,1,2) end end end,nil,nil,CATEGORY_DESTROY|CATEGORY_TOHAND)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_GRAVE,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(function(tc) return W.xyz(tc) and tc:IsAbleToExtra() end),tp,LOCATION_GRAVE,0,1,nil) and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(function(tc) return W.rankspell(tc) and tc:IsAbleToHand() end),tp,LOCATION_GRAVE,0,1,nil) end end,function(e,tp) local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(function(tc) return W.xyz(tc) and tc:IsAbleToExtra() end),tp,LOCATION_GRAVE,0,nil);if #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then W.add(tp,W.rankspell,LOCATION_GRAVE) end end,function() return c:GetFlagEffect(id)==0 end,Cost.SelfBanish,CATEGORY_TODECK|CATEGORY_TOHAND)
 W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS,EVENT_TO_GRAVE,nil,nil,nil,nil,function(e) c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1) end)
end
